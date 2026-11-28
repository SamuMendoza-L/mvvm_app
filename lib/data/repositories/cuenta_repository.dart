import 'package:mvvm_app/data/repositories/datos_exception.dart';
import 'package:mvvm_app/data/services/auth_service.dart';
import 'package:mvvm_app/domain/models/usuario.dart';

class CuentaRepository {
  CuentaRepository(this._service);

  final AuthService _service;

  Stream<Usuario?> sesion() {
    return _service.sesion().map(
      (user) => user == null
          ? null
          : Usuario(uid: user.uid, correo: user.email ?? ''),
    );
  }

  Future<void> registrar(String correo, String clave) {
    return proteger(() => _service.registrar(correo, clave));
  }

  Future<void> iniciar(String correo, String clave) {
    return proteger(() => _service.iniciar(correo, clave));
  }

  Future<void> salir() => proteger(_service.salir);
}
