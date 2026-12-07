import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'app/theme_provider.dart';

import 'data/database/database_helper.dart';
import 'data/repositories/category_repository_impl.dart';
import 'data/repositories/item_repository_impl.dart';
import 'data/services/image_service.dart';

import 'presentation/viewmodels/category_viewmodel.dart';
import 'presentation/viewmodels/item_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();

  final database = await DatabaseHelper.instance.database;

  final itemRepository = ItemRepositoryImpl(database);
  final categoryRepository = CategoryRepositoryImpl(database);

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: itemRepository),
        Provider.value(value: categoryRepository),
        Provider(create: (_) => ImageService()),

        ChangeNotifierProvider.value(
          value: themeProvider,
        ),

        ChangeNotifierProvider(
          create: (_) => CategoryViewModel(categoryRepository)..load(),
        ),

        ChangeNotifierProvider(
          create: (_) => ItemViewModel(itemRepository)..load(),
        ),
      ],
      child: const CollectorCatalogApp(),
    ),
  );
}