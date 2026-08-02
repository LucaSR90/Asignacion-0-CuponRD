# CuponRD 🎫

CuponRD es una aplicación móvil moderna desarrollada en Flutter diseñada para la gestión y redención de cupones, descuentos y promociones en la República Dominicana. La aplicación combina tecnologías de Inteligencia Artificial (OCR), persistencia offline y sincronización en tiempo real con Firebase.

## 🚀 Características Principales

- **Escáner de Cupones IA**: Módulo de cámara con Google ML Kit para extraer texto y códigos de cupones físicos mediante OCR, con recorte inteligente al marco.
- **Autenticación con Firebase**: Sistema de inicio de sesión y registro seguro, con opción de acceso como invitado.
- **Cartera Offline (Hive)**: Guarda tus cupones favoritos y accede a ellos sin conexión a internet. Los cupones escaneados se organizan en una categoría especial.
- **Buscador Reactivo**: Filtrado instantáneo de ofertas por título, tienda, categoría o código promocional.
- **Detalle de Oferta Dinámico**: Temporizador en tiempo real (countdown), barra de disponibilidad de cupones y flujo de redención con código QR.
- **Modo Oscuro**: Interfaz adaptativa con alto contraste para una mejor experiencia visual en entornos de poca luz.
- **Sincronización en la Nube**: Catálogo de ofertas gestionado desde Cloud Firestore con actualización en tiempo real.

## 🛠️ Tecnologías Utilizadas

- **Framework**: [Flutter](https://flutter.dev/) (v3.x)
- **Lenguaje**: [Dart](https://dart.dev/)
- **Gestión de Estado**: [Riverpod](https://riverpod.dev/)
- **Base de Datos Local**: [Hive](https://docs.hivedb.dev/)
- **Backend**: [Firebase](https://firebase.google.com/) (Auth, Firestore)
- **IA/OCR**: [Google ML Kit Text Recognition](https://developers.google.com/ml-kit/vision/text-recognition)
- **Navegación**: [GoRouter](https://pub.dev/packages/go_router)

## 📋 Requisitos Previos

- Flutter SDK instalado.
- Android Studio / VS Code.
- Un dispositivo Android o emulador con servicios de Google Play (para el OCR).

## 🔧 Instalación

1.  Clona el repositorio:
    ```bash
    git clone https://github.com/TU_USUARIO/cupon_rd.git
    ```
2.  Instala las dependencias:
    ```bash
    flutter pub get
    ```
3.  Ejecuta la generación de código (Hive/Riverpod):
    ```bash
    dart run build_runner build --delete-conflicting-outputs
    ```
4.  Configura tu proyecto en Firebase y añade los archivos correspondientes:
    -   `google-services.json` en `android/app/`.
5.  Ejecuta la aplicación:
    ```bash
    flutter run
    ```

## 🧪 Pruebas

Para ejecutar los tests unitarios y de widgets:
```bash
flutter test
```

## 🖋️ Créditos

Este proyecto fue desarrollado como parte de la asignatura de **Aplicaciones Móviles**.

---
Desarrollado con ❤️ para República Dominicana 🇩🇴
