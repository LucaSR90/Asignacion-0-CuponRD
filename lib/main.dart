import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/providers/app_providers.dart';

void main() {
  runApp(const ProviderScope(child: CuponRDApp()));
}

class CuponRDApp extends ConsumerWidget {
  const CuponRDApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goRouter = ref.watch(goRouterProvider);
    final isDarkMode = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'CuponRD',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: goRouter,
      localizationsDelegates: const [
        // Agregar localizaciones si es necesario
      ],
    );
  }
}
