import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resachev_client/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Affiche l\'accueil puis change le thème', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('Gestion des rendez-vous'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Passer en mode sombre'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Passer en mode clair'), findsOneWidget);
  });
}
