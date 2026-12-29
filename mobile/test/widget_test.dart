import 'package:devondeck_mobile/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('affiche l accueil pour une session non authentifiee',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final deps =
        buildDeps((request) async => throw StateError('aucun appel attendu'));

    await tester.pumpWidget(DevOnDeckApp(deps: deps));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('welcome-login')), findsOneWidget);
    expect(find.byKey(const Key('welcome-dev')), findsOneWidget);
    expect(find.byKey(const Key('welcome-org')), findsOneWidget);
  });
}
