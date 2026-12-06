import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/issue_provider.dart';
import 'repositories/issue_repository.dart';
import 'repositories/issue_repository_sqlite.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/sync_service.dart';
import 'utils/konstanta.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {}

  if (!Konstanta.kunciLengkap) {
    runApp(const LayarKunciKosong());
    return;
  }

  final IssueRepository repo = IssueRepositorySqlite();
  final auth = AuthProvider(repo);
  auth.periksaSesi();

  final sync = SyncService(repo, () => auth.token, () => auth.profil);
  final issues = IssueProvider(repo, sync);
  issues.saatSesiBerakhir = () => auth.keluar(sesiBerakhir: true);

  runApp(BranchOpsApp(auth: auth, issues: issues));
}

class BranchOpsApp extends StatelessWidget {
  final AuthProvider auth;
  final IssueProvider issues;

  const BranchOpsApp({super.key, required this.auth, required this.issues});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: issues),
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
    final auth = context.watch<AuthProvider>();

    if (auth.memuat) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return auth.sudahLogin ? const HomeScreen() : const LoginScreen();
  }
}

class LayarKunciKosong extends StatelessWidget {
  const LayarKunciKosong({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text(
              'File .env belum lengkap.\nSalin .env.example menjadi .env lalu isi SUPABASE_URL dan SUPABASE_ANON_KEY.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
