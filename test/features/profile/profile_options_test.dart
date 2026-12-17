import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:community_connect/src/common_widgets/profile_form_fields.dart';
import 'package:community_connect/src/features/profile/data/profile_options.dart';

void main() {
  test('street name is required only for Ghanera', () {
    expect(isStreetNameRequired('Ghanera'), isTrue);
    expect(isStreetNameRequired(' ghanera '), isTrue);
    expect(isStreetNameRequired('Valsad'), isFalse);
    expect(isStreetNameRequired(''), isFalse);
  });

  test('different surname applies only to women who are or were married', () {
    expect(showsDifferentSurname('Female', 'Married'), isTrue);
    expect(showsDifferentSurname('Female', 'Widowed'), isTrue);
    expect(showsDifferentSurname('Female', 'Divorced'), isTrue);
    expect(showsDifferentSurname('Female', 'Unmarried'), isFalse);
    expect(showsDifferentSurname('Female', null), isFalse);
    expect(showsDifferentSurname('Male', 'Married'), isFalse);
  });

  group('splitFullName', () {
    test('without middle name', () {
      expect(splitFullName('Ravi Agarwal'), (first: 'Ravi', last: 'Agarwal'));
      expect(splitFullName('Ravi'), (first: 'Ravi', last: ''));
      expect(splitFullName(null), (first: '', last: ''));
    });

    test('with middle name and surname', () {
      expect(
        splitFullName(
          'Ravi Kumar Agarwal',
          middleName: 'Kumar',
          surname: 'Agarwal',
        ),
        (first: 'Ravi', last: 'Agarwal'),
      );
    });

    test('with middle name but no stored surname', () {
      expect(splitFullName('Ravi Kumar Agarwal', middleName: 'Kumar'), (
        first: 'Ravi',
        last: 'Agarwal',
      ));
    });

    test('multi-word first name', () {
      expect(splitFullName('Jai Prakash Agarwal', surname: 'Agarwal'), (
        first: 'Jai Prakash',
        last: 'Agarwal',
      ));
    });
  });

  testWidgets('Others reveals a text field bound to the controller', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
        home: Scaffold(
          body: OptionDropdownField(
            label: 'Native Village',
            hint: 'Select Native Village',
            options: const ['Ghanera'],
            controller: controller,
            allowOthers: true,
          ),
        ),
        ),
      ),
    );

    await tester.tap(find.text('Select Native Village'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(kOthersOption));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Valsad');
    await tester.pumpAndSettle();
    expect(controller.text, 'Valsad');
    expect(find.text(kOthersOption), findsOneWidget);
  });
}
