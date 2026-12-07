import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../presentation/screens/main_screen.dart';
import '../presentation/theme/app_theme.dart';
import 'theme_provider.dart';

class CollectorCatalogApp extends StatelessWidget {
  const CollectorCatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Каталог коллекционера',
          debugShowCheckedModeBanner: false,

          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),

          themeMode: themeProvider.themeMode,

          home: const MainScreen(),
        );
      },
    );
  }
}