import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController(text: 'cabang01@perusahaan.com');
  final sandiCtrl = TextEditingController();
  String peran = 'pelapor';

  @override
  void dispose() {
    emailCtrl.dispose();
    sandiCtrl.dispose();
    super.dispose();
  }

  void ubahPeran(String baru) {
    setState(() {
      peran = baru;
      emailCtrl.text = baru == 'pelapor'
          ? 'cabang01@perusahaan.com'
          : 'teknisi@perusahaan.com';
    });
  }

  @override
  Widget build(BuildContext context) {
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
                        style: TextStyle(
                            fontSize: 32, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'BranchOps',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text('Laporan masalah cabang, tetap jalan meski offline'),
                  const SizedBox(height: 24),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                          value: 'pelapor', label: Text('Pelapor cabang')),
                      ButtonSegment(value: 'teknisi', label: Text('Teknisi')),
                    ],
                    selected: {peran},
                    onSelectionChanged: (pilihan) => ubahPeran(pilihan.first),
                  ),
                  const SizedBox(height: 16),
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
                    child: FilledButton(
                      onPressed: () {
                        context
                            .read<AuthProvider>()
                            .masuk(peran, emailCtrl.text);
                      },
                      child: const Text('Masuk'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Akun dibuat admin, satu per cabang.',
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
