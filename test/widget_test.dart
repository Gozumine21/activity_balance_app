import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:activity_balance_app/main.dart';

void main() {
  testWidgets('プロフィール未設定時は設定画面が表示される', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ActivityBalanceApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('プロフィール設定'), findsOneWidget);
    expect(find.text('体重 (kg)'), findsOneWidget);
  });
}
