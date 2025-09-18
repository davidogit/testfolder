from django.http import HttpResponse
from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth import authenticate, login, get_user_model
from django.contrib.auth.models import Group
from .models import Activity
from django.contrib import messages
from .decorators import role_required
from Member.decorators import unauthenticated_user,tenant_required,tenant_login_required
from .forms import UserForm
import logging
from django.shortcuts import redirect
from django.http import JsonResponse
from MultiScheme.models import Tenant


# Set up logging for debugging and tracking purposes
logger = logging.getLogger(__name__)

User = get_user_model()

# View to assign roles to users
@tenant_login_required
@tenant_required
@role_required(role=['Admin'])
def assign_roles(request, tenant_id):
    # Retrieve the tenant associated with the request
    tenant = get_object_or_404(Tenant, id=tenant_id)
    
    # Fetch users and roles based on the tenant
    users = User.objects.filter(tenant=tenant)
    roles = Group.objects.all()
    
    if request.method == 'POST':
        # Get the selected username and role from the POST data
        username = request.POST.get('username')
        role_name = request.POST.get('role')

        try:
            # Retrieve the user and role from the database
            person = User.objects.get(username=username, tenant=tenant)
            group = Group.objects.get(name=role_name)

            # Assign the selected role to the user
            person.groups.add(group)
            person.save()

            # Record the activity
            Activity.objects.create(
                user=request.user,
                description=f'Assigned "{role_name}" role to user "{username}".'
            )
            
            # Provide a success message
            messages.success(request, f'Role "{role_name}" assigned to user "{username}" successfully.')

            # Redirect to avoid form resubmission
            return redirect('assign_roles', tenant_id=tenant_id)

        except User.DoesNotExist:
            messages.error(request, 'User does not exist or does not belong to the tenant.')
        except Group.DoesNotExist:
            messages.error(request, 'Role does not exist.')

    # Fetch recent activities
    recent_activities = Activity.objects.order_by('-timestamp')[:10]

    # Render the assign_roles page with users, roles, and recent activities
    return render(request, 'admin_panel/assign_roles.html', {
        'users': users,
        'roles': roles,
        'recent_activities': recent_activities
    })


@tenant_login_required
@tenant_required
@role_required(role=['Admin'])
def add_user(request, tenant_id):
    tenant = request.tenant

    if request.method == 'POST' and request.headers.get('x-requested-with') == 'XMLHttpRequest':
        form = UserForm(request.POST)
        if form.is_valid():
            user = form.save(commit=False)
            user.tenant = tenant
            user.save()
            return JsonResponse({'success': True, 'message': 'User created successfully!'})
        else:
            return JsonResponse({'success': False, 'errors': form.errors}, status=400)

    form = UserForm()
    return render(request, 'admin_panel/add_user.html', {'form': form, 'tenant_id': tenant_id})

# View to manage users
@tenant_login_required
@tenant_required
@role_required(role=['Admin'])
def manage_users(request, tenant_id):
    # tenant = get_object_or_404(Tenant, id=tenant_id)
    tenant = request.tenant
    users = User.objects.filter(tenant=tenant)
    roles = Group.objects.all()

    if request.method == 'POST':
        user_id = request.POST.get('user_id')
        roles_to_add = request.POST.getlist('roles')
        user = get_object_or_404(User, id=user_id, tenant=tenant)
        
        if 'delete_role' in request.POST:
            # Handle deleting a specific role from the user
            role_to_delete = request.POST.get('delete_role')
            group = Group.objects.filter(name=role_to_delete).first()
            if group:
                user.groups.remove(group)
                user.save()
        else:
            # Handle updating roles
            user.groups.clear()
            for role_name in roles_to_add:
                group = Group.objects.filter(name=role_name).first()
                if group:
                    user.groups.add(group)
            user.save()

        return redirect('manage_users', tenant_id=tenant.id)

    return render(request, 'admin_panel/manage_users.html', {
        'tenant': tenant,
        'users': users,
        'roles': roles,
    })



@tenant_login_required
@tenant_required
@role_required(role = ['Admin', ])
def delete_user(request, tenant_id, user_id):
    user = get_object_or_404(User, id=user_id, tenant_id=tenant_id)
    if request.method == 'POST':
        user.delete()
        return redirect('manage_users', tenant_id=tenant_id)  
    

# View to delete a group
@tenant_login_required
@tenant_required
@role_required(role = ['Admin', ])
def delete_group(request, group_id):
    # Retrieve and delete the group based on ID
    group = get_object_or_404(Group, id=group_id)
    group.delete()
    return redirect('admin_panel')

# View for the admin panel, accessible only by users with the 'Admin' role
@tenant_login_required
@tenant_required
@role_required(role = ['Admin', 'Customer'])
def admin_panel(request, *args, **kwargs):
    return render(request, 'admin_panel/admin_panel.html')

@tenant_login_required
@tenant_required
@role_required(role=['Admin'])
def edit_user_view(request, user_id):
    tenant = request.tenant
    user = get_object_or_404(User, id=user_id, tenant=tenant)

    if request.method == 'POST':
        # Check if the delete button was clicked
        if 'delete' in request.POST:
            role_to_delete = request.POST.get('roles')
            group = Group.objects.filter(name=role_to_delete).first()
            if group:
                user.groups.remove(group)

        # Update user roles
        else:
            selected_roles = request.POST.getlist('roles')
            user.groups.set(Group.objects.filter(name__in=selected_roles))
            user.save()

        return redirect('manage_users', tenant_id=tenant.id)  # Redirect to the manage users page

    return render(request, 'admin_panel/edit_user.html', {
        'user': user,
        'roles': Group.objects.all()
    })




# View accessible by both Admin and Customer roles
@tenant_required
@tenant_login_required
@role_required(role=['Admin'])
def admin_panel(request, *args, **kwargs):
    # Render the admin panel template
    return render(request, 'admin_panel/admin_panel.html')


# Custom login view to authenticate users and redirect them based on their roles
# Admin only login view
@unauthenticated_user
def admin_login(request):
    # Set the tenant context for multi-tenancy

    if request.method == 'POST':
        # Retrieve the username and password from the POST request
        email = request.POST['email']
        password = request.POST['password']

        user = authenticate(request, email=email, password=password)

        tenant = user.tenant if user else None

        # Redirect everyone who is not an admin
        if user is None or not user.groups.filter(name='Admin').exists():
            return redirect('invalid_login_details')
     
        
        if user is not None:
            # If authentication is successful, log the user in
            login(request, user)
            logger.info(f'User {user.username} authenticated successfully.')

            # Determine the user's group memberships for role-based redirection
            user_groups = user.groups.values_list('name', flat=True)

            if 'Admin' in user_groups:
                # Redirect Admin users to the admin panel
                logger.info(f'User {user.username} redirected to admin_panel.')
            # Check if the user belongs to the 'Admin' group
            if user.groups.filter(name='Admin').exists():
                login(request, user)

                return redirect('admin_panel', tenant_id=tenant.id)
            else:
                # If the user doesn't belong to a specific group, redirect to a default page
                logger.info(f'User {user.username} does not belong to a specific group, redirecting to a default page.')

                #  Redirect to invalid_login_details view
                return redirect('invalid_login_details')
        else:
            # If authentication fails, display an error message
            messages.error(request, 'Invalid credentials')
            logger.error(f'Authentication failed for username {email}.')

            return redirect('invalid_login_details')
        
    return render(request, 'admin_panel/admin_login.html')