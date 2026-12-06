import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../utils/tampilkan_error.dart';

class DaftarScreen extends StatefulWidget {
  const DaftarScreen({super.key});

  @override
  State<DaftarScreen> createState() => _DaftarScreenState();
}

class _DaftarScreenState extends State<DaftarScreen> {
  final emailCtrl = TextEditingController();
  final sandiCtrl = TextEditingController();
  final ulangCtrl = TextEditingController();
  bool sedangDaftar = false;

  @override
  void dispose() {
    emailCtrl.dispose();
    sandiCtrl.dispose();
    ulangCtrl.dispose();
    super.dispose();
  }

  Future<void> daftar() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final auth = context.read<AuthProvider>();

    if (emailCtrl.text.trim().isEmpty || sandiCtrl.text.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Email dan kata sandi tidak boleh kosong')),
      );
      return;
    }
    if (sandiCtrl.text.length < 6) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Kata sandi minimal 6 karakter')),
      );
      return;
    }
    if (sandiCtrl.text != ulangCtrl.text) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Kata sandi dan pengulangannya tidak sama')),
      );
      return;
    }

    setState(() => sedangDaftar = true);
    try {
      await auth.daftar(emailCtrl.text, sandiCtrl.text);
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
              'Pendaftaran berhasil. Minta admin mengaktifkan akunmu, lalu masuk.'),
        ),
      );
    } catch (e) {
      if (mounted) tampilkanError(context, e, keluarBilaSesiBerakhir: false);
    } finally {
      if (mounted) setState(() => sedangDaftar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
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
                  const SizedBox(height: 12),
                  TextField(
                    controller: ulangCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Ulangi kata sandi',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: sedangDaftar ? null : daftar,
                      child: sedangDaftar
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Daftar'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Setelah mendaftar, akunmu perlu diaktifkan admin (cabang dan peran ditetapkan admin).',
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
