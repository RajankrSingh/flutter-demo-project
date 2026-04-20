import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    await context.read<SessionProvider>().signInDemo(_nameController.text);
    if (!mounted) return;
    context.go('/jobs');
  }

  Future<void> _skip() async {
    await context.read<SessionProvider>().skipAsGuest();
    if (!mounted) return;
    context.go('/jobs');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 600;
            final maxW = isWide ? 440.0 : double.infinity;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxW),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      Icon(Icons.construction_rounded, size: 48, color: scheme.primary),
                      const SizedBox(height: 16),
                      Text(
                        'Welcome to TradeShift',
                        style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sign in with any name for this demo, or skip and browse as a guest.',
                        style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 28),
                      TextField(
                        controller: _nameController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _signIn(),
                        decoration: const InputDecoration(
                          labelText: 'Your name',
                          hintText: 'e.g. Rohan Sharma',
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _signIn,
                        child: const Text('Continue'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _skip,
                        child: const Text('Skip for now'),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'No passwords, no SMS codes — this sample focuses on browsing jobs, filters, and bookmarks.',
                        style: text.bodySmall?.copyWith(color: scheme.outline),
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
