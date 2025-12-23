import 'package:ecodeey/src/utils/app_colors.dart';
import 'package:flutter/material.dart';

class WelcomingPage extends StatefulWidget {
  @override
  _WelcomingPageState createState() => _WelcomingPageState();
}

class _WelcomingPageState extends State<WelcomingPage> {
  bool _isLogin = true;

  // FocusNodes for Login
  final _loginPasswordFocusNode = FocusNode();

  // FocusNodes for Register
  final _registerPhoneFocusNode = FocusNode();
  final _registerPasswordFocusNode = FocusNode();
  final _registerConfirmPasswordFocusNode = FocusNode();

  @override
  void dispose() {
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
    });
  }

  void _continue() {
    if (_isLogin) {
      Navigator.pushReplacementNamed(context, '/');
    } else {
      Navigator.pushReplacementNamed(context, '/complete_profile');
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
    return Column(
      children: [
        const Text(
          'Login',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        TextFormField(
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Email',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.emailAddress,
          onFieldSubmitted: (_) {
            FocusScope.of(context).requestFocus(_loginPasswordFocusNode);
          },
        ),
        const SizedBox(height: 20),
        TextFormField(
          focusNode: _loginPasswordFocusNode,
          textInputAction: TextInputAction.done,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Password',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 50),
        ElevatedButton(
          onPressed: () => _continue(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Text(
            'SIGN IN',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 20),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Don't have an account? Create here"),
            SizedBox(height: 20),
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
    );
  }

  Widget _buildRegister() {
    return Column(
      children: [
        const Text(
          'Register',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        TextFormField(
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Email',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.emailAddress,
          onFieldSubmitted: (_) {
            FocusScope.of(context).requestFocus(_registerPhoneFocusNode);
          },
        ),
        const SizedBox(height: 20),
        TextFormField(
          focusNode: _registerPhoneFocusNode,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Phone',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.phone,
          onFieldSubmitted: (_) {
            FocusScope.of(context).requestFocus(_registerPasswordFocusNode);
          },
        ),
        const SizedBox(height: 20),
        TextFormField(
          focusNode: _registerPasswordFocusNode,
          textInputAction: TextInputAction.next,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Password',
            border: OutlineInputBorder(),
          ),
          onFieldSubmitted: (_) {
            FocusScope.of(
              context,
            ).requestFocus(_registerConfirmPasswordFocusNode);
          },
        ),
        const SizedBox(height: 20),
        TextFormField(
          focusNode: _registerConfirmPasswordFocusNode,
          textInputAction: TextInputAction.done,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Confirm Password',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 30),
        ElevatedButton(
          onPressed: () => _continue(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: const Text(
            'CREATE ACCOUNT',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 10),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Already have an account?'),
            SizedBox(height: 20),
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
    );
  }
}
