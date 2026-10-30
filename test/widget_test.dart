import 'package:flutter_test/flutter_test.dart';

import 'package:branchops/main.dart';

void main() {
  testWidgets('layar login tampil saat aplikasi dibuka', (tester) async {
    await tester.pumpWidget(const BranchOpsApp());

    expect(find.text('BranchOps'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
