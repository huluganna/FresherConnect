import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('App launches and displays LoginScreen brand title', (WidgetTester tester) async {
    await tester.pumpWidget(const FresherConnectApp(isLoggedIn: false));

    expect(find.text('FresherConnect'), findsOneWidget);
    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('Register'), findsOneWidget);
  });
}
