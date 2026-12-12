import 'package:flutter/material.dart';

import '../../core/models/user_role.dart';
import '../../shared/widgets/brand_mark.dart';
import '../../shared/widgets/info_banner.dart';
import '../dashboard/role_dashboard.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final pinController = TextEditingController();

  bool isLogin = true;
  bool hidePin = true;
  bool consent = false;

  UserRole selectedRole = UserRole.survivor;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    pinController.dispose();
    super.dispose();
  }

  void submit() {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) return;

    if (!isLogin && !consent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the prototype notice.')),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (dashboardContext) => RoleDashboard(
          role: selectedRole,
          onSignOut: () {
            Navigator.of(dashboardContext).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const AuthScreen()),
              (route) => false,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: BrandMark(size: 72)),
                  const SizedBox(height: 16),
                  Text(
                    'SAFE-LINK',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Support services, referrals and follow-ups in one place.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const InfoBanner(
                    icon: Icons.info_outline_rounded,
                    tone: BannerTone.warning,
                    title: 'Demonstration only',
                    message: 'Do not enter real names, PINs or sensitive case '
                        'information. Secure authentication is not connected.',
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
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
                              onSelectionChanged: (selection) {
                                setState(() => isLogin = selection.first);
                              },
                            ),
                            const SizedBox(height: 22),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 200),
                              alignment: Alignment.topCenter,
                              child: isLogin
                                  ? const SizedBox(width: double.infinity)
                                  : Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 16),
                                      child: TextFormField(
                                        controller: nameController,
                                        textInputAction: TextInputAction.next,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        decoration: const InputDecoration(
                                          labelText: 'Full name',
                                          prefixIcon:
                                              Icon(Icons.person_outline),
                                        ),
                                        validator: (value) {
                                          if (!isLogin &&
                                              (value == null ||
                                                  value.trim().isEmpty)) {
                                            return 'Enter your name';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                            ),
                            TextFormField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Email address',
                                hintText: 'you@example.com',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Enter your email';
                                }
                                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                    .hasMatch(value.trim())) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: pinController,
                              obscureText: hidePin,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              enableSuggestions: false,
                              autocorrect: false,
                              maxLength: 6,
                              decoration: InputDecoration(
                                labelText: 'PIN',
                                hintText: '4–6 digit PIN',
                                counterText: '',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  tooltip: hidePin ? 'Show PIN' : 'Hide PIN',
                                  onPressed: () =>
                                      setState(() => hidePin = !hidePin),
                                  icon: Icon(
                                    hidePin
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if (value == null ||
                                    !RegExp(r'^\d{4,6}$').hasMatch(value)) {
                                  return 'PIN must contain 4–6 digits';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<UserRole>(
                              initialValue: selectedRole,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Account role',
                                prefixIcon: Icon(Icons.badge_outlined),
                              ),
                              items: UserRole.values.map((role) {
                                return DropdownMenuItem<UserRole>(
                                  value: role,
                                  child: Text(role.label),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => selectedRole = value);
                                }
                              },
                            ),
                            if (!isLogin) ...[
                              const SizedBox(height: 12),
                              CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                value: consent,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                onChanged: (value) {
                                  setState(() => consent = value ?? false);
                                },
                                title: Text(
                                  'I understand this is a demonstration, '
                                  'not a secure service.',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                            const SizedBox(height: 22),
                            FilledButton(
                              onPressed: submit,
                              child: Text(
                                isLogin ? 'Sign in' : 'Create account',
                              ),
                            ),
                          ],
                        ),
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
