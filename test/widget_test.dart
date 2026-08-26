import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_toolkit/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home shell renders primary action', (tester) async {
    tester.binding.platformDispatcher.localeTestValue = const Locale('en');
    addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);
    SharedPreferences.setMockInitialValues({
      'language_v1': 'english',
    });

    await tester.pumpWidget(const ProviderScope(child: QrToolkitApp()));
    await tester.pump();

    expect(find.text('SCAN A CODE'), findsOneWidget);
    expect(find.text('CREATE'), findsOneWidget);
    expect(find.text('HISTORY'), findsOneWidget);
  });
}
