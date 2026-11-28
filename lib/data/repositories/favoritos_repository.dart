import 'package:mvvm_app/data/repositories/datos_exception.dart';
import 'package:mvvm_app/data/services/favoritos_service.dart';

class FavoritosRepository {
  FavoritosRepository(this._service);

  final FavoritosService _service;

  Stream<Set<String>> observar(String uid) {
    return _service
        .observar(uid)
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());
  }

  Future<void> establecer(String uid, String productoId, bool favorito) {
    return proteger(() => _service.establecer(uid, productoId, favorito));
  }
}
