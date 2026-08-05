import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/providers/app_providers.dart';
import 'domain/models/coupon_model.dart';

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    
    debugPrint("Inicializando Firebase...");
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    debugPrint("Inicializando Hive...");
    await Hive.initFlutter();
    
    Hive.registerAdapter(CouponModelAdapter());
    
    debugPrint("Abriendo Box...");
    try {
      await Hive.openBox<CouponModel>('favorite_coupons');
    } catch (e) {
      debugPrint("Error al abrir box, reintentando limpieza: $e");
      await Hive.deleteBoxFromDisk('favorite_coupons');
      await Hive.openBox<CouponModel>('favorite_coupons');
    }

    runApp(const ProviderScope(child: CuponRDApp()));
  } catch (e) {
    debugPrint("Error crítico en main: $e");
    // Intentar arrancar la app aunque falle algo para ver si muestra UI
    runApp(MaterialApp(home: Scaffold(body: Center(child: Text("Error de inicio: $e")))));
  }
}

class CuponRDApp extends ConsumerWidget {
  const CuponRDApp({super.key});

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
