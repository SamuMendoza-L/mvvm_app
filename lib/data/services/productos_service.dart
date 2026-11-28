import 'package:cloud_firestore/cloud_firestore.dart';

class ProductosService {
  final _coleccion = FirebaseFirestore.instance.collection('productos');

  Stream<QuerySnapshot<Map<String, dynamic>>> observar() {
    return _coleccion.snapshots();
  }

  Future<void> agregar(Map<String, dynamic> datos) => _coleccion.add(datos);

  Future<void> actualizar(String id, Map<String, dynamic> datos) {
    return _coleccion.doc(id).update(datos);
  }

  Future<void> borrar(String id) => _coleccion.doc(id).delete();
}
