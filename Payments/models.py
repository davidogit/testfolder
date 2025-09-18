import logging

from django.core.exceptions import ValidationError
from django.db import models, transaction
from django.utils import timezone


from Chart_of_Accounts.models import AccountingService
from Fund.models import Suppliers
from MultiScheme.models import InvestmentScheme
from Fund.generate_invoice import generate_short_alpha_numeric_id
from MultiScheme.models import Tenant
from ProvidentFund.settings import AUTH_USER_MODEL
from contributions.models import StaffAPI
from Member.models import  PaymentRequestBatch
from enum import Enum
from django.db.models import F

logger = logging.getLogger(__name__)

class WithdrawalStatus(models.TextChoices):
    PENDING = "PENDING", "Pending"
    APPROVED = "APPROVED", "Approved"
    REJECTED = "REJECTED", "Rejected"
    COMPLETED = "COMPLETED", "Completed"

class PaymentType(models.TextChoices):
    MEMBER_DEPOSIT = "MEMBER_DEPOSIT", "Member Deposit"
    MEMBER_WITHDRAWAL = "MEMBER_WITHDRAWAL", "Member Withdrawal"
    SUPPLIER_PAYMENT = "SUPPLIER_PAYMENT", "Supplier Payment"
    LOAN_PAYMENT = "LOAN_PAYMENT", "Loan Payment"

class PaymentStatus(models.TextChoices):
    PAYMENT_PENDING = "PAYMENT_PENDING", "Payment Pending"
    PAYMENT_PROCESSING = "PAYMENT_PROCESSING", "Payment Processing"
    PAYMENT_SUCCESS = "PAYMENT_SUCCESS", "Payment Success"
    PAYMENT_FAILED = "PAYMENT_FAILED", "Payment Failed"
    CANCELLED = "CANCELLED", "Cancelled"

class TransactionStatus(models.TextChoices):
    PENDING = "PENDING", "Pending"
    COMPLETED = "COMPLETED", "Completed"
    FAILED = "FAILED", "Failed"
    EXPIRED = "EXPIRED", "Expired"

# MEMBER WITHDRAWAL APPLICATION
class WithdrawalRequest(models.Model):
    """
    Represents a withdrawal request made by a staff member under a specific tenant and scheme.

    The WithdrawalRequest class models a request for the withdrawal of funds. It manages the
    attributes related to the request, such as the withdrawal amount, tenant, scheme, staff
    member involved, and associated statuses. It also provides methods to handle important
    operations such as approving, rejecting, or handling the success of payments related to
    the withdrawal request. The model ensures atomicity and consistency when updating related
    records and performing operations.

    Attributes:
        id : str
            A unique identifier for the withdrawal request (primary key).
        tenant : Tenant
            The tenant associated with the withdrawal request.
        scheme : InvestmentScheme
            The investment scheme from which funds are being withdrawn (nullable).
        staff : StaffAPI
            The staff member initiating the withdrawal request (nullable).
        amount : Decimal
            The amount specified in the withdrawal request.
        status : str
            The status of the withdrawal request (default 'PENDING').
        request_date : datetime
            The date and time when the withdrawal request was created (auto-generated).
        approved : bool
            Indicates if the withdrawal request has been approved (default False).
        approved_by : AUTH_USER_MODEL
            The user who approved the withdrawal request (nullable).
        approval_date : datetime
            The date and time of approval for the withdrawal request (nullable).
        rejected : bool
            Indicates if the withdrawal request has been rejected (default False).
        rejected_by : AUTH_USER_MODEL
            The user who rejected the withdrawal request (nullable).
        rejected_date : date
            The date of rejection for the withdrawal request (nullable).

    Indexes:
        A database index on the `request_date` field.
        A database index on the `tenant` and `staff` fields.
    """
    id = models.CharField(
        primary_key=True,
        max_length=24
    )
    # reference = models.CharField(
    #     max_length=12,
    #     unique=True,
    #     editable=False,
    #     help_text="Alphanumeric reference number for the withdrawal request"
    # )
    tenant = models.ForeignKey(
        Tenant,
        on_delete=models.CASCADE,
        null=False,
        related_name='withdrawal_request'
    )
    scheme = models.ForeignKey(
        InvestmentScheme,
        on_delete=models.CASCADE,
        null=True,
        related_name='withdrawal_request'
    )
    staff = models.ForeignKey(
        StaffAPI,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name='withdrawal_request'
    )
    amount = models.DecimalField(
        max_digits=8,
        decimal_places=2,
        null=False,
        blank=False
    )
    status = models.CharField(
        max_length=20,
        choices=WithdrawalStatus.choices,
        default=WithdrawalStatus.PENDING
    )
    request_date = models.DateTimeField(
        auto_now_add=True,
        null=True
    )
    approved = models.BooleanField(
        default=False
    )
    approved_by = models.ForeignKey(
        AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='approved_payment_request'
    )
    approval_date =  models.DateTimeField(
        null=True,
        blank=True
    )
    rejected = models.BooleanField(
        default=False
    )
    rejected_by = models.ForeignKey(
        AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='rejected_payment_request'
    )
    rejected_date = models.DateField(
        null=True,
        blank=True
    )

    def handle_payment_success(self):
        """
        Handles the success of a payment associated with a withdrawal request.

        This method performs several operations atomically when a payment is successful, the method:
        1. Updates the status of the withdrawal request to 'COMPLETED'.
        2. Decrements the withheld amount field on the associated staff model.
        3. Creates a transaction record for the withdrawal.

        Errors that occur during the process are logged, and the operation is retried
        using a Celery task if it fails.

        Raises:
            Exception: If any error occurs during the operation, the exception is
            logged, and the transaction is rolled back.
        """
        try:
            with transaction.atomic():
                if self.approved:
                    self.status = WithdrawalStatus.COMPLETED
                    self.save()

                    # Only decrement the withheld amount (actual_amount should remain unchanged for withdrawal)
                    self.staff.withheld_amount -= self.amount
                    self.staff.save()

                    # Perform debit and credit operations
                    accounting_service = AccountingService(
                        tenant=self.tenant,
                        user=self.approved_by,
                        scheme=self.scheme
                    )
                    action = 'Member Withdrawal Invoice Payment'
                    amount = self.amount
                    description = f'Payment of {self.amount} to {self.staff.staff_number}'

                    accounting_service.create_entry(action=action, amount=amount, description=description)

                    Transaction.objects.create(
                        tenant=self.tenant,
                        staff=self.staff,
                        scheme=self.scheme,
                        transaction_type='Withdrawal',
                        amount=self.amount,
                        withdrawal_request=self,
                        status=TransactionStatus.COMPLETED
                    )
        except Exception as e:
            logger.error(f'An error occurred while handling payment success for withdrawal request {self.id}: {e}')
            raise

    @classmethod
    def create_withdrawal_request(cls,tenant,scheme,staff,amount,**kwargs):
        """
        Creates a withdrawal request with the given details and adjusts the staff's withheld amount if
        the request is successfully created.

        Parameters:
        tenant : Tenant
            The tenant associated with the withdrawal request.
        scheme : Scheme
            The scheme linked to the withdrawal request.
        staff : Staff
            The staff member making the withdrawal request.
        amount : float
            The amount to be withdrawn.
        **kwargs : dict
            Additional keyword arguments, if applicable.

        Returns:
        WithdrawalRequest
            The created withdrawal request object.

        Raises:
        DoesNotExist
            If the related objects do not exist.

        Notes:
        This method operates within an atomic transaction. If the withdrawal request is created
        successfully, it updates and saves the `withheld_amount` attribute for the related `staff` record.
        """
        with transaction.atomic():
            created = cls.objects.create(
                tenant=tenant,
                scheme=scheme,
                staff=staff,
                amount=amount
            )

            if created:
                # Withhold withdrawal amount
                staff.withheld_amount += amount
                staff.save()
            return created

    def approve(self,**kwargs):
        """
        Approves the payment request and generates a staff withdrawal payment request. Ensures that no duplicative actions
        occur for already approved or rejected requests. Updates the approval status and logs errors during the transaction.

        Raises:
            ValueError: If the payment request has already been approved.
            ValueError: If the payment request has already been rejected.

        Parameters:
            **kwargs: Arbitrary keyword arguments.
                - user: User object representing the approver.

        """
        if self.approved:
            raise ValueError('Payment request has already been approved')
        if self.rejected:
            raise ValueError('Payment request has already been rejected')

        user = kwargs.get('user')

        try:
            with transaction.atomic():
                self.approved = True
                self.approved_by=user
                self.status=WithdrawalStatus.APPROVED
                self.approval_date=timezone.now().date()
                self.save()

                # Import PaymentRequest here to avoid circular import issues
                from .models import PaymentRequest
                
                # Generate a payment request for the staff member
                payment_request = PaymentRequest.create_member_withdrawal_payment(
                    tenant=self.tenant,
                    scheme=self.scheme,
                    staff=self.staff,
                    amount=self.amount,
                    withdrawal_request=self
                )

                # Perform Debit and Credit operations
                accounting_service = AccountingService(
                    tenant=self.tenant,
                    user=user,
                    scheme=self.scheme
                )
                action = 'Member Withdrawal Invoice'
                amount = self.amount
                description = f'Withdrawal for {self.amount} from {self.staff.staff_number}'

                accounting_service.create_entry(action=action, amount=amount, description=description)
                return payment_request
        except ValidationError as val_e:
            raise ValidationError(val_e)
        except Exception as e:
            logger.error(f'An error occurred while approving a withdrawal request: {e}')
            raise Exception(f'An error occurred while approving a withdrawal request: {e}')

    def reject(self,**kwargs):
        """
        Rejects a payment request if it has not been previously approved or rejected and decrements the withheld amount of the user.
        This operation ensures transactional integrity and sets the `rejected` status for the payment request.
        If the operation fails, an error will be logged.

        Parameters:
            kwargs: dict
                Key-value arguments. The 'user' key is expected to provide the user rejecting the payment request.

        Raises:
            ValueError
                If the payment request has already been approved or rejected.
        """
        if self.approved:
            raise ValueError('Payment request has already been approved')
        if self.rejected:
            raise ValueError('Payment request has already been rejected')

        user = kwargs.get('user')
        try:
            with transaction.atomic():
                self.rejected = True
                self.rejected_by=user
                self.status=WithdrawalStatus.REJECTED
                self.rejected_date=timezone.now().date()
                
                # Restore the withheld amount since request is rejected
                self.staff.withheld_amount -= self.amount
                self.staff.save()
                
                self.save()
        except Exception as e:
            logger.error(f'An error occurred while rejecting a withdrawal request: {e}')
            raise ValidationError(f'An error occurred while rejecting a withdrawal request: {e}')

    def __str__(self):
        return f'{self.id} - {self.amount} - {self.staff.staff_number}'
    
    def save(self,*args,**kwargs):
        if not self.id:
            self.id = generate_short_alpha_numeric_id(WithdrawalRequest)
        return super().save(*args, **kwargs)
        
    class Meta:
        indexes = [
            models.Index(fields=['request_date']),
            models.Index(fields=['tenant', 'staff']),
        ]

# TODO This class is meant to handle payment requests from any perspective(Staff payment,Supplier payment,Member payment etc.)
# TODO hence this model is to be reconstructed to suit the intended purpose
class PaymentRequest(models.Model):
    """
    Represents a payment request for various payees including staff and suppliers.

    This model defines a structure to handle payment requests with details such
    as the associated tenant, scheme, payee, amount, payment purpose, status, and
    payment batch. It supports specific payment scenarios like withdrawals,
    loans, or goods purchases and provides class methods for creating these
    requests atomically to ensure data consistency.

    Attributes:
        tenant: ForeignKey
            The tenant to which the payment request belongs.
        scheme: ForeignKey, optional
            The investment scheme under which the payment request is categorized.
        payee_type: CharField
            Specifies the type of the payee (e.g., STAFF or SUPPLIER).
        payment_for: CharField
            Describes the purpose of the payment (e.g., LOAN, WITHDRAWAL, GOODS).
        staff: ForeignKey, optional
            The staff member associated with the payment request, if applicable.
        supplier: ForeignKey, optional
            The supplier associated with the payment request, if applicable.
        amount: DecimalField
            The amount specified for the payment request.
        request_date: DateTimeField
            The date and time when the payment request was created.
        status: CharField
            The current status of the payment request (e.g., pending, approved).
        paid: BooleanField
            Indicates whether the payment request has been fulfilled.
        paid_by: ForeignKey, optional
            The user who fulfilled the payment request, if applicable.
        payment_batch: ForeignKey, optional
            The batch to which this payment request belongs, if part of a batch.
    """
    id = models.CharField(
        max_length=12,
        primary_key=True,
        unique=True,
        editable=False
    )
    tenant = models.ForeignKey(
        Tenant,
        on_delete=models.CASCADE,
        related_name='payment_requests'
    )
    scheme = models.ForeignKey(
        InvestmentScheme,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name='payment_requests'
    )
    
    # Payment type and related objects
    payment_type = models.CharField(
        max_length=20,
        choices=PaymentType.choices,
        default=PaymentType.MEMBER_DEPOSIT
    )
    staff = models.ForeignKey(
        StaffAPI,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name='payment_requests'
    )
    supplier = models.ForeignKey(
        Suppliers,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name='payment_requests'
    )
    
    # Payment details
    amount = models.DecimalField(
        max_digits=15,
        decimal_places=2,
        null=False,
        blank=False
    )
    currency = models.CharField(
        max_length=3,
        default='GHS'
    )
    reference = models.CharField(
        max_length=100,
        unique=True,
        null=False,
        blank=False
    )
    email = models.EmailField()
    
    # Status and timestamps
    status = models.CharField(
        max_length=20,
        choices=PaymentStatus.choices,
        default=PaymentStatus.PAYMENT_PENDING
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    # Paystack integration fields
    paystack_reference = models.CharField(max_length=100, null=True, blank=True)
    authorization_url = models.URLField(null=True, blank=True)
    access_code = models.CharField(max_length=100, null=True, blank=True)
    
    # Completion tracking
    completed_at = models.DateTimeField(null=True, blank=True)
    completed_by = models.ForeignKey(
        AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='completed_payments'
    )
    
    # Links
    withdrawal_request = models.OneToOneField(
        WithdrawalRequest,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name='payment_request'
    )

    class Meta:
        indexes = [
            models.Index(fields=['tenant', 'payment_type']),
            models.Index(fields=['status']),
            models.Index(fields=['reference']),
            models.Index(fields=['created_at']),
        ]

    def save(self, *args, **kwargs):
        if not self.id:
            self.id = generate_short_alpha_numeric_id(PaymentRequest)
        super().save(*args, **kwargs)

    @classmethod
    def create_member_deposit(cls, tenant, scheme, staff, amount, email, reference=None):
        """Create a member deposit payment request"""
        if not reference:
            import uuid
            reference = str(uuid.uuid4())
            
        with transaction.atomic():
            payment_request = cls.objects.create(
                tenant=tenant,
                scheme=scheme,
                staff=staff,
                payment_type=PaymentType.MEMBER_DEPOSIT,
                amount=amount,
                email=email,
                reference=reference
            )
            return payment_request

    @classmethod  
    def create_supplier_payment(cls, tenant, supplier, amount, email, reference=None):
        """Create a supplier payment request"""
        if not reference:
            import uuid
            reference = str(uuid.uuid4())
            
        with transaction.atomic():
            payment_request = cls.objects.create(
                tenant=tenant,
                supplier=supplier,
                payment_type=PaymentType.SUPPLIER_PAYMENT,
                amount=amount,
                email=email,
                reference=reference
            )
            return payment_request

    @classmethod
    def create_member_withdrawal_payment(cls, tenant, scheme, staff, amount, withdrawal_request, reference=None):
        """Create a member withdrawal payment request"""
        if not reference:
            import uuid
            reference = str(uuid.uuid4())
        
        # Ensure staff has email field or provide a default
        email = getattr(staff, 'email', f"{staff.staff_number}@company.com")
            
        with transaction.atomic():
            payment_request = cls.objects.create(
                tenant=tenant,
                scheme=scheme,
                staff=staff,
                payment_type=PaymentType.MEMBER_WITHDRAWAL,
                amount=amount,
                email=email,
                reference=reference,
                withdrawal_request=withdrawal_request
            )
            return payment_request

    def initiate_payment(self):
        """Initialize payment with Paystack"""
        from .utils import PaystackAPI
        
        try:
            # Prepare metadata based on payment type
            metadata = {
                'payment_type': self.payment_type,
                'tenant_id': str(self.tenant.id),
                'payment_request_id': str(self.id),
            }
            
            if self.payment_type == PaymentType.MEMBER_DEPOSIT:
                metadata.update({
                    'scheme_id': str(self.scheme.id),
                    'staff_id': str(self.staff.staff_number),
                })
            elif self.payment_type == PaymentType.SUPPLIER_PAYMENT:
                metadata.update({
                    'supplier_id': str(self.supplier.id),
                })
            elif self.payment_type == PaymentType.MEMBER_WITHDRAWAL:
                metadata.update({
                    'withdrawal_request_id': str(self.withdrawal_request.id),
                })

            # Initialize transaction with Paystack
            response = PaystackAPI.initiate_transaction(
                amount=self.amount,
                email=self.email,
                reference=self.reference,
                metadata=metadata
            )
            
            if response.get('status'):
                data = response.get('data', {})
                self.authorization_url = data.get('authorization_url')
                self.access_code = data.get('access_code')
                self.paystack_reference = data.get('reference')
                self.status = PaymentStatus.PAYMENT_PROCESSING
                self.save(update_fields=['authorization_url', 'access_code', 'paystack_reference', 'status'])
                
                return {
                    'status': True,
                    'data': data
                }
            else:
                self.status = PaymentStatus.PAYMENT_FAILED
                self.save(update_fields=['status'])
                return response
                
        except Exception as e:
            logger.error(f"Error initiating payment for request {self.id}: {str(e)}")
            self.status = PaymentStatus.PAYMENT_FAILED
            self.save(update_fields=['status'])
            return {
                'status': False,
                'message': f'Failed to initiate payment: {str(e)}'
            }

    def handle_successful_payment(self, verified_data=None):
        """Handle successful payment completion"""
        try:
            with transaction.atomic():
                # Update payment request status
                self.status = PaymentStatus.PAYMENT_SUCCESS
                self.completed_at = timezone.now()
                self.save(update_fields=['status', 'completed_at'])
                
                # Create transaction record
                transaction_obj = Transaction.objects.create(
                    tenant=self.tenant,
                    payment_request=self,
                    staff=self.staff,
                    supplier=self.supplier,
                    scheme=self.scheme,
                    transaction_type=self._get_transaction_type(),
                    amount=self.amount,
                    reference=self.reference,
                    status=TransactionStatus.COMPLETED
                )
                
                # Handle specific payment type logic
                if self.payment_type == PaymentType.MEMBER_DEPOSIT:
                    self._handle_member_deposit()
                elif self.payment_type == PaymentType.SUPPLIER_PAYMENT:
                    self._handle_supplier_payment()
                elif self.payment_type == PaymentType.MEMBER_WITHDRAWAL:
                    self._handle_member_withdrawal()
                
                # Send confirmation email
                try:
                    from .tasks import send_payment_confirmation_email
                    send_payment_confirmation_email.delay(str(transaction_obj.id))
                except ImportError:
                    logger.warning("Email task not available - email confirmation not sent")
                
                return True
                
        except Exception as e:
            logger.error(f"Error handling successful payment for {self.id}: {str(e)}")
            return False

    def _get_transaction_type(self):
        """Get transaction type based on payment type"""
        mapping = {
            PaymentType.MEMBER_DEPOSIT: 'Deposit',
            PaymentType.SUPPLIER_PAYMENT: 'Supplier Payment',
            PaymentType.MEMBER_WITHDRAWAL: 'Withdrawal'
        }
        return mapping.get(self.payment_type, 'Other')

    def _handle_member_deposit(self):
        """Handle member deposit specific logic"""
        try:
            # Create contribution record
            from contributions.models import Contribution
            Contribution.objects.create(
                investment_scheme=self.scheme,
                member=self.staff,
                contribution_date=timezone.now(),
                employee_amount=self.amount,
                approved_contribution=True
            )
            
            # Update staff contribution total
            self.staff.contributions = F('contributions') + self.amount
            self.staff.save(update_fields=['contributions'])
        except ImportError:
            logger.warning("Contribution model not available - contribution record not created")

    def _handle_supplier_payment(self):
        """Handle supplier payment specific logic"""
        # Update supplier payment status if needed
        # Add any supplier-specific accounting entries
        pass

    def _handle_member_withdrawal(self):
        """Handle member withdrawal specific logic"""
        if self.withdrawal_request:
            self.withdrawal_request.handle_payment_success()

    def __str__(self):
        return f"{self.payment_type} - {self.amount} - {self.reference}"

class Transaction(models.Model):
    id = models.CharField(
        max_length=12,
        primary_key=True,
        unique = True,
        editable=False
    )
    tenant = models.ForeignKey(
        Tenant,
        on_delete=models.CASCADE,
        related_name='transactions'
    )
    staff = models.ForeignKey(
        StaffAPI,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name='transactions'
    )
    supplier = models.ForeignKey(
        Suppliers,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='transactions'
    )
    scheme = models.ForeignKey(
        InvestmentScheme,
        on_delete= models.CASCADE,
        null=True,
        blank=True,
        related_name ="transactions"
    )
    withdrawal_request =  models.ForeignKey(
        WithdrawalRequest,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name='transactions'
    )
    transaction_date = models.DateTimeField(
        auto_now_add=True,
        null=True,
        blank=True
    )
    transaction_type = models.CharField(
        max_length=20,
        choices=[
            ('Deposit', 'Deposit'),
            ('Withdrawal', 'Withdrawal'),
            ('Supplier Payment', 'Supplier Payment'),
            ('Scheduled Payout', 'Scheduled Payout'),
            ('General Payout', 'General Payout')
        ],
        default='Deposit'
    )

    payment_method = models.CharField(
        max_length=20,
        choices=[
            ('Mobile Money', 'Mobile Money'),
            ('Bank Transfer', 'Bank Transfer'),
            ('Card', 'Card'),
            ('Cheque', 'Cheque')
        ],
        default='Mobile Money'
    )
    amount = models.DecimalField(
        max_digits=15,
        decimal_places=2,
        default=0.00
    )
    reference = models.TextField(
        max_length=255,
        blank=True,
        null=True
    )
    payment_request = models.ForeignKey(
        PaymentRequest,
        on_delete=models.SET_NULL,
        null=True, blank=True,
        related_name='transactions'
    )
    
    status = models.CharField(
        max_length=20,
        choices=TransactionStatus.choices,
        default=TransactionStatus.PENDING
    )

    #Timestamps
    verified_at = models.DateTimeField(null=True, blank=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        indexes = [
            models.Index(fields=['transaction_date']),
            models.Index(fields=['status']),
            models.Index(fields=['tenant', 'transaction_type']),
            models.Index(fields=['reference']),
        ]

    def save(self, *args, **kwargs):
        if not self.id:
            self.id = generate_short_alpha_numeric_id(Transaction)
        super().save(*args, **kwargs)

    def __str__(self):
        return f"{self.transaction_type} - {self.amount} on {self.transaction_date}"