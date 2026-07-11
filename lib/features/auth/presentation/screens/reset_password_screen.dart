import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String? token;

  const ResetPasswordScreen({super.key, this.token});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _tokenController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _resetSuccess = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill token if passed via deep link / query parameter
    if (widget.token != null && widget.token!.isNotEmpty) {
      _tokenController.text = widget.token!;
    }
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _resetPassword() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = context.read<AuthProvider>();

      final rawToken = _tokenController.text.trim();
      final token = _extractToken(rawToken);

      final success = await authProvider.confirmPasswordReset(
        token,
        _passwordController.text,
        _confirmPasswordController.text,
      );

      if (mounted) {
        if (success) {
          setState(() => _resetSuccess = true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(authProvider.errorMessage ?? 'Password reset failed.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  /// Extracts the token from a full URL or returns the raw string if it's just a token.
  /// e.g. "https://...railway.app/api/v1/auth/password-reset-confirm/abc123" → "abc123"
  String _extractToken(String input) {
    if (input.contains('/password-reset-confirm/')) {
      return input.split('/password-reset-confirm/').last;
    }
    if (input.contains('/verify/')) {
      return input.split('/verify/').last;
    }
    // If it's a generic URL, grab the last path segment
    if (input.startsWith('http')) {
      final uri = Uri.tryParse(input);
      if (uri != null && uri.pathSegments.isNotEmpty) {
        return uri.pathSegments.last;
      }
    }
    return input; // Already just a token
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: _resetSuccess ? _buildSuccessView(context) : _buildFormView(context),
        ),
      ),
    );
  }

  Widget _buildFormView(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          Text(
            'Set New Password',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: AppColors.primaryLight,
                ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your new password must be different from previously used passwords.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 40),

          // Token field (hidden if pre-filled via deep link)
          if (widget.token == null || widget.token!.isEmpty)
            Column(
              children: [
                TextFormField(
                  controller: _tokenController,
                  decoration: const InputDecoration(
                    labelText: 'Reset Token or Link',
                    hintText: 'Paste the link from your email',
                    prefixIcon: Icon(Icons.vpn_key_outlined),
                  ),
                  maxLines: 1,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Please paste the link or token from your email';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),

          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'New Password',
              hintText: 'Min. 6 characters',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.textSecondary,
                ),
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please enter a new password';
              if (value.length < 6) return 'Must be at least 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 20),

          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _obscurePassword,
            decoration: const InputDecoration(
              labelText: 'Confirm Password',
              hintText: 'Repeat new password',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please confirm your password';
              if (value != _passwordController.text) return 'Passwords do not match';
              return null;
            },
          ),
          const SizedBox(height: 32),

          Consumer<AuthProvider>(
            builder: (context, auth, child) {
              return ElevatedButton(
                onPressed: auth.isLoading ? null : _resetPassword,
                child: auth.isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Reset Password'),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 60),
        Container(
          height: 120,
          width: 120,
          decoration: BoxDecoration(
            color: Colors.green.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_outline,
            size: 64,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: 48),
        Text(
          'Password Reset!',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: Colors.green,
              ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Your password has been reset successfully.\nYou can now log in with your new password.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 48),
        ElevatedButton(
          onPressed: () => context.go('/login'),
          child: const Text('Continue to Login'),
        ),
      ],
    );
  }
}
