from django.http import JsonResponse


class PaymentExecutor:
    def execute(self,payment_request):
        return NotImplementedError


class ManualExecutor(PaymentExecutor):
    def execute(self,payment_request):

        return JsonResponse({
            'status':'success',
            'message':'Payment executed successfully.'
        })

class BankExecutor(PaymentExecutor):
    def execute(self,payment_request):
        return JsonResponse({
            'status':'success',
            'message':'Payment executed successfully.'
        })

class PaystackExecutor(PaymentExecutor):
    def execute(self,payment_request):
        return JsonResponse({
            'status':'success',
            'message':'Payment executed successfully.'
        })