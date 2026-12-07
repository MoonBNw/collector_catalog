import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme_provider.dart';
import 'categories_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    final isDark = themeProvider.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),

        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.category_outlined),
              title: const Text('Управление категориями'),
              subtitle: const Text(
                'Добавление и удаление собственных категорий',
              ),
              trailing: const Icon(Icons.chevron_right),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CategoriesScreen(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: SwitchListTile(
              secondary: Icon(
                isDark
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
              ),

              title: const Text('Выбор оформления'),

              subtitle: Text(
                isDark
                    ? 'Используется тёмное оформление'
                    : 'Используется светлое оформление',
              ),

              value: isDark,

              onChanged: (value) {
                context.read<ThemeProvider>().setThemeMode(
                  value ? ThemeMode.dark : ThemeMode.light,
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    'Каталог коллекционера',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: 6),

                  Text('Версия 1.0.0'),

                  SizedBox(height: 6),

                  Text(
                    'Данные хранятся локально на устройстве. '
                    'Подключение к интернету не требуется.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}