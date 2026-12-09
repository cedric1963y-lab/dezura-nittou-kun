import 'dart:io';

import 'package:dezura_nittou/app_scope.dart';
import 'package:dezura_nittou/app_shell.dart';
import 'package:dezura_nittou/screens/export_screen.dart';
import 'package:dezura_nittou/state/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_purchase_gateway.dart';
import 'support/harness.dart';

import 'package:dezura_nittou/data/repository.dart';

Future<void> frames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('dezura_v117_'));
  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  testWidgets('guide page 3 names the real button and marks it Premium', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final c = (await tester.runAsync(() async {
      final c = AppController(
        repository: Repository(dir),
        purchases: FakePurchaseGateway(),
        loadFont: loadTestFont,
        now: testNow,
      );
      await c.load();
      return c;
    }))!;
    await tester.pumpWidget(AppShell(controller: c));
    await frames(tester);
    await tester.drag(
      find.byKey(const Key('guide-pages')),
      const Offset(-600, 0),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.drag(
      find.byKey(const Key('guide-pages')),
      const Offset(-600, 0),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('「出面表PDF・CSV」から送れます（プレミアム）'), findsOneWidget);
    expect(find.textContaining('LINE用テキストは無料'), findsOneWidget);
    expect(find.textContaining('「出力」からCSVやPDF'), findsNothing);
    c.dispose();
  });

  for (final premium in [false, true]) {
    testWidgets('PDF button label when premium=$premium', (tester) async {
      tester.view.physicalSize = const Size(1179, 2556);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final c = (await tester.runAsync(
        () => openController(dir, premium: premium),
      ))!;
      await tester.pumpWidget(
        MaterialApp(
          home: AppScope(
            controller: c,
            child: ExportScreen(month: DateTime(2026, 10)),
          ),
        ),
      );
      await frames(tester);
      expect(find.text(premium ? 'PDFを送る' : 'PDFを送る\n（プレミアム）'), findsOneWidget);
      expect(find.text(premium ? 'PDFを送る\n（プレミアム）' : 'PDFを送る'), findsNothing);
      expect(
        find.byIcon(premium ? Icons.ios_share : Icons.lock_outline),
        findsWidgets,
      );
      c.dispose();
    });
  }
}
