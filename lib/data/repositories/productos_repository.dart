import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mvvm_app/data/repositories/datos_exception.dart';
import 'package:mvvm_app/data/services/productos_service.dart';
import 'package:mvvm_app/domain/models/producto.dart';

class ProductosRepository {
  ProductosRepository(this._service);

  final ProductosService _service;

  Stream<List<Producto>> observar() {
    return _service.observar().map(
      (datos) => [for (final doc in datos.docs) _aProducto(doc)],
    );
  }

  Future<void> agregar(String nombre, int precio) {
    return proteger(
      () => _service.agregar({
        'nombre': nombre,
        'precio': precio,
        'disponible': true,
      }),
    );
  }

  Future<void> cambiarDisponible(String id, bool disponible) {
    return proteger(() => _service.actualizar(id, {'disponible': disponible}));
  }

  Future<void> borrar(String id) => proteger(() => _service.borrar(id));

  Producto _aProducto(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    return Producto(
      id: doc.id,
      nombre: d['nombre'] as String,
      precio: d['precio'] as int,
      disponible: d['disponible'] as bool,
      pendiente: doc.metadata.hasPendingWrites,
    );
  }
}
