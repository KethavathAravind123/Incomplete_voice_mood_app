from django.contrib import admin
from django.urls import path
from authentication.views import RegisterView, LoginView, UserProfileDetailView

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/register/', RegisterView.as_view(), name='register'),
    path('api/login/', LoginView.as_view(), name='login'),
    path('api/profile/', UserProfileDetailView.as_view(), name='profile'),
]