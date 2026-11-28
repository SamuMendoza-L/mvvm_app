import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mvvm_app/data/repositories/datos_exception.dart';
import 'package:mvvm_app/data/repositories/productos_repository.dart';
import 'package:mvvm_app/domain/models/producto.dart';

class ProductosViewModel extends ChangeNotifier {
  ProductosViewModel(this._repository) {
    _suscripcion = _repository.observar().listen(
      (lista) {
        productos = lista;
        _notificar();
      },
      onError: (_) {
        productos = const [];
        error = 'No se pudo leer los productos';
        _notificar();
      },
    );
  }

  final ProductosRepository _repository;
  late final StreamSubscription<List<Producto>> _suscripcion;
  bool _cerrado = false;

  List<Producto>? productos;
  String? error;

  bool agregar(String nombre, String precio) {
    final valor = int.tryParse(precio);
    if (nombre.trim().isEmpty || valor == null || valor <= 0) {
      error = 'Escribe un nombre y un precio mayor que cero';
      _notificar();
      return false;
    }
    unawaited(_ejecutar(() => _repository.agregar(nombre.trim(), valor)));
    return true;
  }

  Future<void> cambiarDisponible(String id, bool disponible) {
    return _ejecutar(() => _repository.cambiarDisponible(id, disponible));
  }

  Future<void> borrar(String id) => _ejecutar(() => _repository.borrar(id));

  Future<void> _ejecutar(Future<void> Function() accion) async {
    error = null;
    _notificar();
    try {
      await accion();
    } on DatosException catch (e) {
      error = e.codigo == 'permission-denied'
          ? 'Inicia sesión para guardar cambios'
          : 'Error: ${e.codigo}';
      _notificar();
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
