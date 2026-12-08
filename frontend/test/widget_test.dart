import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:intelligent_library_pbl/main.dart';
import 'package:intelligent_library_pbl/providers/library_provider.dart';

void main() {
  testWidgets('App renders login screen when unauthenticated', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LibraryProvider()),
        ],
        child: const IntelligentLibraryApp(),
      ),
    );

    expect(find.text('Intelligent Library System'), findsOneWidget);
    expect(find.text('Sign In to Workspace'), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
