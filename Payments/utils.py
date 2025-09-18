import requests
import hashlib
import hmac
from django.conf import settings
import logging
from decimal import Decimal
import json

logger = logging.getLogger(__name__)

class PaystackAPI:
    base_url = "https://api.paystack.co"
    
    @classmethod
    def _get_headers(cls):
        """Get headers with proper validation"""
        secret_key = getattr(settings, 'PAYSTACK_SECRET_KEY', None)
        if not secret_key:
            raise ValueError("PAYSTACK_SECRET_KEY is not configured in settings")
        
        return {
            "Authorization": f"Bearer {secret_key}",
            "Content-Type": "application/json"
        }
    
    @classmethod
    def _convert_amount_to_kobo(cls, amount):
        """Convert amount to smallest currency unit (kobo for NGN, pesewas for GHS)"""
        try:
            # Convert to Decimal for precise calculation
            decimal_amount = Decimal(str(amount))
            return int(decimal_amount * 100)
        except (ValueError, TypeError) as e:
            logger.error(f"Invalid amount format: {amount}, Error: {e}")
            raise ValueError(f"Invalid amount: {amount}")
    
    @classmethod
    def _convert_amount_from_kobo(cls, amount_in_kobo):
        """Convert amount from smallest currency unit back to main unit"""
        try:
            return Decimal(str(amount_in_kobo)) / 100
        except (ValueError, TypeError) as e:
            logger.error(f"Invalid kobo amount format: {amount_in_kobo}, Error: {e}")
            return Decimal('0.00')
    
    @classmethod
    def verify_transaction(cls, reference):
        """
        Verify a Paystack transaction with comprehensive error handling
        
        Args:
            reference (str): Transaction reference to verify
            
        Returns:
            dict: API response data or error information
        """
        if not reference:
            return {
                "status": False,
                "message": "Transaction reference is required",
                "data": None
            }
        
        try:
            # Validate configuration
            headers = cls._get_headers()
            if not cls.base_url:
                raise ValueError("Base URL is not configured")
            
            # Construct URL
            url = f"{cls.base_url}/transaction/verify/{reference}"
            
            logger.info(f"Verifying transaction with reference: {reference}")
            
            # Make the request with timeout
            response = requests.get(
                url, 
                headers=headers,
                timeout=30  # 30 second timeout
            )
            
            # Raise an exception for bad status codes
            response.raise_for_status()
            
            # Parse JSON response
            try:
                response_data = response.json()
                
                # Log successful verification
                if response_data.get('status'):
                    logger.info(f"Transaction {reference} verified successfully")
                else:
                    logger.warning(f"Transaction {reference} verification failed: {response_data.get('message', 'Unknown error')}")
                
                return response_data
                
            except ValueError as json_error:
                logger.error(f"Invalid JSON response from Paystack: {json_error}")
                return {
                    "status": False,
                    "message": "Invalid response format from payment gateway",
                    "data": None
                }
                
        except ValueError as config_error:
            logger.error(f"Configuration error: {config_error}")
            return {
                "status": False,
                "message": "Payment gateway configuration error",
                "data": None
            }
            
        except requests.exceptions.Timeout:
            logger.error(f"Timeout verifying transaction {reference}")
            return {
                "status": False,
                "message": "Request timeout - please try again",
                "data": None
            }
            
        except requests.exceptions.ConnectionError:
            logger.error(f"Connection error verifying transaction {reference}")
            return {
                "status": False,
                "message": "Unable to connect to payment gateway",
                "data": None
            }
            
        except requests.exceptions.HTTPError as http_error:
            logger.error(f"HTTP error verifying transaction {reference}: {http_error}")
            status_code = http_error.response.status_code
            
            # Handle specific HTTP status codes
            if status_code == 404:
                message = "Transaction not found"
            elif status_code == 401:
                message = "Invalid API credentials"
            elif status_code == 429:
                message = "Too many requests - please try again later"
            else:
                message = f"Payment gateway error: {status_code}"
                
            return {
                "status": False,
                "message": message,
                "data": None
            }
            
        except requests.exceptions.RequestException as req_error:
            logger.error(f"Request error verifying transaction {reference}: {req_error}")
            return {
                "status": False,
                "message": "Payment verification failed",
                "data": None
            }
            
        except Exception as unexpected_error:
            logger.error(f"Unexpected error verifying transaction {reference}: {unexpected_error}")
            return {
                "status": False,
                "message": "An unexpected error occurred",
                "data": None
            }

    @classmethod
    def initiate_transaction(cls, amount, email, reference, metadata=None, callback_url=None, channels=None):
        """
        Initiate a payment transaction with Paystack
        
        Args:
            amount (Decimal/float/str): Amount to charge
            email (str): Customer email
            reference (str): Unique transaction reference
            metadata (dict): Additional metadata
            callback_url (str): URL to redirect after payment
            channels (list): Payment channels to enable
            
        Returns:
            dict: API response
        """
        try:
            headers = cls._get_headers()
            url = f"{cls.base_url}/transaction/initialize"
            
            # Validate required fields
            if not email or '@' not in email:
                raise ValueError("Valid email address is required")
            
            if not reference:
                raise ValueError("Transaction reference is required")
            
            # Convert amount to kobo/pesewas
            amount_in_kobo = cls._convert_amount_to_kobo(amount)
            
            if amount_in_kobo <= 0:
                raise ValueError("Amount must be greater than zero")
            
            # Get currency from settings or default to NGN
            currency = getattr(settings, 'PAYSTACK_CURRENCY', 'NGN')
            
            payload = {
                "email": email,
                "amount": amount_in_kobo,
                "reference": reference,
                "currency": currency,
                "metadata": metadata or {}
            }
            
            # Add optional fields
            if callback_url:
                payload["callback_url"] = callback_url
            
            if channels:
                payload["channels"] = channels
            
            logger.info(f"Initiating Paystack transaction: {reference} for {amount} {currency}")
            
            response = requests.post(url, headers=headers, json=payload, timeout=30)
            response.raise_for_status()
            
            response_data = response.json()
            
            if response_data.get('status'):
                logger.info(f"Transaction {reference} initiated successfully")
            else:
                logger.error(f"Failed to initiate transaction {reference}: {response_data.get('message', 'Unknown error')}")
            
            return response_data
            
        except ValueError as val_error:
            logger.error(f"Validation error initiating transaction: {val_error}")
            return {
                "status": False,
                "message": str(val_error),
                "data": None
            }
            
        except requests.exceptions.RequestException as req_error:
            logger.error(f"Request error initiating Paystack transaction: {req_error}")
            return {
                "status": False,
                "message": "Failed to initiate payment - network error",
                "data": None
            }
            
        except Exception as e:
            logger.error(f"Unexpected error initiating Paystack transaction: {str(e)}")
            return {
                "status": False,
                "message": f"Failed to initiate payment: {str(e)}",
                "data": None
            }
    
    @classmethod
    def get_banks(cls):
        """Get list of supported banks for transfers"""
        try:
            headers = cls._get_headers()
            url = f"{cls.base_url}/bank"
            
            response = requests.get(url, headers=headers, timeout=30)
            response.raise_for_status()
            
            return response.json()
            
        except Exception as e:
            logger.error(f"Error fetching banks: {str(e)}")
            return {
                "status": False,
                "message": f"Failed to fetch banks: {str(e)}",
                "data": []
            }
    
    @classmethod
    def verify_account_number(cls, account_number, bank_code):
        """Verify bank account number"""
        try:
            headers = cls._get_headers()
            url = f"{cls.base_url}/bank/resolve"
            
            params = {
                "account_number": account_number,
                "bank_code": bank_code
            }
            
            response = requests.get(url, headers=headers, params=params, timeout=30)
            response.raise_for_status()
            
            return response.json()
            
        except Exception as e:
            logger.error(f"Error verifying account number: {str(e)}")
            return {
                "status": False,
                "message": f"Failed to verify account: {str(e)}"
            }
    
    @classmethod
    def create_transfer_recipient(cls, account_number, bank_code, account_name):
        """Create a transfer recipient for withdrawals"""
        try:
            headers = cls._get_headers()
            url = f"{cls.base_url}/transferrecipient"
            
            # Validate inputs
            if not all([account_number, bank_code, account_name]):
                raise ValueError("Account number, bank code, and account name are required")
            
            currency = getattr(settings, 'PAYSTACK_CURRENCY', 'NGN')
            
            payload = {
                "type": "nuban",
                "name": account_name.strip(),
                "account_number": account_number.strip(),
                "bank_code": bank_code.strip(),
                "currency": currency
            }
            
            logger.info(f"Creating transfer recipient for {account_name} - {account_number}")
            
            response = requests.post(url, headers=headers, json=payload, timeout=30)
            response.raise_for_status()
            
            response_data = response.json()
            
            if response_data.get('status'):
                logger.info(f"Transfer recipient created successfully: {response_data.get('data', {}).get('recipient_code', 'N/A')}")
            
            return response_data
            
        except ValueError as val_error:
            logger.error(f"Validation error creating transfer recipient: {val_error}")
            return {
                "status": False,
                "message": str(val_error),
                "data": None
            }
            
        except Exception as e:
            logger.error(f"Error creating transfer recipient: {str(e)}")
            return {
                "status": False,
                "message": f"Failed to create transfer recipient: {str(e)}",
                "data": None
            }
    
    @classmethod
    def initiate_transfer(cls, amount, recipient_code, reason, reference=None):
        """Initiate a transfer to a recipient"""
        try:
            headers = cls._get_headers()
            url = f"{cls.base_url}/transfer"
            
            # Validate inputs
            if not all([amount, recipient_code, reason]):
                raise ValueError("Amount, recipient code, and reason are required")
            
            amount_in_kobo = cls._convert_amount_to_kobo(amount)
            
            if amount_in_kobo <= 0:
                raise ValueError("Transfer amount must be greater than zero")
            
            currency = getattr(settings, 'PAYSTACK_CURRENCY', 'NGN')
            
            payload = {
                "source": "balance",
                "amount": amount_in_kobo,
                "recipient": recipient_code,
                "reason": reason,
                "currency": currency
            }
            
            if reference:
                payload["reference"] = reference
            
            logger.info(f"Initiating transfer of {amount} {currency} to {recipient_code}")
            
            response = requests.post(url, headers=headers, json=payload, timeout=30)
            response.raise_for_status()
            
            response_data = response.json()
            
            if response_data.get('status'):
                logger.info(f"Transfer initiated successfully: {response_data.get('data', {}).get('transfer_code', 'N/A')}")
            
            return response_data
            
        except ValueError as val_error:
            logger.error(f"Validation error initiating transfer: {val_error}")
            return {
                "status": False,
                "message": str(val_error),
                "data": None
            }
            
        except Exception as e:
            logger.error(f"Error initiating transfer: {str(e)}")
            return {
                "status": False,
                "message": f"Failed to initiate transfer: {str(e)}",
                "data": None
            }
    
    @classmethod
    def verify_transfer(cls, transfer_code):
        """Verify a transfer status"""
        try:
            headers = cls._get_headers()
            url = f"{cls.base_url}/transfer/{transfer_code}"
            
            response = requests.get(url, headers=headers, timeout=30)
            response.raise_for_status()
            
            return response.json()
            
        except Exception as e:
            logger.error(f"Error verifying transfer: {str(e)}")
            return {
                "status": False,
                "message": f"Failed to verify transfer: {str(e)}"
            }
    
    @classmethod
    def verify_webhook_signature(cls, payload, signature):
        """
        Verify Paystack webhook signature for security
        
        Args:
            payload (bytes): Raw request body
            signature (str): X-Paystack-Signature header value
            
        Returns:
            bool: True if signature is valid
        """
        try:
            secret_key = getattr(settings, 'PAYSTACK_SECRET_KEY', None)
            if not secret_key:
                logger.error("PAYSTACK_SECRET_KEY not configured")
                return False
            
            # Compute expected signature
            expected_signature = hmac.new(
                secret_key.encode('utf-8'),
                payload,
                hashlib.sha512
            ).hexdigest()
            
            # Compare signatures
            return hmac.compare_digest(expected_signature, signature)
            
        except Exception as e:
            logger.error(f"Error verifying webhook signature: {str(e)}")
            return False
    
    @classmethod
    def get_transaction_timeline(cls, transaction_id):
        """Get transaction timeline/history"""
        try:
            headers = cls._get_headers()
            url = f"{cls.base_url}/transaction/timeline/{transaction_id}"
            
            response = requests.get(url, headers=headers, timeout=30)
            response.raise_for_status()
            
            return response.json()
            
        except Exception as e:
            logger.error(f"Error fetching transaction timeline: {str(e)}")
            return {
                "status": False,
                "message": f"Failed to fetch timeline: {str(e)}"
            }

class PaymentUtils:
    """Additional payment utility functions"""
    
    @staticmethod
    def generate_payment_reference(prefix="PAY"):
        """Generate a unique payment reference"""
        import uuid
        import time
        
        timestamp = str(int(time.time()))
        unique_id = str(uuid.uuid4()).replace('-', '')[:8].upper()
        
        return f"{prefix}_{timestamp}_{unique_id}"
    
    @staticmethod
    def validate_email(email):
        """Validate email format"""
        import re
        
        pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
        return bool(re.match(pattern, email))
    
    @staticmethod
    def format_amount(amount, currency="NGN"):
        """Format amount for display"""
        try:
            formatted_amount = f"{float(amount):,.2f}"
            currency_symbols = {
                'NGN': '₦',
                'GHS': 'GH₵',
                'USD': '$'
            }
            symbol = currency_symbols.get(currency, currency)
            return f"{symbol}{formatted_amount}"
        except (ValueError, TypeError):
            return f"{currency} 0.00"
    
    @staticmethod
    def get_payment_status_display(status):
        """Get human-readable payment status"""
        status_mapping = {
            'PAYMENT_PENDING': 'Payment Pending',
            'PAYMENT_PROCESSING': 'Processing Payment',
            'PAYMENT_SUCCESS': 'Payment Successful',
            'PAYMENT_FAILED': 'Payment Failed',
            'CANCELLED': 'Cancelled'
        }
        return status_mapping.get(status, status)