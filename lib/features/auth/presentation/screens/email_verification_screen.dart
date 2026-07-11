import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String? token;

  const EmailVerificationScreen({super.key, this.token});

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _isChecking = false;
  bool _isVerified = false;
  String _message = 'We have sent a verification link to your email address. Please click the link to verify your account.';

  @override
  void initState() {
    super.initState();
    // If we land here via deep link with a token, automatically attempt to verify
    if (widget.token != null && widget.token!.isNotEmpty) {
      _verifyToken(widget.token!);
    }
  }

  Future<void> _verifyToken(String token) async {
    setState(() {
      _isChecking = true;
      _message = 'Verifying your email, please wait...';
    });

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.verifyEmail(token);

    if (mounted) {
      setState(() {
        _isChecking = false;
        if (success) {
          _isVerified = true;
          _message = 'Email successfully verified! You can now log in securely.';
        } else {
          _isVerified = false;
          _message = authProvider.errorMessage ?? 'Verification failed or link expired.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  color: _isVerified 
                      ? Colors.green.withValues(alpha: 0.1) 
                      : AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isVerified ? Icons.check_circle_outline : Icons.mark_email_read_outlined,
                  size: 64,
                  color: _isVerified ? Colors.green : AppColors.primary,
                ),
              ),
              const SizedBox(height: 48),
              Text(
                _isVerified ? 'Verification Complete' : 'Verify your email',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: _isVerified ? Colors.green : AppColors.primaryLight,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                _message,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              
              if (_isChecking)
                const Center(child: CircularProgressIndicator())
              else if (_isVerified)
                ElevatedButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Continue to Login'),
                )
              else ...[
                ElevatedButton(
                  onPressed: () {
                    context.go('/login');
                  },
                  child: const Text('Open Login Screen'),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    // Typically you'd call an endpoint to resend the verification email here
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please check your email client. Resend logic not yet implemented.')),
                    );
                  },
                  child: const Text('Resend Verification Email'),
                ),
              ],
              const SizedBox(height: 64),
            ],
          ),
        ),
      ),
    );
  }
}

