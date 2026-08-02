# CuponRD

CuponRD es una aplicación móvil desarrollada en **Flutter** para la gestión, almacenamiento y redención de cupones y promociones. La aplicación integra autenticación con Firebase, almacenamiento local, sincronización en la nube y reconocimiento de texto mediante Inteligencia Artificial (OCR), ofreciendo una experiencia moderna para los usuarios.

---

# Características Principales

- Escáner de cupones mediante Google ML Kit (OCR).
- Inicio de sesión y registro con Firebase Authentication.
- Acceso como usuario invitado.
- Almacenamiento local utilizando Hive.
- Sincronización de ofertas con Cloud Firestore.
- Búsqueda inteligente de cupones.
- Organización por categorías.
- Temporizador en tiempo real para ofertas.
- Generación y visualización de códigos QR.
- Modo oscuro.
- Funcionamiento parcial sin conexión a Internet.

---

# Arquitectura

El proyecto sigue una arquitectura modular basada en capas para facilitar el mantenimiento y las pruebas automatizadas.

```text
lib/
├── core/
├── domain/
├── features/
│   ├── authentication/
│   ├── coupons/
│   ├── profile/
│   └── scanner/
├── shared/
└── main.dart
```

Se emplean los siguientes principios:

- Separación entre entidades, modelos y repositorios.
- Gestión de estado mediante Riverpod.
- Navegación mediante GoRouter.
- Persistencia local con Hive.
- Backend con Firebase.

---

# Tecnologías Utilizadas

| Tecnología | Uso |
|------------|-----|
| Flutter | Framework principal |
| Dart | Lenguaje de programación |
| Riverpod | Gestión de estado |
| Firebase Authentication | Autenticación |
| Cloud Firestore | Base de datos |
| Hive | Base de datos local |
| Google ML Kit | Reconocimiento de texto (OCR) |
| GoRouter | Navegación |
| Flutter Test | Pruebas unitarias |
| Integration Test | Pruebas de integración |
| Mocktail | Simulación de dependencias |

---

# Estructura del Proyecto

```text
lib/
test/
integration_test/
docs/
android/
ios/
```

La carpeta **test/** contiene las pruebas unitarias y de widgets.

La carpeta **integration_test/** contiene las pruebas de integración.

La carpeta **docs/** contiene la documentación del proyecto y el informe de pruebas.

---

# Pruebas Automatizadas

Como parte de esta asignación se implementó una suite de pruebas para verificar el correcto funcionamiento de la aplicación.

## Tipos de pruebas implementadas

- Pruebas unitarias.
- Pruebas de widgets.
- Pruebas de integración.
- Pruebas de providers.
- Pruebas de repositorios.
- Pruebas de servicios.

## Herramientas utilizadas

- flutter_test
- integration_test
- Mocktail
- Riverpod Testing

---

# Ejecución de las Pruebas

## Ejecutar todas las pruebas

```bash
flutter test
```

## Generar el reporte de cobertura

```bash
flutter test --coverage
```

## Ejecutar las pruebas de integración

```bash
flutter test integration_test
```

---

# Evidencias

## Ejecución de las pruebas

*(Agregar captura donde se observe "All tests passed")*

![Flutter Test](docs/images/flutter_test.png)

---

## Reporte de cobertura

*(Agregar captura del reporte de cobertura)*

![Coverage](docs/images/coverage.png)

---

## Pantalla principal

![Home](docs/images/home.png)

---

## Inicio de sesión

![Login](docs/images/login.png)

---

## Lista de cupones

![Coupons](docs/images/coupons.png)

---

## Detalle del cupón

![Coupon Detail](docs/images/detail.png)

---

## Prueba de integración

![Integration Test](docs/images/integration.png)

---

# Instalación

## 1. Clonar el repositorio

```bash
git clone https://github.com/Emelyn03/Asignacion-0-CuponRD.git
```

## 2. Entrar al proyecto

```bash
cd Asignacion-0-CuponRD
```

## 3. Instalar las dependencias

```bash
flutter pub get
```

## 4. Generar el código

```bash
dart run build_runner build --delete-conflicting-outputs
```

## 5. Configurar Firebase

Agregar el archivo:

```text
google-services.json
```

en la carpeta:

```text
android/app/
```

## 6. Ejecutar la aplicación

```bash
flutter run
```

---

# Documentación

El repositorio incluye:

- Código fuente del proyecto.
- Suite de pruebas automatizadas.
- Informe de pruebas.
- Evidencias de ejecución.
- Reporte de cobertura.

---

# Integrantes

- Emelyn Fabian Reyes
- Lucas Sita
---

# Asignatura

**Aplicaciones Móviles**

Proyecto desarrollado como parte de la asignación sobre la implementación de pruebas automatizadas en Flutter.

---

# Repositorio

# CuponRD

CuponRD es una aplicación móvil desarrollada en **Flutter** para la gestión, almacenamiento y redención de cupones y promociones. La aplicación integra autenticación con Firebase, almacenamiento local, sincronización en la nube y reconocimiento de texto mediante Inteligencia Artificial (OCR), ofreciendo una experiencia moderna para los usuarios.

---

# Características Principales

- Escáner de cupones mediante Google ML Kit (OCR).
- Inicio de sesión y registro con Firebase Authentication.
- Acceso como usuario invitado.
- Almacenamiento local utilizando Hive.
- Sincronización de ofertas con Cloud Firestore.
- Búsqueda inteligente de cupones.
- Organización por categorías.
- Temporizador en tiempo real para ofertas.
- Generación y visualización de códigos QR.
- Modo oscuro.
- Funcionamiento parcial sin conexión a Internet.

---

# Arquitectura

El proyecto sigue una arquitectura modular basada en capas para facilitar el mantenimiento y las pruebas automatizadas.

```text
lib/
├── core/
├── domain/
├── features/
│   ├── authentication/
│   ├── coupons/
│   ├── profile/
│   └── scanner/
├── shared/
└── main.dart
```

Se emplean los siguientes principios:

- Separación entre entidades, modelos y repositorios.
- Gestión de estado mediante Riverpod.
- Navegación mediante GoRouter.
- Persistencia local con Hive.
- Backend con Firebase.

---

# Tecnologías Utilizadas

| Tecnología | Uso |
|------------|-----|
| Flutter | Framework principal |
| Dart | Lenguaje de programación |
| Riverpod | Gestión de estado |
| Firebase Authentication | Autenticación |
| Cloud Firestore | Base de datos |
| Hive | Base de datos local |
| Google ML Kit | Reconocimiento de texto (OCR) |
| GoRouter | Navegación |
| Flutter Test | Pruebas unitarias |
| Integration Test | Pruebas de integración |
| Mocktail | Simulación de dependencias |

---

# Estructura del Proyecto

```text
lib/
test/
integration_test/
docs/
android/
ios/
```

La carpeta **test/** contiene las pruebas unitarias y de widgets.

La carpeta **integration_test/** contiene las pruebas de integración.

La carpeta **docs/** contiene la documentación del proyecto y el informe de pruebas.

---

# Pruebas Automatizadas

Como parte de esta asignación se implementó una suite de pruebas para verificar el correcto funcionamiento de la aplicación.

## Tipos de pruebas implementadas

- Pruebas unitarias.
- Pruebas de widgets.
- Pruebas de integración.
- Pruebas de providers.
- Pruebas de repositorios.
- Pruebas de servicios.

## Herramientas utilizadas

- flutter_test
- integration_test
- Mocktail
- Riverpod Testing

---

# Ejecución de las Pruebas

## Ejecutar todas las pruebas

```bash
flutter test
```

## Generar el reporte de cobertura

```bash
flutter test --coverage
```

## Ejecutar las pruebas de integración

```bash
flutter test integration_test
```

---

# Evidencias

## Ejecución de las pruebas


<img width="1042" height="70" alt="image" src="https://github.com/user-attachments/assets/dcea65da-0661-40e8-99dd-ffbd201375ad" />


---

## Reporte de cobertura

---

## Pantalla principal

<img width="720" height="1600" alt="image" src="https://github.com/user-attachments/assets/b1679840-5c9e-45b4-861f-7712d3c35479" />

---
# Detalles
<img width="720" height="1600" alt="image" src="https://github.com/user-attachments/assets/072dbf02-18bd-4bc5-9ea9-39147c1e1351" />


---
## Explorar
<img width="720" height="1600" alt="image" src="https://github.com/user-attachments/assets/7707c2f2-4cd3-4465-b3c9-1b295b37ff07" />

---

## Inicio de sesión

![Login](docs/images/login.png)

---

## Favoritos

<img width="720" height="1600" alt="image" src="https://github.com/user-attachments/assets/d2ee8306-95f2-4627-ba25-5620df190bd9" />


---
## Escaneo
<img width="720" height="1600" alt="image" src="https://github.com/user-attachments/assets/6755fd48-59bb-4232-9e91-b8399e13dff7" />


## Detalle del cupón

![Coupon Detail](docs/images/detail.png)

---

## Perfil

<img width="720" height="1600" alt="image" src="https://github.com/user-attachments/assets/38dcbf2b-cc4d-456a-9f33-f20574100d86" />


---

# Instalación

## 1. Clonar el repositorio

```bash
git clone https://github.com/Emelyn03/Asignacion-0-CuponRD.git
```

## 2. Entrar al proyecto

```bash
cd Asignacion-0-CuponRD
```

## 3. Instalar las dependencias

```bash
flutter pub get
```

## 4. Generar el código

```bash
dart run build_runner build --delete-conflicting-outputs
```

## 5. Configurar Firebase

Agregar el archivo:

```text
google-services.json
```

en la carpeta:

```text
android/app/
```

## 6. Ejecutar la aplicación

```bash
flutter run
```

---

# Documentación

El repositorio incluye:

- Código fuente del proyecto.
- Suite de pruebas automatizadas.
- Informe de pruebas.
- Evidencias de ejecución.
- Reporte de cobertura.

---

# Integrantes

- Emelyn Fabian Reyes
- *(Agregar nombre del compañero)*

---

# Asignatura

**Aplicaciones Móviles**

Proyecto desarrollado como parte de la asignación sobre la implementación de pruebas automatizadas en Flutter.

---

# Repositorio

https://github.com/LucaSR90/Asignacion-0-CuponRD.git

---

Desarrollado utilizando Flutter, Firebase y Riverpod.

---

Desarrollado utilizando Flutter, Firebase y Riverpod.
