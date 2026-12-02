
from django.contrib.auth import authenticate
from rest_framework import status,generics
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.tokens import RefreshToken
from rest_framework.permissions import IsAuthenticated
from .serializers import UserProfileDetailSerializer

from .serializers import (
    LoginSerializer,
    UserRegistrationSerializer
)


# =========================================================
# LOGIN
# =========================================================

class LoginView(APIView):

    def post(self, request):

        serializer = LoginSerializer(
            data=request.data
        )

        if not serializer.is_valid():

            return Response(
                serializer.errors,
                status=status.HTTP_400_BAD_REQUEST
            )

        email = serializer.validated_data['email'].lower().strip()

        password = serializer.validated_data['password']

        # Django uses username internally.
        # During registration we set username = email.
        user = authenticate(
            username=email,
            password=password
        )

        if user is None:

            return Response(
                {
                    'error': 'Invalid email or password'
                },
                status=status.HTTP_401_UNAUTHORIZED
            )

        # Generate JWT tokens
        refresh = RefreshToken.for_user(user)

        return Response(
            {
                'message': 'Login successful',

                'access': str(
                    refresh.access_token
                ),

                'refresh': str(refresh),

                'user': {
                    'id': user.id,
                    'first_name': user.first_name,
                    'last_name': user.last_name,
                    'email': user.email,
                }
            },
            status=status.HTTP_200_OK
        )


# =========================================================
# REGISTER
# =========================================================

class RegisterView(APIView):

    def post(self, request):

        serializer = UserRegistrationSerializer(
            data=request.data
        )

        if not serializer.is_valid():

            return Response(
                serializer.errors,
                status=status.HTTP_400_BAD_REQUEST
            )

        user = serializer.save()

        # Generate JWT tokens immediately
        refresh = RefreshToken.for_user(user)

        return Response(
            {
                'message': 'User created successfully',

                'access': str(
                    refresh.access_token
                ),

                'refresh': str(refresh),

                'user': {
                    'id': user.id,
                    'first_name': user.first_name,
                    'last_name': user.last_name,
                    'email': user.email,
                }
            },
            status=status.HTTP_201_CREATED
        )


class UserProfileDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = UserProfileDetailSerializer
    permission_classes = [IsAuthenticated] 

    def get_object(self):
        # Automatically extracts the user from the validated JWT token in the header
        # This guarantees a user can only access and modify their own data
        return self.request.user