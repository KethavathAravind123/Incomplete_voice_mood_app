import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'forgot_password_screen.dart';
import '../providers/auth_providers.dart';
import '../../dashboard/dashboard_screen.dart';


class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}


class _LoginScreenState extends ConsumerState<LoginScreen> {

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  bool _obscurePassword = true;

  // ==========================================================
  // ERROR MESSAGES
  // ==========================================================

  String? _emailError;
  String? _passwordError;


  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }


  // ==========================================================
  // VALIDATE LOGIN FORM
  // ==========================================================

  bool _validateForm() {

    bool isValid = true;

    final email = _emailController.text.trim();
    final password = _passwordController.text;


    // --------------------------------------------------------
    // EMAIL
    // --------------------------------------------------------

    if (email.isEmpty) {

      setState(() {
        _emailError = 'Email is required.';
      });

      isValid = false;

    } else {

      final emailRegex = RegExp(
        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
      );

      if (!emailRegex.hasMatch(email)) {

        setState(() {
          _emailError =
              'Please enter a valid email address.';
        });

        isValid = false;

      } else {

        setState(() {
          _emailError = null;
        });
      }
    }


    // --------------------------------------------------------
    // PASSWORD
    // --------------------------------------------------------

    if (password.isEmpty) {

      setState(() {
        _passwordError = 'Password is required.';
      });

      isValid = false;

    } else {

      setState(() {
        _passwordError = null;
      });
    }


    return isValid;
  }


  // ==========================================================
  // LOGIN
  // ==========================================================

  Future<void> _login() async {

    // First validate locally
    if (!_validateForm()) {
      return;
    }


    final email = _emailController.text.trim();
    final password = _passwordController.text;


    try {

      // ======================================================
      // CALL DJANGO
      // ======================================================

      await ref.read(authProvider.notifier).login(
        email,
        password,
      );


      // ======================================================
      // LOGIN SUCCESS
      // ======================================================

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,

        MaterialPageRoute(
          builder: (context) =>
              const DashboardScreen(),
        ),

        (Route<dynamic> route) => false,
      );

    } catch (e) {

      // ======================================================
      // DJANGO ERROR
      // ======================================================

      if (!mounted) return;

      final message = e
          .toString()
          .replaceFirst('Exception: ', '');


      ScaffoldMessenger.of(context)
          .hideCurrentSnackBar();


      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            message,

            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),

          backgroundColor:
              const Color(0xFFE94057),

          behavior:
              SnackBarBehavior.floating,

          margin:
              const EdgeInsets.all(16),

          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(12),
          ),

          duration:
              const Duration(seconds: 3),
        ),
      );
    }
  }


  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {

    final authState =
        ref.watch(authProvider);

    final isLoading =
        authState == AuthState.loading;


    return Scaffold(
      backgroundColor:
          const Color(0xFF0B0D17),

      body: Stack(
        children: [

          // ==================================================
          // AMBIENT BACKGROUND
          // ==================================================

          Positioned(
            top: -50,
            right: -50,

            child: Container(
              width: 200,
              height: 200,

              decoration:
                  const BoxDecoration(
                shape: BoxShape.circle,

                color:
                    Color(0xFF6C63FF),
              ),
            ),
          ),


          // ==================================================
          // BACKGROUND BLUR
          // ==================================================

          BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 80,
              sigmaY: 80,
            ),

            child:
                Container(
              color: Colors.transparent,
            ),
          ),


          // ==================================================
          // MAIN CONTENT
          // ==================================================

          SafeArea(
            child: CustomScrollView(

              physics:
                  const BouncingScrollPhysics(),

              slivers: [

                SliverFillRemaining(
                  hasScrollBody: false,

                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 24.0,
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        const SizedBox(height: 10),


                        // ====================================
                        // BACK BUTTON
                        // ====================================

                        GestureDetector(
                          onTap: () =>
                              Navigator.pop(context),

                          child: Container(
                            padding:
                                const EdgeInsets.all(12),

                            decoration:
                                BoxDecoration(
                              color:
                                  Colors.white
                                      .withOpacity(0.05),

                              shape:
                                  BoxShape.circle,

                              border:
                                  Border.all(
                                color:
                                    Colors.white
                                        .withOpacity(0.1),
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


                        const SizedBox(height: 40),


                        // ====================================
                        // TITLE
                        // ====================================

                        const Text(
                          'Welcome back',

                          style:
                              TextStyle(
                            fontSize: 32,
                            fontWeight:
                                FontWeight.bold,
                            color:
                                Colors.white,
                          ),
                        ),


                        const SizedBox(height: 8),


                        Text(
                          'Sign in to access your voice memories.',

                          style:
                              TextStyle(
                            fontSize: 16,
                            color:
                                Colors.white
                                    .withOpacity(0.7),
                          ),
                        ),


                        const SizedBox(height: 48),


                        // ====================================
                        // EMAIL
                        // ====================================

                        _buildTextField(
                          controller:
                              _emailController,

                          label:
                              'Email Address',

                          icon:
                              Icons.email_outlined,

                          keyboardType:
                              TextInputType.emailAddress,

                          errorText:
                              _emailError,

                          onChanged: (_) {
                            if (_emailError != null) {
                              setState(() {
                                _emailError = null;
                              });
                            }
                          },
                        ),


                        const SizedBox(height: 24),


                        // ====================================
                        // PASSWORD
                        // ====================================

                        _buildTextField(
                          controller:
                              _passwordController,

                          label:
                              'Password',

                          icon:
                              Icons.lock_outline_rounded,

                          isPassword:
                              true,

                          errorText:
                              _passwordError,

                          onChanged: (_) {
                            if (_passwordError != null) {
                              setState(() {
                                _passwordError = null;
                              });
                            }
                          },
                        ),


                        const SizedBox(height: 8),


                        // ====================================
                        // FORGOT PASSWORD
                        // ====================================

                        Align(
                          alignment:
                              Alignment.centerRight,

                          child:
                              TextButton(
                            onPressed: () {

                              Navigator.push(
                                context,

                                MaterialPageRoute(
                                  builder: (context) =>
                                      ForgotPasswordScreen(),
                                ),
                              );
                            },

                            child:
                                const Text(
                              'Forgot Password?',

                              style:
                                  TextStyle(
                                color:
                                    Color(0xFF6C63FF),

                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),
                          ),
                        ),


                        const Spacer(),

                        const SizedBox(height: 24),


                        // ====================================
                        // LOGIN BUTTON
                        // ====================================

                        Container(
                          width:
                              double.infinity,

                          height:
                              56,

                          decoration:
                              BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(16),

                            gradient:
                                const LinearGradient(
                              colors: [
                                Color(0xFF6C63FF),
                                Color(0xFFE94057),
                              ],

                              begin:
                                  Alignment.centerLeft,

                              end:
                                  Alignment.centerRight,
                            ),

                            boxShadow: [
                              BoxShadow(
                                color:
                                    const Color(
                                      0xFF6C63FF,
                                    ).withOpacity(0.4),

                                blurRadius:
                                    20,

                                offset:
                                    const Offset(0, 8),
                              ),
                            ],
                          ),

                          child:
                              ElevatedButton(
                            onPressed:
                                isLoading
                                    ? null
                                    : _login,

                            style:
                                ElevatedButton.styleFrom(
                              backgroundColor:
                                  Colors.transparent,

                              disabledBackgroundColor:
                                  Colors.transparent,

                              shadowColor:
                                  Colors.transparent,

                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(16),
                              ),
                            ),

                            child:
                                isLoading

                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,

                                        child:
                                            CircularProgressIndicator(
                                          color:
                                              Colors.white,

                                          strokeWidth:
                                              2,
                                        ),
                                      )

                                    : const Text(
                                        'Log In',

                                        style:
                                            TextStyle(
                                          fontSize: 18,

                                          fontWeight:
                                              FontWeight.bold,

                                          color:
                                              Colors.white,
                                        ),
                                      ),
                          ),
                        ),


                        const SizedBox(height: 40),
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


  // ==========================================================
  // TEXT FIELD
  // ==========================================================

  Widget _buildTextField({
    required TextEditingController controller,

    required String label,

    required IconData icon,

    bool isPassword = false,

    TextInputType keyboardType =
        TextInputType.text,

    String? errorText,

    ValueChanged<String>? onChanged,
  }) {

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        Text(
          label,

          style:
              TextStyle(
            color:
                Colors.white.withOpacity(0.8),

            fontWeight:
                FontWeight.w500,

            fontSize: 14,
          ),
        ),


        const SizedBox(height: 8),


        TextField(
          controller:
              controller,

          obscureText:
              isPassword
                  ? _obscurePassword
                  : false,

          keyboardType:
              keyboardType,

          style:
              const TextStyle(
            color: Colors.white,
          ),

          onChanged:
              onChanged,

          decoration:
              InputDecoration(
            filled:
                true,

            fillColor:
                Colors.white.withOpacity(0.05),

            prefixIcon:
                Icon(
              icon,

              color:
                  Colors.white.withOpacity(0.5),
            ),

            suffixIcon:
                isPassword

                    ? IconButton(
                        icon:
                            Icon(
                          _obscurePassword
                              ? Icons
                                  .visibility_off_outlined
                              : Icons
                                  .visibility_outlined,

                          color:
                              Colors.white
                                  .withOpacity(0.5),
                        ),

                        onPressed: () {
                          setState(() {
                            _obscurePassword =
                                !_obscurePassword;
                          });
                        },
                      )

                    : null,


            // ==============================================
            // ERROR
            // ==============================================

            errorText:
                errorText,

            errorStyle:
                const TextStyle(
              color:
                  Color(0xFFFF6B81),

              fontSize:
                  12,
            ),


            border:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(16),

              borderSide:
                  BorderSide.none,
            ),


            enabledBorder:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(16),

              borderSide:
                  BorderSide(
                color:
                    errorText != null
                        ? const Color(
                            0xFFE94057,
                          )
                        : Colors.white
                            .withOpacity(0.1),
              ),
            ),


            focusedBorder:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(16),

              borderSide:
                  BorderSide(
                color:
                    errorText != null
                        ? const Color(
                            0xFFE94057,
                          )
                        : const Color(
                            0xFF6C63FF,
                          ),

                width: 2,
              ),
            ),


            contentPadding:
                const EdgeInsets.symmetric(
              vertical: 18,
            ),
          ),
        ),
      ],
    );
  }
}