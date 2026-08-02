import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:cupon_rd/main.dart';
import 'package:cupon_rd/domain/models/coupon_model.dart';
import 'dart:io';

void main() {
  setUpAll(() async {
    // Inicializar Hive para el entorno de test en una carpeta temporal
    final tempDir = Directory.systemTemp.createTempSync();
    Hive.init(tempDir.path);
    
    // Registrar el adaptador si no está registrado
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(CouponModelAdapter());
    }
    
    // Abrir la caja necesaria para que HomeScreen no falle
    await Hive.openBox<CouponModel>('favorite_coupons');
  });

  testWidgets('App load smoke test', (WidgetTester tester) async {
    // Construir la app dentro de un ProviderScope
    await tester.pumpWidget(
      const ProviderScope(
        child: CuponRDApp(),
      ),
    );

    // Verificar que el Splash se muestra inicialmente
    expect(find.text('CuponRD'), findsOneWidget);

    // Avanzar el tiempo para completar el timer del Splash
    await tester.pump(const Duration(seconds: 3));
    
    // Dejar que todas las animaciones y microtareas terminen
    await tester.pumpAndSettle();
  });
}
