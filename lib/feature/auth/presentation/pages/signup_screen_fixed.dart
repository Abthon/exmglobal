import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_better_auth/flutter_better_auth.dart' hide Failure;
import '../providers/auth_providers.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user_entity.dart';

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
      _isNameValid = name.isNotEmpty;
      _nameErrorText = _isNameValid ? '' : 'Name cannot be empty';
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
      _isPhoneValid = phone.isNotEmpty;
      _phoneErrorText = _isPhoneValid ? '' : 'Phone cannot be empty';
    });
  }

  void _validateUsername(String username) {
    setState(() {
      _isUsernameValid = username.isNotEmpty;
      _usernameErrorText = _isUsernameValid ? '' : 'Username cannot be empty';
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

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(currentUserProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FD),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: BetterAuthConsumer(
          builder: (context, client) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    Center(
                      child: Text(
                        'Sign Up',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: Text(
                        'Create your EXM Global account',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF7B7B7B),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    
                    // Name Field
                    _buildTextField(
                      label: 'Name',
                      controller: _nameController,
                      onChanged: _validateName,
                      isValid: _isNameValid,
                      errorText: _nameErrorText,
                      icon: Icons.person_outline,
                      isLoading: isLoading,
                    ),
                    const SizedBox(height: 20),
                    
                    // Email Field
                    _buildTextField(
                      label: 'Email',
                      controller: _emailController,
                      onChanged: _validateEmail,
                      isValid: _isEmailValid,
                      errorText: _emailErrorText,
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      isLoading: isLoading,
                    ),
                    const SizedBox(height: 20),
                    
                    // Phone Field
                    _buildTextField(
                      label: 'Phone',
                      controller: _phoneController,
                      onChanged: _validatePhone,
                      isValid: _isPhoneValid,
                      errorText: _phoneErrorText,
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      isLoading: isLoading,
                    ),
                    const SizedBox(height: 20),
                    
                    // Username Field
                    _buildTextField(
                      label: 'Username',
                      controller: _usernameController,
                      onChanged: _validateUsername,
                      isValid: _isUsernameValid,
                      errorText: _usernameErrorText,
                      icon: Icons.account_circle_outlined,
                      isLoading: isLoading,
                    ),
                    const SizedBox(height: 20),
                    
                    // Password Field
                    Text(
                      'Password',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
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
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Color(0xFF7B7B7B),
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
                              color: const Color(0xFF7B7B7B),
                            ),
                          ),
                          hintText: '••••••••••',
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
                    
                    const SizedBox(height: 30),
                    
                    // Sign Up Button
                    Container(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : () async {
                          final name = _nameController.text.trim();
                          final email = _emailController.text.trim();
                          final phone = _phoneController.text.trim();
                          final username = _usernameController.text.trim();
                          final password = _passwordController.text;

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

                          // Set loading state
                          ref.read(currentUserProvider.notifier).setLoading();

                          try {
                            final result = await client.signUp.email(
                              name: name,
                              email: email,
                              password: password,
                              // Note: flutter_better_auth might not support phone and username in signUp.email
                              // You might need to update the user profile after signup
                            );
                            
                            if (result.error != null) {
                              final failure = Failure.authentication(
                                message: result.error!.message ?? 'Sign up failed'
                              );
                              ref.read(currentUserProvider.notifier).setError(failure);
                              
                              setState(() {
                                _generalError = failure.message;
                              });
                              
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(_generalError ?? 'Sign up failed'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            } else if (result.data?.user != null) {
                              final user = result.data!.user!;
                              final userEntity = UserEntity(
                                id: user.id,
                                email: user.email,
                                name: user.name,
                                image: user.image,
                              );
                              ref.read(currentUserProvider.notifier).setUser(userEntity);
                              
                              // Show success message
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Account created! Please check your email to verify.'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              
                              // Navigate to login
                              context.go('/login');
                            } else {
                              final failure = Failure.authentication(message: 'No user data received');
                              ref.read(currentUserProvider.notifier).setError(failure);
                            }
                          } catch (e) {
                            final failure = Failure.network(message: 'Network error: ${e.toString()}');
                            ref.read(currentUserProvider.notifier).setError(failure);
                            
                            setState(() {
                              _generalError = failure.message;
                            });
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(_generalError ?? 'Sign up failed'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2B2D5A),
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
                                'Sign Up',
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
                          "Already have an account? ",
                          style: TextStyle(
                            color: Color(0xFF7B7B7B),
                            fontSize: 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            context.go('/login');
                          },
                          child: const Text(
                            'Login',
                            style: TextStyle(
                              color: Color(0xFF2B2D5A),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required Function(String) onChanged,
    required bool isValid,
    required String errorText,
    required IconData icon,
    TextInputType? keyboardType,
    required bool isLoading,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isValid ? const Color(0xFFF5F5F5) : Colors.red,
              width: 1.5,
            ),
          ),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            keyboardType: keyboardType,
            enabled: !isLoading,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 15,
              ),
              prefixIcon: Icon(icon, color: const Color(0xFF7B7B7B)),
            ),
          ),
        ),
        if (!isValid) ...[
          const SizedBox(height: 8),
          Text(
            errorText,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}
