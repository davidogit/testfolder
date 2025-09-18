import logging
from django.contrib.auth import get_user_model
from django.contrib.auth.models import Group
from django.core.management import BaseCommand
from django.db import transaction
from MultiScheme.constants import REQUIRED_GROUPS
from MultiScheme.models import Tenant
from django.conf import settings

logger = logging.getLogger(__name__)
User = get_user_model()

class Command(BaseCommand):
    help = "Seeds the database with required groups and users"

    def handle(self, *args, **options):
        try:
            with transaction.atomic():
                # Ensure tenant exists
                tenant, created = Tenant.objects.get_or_create(
                    id=1,
                    defaults={
                        'company_code': 'PF-0001',
                        'name': 'Test Tenant',
                        'email': 'huvisoncollins@gmail.com',
                        'tel_number': '1234567890',
                        'address': '123 Main Street, Suite 100',
                        'api_endpoint_member': 'https://api/v1/member-list',
                        'api_endpoint_contribution': 'https://api/v1/contributions-list'
                    }
                )
                if created:
                    logger.info(f"Created default tenant: {tenant}")

                # Ensure groups exist
                created_count = 0
                for group_name in REQUIRED_GROUPS:
                    _, created = Group.objects.get_or_create(name=group_name)
                    if created:
                        created_count += 1
                        logger.info(f"Created missing group: {group_name}")
                if created_count > 0:
                    logger.info(f"{created_count} groups created at startup")

                # Ensure default superuser
                default_user, created = User.objects.get_or_create(
                    email=settings.DEFAULT_USER_EMAIL,
                    defaults={
                        "tenant": tenant,
                        "username": settings.DEFAULT_USER_USERNAME,
                        "is_active": True,
                        "is_staff": True,
                        "is_superuser": False,
                        "company_code": 'PF-0001'
                    }
                )
                if created:
                    default_user.set_password(settings.DEFAULT_USER_PASSWORD)
                    default_user.save()
                    logger.info(f"Created superuser: {default_user}")

                # Ensure default admin
                default_admin, created = User.objects.get_or_create(
                    email=settings.DEFAULT_ADMIN_EMAIL,
                    defaults={
                        "tenant": tenant,
                        "username": settings.DEFAULT_ADMIN_USERNAME,
                        "is_active": True,
                        "is_staff": True,
                        "is_superuser": True,
                        "company_code": 'PF-0001'
                    }
                )
                if created:
                    default_admin.set_password(settings.DEFAULT_ADMIN_PASSWORD)
                    default_admin.save()
                    logger.info(f"Created default admin: {default_admin}")

                # Assign groups
                blacklisted_groups = ['Admin', 'Member']
                all_groups = Group.objects.all()

                # Admin gets only an Admin group
                admin_group = Group.objects.get(name='Admin')
                default_admin.groups.add(admin_group)
                logger.info(f"Added group: Admin to admin: {default_admin}")

                # Superuser gets all other groups
                for group in all_groups:
                    if group.name in blacklisted_groups:
                        continue
                    default_user.groups.add(group)
                    logger.info(f"Added group: {group} to user: {default_user}")
                self.stdout.write(self.style.SUCCESS("Initial data setup complete."))
        except Exception as e:
            self.stderr.write(self.style.ERROR(f"Error: {e}"))