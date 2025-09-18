from django.shortcuts import render
import json
import uuid
import logging
from decimal import Decimal, InvalidOperation
from django.conf import settings
from django.http import JsonResponse, HttpResponse
from django.shortcuts import render
from django.views import View
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_POST, require_GET
from django.utils.decorators import method_decorator
from django.urls import reverse
from django_ratelimit.decorators import ratelimit

from Admin.decorators import role_required
from Member.decorators import tenant_required, tenant_login_required
from MultiScheme.models import InvestmentScheme
from Payments.models import Transaction
from Fund.models import Suppliers
from .services import PaymentService, WebhookService
from .models import PaymentRequest
from .utils import PaystackAPI
from django.views.generic import ListView
from .models import WithdrawalRequest
from MultiScheme.models import InvestmentScheme
from contributions.models import StaffAPI
from approval_workflow.approval_engine import ApprovalWorkflowEngine
from approval_workflow.models import ApprovalActionType
from Member.tasks import notify_user_email_sms


logger = logging.getLogger(__name__)


# Unified Payment Creation View
@method_decorator(tenant_login_required, name="dispatch")
@method_decorator(tenant_required, name='dispatch')
@method_decorator(role_required(role=['Member', 'Admin']), name='dispatch')
@method_decorator(ratelimit(key='ip', rate='5/m', method='POST'), name='post')
class CreatePaymentView(View):
    
    
    template_name = 'Payments/create_payment.html'

    def get(self, request, *args, **kwargs):
        tenant = request.tenant
        payment_type = kwargs.get('payment_type', 'member_deposit')
        
        context = {
            'PAYSTACK_PUBLIC_KEY': settings.PAYSTACK_PUBLIC_KEY,
            'reference': str(uuid.uuid4()),
            'payment_type': payment_type,
        }
        
        if payment_type == 'member_deposit':
            context['schemes'] = InvestmentScheme.objects.filter(
                tenant=tenant, 
                approved=True
            )
            context['title'] = 'Make a Deposit'
            context['description'] = 'Contribute to your selected scheme'
            
        elif payment_type == 'supplier_payment':
            context['suppliers'] = Suppliers.objects.filter(
                tenant=tenant, 
                is_active=True
            )
            context['title'] = 'Pay Supplier'
            context['description'] = 'Make payment to supplier'
            
        return render(request, self.template_name, context)

    def post(self, request, *args, **kwargs):
        try:
            data = json.loads(request.body)
            tenant = request.tenant
            payment_type = kwargs.get('payment_type', 'member_deposit')
            
            # Common validation
            amount = data.get('amount')
            email = data.get('email')
            reference = data.get('reference')

            if not all([amount, email, reference]):
                return JsonResponse({
                    'status': 'error', 
                    'message': 'Missing required fields.'
                }, status=400)

            try:
                amount = Decimal(str(amount))
            except (ValueError, InvalidOperation):
                return JsonResponse({
                    'status': 'error', 
                    'message': 'Invalid amount format.'
                }, status=400)

            # Check for duplicate reference
            if PaymentRequest.objects.filter(reference=reference).exists():
                return JsonResponse({
                    'status': 'error', 
                    'message': 'Duplicate reference detected.'
                }, status=400)

            payment_service = PaymentService(tenant)

            # Handle different payment types
            if payment_type == 'member_deposit':
                result = self._handle_member_deposit(
                    request, data, payment_service, amount, email
                )
            elif payment_type == 'supplier_payment':
                result = self._handle_supplier_payment(
                    request, data, payment_service, amount, email
                )
            else:
                return JsonResponse({
                    'status': 'error',
                    'message': 'Invalid payment type.'
                }, status=400)

            return JsonResponse(result)

        except json.JSONDecodeError:
            logger.error("Invalid JSON in request body")
            return JsonResponse({
                'status': 'error', 
                'message': 'Invalid JSON in request body'
            }, status=400)
        except Exception as e:
            logger.error(f"Unexpected error in CreatePaymentView: {str(e)}")
            return JsonResponse({
                'status': 'error', 
                'message': 'An unexpected error occurred.'
            }, status=500)

    def _handle_member_deposit(self, request, data, payment_service, amount, email):
        """Handle member deposit payment creation"""
        scheme_id = data.get('scheme_id')
        staff_id = request.user.member.staff_id if hasattr(request.user, 'member') else None
        
        if not scheme_id or not staff_id:
            return {
                'status': 'error',
                'message': 'Scheme selection and staff ID are required.'
            }

        try:
            scheme_id = int(scheme_id)
            staff_id = int(staff_id)
        except (ValueError, TypeError):
            return {
                'status': 'error',
                'message': 'Invalid scheme or staff ID.'
            }

        result = payment_service.create_member_deposit_payment(
            staff_id=staff_id,
            scheme_id=scheme_id,
            amount=amount,
            email=email
        )

        if result.get('status'):
            # Add redirect URL for member deposits
            history_url = reverse('transaction_history', kwargs={
                'tenant_id': request.tenant.id,
                'staff_id': staff_id
            })
            result['redirect_url'] = history_url
            
        return result

    def _handle_supplier_payment(self, request, data, payment_service, amount, email):
        """Handle supplier payment creation"""
        supplier_id = data.get('supplier_id')
        description = data.get('description', '')
        
        if not supplier_id:
            return {
                'status': 'error',
                'message': 'Supplier selection is required.'
            }

        try:
            supplier_id = int(supplier_id)
        except (ValueError, TypeError):
            return {
                'status': 'error',
                'message': 'Invalid supplier ID.'
            }

        return payment_service.create_supplier_payment(
            supplier_id=supplier_id,
            amount=amount,
            email=email,
            description=description
        )


# Enhanced Balance View
@method_decorator(tenant_login_required, name="dispatch")
@method_decorator(tenant_required, name='dispatch')
@method_decorator(role_required(role=['Member']), name='dispatch')
class GetBalanceView(View):
    """Get member balance for a specific scheme"""
    
    def get(self, request, *args, **kwargs):
        scheme_id = self.kwargs.get("scheme_id")
        staff_id = self.kwargs.get("staff_id")
        tenant = getattr(request, 'tenant', None)
        
        if not tenant:
            return JsonResponse({
                'status': 'error',
                'message': 'Tenant not found.',
                'balance': '0.00'
            }, status=400)

        try:
            scheme_id = int(scheme_id)
            staff_id = int(staff_id)
        except (ValueError, TypeError):
            return JsonResponse({
                'status': 'error',
                'message': 'Invalid scheme or staff ID.',
                'balance': '0.00'
            }, status=400)

        payment_service = PaymentService(tenant)
        result = payment_service.get_member_balance(staff_id, scheme_id)
        
        return JsonResponse(result)


# Enhanced Verification View
@require_GET
def verify_payment(request, reference):
    """Verify payment status with Paystack"""
    try:
        tenant = getattr(request, 'tenant', None)
        if not tenant:
            return JsonResponse({
                'status': 'error',
                'message': 'Tenant not found.'
            }, status=400)

        payment_service = PaymentService(tenant)
        result = payment_service.verify_and_complete_payment(reference)
        
        return JsonResponse(result)
        
    except Exception as e:
        logger.error(f"Error in verify_payment: {str(e)}")
        return JsonResponse({
            'status': 'error',
            'message': 'Verification failed.'
        }, status=500)


# Webhook Handler
@csrf_exempt
@require_POST
def paystack_webhook(request):
    """Handle Paystack webhooks"""
    try:
        # Verify webhook signature (optional but recommended)
        signature = request.headers.get('X-Paystack-Signature')
        
        if signature:
            import hmac
            import hashlib
            
            secret = settings.PAYSTACK_SECRET_KEY.encode('utf-8')
            body = request.body
            expected_signature = hmac.new(secret, body, hashlib.sha512).hexdigest()
            
            if not hmac.compare_digest(signature, expected_signature):
                logger.warning("Invalid webhook signature")
                return HttpResponse(status=400)

        # Parse webhook payload
        payload = json.loads(request.body)
        
        # Process webhook
        result = WebhookService.handle_payment_webhook(payload)
        
        if result.get('status'):
            return HttpResponse(status=200)
        else:
            logger.error(f"Webhook processing failed: {result.get('message')}")
            return HttpResponse(status=400)
            
    except json.JSONDecodeError:
        logger.error("Invalid JSON in webhook payload")
        return HttpResponse(status=400)
    except Exception as e:
        logger.error(f"Error processing webhook: {str(e)}")
        return HttpResponse(status=500)


# Enhanced Withdrawal View (updated to work with new architecture)
@method_decorator(tenant_login_required, name="dispatch")
@method_decorator(tenant_required, name='dispatch')
@method_decorator(role_required(role=['Member']), name='dispatch')
class WithdrawalView(View):
    """Handle member withdrawal requests"""
    
    template_name = 'Payments/withdrawal.html'

    def get_context_data(self, **kwargs):
        context = {}
        tenant = getattr(self.request, 'tenant', None)
        if tenant:
            context["schemes"] = InvestmentScheme.objects.filter(
                tenant=tenant, 
                approved=True
            )
        return context

    def get(self, request, *args, **kwargs):
        context = self.get_context_data()
        return render(request, self.template_name, context)

    def post(self, request, *args, **kwargs):
        try:
            data = json.loads(request.body)
            tenant = request.tenant
            member = request.user.member
            scheme_id = data.get('scheme_id')
            amount = data.get('amount')

            if not all([scheme_id, amount, member]):
                return JsonResponse({
                    'status': 'error', 
                    'message': 'Missing required fields.'
                }, status=400)

            try:
                amount = Decimal(str(amount))
                scheme_id = int(scheme_id)
            except (ValueError, InvalidOperation, TypeError):
                return JsonResponse({
                    'status': 'error',
                    'message': 'Invalid amount or scheme ID.'
                }, status=400)

            if amount <= 0:
                return JsonResponse({
                    'status': 'error',
                    'message': 'Withdrawal amount must be greater than zero.'
                }, status=400)

            # Check balance first
            payment_service = PaymentService(tenant)
            balance_result = payment_service.get_member_balance(
                member.staff_id, 
                scheme_id
            )
            
            if not balance_result.get('status'):
                return JsonResponse({
                    'status': 'error',
                    'message': balance_result.get('message', 'Unable to check balance.')
                }, status=400)

            available_balance = Decimal(balance_result.get('balance', '0'))
            if amount > available_balance:
                return JsonResponse({
                    'status': 'error',
                    'message': f'Insufficient balance. Available: GHS {available_balance}'
                }, status=400)

            
            
            
            scheme = InvestmentScheme.objects.get(
                id=scheme_id, 
                tenant=tenant, 
                approved=True
            )
            staff = StaffAPI.objects.get(
                tenant=tenant,
                staff_number=member.staff_id
            )

            withdrawal_request = WithdrawalRequest.create_withdrawal_request(
                tenant=tenant,
                staff=staff,
                scheme=scheme,
                amount=amount
            )

            if not withdrawal_request:
                return JsonResponse({
                    'status': 'error',
                    'message': 'Failed to create withdrawal request.'
                }, status=400)

            
            
            engine = ApprovalWorkflowEngine(
                tenant=tenant,
                target_object=withdrawal_request,
                action_type=ApprovalActionType.MEMBER_WITHDRAWAL_INITIAL_APPROVAL.value
            )
            engine.start_workflow()

            # Send notifications (existing logic)
            
            notify_user_email_sms.delay(
                tenant_id=tenant.id,
                member_name=member.user.get_full_name(),
                first_name=member.user.first_name,
                last_name=member.user.last_name,
                user_email=member.user.email,
                tel_number=member.tel_number,
                amount=amount,
                scheme_name=scheme.name
            )

            return JsonResponse({
                'status': 'success',
                'message': 'Withdrawal request submitted for approval.'
            })

        except Exception as e:
            logger.error(f"Unexpected error in WithdrawalView: {str(e)}")
            return JsonResponse({
                'status': 'error', 
                'message': 'An unexpected error occurred.'
            }, status=500)


# Payment Status View
@method_decorator(tenant_login_required, name="dispatch")
@method_decorator(tenant_required, name='dispatch')
class PaymentStatusView(View):
    """Get payment status"""
    
    def get(self, request, reference):
        try:
            tenant = request.tenant
            payment_request = PaymentRequest.objects.get(
                reference=reference,
                tenant=tenant
            )
            
            return JsonResponse({
                'status': 'success',
                'payment_status': payment_request.status,
                'amount': str(payment_request.amount),
                'created_at': payment_request.created_at.isoformat(),
                'payment_type': payment_request.payment_type
            })
            
        except PaymentRequest.DoesNotExist:
            return JsonResponse({
                'status': 'error',
                'message': 'Payment not found.'
            }, status=404)
        except Exception as e:
            logger.error(f"Error getting payment status: {str(e)}")
            return JsonResponse({
                'status': 'error',
                'message': 'Error retrieving payment status.'
            }, status=500)


@method_decorator(tenant_login_required, name="dispatch")
@method_decorator(tenant_required, name='dispatch')
@method_decorator(role_required(role=['Member']), name='dispatch')
class TransactionView(ListView):
    model = Transaction
    template_name = 'payments/transaction_history.html'
    paginate_by = 10
    context_object_name = 'transactions'

    def get_queryset(self):
        tenant = self.request.tenant
        staff_id = self.kwargs.get('staff_id')

        # Get filter parameters
        scheme_id = self.request.GET.get('scheme_id')
        status = self.request.GET.get('status')
        transaction_type = self.request.GET.get('transaction_type')
        payment_method = self.request.GET.get('payment_method')
        date_from = self.request.GET.get('date_from')
        date_to = self.request.GET.get('date_to')
        search = self.request.GET.get('search')
        sort_by = self.request.GET.get('sort', '-transaction_date')
        page_size = self.request.GET.get('page_size', self.paginate_by)

        # Update paginate_by if page_size is provided
        self.paginate_by = int(page_size) if page_size and page_size.isdigit() else self.paginate_by

        # Get staff object
        staff = get_object_or_404(StaffAPI, tenant=tenant, staff_number=staff_id)

        # Query Transactions (includes WithdrawalRequest transactions)
        transactions = Transaction.objects.filter(staff=staff, tenant=tenant)

        # Apply filters
        if scheme_id:
            transactions = transactions.filter(scheme__id=scheme_id)
        if status:
            transactions = transactions.filter(status=status)
        if transaction_type:
            transactions = transactions.filter(transaction_type=transaction_type)
        if payment_method:
            transactions = transactions.filter(payment_method=payment_method)
        if date_from:
            transactions = transactions.filter(transaction_date__gte=date_from)
        if date_to:
            transactions = transactions.filter(transaction_date__lte=date_to)
        if search:
            transactions = transactions.filter(
                Q(id__icontains=search) | 
                Q(reference_number__icontains=search)
            )

        # Sorting
        transactions = transactions.order_by(sort_by)
        return transactions

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        tenant = self.request.tenant
        staff_id = self.kwargs.get('staff_id')

        try:
            staff = get_object_or_404(StaffAPI, tenant=tenant, staff_number=staff_id)
            context['schemes'] = staff.investment_scheme.all()
        except StaffAPI.DoesNotExist:
            context['error'] = 'No transaction data available for this user'

        # Add current filter parameters to context for preserving them in pagination
        context['current_filters'] = self.request.GET.urlencode()
        
        return context

    def render_to_response(self, context, **response_kwargs):
        if self.request.headers.get('X-Requested-With') == 'XMLHttpRequest':
            # AJAX request - return JSON data
            transactions_data = []
            for transaction in context['transactions']:
                transactions_data.append({
                    'id': transaction.id,
                    'date': transaction.transaction_date.strftime("%M %d, %Y") if transaction.transaction_date else transaction.request_date.strftime("%M %d, %Y"),
                    'time': transaction.transaction_date.strftime("%h:%i %A") if transaction.transaction_date else transaction.request_date.strftime("%h:%i %A"),
                    'amount': f"GHS {transaction.amount:.2f}",
                    'type': transaction.transaction_type,
                    'payment_method': transaction.payment_method or 'N/A',
                    'status': transaction.status if transaction.status else ('completed' if transaction.approved else 'pending')
                })
            
            data = {
                'transactions': transactions_data,
                'has_next': context['page_obj'].has_next(),
                'has_previous': context['page_obj'].has_previous(),
                'num_pages': context['page_obj'].paginator.num_pages,
                'current_page': context['page_obj'].number,
                'total_count': context['page_obj'].paginator.count
            }
            return JsonResponse(data)
        else:
            # Regular request - return HTML
            return super().render_to_response(context, **response_kwargs)