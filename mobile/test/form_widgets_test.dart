import 'package:devondeck_mobile/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('long dropdown options scroll without overflowing', (
    tester,
  ) async {
    String? selectedValue;
    await tester.binding.setSurfaceSize(const Size(400, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DropdownField(
            label: 'Ville',
            icon: Icons.location_city,
            items: List.generate(30, (index) => 'Ville $index'),
            onChanged: (value) => selectedValue = value,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(find.text('Ville 29'), findsOneWidget);

    await tester.tap(find.text('Ville 29'));
    await tester.pumpAndSettle();
    expect(selectedValue, 'Ville 29');
    expect(tester.takeException(), isNull);
  });
}
