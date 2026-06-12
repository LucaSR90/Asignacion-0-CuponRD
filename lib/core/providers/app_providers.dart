import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider para tema (claro/oscuro)
final themeProvider = StateProvider<bool>((ref) {
  return false; // false = light, true = dark
});

// Provider para estado de carga global
final loadingProvider = StateProvider<bool>((ref) {
  return false;
});

// Provider para mensajes de error global
final errorProvider = StateProvider<String?>((ref) {
  return null;
});
