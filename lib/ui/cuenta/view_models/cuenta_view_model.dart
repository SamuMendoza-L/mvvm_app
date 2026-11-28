import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mvvm_app/data/repositories/cuenta_repository.dart';
import 'package:mvvm_app/data/repositories/datos_exception.dart';
import 'package:mvvm_app/domain/models/usuario.dart';

class CuentaViewModel extends ChangeNotifier {
  CuentaViewModel(this._repository) {
    _suscripcion = _repository.sesion().listen((u) {
      usuario = u;
      _notificar();
    });
  }

  final CuentaRepository _repository;
  late final StreamSubscription<Usuario?> _suscripcion;
  bool _cerrado = false;

  Usuario? usuario;
  String? error;

  Future<void> registrar(String correo, String clave) {
    return _ejecutar(() => _repository.registrar(correo.trim(), clave));
  }

  Future<void> iniciar(String correo, String clave) {
    return _ejecutar(() => _repository.iniciar(correo.trim(), clave));
  }

  Future<void> salir() => _ejecutar(_repository.salir);

  Future<void> _ejecutar(Future<void> Function() accion) async {
    error = null;
    _notificar();
    try {
      await accion();
    } on DatosException catch (e) {
      error = _mensajeDe(e.codigo);
      _notificar();
    }
  }

  String _mensajeDe(String codigo) {
    switch (codigo) {
      case 'email-already-in-use':
        return 'Ese correo ya tiene una cuenta';
      case 'weak-password':
        return 'La contraseña es muy corta: usa al menos 6 caracteres';
      case 'invalid-email':
        return 'El correo no tiene un formato válido';
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos';
      case 'network-request-failed':
        return 'Sin conexión: revisa tu internet';
      default:
        return 'Error: $codigo';
    }
  }

  void _notificar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    _suscripcion.cancel();
    super.dispose();
  }
}
