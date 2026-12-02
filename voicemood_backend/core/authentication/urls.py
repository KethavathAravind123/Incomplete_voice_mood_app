from django.urls import path
from .views import LoginView,RegisterView,UserProfileDetailView
# Assuming your registration view is imported here too, e.g., from .views import RegisterView

urlpatterns = [
    path('register/', RegisterView.as_view(), name='register'),
    path('login/', LoginView.as_view(), name='login'),
    path('profile/', UserProfileDetailView.as_view(), name='profile'),
]
