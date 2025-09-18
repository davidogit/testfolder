# services.py - New file for payment business logic

import logging
from decimal import Decimal
from typing import Dict, Any, Optional
from django.db import transaction
from django.utils import timezone

from .models import PaymentRequest, Transaction, PaymentType, PaymentStatus
from .utils import PaystackAPI
from contributions.models import StaffAPI, Membership
from MultiScheme.models import InvestmentScheme, Tenant
from Fund.models import Suppliers

logger = logging.getLogger(__name__)


class PaymentService:
    """Centralized payment service for handling all payment operations"""
    
    def __init__(self, tenant: Tenant):
        self.tenant = tenant
    
    def create_member_deposit_payment(
        self, 
        staff_id: int, 
        scheme_id: int, 
        amount: Decimal, 
        email: str
    ) -> Dict[str, Any]:
        """
        Create and initialize a member deposit payment
        
        Args:
            staff_id: Staff member ID
            scheme_id: Investment scheme ID
            amount: Payment amount
            email: Email for payment notifications
            
        Returns:
            Dict containing payment initialization result
        """
        try:
            with transaction.atomic():
                # Validate staff and scheme
                staff = StaffAPI.objects.get(
                    staff_number=staff_id, 
                    tenant=self.tenant
                )
                scheme = InvestmentScheme.objects.get(
                    id=scheme_id, 
                    tenant=self.tenant, 
                    approved=True
                )
                
                # Check if staff is enrolled in scheme
                membership = Membership.objects.filter(
                    tenant=self.tenant,
                    scheme=scheme,
                    staff=staff
                ).exists()
                
                if not membership:
                    return {
                        'status': False,
                        'message': 'Staff member is not enrolled in this scheme'
                    }
                
                # Validate amount
                if amount < Decimal('1.00'):
                    return {
                        'status': False,
                        'message': 'Minimum payment amount is GHS 1.00'
                    }
                
                # Create payment request
                payment_request = PaymentRequest.create_member_deposit(
                    tenant=self.tenant,
                    scheme=scheme,
                    staff=staff,
                    amount=amount,
                    email=email
                )
                
                # Initialize payment with Paystack
                result = payment_request.initiate_payment()
                
                if result.get('status'):
                    return {
                        'status': True,
                        'payment_request_id': payment_request.id,
                        'reference': payment_request.reference,
                        'authorization_url': payment_request.authorization_url,
                        'access_code': payment_request.access_code,
                        'amount_in_kobo': int(amount * 100)
                    }
                else:
                    return result
                    
        except StaffAPI.DoesNotExist:
            return {
                'status': False,
                'message': 'Staff member not found'
            }
        except InvestmentScheme.DoesNotExist:
            return {
                'status': False,
                'message': 'Investment scheme not found or not approved'
            }
        except Exception as e:
            logger.error(f"Error creating member deposit payment: {str(e)}")
            return {
                'status': False,
                'message': 'An error occurred while creating the payment'
            }
    
    def create_supplier_payment(
        self, 
        supplier_id: int, 
        amount: Decimal, 
        email: str,
        description: Optional[str] = None
    ) -> Dict[str, Any]:
        """
        Create and initialize a supplier payment
        
        Args:
            supplier_id: Supplier ID
            amount: Payment amount
            email: Email for payment notifications
            description: Optional payment description
            
        Returns:
            Dict containing payment initialization result
        """
        try:
            with transaction.atomic():
                # Validate supplier
                supplier = Suppliers.objects.get(
                    id=supplier_id,
                    tenant=self.tenant,
                    is_active=True
                )
                
                # Validate amount
                if amount < Decimal('1.00'):
                    return {
                        'status': False,
                        'message': 'Minimum payment amount is GHS 1.00'
                    }
                
                # Create payment request
                payment_request = PaymentRequest.create_supplier_payment(
                    tenant=self.tenant,
                    supplier=supplier,
                    amount=amount,
                    email=email
                )
                
                # Initialize payment with Paystack
                result = payment_request.initiate_payment()
                
                if result.get('status'):
                    return {
                        'status': True,
                        'payment_request_id': payment_request.id,
                        'reference': payment_request.reference,
                        'authorization_url': payment_request.authorization_url,
                        'access_code': payment_request.access_code
                    }
                else:
                    return result
                    
        except Suppliers.DoesNotExist:
            return {
                'status': False,
                'message': 'Supplier not found'
            }
        except Exception as e:
            logger.error(f"Error creating supplier payment: {str(e)}")
            return {
                'status': False,
                'message': 'An error occurred while creating the payment'
            }
    
    def verify_and_complete_payment(self, reference: str) -> Dict[str, Any]:
        """
        Verify payment with Paystack and complete the transaction
        
        Args:
            reference: Payment reference to verify
            
        Returns:
            Dict containing verification result
        """
        try:
            # Get payment request
            payment_request = PaymentRequest.objects.get(
                reference=reference,
                tenant=self.tenant
            )
            
            if payment_request.status == PaymentStatus.SUCCESS:
                return {
                    'status': True,
                    'message': 'Payment already completed',
                    'payment_request': payment_request
                }
            
            # Verify with Paystack
            verification_result = PaystackAPI.verify_transaction(reference)
            
            if not verification_result.get('status'):
                return {
                    'status': False,
                    'message': 'Payment verification failed',
                    'details': verification_result.get('message', 'Unknown error')
                }
            
            paystack_data = verification_result.get('data', {})
            
            if paystack_data.get('status') == 'success':
                # Verify amount matches
                verified_amount = Decimal(str(paystack_data.get('amount', 0))) / 100
                if abs(verified_amount - payment_request.amount) > Decimal('0.01'):
                    logger.error(f"Amount mismatch for payment {reference}: expected {payment_request.amount}, got {verified_amount}")
                    return {
                        'status': False,
                        'message': 'Payment amount verification failed'
                    }
                
                # Complete the payment
                success = payment_request.handle_successful_payment(paystack_data)
                
                if success:
                    return {
                        'status': True,
                        'message': 'Payment completed successfully',
                        'payment_request': payment_request
                    }
                else:
                    return {
                        'status': False,
                        'message': 'Error completing payment'
                    }
                    
            elif paystack_data.get('status') == 'failed':
                payment_request.status = PaymentStatus.FAILED
                payment_request.save(update_fields=['status'])
                return {
                    'status': False,
                    'message': 'Payment failed',
                    'details': paystack_data.get('gateway_response', 'Payment was not successful')
                }
            else:
                return {
                    'status': False,
                    'message': 'Payment still processing',
                    'details': f"Current status: {paystack_data.get('status', 'unknown')}"
                }
                
        except PaymentRequest.DoesNotExist:
            return {
                'status': False,
                'message': 'Payment request not found'
            }
        except Exception as e:
            logger.error(f"Error verifying payment {reference}: {str(e)}")
            return {
                'status': False,
                'message': 'An error occurred during payment verification'
            }
    
    def get_member_balance(self, staff_id: int, scheme_id: int) -> Dict[str, Any]:
        """
        Get available balance for a member in a specific scheme
        
        Args:
            staff_id: Staff member ID
            scheme_id: Investment scheme ID
            
        Returns:
            Dict containing balance information
        """
        try:
            # Get staff and scheme
            staff = StaffAPI.objects.get(
                staff_number=staff_id,
                tenant=self.tenant
            )
            scheme = InvestmentScheme.objects.get(
                id=scheme_id,
                tenant=self.tenant,
                approved=True
            )
            
            # Get membership
            membership = Membership.objects.filter(
                tenant=self.tenant,
                scheme=scheme,
                staff=staff
            ).first()
            
            if not membership:
                return {
                    'status': False,
                    'message': 'Member is not enrolled in this scheme',
                    'balance': '0.00'
                }
            
            # Calculate available balance
            if hasattr(membership, 'total_earnings') and membership.total_earnings:
                available_balance = membership.total_earnings
            else:
                # Fallback calculation
                from contributions.models import Contribution
                total_contributions = Contribution.objects.filter(
                    member=staff,
                    investment_scheme=scheme,
                    approved_contribution=True
                ).aggregate(
                    total=models.Sum('employee_amount') + models.Sum('employer_amount')
                )['total'] or Decimal('0.00')
                
                profits = getattr(membership, 'profits', Decimal('0.00')) or Decimal('0.00')
                available_balance = total_contributions + profits
            
            return {
                'status': True,
                'balance': f"{available_balance:.2f}",
                'scheme_name': scheme.name,
                'member_name': f"{staff.first_name} {staff.last_name}"
            }
            
        except StaffAPI.DoesNotExist:
            return {
                'status': False,
                'message': 'Staff member not found',
                'balance': '0.00'
            }
        except InvestmentScheme.DoesNotExist:
            return {
                'status': False,
                'message': 'Investment scheme not found',
                'balance': '0.00'
            }
        except Exception as e:
            logger.error(f"Error getting member balance: {str(e)}")
            return {
                'status': False,
                'message': 'An error occurred while fetching balance',
                'balance': '0.00'
            }


class WebhookService:
    """Service for handling Paystack webhooks"""
    
    @staticmethod
    def handle_payment_webhook(payload: Dict[str, Any]) -> Dict[str, Any]:
        """
        Handle incoming Paystack webhook for payment events
        
        Args:
            payload: Webhook payload from Paystack
            
        Returns:
            Dict containing processing result
        """
        try:
            event = payload.get('event')
            data = payload.get('data', {})
            reference = data.get('reference')
            
            if not reference:
                return {
                    'status': False,
                    'message': 'No reference in webhook payload'
                }
            
            # Get payment request
            try:
                payment_request = PaymentRequest.objects.get(reference=reference)
            except PaymentRequest.DoesNotExist:
                logger.warning(f"Payment request not found for reference: {reference}")
                return {
                    'status': False,
                    'message': 'Payment request not found'
                }
            
            # Handle different webhook events
            if event == 'charge.success':
                if payment_request.status != PaymentStatus.SUCCESS:
                    # Verify the payment again to be sure
                    verification_result = PaystackAPI.verify_transaction(reference)
                    
                    if verification_result.get('status') and verification_result.get('data', {}).get('status') == 'success':
                        success = payment_request.handle_successful_payment(data)
                        
                        if success:
                            logger.info(f"Payment completed via webhook: {reference}")
                            return {
                                'status': True,
                                'message': 'Payment completed successfully'
                            }
                        else:
                            return {
                                'status': False,
                                'message': 'Error completing payment'
                            }
                else:
                    return {
                        'status': True,
                        'message': 'Payment already completed'
                    }
                    
            elif event == 'charge.failed':
                payment_request.status = PaymentStatus.FAILED
                payment_request.save(update_fields=['status'])
                logger.info(f"Payment failed via webhook: {reference}")
                return {
                    'status': True,
                    'message': 'Payment failure recorded'
                }
            
            else:
                logger.info(f"Unhandled webhook event: {event}")
                return {
                    'status': True,
                    'message': 'Event acknowledged but not processed'
                }
                
        except Exception as e:
            logger.error(f"Error handling payment webhook: {str(e)}")
            return {
                'status': False,
                'message': 'Error processing webhook'
            }