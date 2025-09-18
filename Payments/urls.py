from django.urls import path
from .views import CreatePaymentView    
from .views import GetBalanceView
from .views import WithdrawalView
from .views import verify_payment
from .views import paystack_webhook
from .views import PaymentStatusView

urlpatterns = [
    # Unified payment creation endpoints
    path('deposit/', CreatePaymentView.as_view(), {'payment_type': 'member_deposit'}, name='create_member_deposit'),
    path('supplier-payment/', CreatePaymentView.as_view(), {'payment_type': 'supplier_payment'}, name='create_supplier_payment'),
    
    # Legacy endpoint for backward compatibility
    path('deposit/<int:staff_id>/', CreatePaymentView.as_view(), {'payment_type': 'member_deposit'}, name='create_transaction'),
    
    # Payment verification and status
    path('verify/<str:reference>/', verify_payment, name='verify_payment'),
    path('status/<str:reference>/', PaymentStatusView.as_view(), name='payment_status'),
    
    # Webhook endpoint
    path('webhook/paystack/', paystack_webhook, name='paystack_webhook'),
    
    # Balance and withdrawal endpoints
    path('get-balance/<int:scheme_id>/<int:staff_id>/', GetBalanceView.as_view(), name='get_balance'),
    path('withdraw/<int:staff_id>/', WithdrawalView.as_view(), name='withdraw'),
]
