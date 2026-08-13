import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/favorite_page.dart';
import 'pages/main_page.dart';
import 'themes/theme.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FavoriteProvider()..loadFavorites(),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..loadTheme()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UsersApp',

      theme: themeProvider.lightTheme,
      darkTheme: themeProvider.darkTheme,

      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,

      home: const MainPage(),
    );
  }
}
