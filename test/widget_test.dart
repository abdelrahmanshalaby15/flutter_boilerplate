import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_boilerplate/app.dart';
import 'package:flutter_boilerplate/core/di/injection.dart';

void main() {
  testWidgets('renders login page', (WidgetTester tester) async {
    await configureDependencies();
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });
}
