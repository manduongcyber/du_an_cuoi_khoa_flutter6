import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_final_term_project/main.dart';

void main() {
  testWidgets('Airbnb home shows its destination search', (tester) async {
    await tester.pumpWidget(const AirbnbApp());
    expect(find.text('Bạn muốn đi đâu?'), findsOneWidget);
  });
}
