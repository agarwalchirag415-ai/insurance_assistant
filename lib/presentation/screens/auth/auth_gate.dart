import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../home_shell.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (auth.isLoggedIn) return const HomeShell();
    final service = ref.watch(authServiceProvider);
    return service.hasAnyAccount ? const LoginScreen() : const RegisterScreen();
  }
}
