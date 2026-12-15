import 'package:flutter/material.dart';

import '../../core/models/user_role.dart';
import '../../shared/widgets/brand_mark.dart';
import '../dashboard/role_dashboard.dart';
import 'data/auth_api.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final codeController = TextEditingController();

  bool isLogin = true;
  bool codeSent = false;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    codeController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> submitEmail() async {
    FocusScope.of(context).unfocus();

    if (!formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final email = emailController.text.trim().toLowerCase();

      if (isLogin) {
        await AuthApi.requestCode(email);
      } else {
        await AuthApi.register(
          email: email,
          displayName: nameController.text.trim(),
        );
      }

      if (!mounted) return;

      setState(() {
        codeSent = true;
        codeController.clear();
      });

      showMessage('Check your email for the six-digit verification code.');
    } catch (error) {
      showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  UserRole parseRole(dynamic value) {
    switch (value) {
      case 'survivor':
        return UserRole.survivor;
      case 'service_provider':
        return UserRole.serviceProvider;
      case 'case_worker':
        return UserRole.caseWorker;
      case 'administrator':
        return UserRole.administrator;
      default:
        throw Exception(
          'Your account has an unsupported role. Please contact support.',
        );
    }
  }

  Future<void> verifyCode() async {
    FocusScope.of(context).unfocus();

    if (!formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final user = await AuthApi.verifyCode(
        email: emailController.text.trim().toLowerCase(),
        code: codeController.text.trim(),
      );

      final role = parseRole(user['role']);

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (dashboardContext) => RoleDashboard(
            role: role,
            onSignOut: () {
              AuthApi.signOut();

              Navigator.of(dashboardContext).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const AuthScreen(),
                ),
                (route) => false,
              );
            },
          ),
        ),
      );
    } catch (error) {
      AuthApi.signOut();
      showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void changeMode(bool login) {
    setState(() {
      isLogin = login;
      codeSent = false;
      codeController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 36),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: BrandMark(size: 76)),
                  const SizedBox(height: 16),
                  Text(
                    'SAFE-LINK',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Support services, referrals and follow-ups in one place.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SegmentedButton<bool>(
                              expandedInsets: EdgeInsets.zero,
                              showSelectedIcon: false,
                              segments: const [
                                ButtonSegment(
                                  value: true,
                                  label: Text('Sign in'),
                                ),
                                ButtonSegment(
                                  value: false,
                                  label: Text('Create account'),
                                ),
                              ],
                              selected: {isLogin},
                              onSelectionChanged: isLoading
                                  ? null
                                  : (selection) {
                                      changeMode(selection.first);
                                    },
                            ),
                            const SizedBox(height: 24),
                            if (!isLogin && !codeSent) ...[
                              TextFormField(
                                controller: nameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Full name',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: (value) {
                                  if (!isLogin &&
                                      (value == null ||
                                          value.trim().length < 2)) {
                                    return 'Enter your full name';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                            ],
                            TextFormField(
                              controller: emailController,
                              readOnly: codeSent,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: codeSent
                                  ? TextInputAction.next
                                  : TextInputAction.done,
                              decoration: const InputDecoration(
                                labelText: 'Email address',
                                hintText: 'you@example.com',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Enter your email address';
                                }

                                if (!RegExp(
                                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                ).hasMatch(value.trim())) {
                                  return 'Enter a valid email address';
                                }

                                return null;
                              },
                            ),
                            if (codeSent) ...[
                              const SizedBox(height: 20),
                              Text(
                                'Email verification',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Enter the six-digit code sent to '
                                '${emailController.text.trim()}.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: codeController,
                                keyboardType: TextInputType.number,
                                maxLength: 6,
                                autofocus: true,
                                textInputAction: TextInputAction.done,
                                decoration: const InputDecoration(
                                  labelText: 'Verification code',
                                  hintText: '000000',
                                  counterText: '',
                                  prefixIcon: Icon(Icons.verified_user_outlined),
                                ),
                                validator: (value) {
                                  if (value == null ||
                                      !RegExp(r'^\d{6}$').hasMatch(value)) {
                                    return 'Enter the six-digit code';
                                  }
                                  return null;
                                },
                              ),
                            ],
                            const SizedBox(height: 22),
                            if (!isLogin && !codeSent)
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: scheme.secondaryContainer
                                      .withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.shield_outlined,
                                      color: scheme.onSecondaryContainer,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'New public accounts receive Survivor '
                                        'access. Other roles are assigned '
                                        'through authorized administration.',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 22),
                            FilledButton(
                              onPressed: isLoading
                                  ? null
                                  : codeSent
                                      ? verifyCode
                                      : submitEmail,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        codeSent
                                            ? 'Verify and continue'
                                            : isLogin
                                                ? 'Send sign-in code'
                                                : 'Create account',
                                      ),
                              ),
                            ),
                            if (codeSent) ...[
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: isLoading
                                    ? null
                                    : () {
                                        setState(() {
                                          codeSent = false;
                                          codeController.clear();
                                        });
                                      },
                                child: const Text('Use a different email'),
                              ),
                              TextButton(
                                onPressed: isLoading ? null : submitEmail,
                                child: const Text('Resend verification code'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Your account access is determined by your registered '
                    'SAFE-LINK profile.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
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
