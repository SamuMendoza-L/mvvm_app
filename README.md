# mvvm_app

Este proyecto es la app de la guía "MVVM y Repository Pattern" (semana 12), con los pasos 1 a 14 hechos.

**No viene conectada a Firebase.** Hay que conectarla a tu propio proyecto de Firebase.

## Cómo dejarla funcionando

1. Desde esta carpeta, ejecuta `flutter pub get`.
2. Si nunca lo has hecho en tu computador, ejecuta:
   - `dart pub global activate flutterfire_cli`
   - `firebase login`
3. Ejecuta `flutterfire configure`:
   - Elige tu proyecto de Firebase.
   - Marca **android** y **web**, porque el profe la prueba en Chrome.
   - Confirma que el identificador sea `co.edu.iue.mvvm_app`.

   Esto crea `lib/firebase_options.dart` y `android/app/google-services.json`.
4. En la consola de Firebase:
   - En Authentication, activa el método **Correo electrónico/contraseña**.
   - Crea la base de Firestore.
   - Publica estas reglas:

     ```
     rules_version = '2';
     service cloud.firestore {
       match /databases/{database}/documents {
         match /productos/{doc} {
           allow read: if true;
           allow write: if request.auth != null;
         }
         match /usuarios/{uid}/favoritos/{productoId} {
           allow read, write: if request.auth != null && request.auth.uid == uid;
         }
       }
     }
     ```
5. Comprueba que todo esté bien:
   - `flutter analyze` debe responder `No issues found!`.
   - `flutter test` debe responder `All tests passed!`.
6. Ejecuta la app con `flutter run -d chrome`, o en el emulador de Android.

Antes del paso 3, `flutter analyze` muestra 2 errores en `main.dart` porque todavía no existe `firebase_options.dart`. Es normal y desaparecen al terminar el paso 3.
