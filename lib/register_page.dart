import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final pass1 = TextEditingController();
  final pass2 = TextEditingController();

  bool agreed = false;
  bool _showError = false;
  bool _busy = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    pass1.dispose();
    pass2.dispose();
    super.dispose();
  }

  InputDecoration _pillField(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white, // white textbox background
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
    );
  }

  bool get _valid =>
      name.text.trim().isNotEmpty &&
          email.text.trim().isNotEmpty &&
          pass1.text.length >= 6 &&
          pass1.text == pass2.text &&
          agreed;

  Future<void> _onSignUp() async {
    if (!_valid) {
      setState(() => _showError = true);
      return;
    }
    setState(() {
      _busy = true;
      _showError = false;
    });
    try {
      //
      await AuthService.signUpOrLinkIfAnonymous(
        email.text,
        pass1.text,
        displayName: name.text,
      );
      // 
      if (!mounted) return;
      Navigator.pop(context); // optional: pop Register off stack
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sign up failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmYellow,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.home, size: 18),
                      ),
                    ),
                    const SizedBox(height: 40),
                    Text(
                      'Register',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 36),

                    TextField(
                      controller: name,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      decoration: _pillField('Full Name', Icons.person_outline),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      decoration: _pillField('Email', Icons.alternate_email),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: pass1,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      decoration: _pillField('Password (min 6 chars)', Icons.lock_outline),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: pass2,
                      obscureText: true,
                      onChanged: (_) => setState(() {}),
                      decoration: _pillField('Repeat Password', Icons.lock_reset_outlined),
                    ),

                    if (_showError && !_valid) ...[
                      const SizedBox(height: 8),
                      Text(
                        pass1.text != pass2.text
                            ? 'Passwords do not match.'
                            : 'Please fill all fields (password ≥ 6, agree to Terms).',
                        style: const TextStyle(color: Colors.black87, fontSize: 12),
                      ),
                    ],

                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Checkbox(
                          value: agreed,
                          onChanged: _busy ? null : (v) => setState(() => agreed = v ?? false),
                          activeColor: AppColors.primaryRed,
                        ),
                        const Expanded(
                          child: Text('I agree to all statements in Terms of Service'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _valid ? Colors.white : Colors.white70,
                          foregroundColor: Colors.black87,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          elevation: 1,
                        ),
                        onPressed: _busy ? null : _onSignUp,
                        child: _busy
                            ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                            : const Text(
                          'Sign Up',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}