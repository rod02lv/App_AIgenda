// This is a basic Flutter widget test.
//
// It verifies that the app builds successfully with the localization
// setup wired in (MyApp now needs a LocaleCubit instance).

import 'package:ajenda_app/config/localization/locale_cubit.dart';
import 'package:ajenda_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App builds without throwing', (WidgetTester tester) async {
    final localeCubit = LocaleCubit();
    await localeCubit.init();

    await tester.pumpWidget(MyApp(localeCubit: localeCubit));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}