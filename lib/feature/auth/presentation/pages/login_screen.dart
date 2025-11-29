import 'package:exmglobal/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_better_auth/flutter_better_auth.dart' hide Failure;
import '../providers/auth_providers.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/dio_provider.dart';
import '../../domain/entities/user_entity.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isPasswordVisible = false;
  bool _isEmailValid = true;
  bool _isPasswordValid = true;
  String _emailErrorText = '';
  String _passwordErrorText = '';
  String? _generalError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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

  void _validatePassword(String password) {
    setState(() {
      _isPasswordValid = password.isNotEmpty;
      _passwordErrorText = _isPasswordValid ? '' : 'Password must not be empty';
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Center(
                                child: Text(
                                  'Login',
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
                                  'Welcome back to EXM Global',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF7B7B7B),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 30),
                              
                              // Email Field
                              Text(
                                'Email',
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
                                    color: _isEmailValid
                                        ? const Color(0xFFF5F5F5)
                                        : Colors.red,
                                    width: 1.5,
                                  ),
                                ),
                                child: TextField(
                                  controller: _emailController,
                                  onChanged: _validateEmail,
                                  keyboardType: TextInputType.emailAddress,
                                  enabled: !isLoading,
                                  decoration: const InputDecoration(
                                    hintText: 'example@email.com',
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 15,
                                    ),
                                    prefixIcon: Icon(Icons.email_outlined, color: Color(0xFF7B7B7B)),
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

                              const SizedBox(height: 30.0,),

                              // Login Button
                              Container(
                                width: double.infinity,
                                height: 55,
                                child: ElevatedButton(
                                  onPressed: isLoading ? null : () async {
                                    final email = _emailController.text.trim();
                                    final password = _passwordController.text;
                                    print("Email: ${email}, and ${password}");
                                    _validateEmail(email);
                                    _validatePassword(password);

                                    if (!_isEmailValid || !_isPasswordValid) {
                                      return;
                                    }

                                    // Set loading state
                                    ref.read(currentUserProvider.notifier).setLoading();

                                    try {
                                      final result = await client.signIn.email(
                                        email: email,
                                        password: password,
                                      );
                                      
                                      print("The result ${result}");
                                      if (result.error != null) {
                                        final failure = Failure.authentication(
                                          message: result.error!.message ?? 'Authentication failed'
                                        );
                                        ref.read(currentUserProvider.notifier).setError(failure);
                                        
                                        setState(() {
                                          _generalError = failure.message;
                                        });
                                        
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(_generalError ?? 'Login failed'),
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
                                        
                                        // Sync cookies from Better Auth to Dio
                                        // This ensures subsequent Dio requests will have the session cookie
                                        try {
                                          final cookieSyncService = ref.read(cookieSyncServiceProvider);
                                          await cookieSyncService.syncSessionCookies(client);
                                          print('Cookies synced successfully');
                                        } catch (e) {
                                          print('Cookie sync warning: $e');
                                          // Continue anyway - the login was successful
                                        }
                                        
                                        context.go('/home');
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
                                          content: Text(_generalError ?? 'Login failed'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  },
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
                                          'Login',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Sign Up Link
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    "Don't have an account? ",
                                    style: TextStyle(
                                      color: Color(0xFF7B7B7B),
                                      fontSize: 14,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      context.go('/signup');
                                    },
                                    child: const Text(
                                      'Sign Up',
                                      style: TextStyle(
                                        color: Color(0xFF7B7B7B),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 30),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
