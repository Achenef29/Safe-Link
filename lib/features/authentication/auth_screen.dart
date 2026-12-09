import 'package:flutter/material.dart';

import '../../core/models/user_role.dart';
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
    if (!formKey.currentState!.validate()) return;

    if (!isLogin && !consent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the prototype notice.'),
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (dashboardContext) => RoleDashboard(
          role: selectedRole,
          onSignOut: () {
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: const BorderSide(color: Color(0xFFE3EAE7)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.link_rounded,
                          size: 48,
                          color: Color(0xFF176B67),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'SAFE-LINK',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF173A38),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          isLogin ? 'Welcome back' : 'Create your account',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: _modeButton(
                                'Sign in',
                                isLogin,
                                () => setState(() => isLogin = true),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _modeButton(
                                'Create account',
                                !isLogin,
                                () => setState(() => isLogin = false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        if (!isLogin) ...[
                          const Text('Full name'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: nameController,
                            decoration: const InputDecoration(
                              hintText: 'Enter your name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (value) {
                              if (!isLogin &&
                                  (value == null || value.trim().isEmpty)) {
                                return 'Enter your name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                        ],
                        const Text('Email address'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            hintText: 'you@example.com',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter your email';
                            }
                            if (!RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            ).hasMatch(value.trim())) {
                              return 'Enter a valid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        const Text('PIN'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: pinController,
                          obscureText: hidePin,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: InputDecoration(
                            hintText: '4–6 digit PIN',
                            counterText: '',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() => hidePin = !hidePin);
                              },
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
                        const Text('Account role'),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<UserRole>(
                          initialValue: selectedRole,
                          isExpanded: true,
                          decoration: const InputDecoration(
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
                            controlAffinity: ListTileControlAffinity.leading,
                            onChanged: (value) {
                              setState(() => consent = value ?? false);
                            },
                            title: const Text(
                              'I understand this is a demonstration, '
                              'not a secure service.',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF176B67),
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(52),
                          ),
                          child: Text(
                            isLogin ? 'Sign in' : 'Create account',
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'DEMONSTRATION ONLY\n'
                          'Do not enter real names, PINs, or sensitive '
                          'case information. Secure authentication '
                          'is not connected.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.5,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _modeButton(
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFE5F1EF) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            color: active ? const Color(0xFF176B67) : Colors.blueGrey,
          ),
        ),
      ),
    );
  }
}
