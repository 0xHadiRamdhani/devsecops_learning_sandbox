import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:devsecops_learning_sandbox/main.dart';

void main() {
  testWidgets('App starts with splash screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DevSecOpsApp());

    // Verify that our app starts with splash screen elements.
    expect(find.byType(MaterialApp), findsOneWidget);

    // Wait for splash screen animation
    await tester.pumpAndSettle();

    // Verify navigation structure is loaded
    expect(find.byType(Router), findsOneWidget);
  });

  testWidgets('App has correct title', (WidgetTester tester) async {
    await tester.pumpWidget(const DevSecOpsApp());

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.title, 'DevSecOps Learning Sandbox');
  });
}
