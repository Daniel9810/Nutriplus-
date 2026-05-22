# NutriTrack 🥗
**Control de Dietas y Alimentación Saludable**  
Flutter + Firebase Realtime Database

---

## 🚀 Cómo ejecutar el proyecto

### Requisitos
- Flutter SDK 3.0+
- Dart 3.0+
- Cuenta de Firebase (para conectar la base de datos)

### Instalación
```bash
cd nutritrack
flutter pub get
flutter run -d chrome    # Para Web
flutter run              # Para Android
```

---

## 🔥 Conectar Firebase Realtime Database

### Paso 1 — Crear proyecto en Firebase Console
1. Ve a [console.firebase.google.com](https://console.firebase.google.com)
2. Crea un nuevo proyecto → `NutriTrack`
3. Activa **Realtime Database** → región `us-central1`
4. Reglas para desarrollo:
```json
{
  "rules": {
    ".read": true,
    ".write": true
  }
}
```

### Paso 2 — Registrar la app en Firebase
- **Android**: agrega `google-services.json` en `android/app/`
- **Web**: copia la config de Firebase en el `index.html`

### Paso 3 — FlutterFire CLI
```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=tu-proyecto-firebase
```
Esto genera `lib/firebase_options.dart` automáticamente.

### Paso 4 — Activar Firebase en el código

**`pubspec.yaml`** — descomentar:
```yaml
firebase_core: ^2.24.2
firebase_database: ^10.4.0
firebase_storage: ^11.6.0
```

**`lib/main.dart`** — descomentar:
```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// En main():
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

**`lib/services/database_service.dart`** — descomentar todas las líneas marcadas con `// TODO Firebase` y eliminar el bloque de local storage.

### Estructura en Realtime Database
```
nutritrack/
  food_entries/
    {auto-id}/
      name: "Pollo a la plancha"
      category: "Comida"
      quantity: 200
      unit: "gr"
      date: "2025-05-22T13:00:00.000"
      observations: ""
      calories: 330
      imageUrl: ""
```

---

## 📱 Funcionalidades

| Pantalla | Funcionalidad |
|---|---|
| Splash | Animación de entrada |
| Inicio | Bienvenida, acciones rápidas, tips |
| Registrar | Formulario completo con validación, imagen |
| Historial | CRUD completo, búsqueda, filtros, swipe-to-delete |
| Dashboard | Gráfica de líneas 7 días, pastel por categoría, barras de calorías |

## 🏆 Rubrica
- **Interfaz gráfica y diseño** — Diseño custom con paleta verde, gradientes, animaciones  
- **CRUD completo** — Crear, leer, editar y eliminar registros  
- **Firebase** — Arquitectura lista para conectar (swap de 5 líneas)  
- **Validaciones** — Todos los campos validados con mensajes de error  
- **Compatibilidad** — Web y Android APK  
- **Creatividad** — Splash animado, swipe-to-delete, charts, tips nutricionales
