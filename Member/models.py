from decimal import Decimal
import os
from django.db import models, transaction
from django.contrib.auth.models import User
from requests import options
from MultiScheme.models import Tenant
from django.conf import settings
import uuid
from Chart_of_Accounts.models import BankAccount
from contributions.models import StaffAPI
from MultiScheme.models import InvestmentScheme
from django.utils import timezone
from django.core.validators import FileExtensionValidator
import random
from django.db import IntegrityError
from django.db.models import JSONField
from Fund.generate_invoice import generate_short_alpha_numeric_id


# Create your models here.

class Member(models.Model):
    tenant = models.ForeignKey(
        Tenant,
        on_delete=models.CASCADE,
        null=True
    )
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='member'
    )
    staff_id = models.PositiveIntegerField(
        unique=True,
        null=True,
        blank=False
    )
    tel_number = models.CharField(
        max_length=10
    )

    address = models.CharField(
        max_length=50,
        blank=True,
        null=True
    )
    date_of_birth = models.DateField(
        auto_now=False,
        auto_now_add=False,
        null=True
    )
    nationality = models.CharField(
        max_length = 50,
        blank=True,
        null=True
    )
    marital_status = models.CharField(
        max_length =50,
        blank=True,
        null=True
    )
    select ='select'
    male='Male'
    female = 'Female'
    other ='Other'
    gender_choice = [
        (select ,'select'),
        (male ,'Male'),
        (female, 'Female'),
        (other,'Other'),
    ]
    gender = models.CharField(
        choices=gender_choice,
        default='',
        max_length=10
    )
    employment_date = models.DateField(
        auto_now=False,
        auto_now_add=False,
        null=True
    )
    department = models.CharField(
        max_length = 200,
        blank=True,
        null=True
    )
    job_title = models.CharField(
        max_length = 200,
        blank=True,
        null=True
    )
    registration_date = models.DateTimeField(
        null=True
    )
    scheme_approval = models.BooleanField(
        default=False
    )
    investment_scheme = models.ForeignKey(
        InvestmentScheme,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name='member'
    )


    def __str__(self):
        return f'{self.user.username}\'s account'
    

    # dynamic file path for document uploads
    def upload_image(self,filename):
        tenant_name = self.tenant.name
        user_name = self.user.username

        return os.path.join('File_uploads',tenant_name,user_name,filename)

    image = models.ImageField(
        upload_to=upload_image,
        blank=True,
        null=True,
        default='profile_images/default_profile_pic.png'
    )





# SCHEME APPLICATION MODEL
class SchemeApproval(models.Model):
    
    tenant = models.ForeignKey(
        Tenant,
        on_delete=models.CASCADE
    )
    member = models.ForeignKey(
        Member,
        on_delete=models.CASCADE
    )
    staff = models.ForeignKey(
        StaffAPI,
        on_delete=models.CASCADE
    )
    scheme = models.ForeignKey(
        InvestmentScheme,
        on_delete=models.CASCADE
    )
    # applied_date = models.DateTimeField(auto_now_add=True)
    approval_date = models.DateTimeField(
        null=True,
        blank=True
    )
    application_date = models.DateTimeField(
        null=True,
        blank=True
    )
    approved_by_hr = models.BooleanField(
        default=False
    )


    # dynamic file path for document uploads
    def upload_file(self,filename):
        tenant_name = self.tenant.name
        user_name = self.member.user.username

        return os.path.join('File_uploads',tenant_name,'MEMBER_UPLOADS',user_name,filename)


    document = models.FileField(
        blank=True,
        null=True,
        upload_to=upload_file,
        validators=[FileExtensionValidator(allowed_extensions=['pdf','docx'])]
    )


    # method to approve scheme applications
    def approve(self):
        self.approved_by_hr = True
        self.approval_date = timezone.now()
        self.save()

        # Add member to scheme(but in this case we have to set it on the StaffApi model)
        self.staff.investment_scheme.add(self.scheme)

class ExitApproval(models.Model):
    tenant = models.ForeignKey(
        Tenant,
        on_delete=models.CASCADE
    )
    member = models.ForeignKey(
        Member,
        on_delete=models.CASCADE
    )
    staff = models.ForeignKey(
        StaffAPI,
        on_delete=models.CASCADE
    )
    scheme = models.ForeignKey(
        InvestmentScheme,
        on_delete=models.CASCADE
    )
    reason = models.CharField(
        max_length=500,
        default=''
    )
    application_date = models.DateTimeField(
        auto_now_add=True,
        null=False,
        blank=True
    )
    approval_date = models.DateTimeField(
        null=True,
        blank=True
    )
    approved = models.BooleanField(
        default=False
    )

    def __str__(self):
        return f'{self.tenant.name} - {self.member.user.username}\'s EXIT application'


class BatchStatus(models.TextChoices):
    DRAFT = "DRAFT", "Draft"
    PENDING_SUBMISSION = "PENDING_SUBMISSION", "Pending Submission"
    PROCESSING = "PROCESSING", "Processing"
    PARTIALLY_PROCESSED = "PARTIALLY_PROCESSED", "Partially Processed"
    COMPLETED = "COMPLETED", "Completed"
    FAILED = "FAILED", "Failed"
    CANCELLED = "CANCELLED", "Cancelled"


class PaymentMethod(models.TextChoices):
    PAYSTACK = 'PAYSTACK', 'Paystack'
    BANK = 'BANK', 'Bank'
    CHEQUE = 'CHEQUE', 'Cheque'

class PaymentRequestBatch(models.Model):
    id = models.CharField(
        max_length=12,
        primary_key=True,
        editable=False,
        unique=True
    )
    tenant = models.ForeignKey(
        Tenant,
        on_delete=models.CASCADE,
        null=False,
        blank=False
    )
    bank = models.ForeignKey(
        BankAccount,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='withdrawal_batch'
    )
    payment_type = models.CharField(
        max_length=255,
        blank=False,
        null=False,
        choices=PaymentMethod.choices,
    )
    date_created = models.DateTimeField(
        auto_now_add=True
    )
    last_updated = models.DateTimeField(
        auto_now=True
    )
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='created_payment_request_batch'
    )
    status = models.CharField(
        choices=BatchStatus.choices,
        null=False,
        blank=False,
        max_length=20,
        default=BatchStatus.PENDING_SUBMISSION,
        help_text='The current status of the payment request batch'
    )
    # dynamic file path for document uploads
    def upload_file(self,filename):
        tenant_name = self.tenant.name

        return os.path.join('File_uploads',tenant_name,'BATCH_UPLOADS',filename)
    bank_file = models.FileField(
        null=True,
        blank=True,
        upload_to=upload_file,
        validators=[FileExtensionValidator(allowed_extensions=['xls','xlsx'])]
    )


    def __str__(self):
        return f'Payment Request Batch | {self.tenant} |  {self.id}'
    
    @property
    def total_amount(self):
        payment_requests = self.payment_request.all()
        total = Decimal(0)
        if payment_requests:
            for p in payment_requests:
                total += p.amount
        return total

    
    def save(self,*args,**kwargs):
        if not self.id:
            self.id = generate_short_alpha_numeric_id(PaymentRequestBatch)
        return super().save(*args,**kwargs)