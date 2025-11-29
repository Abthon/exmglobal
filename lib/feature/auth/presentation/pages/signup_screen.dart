import 'package:exmglobal/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_providers.dart';
import '../../../../core/error/failures.dart';
// import 'package:url_launcher/url_launcher.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isPasswordVisible = false;
  bool _isNameValid = true;
  bool _isEmailValid = true;
  bool _isPhoneValid = true;
  bool _isUsernameValid = true;
  bool _isPasswordValid = true;
  
  String _nameErrorText = '';
  String _emailErrorText = '';
  String _phoneErrorText = '';
  String _usernameErrorText = '';
  String _passwordErrorText = '';
  String? _generalError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _validateName(String name) {
    setState(() {
      if (name.isEmpty) {
        _isNameValid = false;
        _nameErrorText = 'Name cannot be empty';
      } else {
        _isNameValid = true;
        _nameErrorText = '';
      }
    });
  }

  void _validateEmail(String email) {
    setState(() {
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (email.isEmpty) {
        _isEmailValid = false;
        _emailErrorText = 'Email cannot be empty';
      } else if (!emailRegex.hasMatch(email)) {
        _isEmailValid = false;
        _emailErrorText = 'Enter a valid email address';
      } else {
        _isEmailValid = true;
        _emailErrorText = '';
      }
    });
  }

  void _validatePhone(String phone) {
    setState(() {
      final phoneRegex = RegExp(r'^\+?[1-9]\d{1,14}$');
      if (phone.isEmpty) {
        _isPhoneValid = false;
        _phoneErrorText = 'Phone number cannot be empty';
      } else if (!phoneRegex.hasMatch(phone)) {
        _isPhoneValid = false;
        _phoneErrorText = 'Enter a valid phone number';
      } else {
        _isPhoneValid = true;
        _phoneErrorText = '';
      }
    });
  }

  void _validateUsername(String username) {
    setState(() {
      if (username.isEmpty) {
        _isUsernameValid = false;
        _usernameErrorText = 'Username cannot be empty';
      } else if (username.length < 3) {
        _isUsernameValid = false;
        _usernameErrorText = 'Username must be at least 3 characters';
      } else {
        _isUsernameValid = true;
        _usernameErrorText = '';
      }
    });
  }

  void _validatePassword(String password) {
    setState(() {
      if (password.isEmpty) {
        _isPasswordValid = false;
        _passwordErrorText = 'Password cannot be empty';
      } else if (password.length < 8) {
        _isPasswordValid = false;
        _passwordErrorText = 'Password must be at least 8 characters';
      } else {
        _isPasswordValid = true;
        _passwordErrorText = '';
      }
    });
  }

  void _handleSignup() async {
    setState(() => _generalError = null);

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    _validateName(name);
    _validateEmail(email);
    _validatePhone(phone);
    _validateUsername(username);
    _validatePassword(password);

    if (!_isNameValid ||
        !_isEmailValid ||
        !_isPhoneValid ||
        !_isUsernameValid ||
        !_isPasswordValid) {
      return;
    }

    await ref
        .read(currentUserProvider.notifier)
        .signUp(name, email, password, phone, username);

    final authState = ref.read(currentUserProvider);
    authState.whenOrNull(
      data: (user) {
        if (user != null) {
          context.go('/login');
        }
      },
      error: (error, _) {
        if (error is Failure) {
          setState(() {
            _generalError = error.when(
              server: (message, _) => message,
              network: (message) => message,
              authentication: (message) => message,
              validation: (message) => message,
              unknown: (message) => message,
            );
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_generalError ?? 'Signup failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );
  }

  Future<void> _getLegalInfo(BuildContext context) async {
    // final Uri url = Uri.parse('https://www.navithera.com/privacy');
    // try {
    //   if (await canLaunchUrl(url)) {
    //     await launchUrl(url, mode: LaunchMode.externalApplication);
    //   } else {
    //     ScaffoldMessenger.of(context).showSnackBar(
    //       const SnackBar(content: Text('Could not open the link')),
    //     );
    //   }
    // } catch (e) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text('Something went wrong')),
    //   );
    // }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Terms and Privacy Policy link clicked')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(currentUserProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FD),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          width: 200,
                          height: 200,
                          //errorBuilder: (context, error, stackTrace) {
                          //    return Icon(Icons.health_and_safety, size: 100, color: Color(0xFF2263F6));
                          //},
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(30),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                        // Header
                        Text(
                          'Create Account',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Sign up to get started',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF7B7B7B),
                          ),
                        ),
                        const SizedBox(height: 30),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [ 
                              // Full Name Field
                              RichText(
                                text: const TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Full Name',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' *',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.red,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5F5),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _isNameValid
                                        ? const Color(0xFFF5F5F5)
                                        : Colors.red,
                                    width: 1.5,
                                  ),
                                ),
                                child: TextField(
                                  controller: _nameController,
                                  onChanged: _validateName,
                                  enabled: !isLoading,
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: 'John Doe',
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 15,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.person_outline,
                                      color: Color(0xFF7B7B7B),
                                    ),
                                  ),
                                ),
                              ),
                              if (!_isNameValid) ...[
                                const SizedBox(height: 8),
                                Text(
                                  _nameErrorText,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                          
                              const SizedBox(height: 20),
                          
                              // Email Field
                              RichText(
                                text: const TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Email Address',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' *',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.red,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5F5),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _isEmailValid
                                        ? const Color(0xFFF5F5F5)
                                        : Colors.red,
                                    width: 1.5,
                                  ),
                                ),
                                child: TextField(
                                  controller: _emailController,
                                  onChanged: _validateEmail,
                                  enabled: !isLoading,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: const InputDecoration(
                                    hintText: 'example@email.com',
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 15,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.email_outlined,
                                      color: Color(0xFF7B7B7B),
                                    ),
                                  ),
                                ),
                              ),
                              if (!_isEmailValid) ...[
                                const SizedBox(height: 8),
                                Text(
                                  _emailErrorText,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                          
                              const SizedBox(height: 20),
                          
                              // Phone Field
                              RichText(
                                text: const TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Phone Number',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' *',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.red,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5F5),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _isPhoneValid
                                        ? const Color(0xFFF5F5F5)
                                        : Colors.red,
                                    width: 1.5,
                                  ),
                                ),
                                child: TextField(
                                  controller: _phoneController,
                                  onChanged: _validatePhone,
                                  enabled: !isLoading,
                                  keyboardType: TextInputType.phone,
                                  decoration: const InputDecoration(
                                    hintText: '+1234567890',
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 15,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.phone_outlined,
                                      color: Color(0xFF7B7B7B),
                                    ),
                                  ),
                                ),
                              ),
                              if (!_isPhoneValid) ...[
                                const SizedBox(height: 8),
                                Text(
                                  _phoneErrorText,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                          
                              const SizedBox(height: 20),
                          
                              // Username Field
                              RichText(
                                text: const TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Username',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' *',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.red,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5F5),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _isUsernameValid
                                        ? const Color(0xFFF5F5F5)
                                        : Colors.red,
                                    width: 1.5,
                                  ),
                                ),
                                child: TextField(
                                  controller: _usernameController,
                                  onChanged: _validateUsername,
                                  enabled: !isLoading,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    hintText: 'johndoe',
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 15,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.alternate_email,
                                      color: Color(0xFF7B7B7B),
                                    ),
                                  ),
                                ),
                              ),
                              if (!_isUsernameValid) ...[
                                const SizedBox(height: 8),
                                Text(
                                  _usernameErrorText,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                          
                              const SizedBox(height: 20),
                          
                              // Password Field
                              RichText(
                                text: const TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Password',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' *',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.red,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5F5),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _isPasswordValid
                                        ? const Color(0xFFF5F5F5)
                                        : Colors.red,
                                    width: 1.5,
                                  ),
                                ),
                                child: TextField(
                                  controller: _passwordController,
                                  enabled: !isLoading,
                                  obscureText: !_isPasswordVisible,
                                  onChanged: _validatePassword,
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 15,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.lock_outline,
                                      color: _isPasswordValid
                                          ? const Color(0xFF7B7B7B)
                                          : Colors.red,
                                    ),
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _isPasswordVisible = !_isPasswordVisible;
                                        });
                                      },
                                      icon: Icon(
                                        _isPasswordVisible
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                        color: _isPasswordValid
                                            ? const Color(0xFF7B7B7B)
                                            : Colors.red,
                                      ),
                                    ),
                                    hintText: 'Create a password',
                                    hintStyle: const TextStyle(color: Color(0xFF9B9B9B)),
                                  ),
                                ),
                              ),
                              if (!_isPasswordValid) ...[
                                const SizedBox(height: 8),
                                Text(
                                  _passwordErrorText,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                          
                              const SizedBox(height: 20),
                          
                              // Terms and Conditions
                              GestureDetector(
                                onTap: () => _getLegalInfo(context),
                                child: RichText(
                                  text: const TextSpan(
                                    text: 'By signing up you agree to our ',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF7B7B7B),
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Terms and Privacy Policy',
                                        style: TextStyle(
                                          color: Color(0xFF7B7B7B),
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          
                              const SizedBox(height: 30),
                          
                              // Sign Up Button
                              Container(
                                width: double.infinity,
                                height: 55,
                                child: ElevatedButton(
                                  onPressed: isLoading ? null : _handleSignup,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          height: 24,
                                          width: 24,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text(
                                          'Sign up',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                          
                              const SizedBox(height: 20),
                          
                              // Login Link
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    "Already have an account?",
                                    style: TextStyle(
                                      color: Color(0xFF7B7B7B),
                                      fontSize: 14,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      context.go('/login');
                                    },
                                    child: const Text(
                                      "Login",
                                      style: TextStyle(
                                        color: Color(0xFF7B7B7B),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
