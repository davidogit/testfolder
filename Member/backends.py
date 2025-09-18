from typing import Any
from django.contrib.auth.backends import ModelBackend
from django.contrib.auth.base_user import AbstractBaseUser
from django.http import HttpRequest
from django.contrib.auth import get_user_model
import logging
logger = logging.getLogger(__name__)


# create a backend to make sure users are mapped to their tenant's views
class TenantAwareBackend(ModelBackend):

    def authenticate(self, request: HttpRequest, email: str | None = ..., password: str | None = ...,  **kwargs: Any) -> AbstractBaseUser | None:

        UserModel = get_user_model()

        try:
            # We search db for a user
            user = UserModel.objects.get(email=email)
            if user.check_password(password):
                return user
        except UserModel.DoesNotExist:
            return None

    def get_user(self,user_id):
        UserModel = get_user_model()
        try:
            return UserModel.objects.get(pk=user_id)
        except UserModel.DoesNotExist:
            return None