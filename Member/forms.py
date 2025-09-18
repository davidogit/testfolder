from django import forms
from django.core.validators import validate_email

from MultiScheme.models import Tenant
from contributions.models import StaffAPI
from .models import Member
from django.contrib.auth import get_user_model
from django.contrib.auth.forms import UserCreationForm
from .models import Member
import logging

logger = logging.getLogger(__name__)

class CombinedProfileForm(forms.ModelForm):
    # username = forms.CharField(required=True)
    # email = forms.EmailField(required=True)
    # Add other User model fields if necessary

    class Meta:
        model = Member
        fields = ['tel_number', 'address', 'nationality', 'image', 'marital_status', 'employment_date', 'department', 'job_title', 'scheme_approval']

        widgets = {
            'tel_number': forms.TextInput(attrs={'class': 'form-control'}),
            'address': forms.TextInput(attrs={'class': 'form-control'}),
            'date_of_birth': forms.DateInput(attrs={'type': 'date', 'class': 'form-control'}),
            'employment_date': forms.DateInput(attrs={'type': 'date', 'class': 'form-control'}),
            'nationality': forms.TextInput(attrs={'class': 'form-control'}),
            'marital_status': forms.TextInput(attrs={'class': 'form-control'}),
            'gender': forms.Select(attrs={'class': 'form-control'}),
            'department': forms.TextInput(attrs={'class': 'form-control'}),
            'job_title': forms.TextInput(attrs={'class': 'form-control'}),
            'image': forms.FileInput(attrs={'class': 'form-control-file'}),
        }




class MemberForm(forms.ModelForm):

    class Meta:
        model = Member
        fields = ('staff_id','tel_number')

class UserRegistrationForm(UserCreationForm):
    company_code = forms.CharField(max_length=10)
    staff_id = forms.CharField(max_length=20)
    password1 = forms.CharField(widget=forms.PasswordInput)
    password2 = forms.CharField(widget=forms.PasswordInput)
    class Meta:
        model = get_user_model()
        fields = ('username', 'first_name', 'last_name', 'email','company_code','staff_id', 'password1', 'password2')

    def clean(self):
        cleaned_data = super().clean()
        company_code = cleaned_data.get('company_code')
        staff_id = cleaned_data.get('staff_id')
        email = cleaned_data.get('email')
        password1 = cleaned_data.get("password1")
        password2 = cleaned_data.get("password2")

        if get_user_model().objects.filter(email=email).exists():
            raise forms.ValidationError("Email already in use.")

        if password1 != password2:
            raise forms.ValidationError("Passwords do not match.")

        # Find said tenant
        try:
            tenant = Tenant.objects.get(company_code=company_code)
        except Tenant.DoesNotExist:
            raise forms.ValidationError("Invalid staff or company details.")

        # Verify user said staff_id
        if not StaffAPI.objects.filter(tenant=tenant, staff_number=staff_id).exists():
            raise forms.ValidationError("Invalid staff or company details.")

        cleaned_data['tenant'] = tenant
        return cleaned_data

    def save(self, commit = True):
        user = super().save(commit=False)
        user.tenant = self.cleaned_data['tenant']
        user.set_password(self.cleaned_data['password1'])
        if commit:
            user.save()
        return user


class LoginForm(forms.Form):
    email = forms.EmailField()
    password = forms.CharField(widget=forms.PasswordInput)

    def clean_email(self):
        cleaned_data = super().clean()
        email = cleaned_data.get('email')
        password = cleaned_data.get('password')

        if not email or not password:
            raise forms.ValidationError("Please enter your email and password.")

        if not validate_email(email):
            raise forms.ValidationError("Please enter a valid email address.")

        return cleaned_data