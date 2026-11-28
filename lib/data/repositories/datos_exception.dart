import 'package:firebase_core/firebase_core.dart';

class DatosException implements Exception {
  const DatosException(this.codigo);

  final String codigo;
}

Future<void> proteger(Future<void> Function() accion) async {
  try {
    await accion();
  } on FirebaseException catch (e) {
    throw DatosException(e.code);
  }
}
