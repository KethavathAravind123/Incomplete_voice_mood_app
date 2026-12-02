import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:voicemood/features/auth/presentations/login_screen.dart';

import '../providers/auth_providers.dart';


class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() =>
      _RegisterScreenState();
}


class _RegisterScreenState
    extends ConsumerState<RegisterScreen> {

  // =========================================================
  // CONTROLLERS
  // =========================================================

  final TextEditingController _nameController =
      TextEditingController();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final TextEditingController _phoneController =
      TextEditingController();

  final TextEditingController _ageController =
      TextEditingController();

  final TextEditingController _bioController =
      TextEditingController();


  // =========================================================
  // STATE
  // =========================================================

  bool _obscurePassword = true;

  bool _obscureConfirmPassword = true;

  bool isLoading = false;

  String? _selectedGender;


  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    _bioController.dispose();

    super.dispose();
  }


  // =========================================================
  // EMAIL VALIDATION
  // =========================================================

  bool _isValidEmail(String email) {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(email);
  }


  // =========================================================
  // STRONG PASSWORD VALIDATION
  // =========================================================

  bool _isStrongPassword(String password) {

    // At least 8 characters
    if (password.length < 8) {
      return false;
    }

    // Uppercase
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return false;
    }

    // Lowercase
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return false;
    }

    // Number
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return false;
    }

    // Special character
    if (!RegExp(
      r'[!@#$%^&*(),.?":{}|<>_\-\\/\[\];`~+=]',
    ).hasMatch(password)) {
      return false;
    }

    return true;
  }


  // =========================================================
  // REGISTER
  // =========================================================

  Future<void> _register() async {

    // -------------------------------------------------------
    // Get values
    // -------------------------------------------------------

    final String name =
        _nameController.text.trim();

    final String email =
        _emailController.text.trim();

    final String password =
        _passwordController.text;

    final String confirmPassword =
        _confirmPasswordController.text;

    final String phone =
        _phoneController.text.trim();

    final String ageText =
        _ageController.text.trim();

    final String bio =
        _bioController.text.trim();


    // =======================================================
    // NAME VALIDATION
    // =======================================================

    if (name.isEmpty) {
      _showError(
        'Please enter your full name.',
      );

      return;
    }


    if (name.length < 2) {
      _showError(
        'Name must contain at least 2 characters.',
      );

      return;
    }


    // =======================================================
    // EMAIL VALIDATION
    // =======================================================

    if (email.isEmpty) {
      _showError(
        'Please enter your email address.',
      );

      return;
    }


    if (!_isValidEmail(email)) {
      _showError(
        'Please enter a valid email address.',
      );

      return;
    }


    // =======================================================
    // PASSWORD VALIDATION
    // =======================================================

    if (password.isEmpty) {
      _showError(
        'Please enter a password.',
      );

      return;
    }


    if (!_isStrongPassword(password)) {
      _showError(
        'Password must contain at least 8 characters, '
        'one uppercase letter, one lowercase letter, '
        'one number and one special character.',
      );

      return;
    }


    // =======================================================
    // CONFIRM PASSWORD
    // =======================================================

    if (confirmPassword.isEmpty) {
      _showError(
        'Please confirm your password.',
      );

      return;
    }


    if (password != confirmPassword) {
      _showError(
        'Passwords do not match.',
      );

      return;
    }


    // =======================================================
    // GENDER VALIDATION
    // =======================================================

    if (_selectedGender == null) {
      _showError(
        'Please select your gender.',
      );

      return;
    }


    // =======================================================
    // PHONE VALIDATION
    // =======================================================

    if (phone.isNotEmpty) {

      // Allows digits and optional + at beginning
      final bool validPhone = RegExp(
        r'^\+?[0-9]{7,15}$',
      ).hasMatch(phone);

      if (!validPhone) {
        _showError(
          'Please enter a valid phone number.',
        );

        return;
      }
    }


    // =======================================================
    // AGE VALIDATION
    // =======================================================

    int? age;

    if (ageText.isNotEmpty) {

      age = int.tryParse(ageText);

      if (age == null) {
        _showError(
          'Please enter a valid age.',
        );

        return;
      }


      if (age < 1 || age > 99) {
        _showError(
          'Age must be between 1 and 99.',
        );

        return;
      }
    }


    // =======================================================
    // PREVENT DOUBLE SUBMISSION
    // =======================================================

    if (isLoading) {
      return;
    }


    // =======================================================
    // START LOADING
    // =======================================================

    setState(() {
      isLoading = true;
    });


    try {

      // =====================================================
      // GET AUTH SERVICE
      // =====================================================

      final authService =
          ref.read(authServiceProvider);


      // =====================================================
      // SEND DATA TO DJANGO
      // =====================================================

      await authService.registerUser(

        firstName: name,

        email: email,

        password: password,

        confirmPassword: confirmPassword,

        gender: _selectedGender!,

        phoneNumber: phone.isEmpty
            ? null
            : phone,

        age: age,

        bio: bio.isEmpty
            ? null
            : bio,
      );


      // =====================================================
      // CHECK SCREEN STILL EXISTS
      // =====================================================

      if (!mounted) {
        return;
      }


      // =====================================================
      // SUCCESS MESSAGE
      // =====================================================

      ScaffoldMessenger.of(context)
          .hideCurrentSnackBar();

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Account created successfully!',
          ),
          behavior:
              SnackBarBehavior.floating,
        ),
      );


      // =====================================================
      // GO TO LOGIN
      // =====================================================

      await Future.delayed(
        const Duration(
          milliseconds: 700,
        ),
      );


      if (!mounted) {
        return;
      }


      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const LoginScreen(),
        ),
      );


    } catch (e) {

      // =====================================================
      // ERROR
      // =====================================================

      if (!mounted) {
        return;
      }


      String errorMessage =
          e.toString();


      // Remove "Exception: "
      if (errorMessage.startsWith(
        'Exception: ',
      )) {

        errorMessage =
            errorMessage.substring(
          'Exception: '.length,
        );
      }


      _showError(
        errorMessage,
      );


    } finally {

      // =====================================================
      // STOP LOADING
      // =====================================================

      if (mounted) {

        setState(() {
          isLoading = false;
        });
      }
    }
  }


  // =========================================================
  // SHOW ERROR
  // =========================================================

  void _showError(String message) {

    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          message,
        ),
        behavior:
            SnackBarBehavior.floating,
      ),
    );
  }


  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(0xFF0B0D17),

      body: Stack(

        children: [

          // ===================================================
          // BACKGROUND GLOW
          // ===================================================

          Positioned(
            top: -50,
            left: -50,

            child: Container(
              width: 200,
              height: 200,

              decoration:
                  const BoxDecoration(
                shape:
                    BoxShape.circle,
                color:
                    Color(0xFFE94057),
              ),
            ),
          ),


          Positioned(
            bottom: 100,
            right: -80,

            child: Container(
              width: 250,
              height: 250,

              decoration:
                  const BoxDecoration(
                shape:
                    BoxShape.circle,
                color:
                    Color(0xFF6C63FF),
              ),
            ),
          ),


          // ===================================================
          // BLUR
          // ===================================================

          BackdropFilter(
            filter:
                ImageFilter.blur(
              sigmaX: 80,
              sigmaY: 80,
            ),

            child: Container(
              color:
                  Colors.transparent,
            ),
          ),


          // ===================================================
          // CONTENT
          // ===================================================

          SafeArea(

            child: CustomScrollView(

              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior
                      .onDrag,

              slivers: [

                SliverFillRemaining(

                  hasScrollBody: false,

                  child: Padding(

                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 24,
                    ),

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        const SizedBox(
                          height: 10,
                        ),


                        // =================================================
                        // BACK BUTTON
                        // =================================================

                        GestureDetector(

                          onTap: isLoading
                              ? null
                              : () {
                                  Navigator.pop(
                                    context,
                                  );
                                },

                          child: Container(

                            padding:
                                const EdgeInsets.all(
                              12,
                            ),

                            decoration:
                                BoxDecoration(
                              color: Colors.white
                                  .withOpacity(
                                0.05,
                              ),

                              shape:
                                  BoxShape.circle,

                              border:
                                  Border.all(
                                color: Colors.white
                                    .withOpacity(
                                  0.1,
                                ),
                              ),
                            ),

                            child:
                                const Icon(
                              Icons
                                  .arrow_back_ios_new_rounded,

                              color:
                                  Colors.white,

                              size: 20,
                            ),
                          ),
                        ),


                        const SizedBox(
                          height: 40,
                        ),


                        // =================================================
                        // TITLE
                        // =================================================

                        const Text(
                          'Create Account',

                          style:
                              TextStyle(
                            fontSize: 32,

                            fontWeight:
                                FontWeight.bold,

                            color:
                                Colors.white,
                          ),
                        ),


                        const SizedBox(
                          height: 8,
                        ),


                        Text(
                          'Start your voice memory journey today.',

                          style:
                              TextStyle(
                            fontSize: 16,

                            color: Colors.white
                                .withOpacity(
                              0.7,
                            ),
                          ),
                        ),


                        const SizedBox(
                          height: 40,
                        ),


                        // =================================================
                        // FULL NAME
                        // =================================================

                        _buildTextField(
                          controller:
                              _nameController,

                          label:
                              'Full Name',

                          icon:
                              Icons
                                  .person_outline_rounded,

                          keyboardType:
                              TextInputType.name,

                          textCapitalization:
                              TextCapitalization.words,
                        ),


                        const SizedBox(
                          height: 20,
                        ),


                        // =================================================
                        // EMAIL
                        // =================================================

                        _buildTextField(
                          controller:
                              _emailController,

                          label:
                              'Email Address',

                          icon:
                              Icons
                                  .email_outlined,

                          keyboardType:
                              TextInputType
                                  .emailAddress,

                          textCapitalization:
                              TextCapitalization.none,
                        ),


                        const SizedBox(
                          height: 20,
                        ),


                        // =================================================
                        // PASSWORD
                        // =================================================

                        _buildTextField(
                          controller:
                              _passwordController,

                          label:
                              'Password',

                          icon:
                              Icons
                                  .lock_outline_rounded,

                          isPassword:
                              true,

                          obscurePassword:
                              _obscurePassword,

                          onTogglePassword:
                              () {

                            setState(() {

                              _obscurePassword =
                                  !_obscurePassword;
                            });
                          },
                        ),


                        const SizedBox(
                          height: 10,
                        ),


                        // =================================================
                        // PASSWORD REQUIREMENTS
                        // =================================================

                        Padding(

                          padding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal: 4,
                          ),

                          child: Text(
                            'Use 8+ characters with uppercase, '
                            'lowercase, number & special character.',

                            style:
                                TextStyle(
                              color: Colors.white
                                  .withOpacity(
                                0.5,
                              ),

                              fontSize:
                                  12,
                            ),
                          ),
                        ),


                        const SizedBox(
                          height: 20,
                        ),


                        // =================================================
                        // CONFIRM PASSWORD
                        // =================================================

                        _buildTextField(
                          controller:
                              _confirmPasswordController,

                          label:
                              'Confirm Password',

                          icon:
                              Icons
                                  .lock_reset_outlined,

                          isPassword:
                              true,

                          obscurePassword:
                              _obscureConfirmPassword,

                          onTogglePassword:
                              () {

                            setState(() {

                              _obscureConfirmPassword =
                                  !_obscureConfirmPassword;
                            });
                          },
                        ),


                        const SizedBox(
                          height: 30,
                        ),


                        // =================================================
                        // GENDER TITLE
                        // =================================================

                        Text(
                          'Gender',

                          style:
                              TextStyle(
                            color: Colors.white
                                .withOpacity(
                              0.8,
                            ),

                            fontWeight:
                                FontWeight.w500,

                            fontSize:
                                14,
                          ),
                        ),


                        const SizedBox(
                          height: 12,
                        ),


                        // =================================================
                        // GENDER OPTIONS
                        // =================================================

                        Container(

                          padding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),

                          decoration:
                              BoxDecoration(

                            color: Colors.white
                                .withOpacity(
                              0.05,
                            ),

                            borderRadius:
                                BorderRadius
                                    .circular(
                              16,
                            ),

                            border:
                                Border.all(
                              color: Colors.white
                                  .withOpacity(
                                0.1,
                              ),
                            ),
                          ),

                          child:
                              Column(
                            children: [

                              _buildGenderOption(
                                title:
                                    'Male',

                                value:
                                    'male',
                              ),


                              _buildGenderOption(
                                title:
                                    'Female',

                                value:
                                    'female',
                              ),


                              _buildGenderOption(
                                title:
                                    'Other',

                                value:
                                    'other',
                              ),
                            ],
                          ),
                        ),


                        const SizedBox(
                          height: 30,
                        ),


                        // =================================================
                        // DIVIDER
                        // =================================================

                        Divider(
                          color:
                              Colors.white
                                  .withOpacity(
                            0.1,
                          ),
                        ),


                        const SizedBox(
                          height: 10,
                        ),


                        // =================================================
                        // PHONE
                        // =================================================

                        _buildTextField(
                          controller:
                              _phoneController,

                          label:
                              'Phone Number (Optional)',

                          icon:
                              Icons
                                  .phone_outlined,

                          keyboardType:
                              TextInputType.phone,
                        ),


                        const SizedBox(
                          height: 20,
                        ),


                        // =================================================
                        // AGE
                        // =================================================

                        _buildTextField(
                          controller:
                              _ageController,

                          label:
                              'Age (Optional)',

                          icon:
                              Icons
                                  .cake_outlined,

                          keyboardType:
                              TextInputType.number,

                          maxLength:
                              2,
                        ),


                        const SizedBox(
                          height: 20,
                        ),


                        // =================================================
                        // BIO
                        // =================================================

                        _buildTextField(
                          controller:
                              _bioController,

                          label:
                              'Bio (Optional)',

                          icon:
                              Icons
                                  .info_outline,

                          keyboardType:
                              TextInputType.multiline,

                          maxLines:
                              3,
                        ),


                        const SizedBox(
                          height: 32,
                        ),


                        // =================================================
                        // SIGN UP BUTTON
                        // =================================================

                        Container(

                          width:
                              double.infinity,

                          height:
                              56,

                          decoration:
                              BoxDecoration(

                            borderRadius:
                                BorderRadius
                                    .circular(
                              16,
                            ),

                            gradient:
                                const LinearGradient(
                              colors: [

                                Color(
                                  0xFFE94057,
                                ),

                                Color(
                                  0xFFF27121,
                                ),
                              ],

                              begin:
                                  Alignment
                                      .centerLeft,

                              end:
                                  Alignment
                                      .centerRight,
                            ),

                            boxShadow: [

                              BoxShadow(

                                color:
                                    const Color(
                                  0xFFE94057,
                                ).withOpacity(
                                  0.4,
                                ),

                                blurRadius:
                                    20,

                                offset:
                                    const Offset(
                                  0,
                                  8,
                                ),
                              ),
                            ],
                          ),


                          child:
                              ElevatedButton(

                            onPressed:
                                isLoading
                                    ? null
                                    : _register,

                            style:
                                ElevatedButton
                                    .styleFrom(

                              backgroundColor:
                                  Colors.transparent,

                              disabledBackgroundColor:
                                  Colors.transparent,

                              shadowColor:
                                  Colors.transparent,

                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                  16,
                                ),
                              ),
                            ),


                            child:

                                isLoading

                                    ? const SizedBox(
                                        width:
                                            24,

                                        height:
                                            24,

                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth:
                                              2,

                                          color:
                                              Colors.white,
                                        ),
                                      )

                                    : const Text(
                                        'Sign Up',

                                        style:
                                            TextStyle(
                                          fontSize:
                                              18,

                                          fontWeight:
                                              FontWeight.bold,

                                          color:
                                              Colors.white,
                                        ),
                                      ),
                          ),
                        ),


                        const SizedBox(
                          height: 24,
                        ),


                        // =================================================
                        // LOGIN LINK
                        // =================================================

                        Center(

                          child:
                              GestureDetector(

                            onTap:
                                isLoading
                                    ? null
                                    : () {

                                        Navigator.pop(
                                          context,
                                        );

                                        Navigator.push(
                                          context,

                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    const LoginScreen(),
                                          ),
                                        );
                                      },


                            child:
                                RichText(

                              text:
                                  TextSpan(

                                text:
                                    'Already have an account? ',

                                style:
                                    TextStyle(
                                  color: Colors.white
                                      .withOpacity(
                                    0.7,
                                  ),

                                  fontSize:
                                      14,
                                ),


                                children: const [

                                  TextSpan(
                                    text:
                                        'Log In',

                                    style:
                                        TextStyle(
                                      color:
                                          Color(
                                        0xFFF27121,
                                      ),

                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),


                        const SizedBox(
                          height: 40,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  // =========================================================
  // GENDER OPTION
  // =========================================================

  Widget _buildGenderOption({

    required String title,

    required String value,

  }) {

    return CheckboxListTile(

      value:
          _selectedGender == value,


      onChanged:
          isLoading
              ? null
              : (bool? selected) {

                  if (selected != true) {
                    return;
                  }

                  setState(() {

                    _selectedGender =
                        value;
                  });
                },


      title:
          Text(
        title,

        style:
            const TextStyle(
          color:
              Colors.white,

          fontSize:
              15,
        ),
      ),


      activeColor:
          const Color(
        0xFFE94057,
      ),


      checkColor:
          Colors.white,


      controlAffinity:
          ListTileControlAffinity
              .leading,


      contentPadding:
          const EdgeInsets.symmetric(
        horizontal: 8,
      ),
    );
  }


  // =========================================================
  // TEXT FIELD
  // =========================================================

  Widget _buildTextField({

    required TextEditingController
        controller,

    required String label,

    required IconData icon,

    bool isPassword =
        false,

    bool obscurePassword =
        true,

    VoidCallback?
        onTogglePassword,

    TextInputType keyboardType =
        TextInputType.text,

    TextCapitalization
        textCapitalization =
            TextCapitalization.none,

    int maxLines =
        1,

    int? maxLength,

  }) {

    return Column(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        // =======================================================
        // LABEL
        // =======================================================

        Text(
          label,

          style:
              TextStyle(
            color: Colors.white
                .withOpacity(
              0.8,
            ),

            fontWeight:
                FontWeight.w500,

            fontSize:
                14,
          ),
        ),


        const SizedBox(
          height: 8,
        ),


        // =======================================================
        // TEXT FIELD
        // =======================================================

        TextField(

          controller:
              controller,

          enabled:
              !isLoading,

          obscureText:
              isPassword
                  ? obscurePassword
                  : false,

          keyboardType:
              keyboardType,

          textCapitalization:
              textCapitalization,

          maxLines:
              isPassword
                  ? 1
                  : maxLines,

          maxLength:
              maxLength,

          style:
              const TextStyle(
            color:
                Colors.white,
          ),


          decoration:
              InputDecoration(

            counterText:
                maxLength != null
                    ? null
                    : '',


            filled:
                true,


            fillColor:
                Colors.white
                    .withOpacity(
              0.05,
            ),


            // =================================================
            // PREFIX ICON
            // =================================================

            prefixIcon:
                maxLines > 1

                    ? Padding(
                        padding:
                            const EdgeInsets
                                .only(
                          bottom:
                              40,
                        ),

                        child:
                            Icon(
                          icon,

                          color:
                              Colors.white
                                  .withOpacity(
                            0.5,
                          ),
                        ),
                      )

                    : Icon(
                        icon,

                        color:
                            Colors.white
                                .withOpacity(
                          0.5,
                        ),
                      ),


            // =================================================
            // PASSWORD VISIBILITY
            // =================================================

            suffixIcon:

                isPassword

                    ? IconButton(

                        icon:
                            Icon(

                          obscurePassword
                              ? Icons
                                  .visibility_off_outlined
                              : Icons
                                  .visibility_outlined,

                          color:
                              Colors.white
                                  .withOpacity(
                            0.5,
                          ),
                        ),

                        onPressed:
                            isLoading
                                ? null
                                : onTogglePassword,
                      )

                    : null,


            // =================================================
            // BORDER
            // =================================================

            border:
                OutlineInputBorder(

              borderRadius:
                  BorderRadius
                      .circular(
                16,
              ),

              borderSide:
                  BorderSide.none,
            ),


            enabledBorder:
                OutlineInputBorder(

              borderRadius:
                  BorderRadius
                      .circular(
                16,
              ),

              borderSide:
                  BorderSide(
                color:
                    Colors.white
                        .withOpacity(
                  0.1,
                ),
              ),
            ),


            focusedBorder:
                OutlineInputBorder(

              borderRadius:
                  BorderRadius
                      .circular(
                16,
              ),

              borderSide:
                  const BorderSide(

                color:
                    Color(
                  0xFFE94057,
                ),

                width:
                    2,
              ),
            ),


            disabledBorder:
                OutlineInputBorder(

              borderRadius:
                  BorderRadius
                      .circular(
                16,
              ),

              borderSide:
                  BorderSide(
                color:
                    Colors.white
                        .withOpacity(
                  0.05,
                ),
              ),
            ),


            contentPadding:
                const EdgeInsets
                    .symmetric(
              vertical:
                  18,

              horizontal:
                  16,
            ),
          ),
        ),
      ],
    );
  }
}