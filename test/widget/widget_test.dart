
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:collector_catalog/app/theme_provider.dart';
import 'package:collector_catalog/presentation/screens/settings_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Переключение светлой и темной темы',
      (WidgetTester tester) async {
    final themeProvider = ThemeProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<ThemeProvider>.value(
        value: themeProvider,
        child: Consumer<ThemeProvider>(
          builder: (context, provider, child) {
            return MaterialApp(
              theme: ThemeData.light(),
              darkTheme: ThemeData.dark(),
              themeMode: provider.themeMode,
              home: const SettingsScreen(),
            );
          },
        ),
      ),
    );

    // Проверяем начальную темную тему.
    expect(
      find.text('Используется тёмное оформление'),
      findsOneWidget,
    );

    expect(
      tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      ).themeMode,
      ThemeMode.dark,
    );

    // Переключаем оформление.
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    // Проверяем светлую тему.
    expect(
      find.text('Используется светлое оформление'),
      findsOneWidget,
    );

    expect(
      tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      ).themeMode,
      ThemeMode.light,
    );
  });
}
