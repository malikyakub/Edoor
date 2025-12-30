import 'package:edoor/src/utils/app_colors.dart';
import 'package:edoor/utils/logger.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:edoor/providers/auth_provider.dart';
import 'package:edoor/providers/profiles_provider.dart';

class WelcomingPage extends StatefulWidget {
  @override
  _WelcomingPageState createState() => _WelcomingPageState();
}

class _WelcomingPageState extends State<WelcomingPage> {
  bool _isLogin = true;
  bool _isLoading = false;
  bool _isLoginWithEmail = true;

  // Form controllers
  final _loginIdentifierController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _registerPhoneController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _registerConfirmPasswordController = TextEditingController();

  // Form keys
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  // FocusNodes for Login
  final _loginPasswordFocusNode = FocusNode();

  // FocusNodes for Register
  final _registerPhoneFocusNode = FocusNode();
  final _registerPasswordFocusNode = FocusNode();
  final _registerConfirmPasswordFocusNode = FocusNode();

  @override
  void dispose() {
    // Dispose controllers
    _loginIdentifierController.dispose();
    _loginPasswordController.dispose();
    _registerEmailController.dispose();
    _registerPhoneController.dispose();
    _registerPasswordController.dispose();
    _registerConfirmPasswordController.dispose();
    // Dispose login focus nodes
    _loginPasswordFocusNode.dispose();
    // Dispose register focus nodes
    _registerPhoneFocusNode.dispose();
    _registerPasswordFocusNode.dispose();
    _registerConfirmPasswordFocusNode.dispose();
    super.dispose();
  }

  void _toggleForm() {
    setState(() {
      _isLogin = !_isLogin;
      // Clear error messages when switching forms
    });
  }

  String? _validateIdentifier(String? value) {
    if (value == null || value.isEmpty) {
      return '${_isLoginWithEmail ? 'Email' : 'Student ID'} is required';
    }
    if (_isLoginWithEmail) {
      final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
      if (!emailRegex.hasMatch(value)) {
        return 'Please enter a valid email address';
      }
    }
    return null;
  }

  Future<void> _handleLogin() async {
    if (!_loginFormKey.currentState!.validate()) {
      Logger.warning('Login form validation failed', tag: 'WelcomingPage');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final identifier = _loginIdentifierController.text.trim();
    final password = _loginPasswordController.text;

    Logger.info('Login attempt initiated for: $identifier', tag: 'WelcomingPage');
    final response = await authProvider.signIn(identifier, password, isLoginWithEmail: _isLoginWithEmail);

    setState(() {
      _isLoading = false;
    });

    if (response.hasError) {
      // Show error message
      String errorMessage = response.err ?? 'An error occurred during login';
      
      // Handle specific error messages
      if (errorMessage.contains('Invalid login credentials') ||
          errorMessage.contains('Invalid credentials')) {
        errorMessage = 'Invalid email or password. Please try again.';
      } else if (errorMessage.contains('Email not confirmed')) {
        errorMessage = 'Please verify your email before signing in.';
      }

      Logger.error('Login failed for: $identifier - $errorMessage', tag: 'WelcomingPage');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } else {
      Logger.success('Login successful for: $identifier', tag: 'WelcomingPage');
      // Show success message and navigate
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login successful!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        
        // Navigate to home page
        Navigator.pushReplacementNamed(context, '/');
      }
    }
  }

  Future<void> _handleRegister() async {
    if (!_registerFormKey.currentState!.validate()) {
      return;
    }

    // Check if passwords match
    if (_registerPasswordController.text !=
        _registerConfirmPasswordController.text) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Passwords do not match'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final email = _registerEmailController.text.trim();
    final password = _registerPasswordController.text;
    final phone = _registerPhoneController.text.trim();

    final response = await authProvider.signUp(
      email,
      password,
      metadata: {'phone': phone},
    );

    setState(() {
      _isLoading = false;
    });

    if (response.hasError) {
      // Show error message
      String errorMessage = response.err ?? 'An error occurred during registration';
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } else {
      Logger.success('Registration successful for: $email', tag: 'WelcomingPage');
      // Create profile in public.profiles table
      // Get user from authProvider (works even if session is null)
      final user = authProvider.user;
      if (user != null) {
        Logger.info('Creating profile for registered user: ${user.id}', tag: 'WelcomingPage');
        final profilesProvider = Provider.of<ProfilesProvider>(context, listen: false);
        
        // Create profile with user id, email (required), and full_name (will be updated in profile completion)
        final profileData = {
          'id': user.id,
          'email': user.email ?? email, // Email is required in profiles table
          'full_name': user.email?.split('@')[0] ?? 'User', // Use email prefix as temporary name
        };
        
        final profileResponse = await profilesProvider.createProfile(profileData);
        
        if (profileResponse.hasError) {
          // Profile creation failed, but user is registered
          Logger.error('Profile creation failed for user: ${user.id} - ${profileResponse.err}', tag: 'WelcomingPage');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Account created but profile setup failed: ${profileResponse.err}'),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 4),
              ),
            );
          }
        } else {
          Logger.success('Profile created successfully for user: ${user.id}', tag: 'WelcomingPage');
        }
      } else {
        Logger.warning('Registration successful but user object is null', tag: 'WelcomingPage');
      }
      
      // Show success message and navigate
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration successful! Please complete your profile.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
        
        // Navigate to profile completion page
        Logger.info('Navigating to profile completion page', tag: 'WelcomingPage');
        Navigator.pushReplacementNamed(context, '/complete_profile');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            Container(
              height: screenHeight * 0.4,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/background-flag.jpg"),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0.0, -30.0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: screenHeight * 0.6,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
                  child: _isLogin ? _buildLogin() : _buildRegister(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogin() {
    return Form(
      key: _loginFormKey,
      child: SingleChildScrollView(
        child: Column(
          children: [
            const Text(
              'Login',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('Email'),
                  selected: _isLoginWithEmail,
                  onSelected: (selected) {
                    setState(() {
                      _isLoginWithEmail = true;
                    });
                  },
                ),
                const SizedBox(width: 10),
                ChoiceChip(
                  label: const Text('Student ID'),
                  selected: !_isLoginWithEmail,
                  onSelected: (selected) {
                    setState(() {
                      _isLoginWithEmail = false;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _loginIdentifierController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: _isLoginWithEmail ? 'Email' : 'Student ID',
                border: const OutlineInputBorder(),
              ),
              keyboardType: _isLoginWithEmail ? TextInputType.emailAddress : TextInputType.text,
              validator: _validateIdentifier,
              onFieldSubmitted: (_) {
                FocusScope.of(context).requestFocus(_loginPasswordFocusNode);
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _loginPasswordController,
              focusNode: _loginPasswordFocusNode,
              textInputAction: TextInputAction.done,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Password is required';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
              onFieldSubmitted: (_) {
                if (!_isLoading) {
                  _handleLogin();
                }
              },
            ),
            const SizedBox(height: 50),
            ElevatedButton(
              onPressed: _isLoading ? null : _handleLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                disabledBackgroundColor: Colors.grey,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'SIGN IN',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
            const SizedBox(height: 20),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have an account? Create here"),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => _toggleForm(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text(
                    'REGISTER',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegister() {
    return Form(
      key: _registerFormKey,
      child: SingleChildScrollView(
        child: Column(
          children: [
            const Text(
              'Register',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _registerEmailController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Email is required';
                }
                final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
                if (!emailRegex.hasMatch(value)) {
                  return 'Please enter a valid email address';
                }
                return null;
              },
              onFieldSubmitted: (_) {
                FocusScope.of(context).requestFocus(_registerPhoneFocusNode);
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _registerPhoneController,
              focusNode: _registerPhoneFocusNode,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Phone',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Phone is required';
                }
                return null;
              },
              onFieldSubmitted: (_) {
                FocusScope.of(context).requestFocus(_registerPasswordFocusNode);
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _registerPasswordController,
              focusNode: _registerPasswordFocusNode,
              textInputAction: TextInputAction.next,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Password is required';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
              onFieldSubmitted: (_) {
                FocusScope.of(context)
                    .requestFocus(_registerConfirmPasswordFocusNode);
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _registerConfirmPasswordController,
              focusNode: _registerConfirmPasswordFocusNode,
              textInputAction: TextInputAction.done,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm Password',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please confirm your password';
                }
                if (value != _registerPasswordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
              onFieldSubmitted: (_) {
                if (!_isLoading) {
                  _handleRegister();
                }
              },
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _isLoading ? null : _handleRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                disabledBackgroundColor: Colors.grey,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'CREATE ACCOUNT',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
            const SizedBox(height: 10),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Already have an account?'),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => _toggleForm(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text(
                    'BACK TO LOGIN',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
