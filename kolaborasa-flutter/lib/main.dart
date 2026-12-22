import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_routes.dart';
import 'core/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/category_provider.dart';
import 'providers/idea_provider.dart';

void main() {
  runApp(const KolaborasaApp());
}

class KolaborasaApp extends StatelessWidget {
  const KolaborasaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => IdeaProvider()),
      ],
      child: MaterialApp(
        title: 'Kolaborasa',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.shell,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}
