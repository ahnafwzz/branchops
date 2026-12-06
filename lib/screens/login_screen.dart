import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../utils/tampilkan_error.dart';
import 'daftar_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final sandiCtrl = TextEditingController();
  bool sedangMasuk = false;

  @override
  void dispose() {
    emailCtrl.dispose();
    sandiCtrl.dispose();
    super.dispose();
  }

  Future<void> masuk() async {
    if (emailCtrl.text.trim().isEmpty || sandiCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dan kata sandi tidak boleh kosong')),
      );
      return;
    }

    setState(() => sedangMasuk = true);
    try {
      await context.read<AuthProvider>().masuk(emailCtrl.text, sandiCtrl.text);
    } catch (e) {
      if (mounted) tampilkanError(context, e, keluarBilaSesiBerakhir: false);
    } finally {
      if (mounted) setState(() => sedangMasuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pesanLogin = context.watch<AuthProvider>().pesanLogin;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 36,
                    child: Text('B',
                        style:
                            TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'BranchOps',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text('Laporan masalah cabang, tetap jalan meski offline'),
                  const SizedBox(height: 24),
                  if (pesanLogin != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red.shade700),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(pesanLogin),
                    ),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: sandiCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Kata sandi',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: sedangMasuk ? null : masuk,
                      child: sedangMasuk
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Masuk'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const DaftarScreen()),
                      );
                    },
                    child: const Text('Belum punya akun? Daftar'),
                  ),
                  const Text(
                    'Akun baru perlu diaktifkan admin sebelum bisa dipakai.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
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
