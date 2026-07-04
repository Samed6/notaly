import 'package:flutter_test/flutter_test.dart';

import 'package:notaly/main.dart';

void main() {
  testWidgets('Affiche l\'écran de connexion au démarrage', (WidgetTester tester) async {
    await tester.pumpWidget(const NotalyApp());
    await tester.pump();

    expect(find.text('Notaly'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });
}
