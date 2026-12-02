
from django.contrib.auth.models import User
from rest_framework import serializers
from .models import UserProfile


class UserRegistrationSerializer(serializers.ModelSerializer):

    # Password fields
    password = serializers.CharField(
        write_only=True,
        min_length=8
    )

    confirm_password = serializers.CharField(
        write_only=True
    )

    # Profile fields
    phone_number = serializers.CharField(
        required=False,
        allow_blank=True
    )

    age = serializers.IntegerField(
        required=False,
        allow_null=True,
        max_value=99
    )

    gender = serializers.ChoiceField(
        choices=UserProfile.GENDER_CHOICES,
        required=False,
        allow_null=True
    )

    bio = serializers.CharField(
        required=False,
        allow_blank=True
    )

    class Meta:
        model = User

        fields = (
            'first_name',
            'last_name',
            'email',
            'password',
            'confirm_password',
            'phone_number',
            'age',
            'gender',
            'bio',
        )

    # -------------------------
    # EMAIL VALIDATION
    # -------------------------

    def validate_email(self, value):

        value = value.lower().strip()

        if User.objects.filter(
            email__iexact=value
        ).exists():

            raise serializers.ValidationError(
                "Use the another email user already exists"
            )

        return value

    # -------------------------
    # PASSWORD VALIDATION
    # -------------------------

    def validate_password(self, value):

        if len(value) < 8:
            raise serializers.ValidationError(
                "Password must contain at least 8 characters."
            )

        if not any(char.isupper() for char in value):
            raise serializers.ValidationError(
                "Password must contain at least one uppercase letter."
            )

        if not any(char.islower() for char in value):
            raise serializers.ValidationError(
                "Password must contain at least one lowercase letter."
            )

        if not any(char.isdigit() for char in value):
            raise serializers.ValidationError(
                "Password must contain at least one number."
            )

        special_characters = "!@#$%^&*(),.?\":{}|<>_-+=[]\\/;`~"

        if not any(
            char in special_characters
            for char in value
        ):
            raise serializers.ValidationError(
                "Password must contain at least one special character."
            )

        return value

    # -------------------------
    # PASSWORD CONFIRMATION
    # -------------------------

    def validate(self, attrs):

        password = attrs.get('password')
        confirm_password = attrs.get('confirm_password')

        if password != confirm_password:
            raise serializers.ValidationError({
                'confirm_password': 'Passwords do not match.'
            })

        return attrs

    # -------------------------
    # CREATE USER
    # -------------------------

    def create(self, validated_data):

        # Remove fields that belong to UserProfile
        phone_number = validated_data.pop(
            'phone_number',
            ''
        )

        age = validated_data.pop(
            'age',
            None
        )

        gender = validated_data.pop(
            'gender',
            None
        )

        bio = validated_data.pop(
            'bio',
            ''
        )

        # confirm_password is only for validation.
        # NEVER save it.
        validated_data.pop(
            'confirm_password'
        )

        email = validated_data['email']

        # Create Django User
        user = User.objects.create_user(
            username=email,
            email=email,
            password=validated_data['password'],
            first_name=validated_data.get(
                'first_name',
                ''
            ),
            last_name=validated_data.get(
                'last_name',
                ''
            )
        )

        # Create UserProfile
        UserProfile.objects.create(
            user=user,
            phone_number=phone_number,
            age=age,
            gender=gender,
            bio=bio
        )

        return user


# -------------------------
# LOGIN
# -------------------------

class LoginSerializer(serializers.Serializer):

    email = serializers.EmailField()

    password = serializers.CharField(
        write_only=True
    )

class UserProfileDetailSerializer(serializers.ModelSerializer):
    # Map fields directly from the related UserProfile model
    phone_number = serializers.CharField(
        source='userprofile.phone_number', 
        required=False, 
        allow_blank=True
    )
    
    age = serializers.IntegerField(
        source='userprofile.age', 
        required=False, 
        allow_null=True,
        max_value=99
    )
    
    gender = serializers.ChoiceField(
        choices=UserProfile.GENDER_CHOICES,
        source='userprofile.gender',
        required=False,
        allow_null=True
    )
    
    bio = serializers.CharField(
        source='userprofile.bio', 
        required=False, 
        allow_blank=True
    )

    class Meta:
        model = User
        fields = (
            'id', 
            'first_name', 
            'last_name', 
            'email', 
            'phone_number', 
            'age', 
            'gender',
            'bio'
        )
        # Prevent users from changing their core ID or email via the profile endpoint
        read_only_fields = ('id', 'email')

    def update(self, instance, validated_data):
        # 1. Pop out the profile-specific data safely
        profile_data = validated_data.pop('userprofile', {})

        # 2. Update the core User model (first_name, last_name)
        instance.first_name = validated_data.get('first_name', instance.first_name)
        instance.last_name = validated_data.get('last_name', instance.last_name)
        instance.save()

        # 3. Update the linked UserProfile model
        profile = instance.userprofile
        profile.phone_number = profile_data.get('phone_number', profile.phone_number)
        profile.age = profile_data.get('age', profile.age)
        profile.gender = profile_data.get('gender', profile.gender)
        profile.bio = profile_data.get('bio', profile.bio)
        profile.save()

        return instance
