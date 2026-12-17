import 'package:flutter/material.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/auth/auth_storage.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../app/router/app_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiClient.post(
        'auth/login',
        {
          'email': _emailController.text,
          'password': _passwordController.text,
        },
        withAuth: false,
      );
      if (!response.success || response.data is! Map) {
        setState(() {
          _errorMessage = response.message ?? 'Login failed. Please try again.';
        });
        return;
      }

      final responseData = Map<String, dynamic>.from(response.data as Map);
      final user = responseData['user'];
      final accessToken = responseData['access']?.toString();
      final refreshToken = responseData['refresh']?.toString();
      final role = user is Map ? user['role']?.toString() : null;
      if (accessToken == null ||
          refreshToken == null ||
          role == null ||
          accessToken.isEmpty ||
          refreshToken.isEmpty) {
        setState(() {
          _errorMessage = 'The server returned incomplete login details.';
        });
        return;
      }

      await AuthStorage.saveTokens(accessToken, refreshToken, role);

      if (!mounted) return;

      if (role.toUpperCase() == 'OWNER' || role.toUpperCase() == 'ADMIN') {
        Navigator.of(context)
            .pushReplacementNamed(AppRouter.ownerDashboardRoute);
      } else if (role.toUpperCase() == 'TENANT') {
        Navigator.of(context)
            .pushReplacementNamed(AppRouter.tenantDashboardRoute);
      } else {
        Navigator.of(context)
            .pushReplacementNamed(AppRouter.ownerDashboardRoute); // Fallback
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Login failed: $e';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login to PMS Pro')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.red.shade100,
                  child: Text(_errorMessage!,
                      style: const TextStyle(color: Colors.red)),
                ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Email',
                controller: _emailController,
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required field' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Password',
                controller: _passwordController,
                obscureText: true,
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required field' : null,
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Login',
                onPressed: _login,
                isLoading: _isLoading,
              ),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRouter.registerRoute),
                child: const Text('Don\'t have an account? Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
