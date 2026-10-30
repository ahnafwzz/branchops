import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/issue_provider.dart';
import 'repositories/issue_repository.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const BranchOpsApp());
}

class BranchOpsApp extends StatelessWidget {
  const BranchOpsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
          create: (_) => IssueProvider(IssueRepositoryMemori())..muat(),
        ),
      ],
      child: MaterialApp(
        title: 'BranchOps',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.blueGrey, useMaterial3: true),
        home: const PintuMasuk(),
      ),
    );
  }
}

class PintuMasuk extends StatelessWidget {
  const PintuMasuk({super.key});

  @override
  Widget build(BuildContext context) {
    final sudahLogin = context.watch<AuthProvider>().sudahLogin;
    return sudahLogin ? const HomeScreen() : const LoginScreen();
  }
}
