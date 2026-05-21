import 'package:flutter_test/flutter_test.dart';
import 'package:rikz_dictionary/main.dart';

void main() {
  testWidgets('App starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const RikzDictionaryApp());
    expect(find.text('Rikz Dictionary'), findsOneWidget);
  });
}