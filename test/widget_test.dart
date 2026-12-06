import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:branchops/main.dart';
import 'package:branchops/providers/auth_provider.dart';
import 'package:branchops/providers/issue_provider.dart';
import 'package:branchops/repositories/issue_repository.dart';

void main() {
  testWidgets('layar login tampil saat belum masuk', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});

    final repo = IssueRepositoryMemori();
    final auth = AuthProvider(repo);
    auth.periksaSesi();
    final issues = IssueProvider(repo);

    await tester.pumpWidget(BranchOpsApp(auth: auth, issues: issues));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('BranchOps'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
