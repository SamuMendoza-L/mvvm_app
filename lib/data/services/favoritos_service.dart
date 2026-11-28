import 'package:cloud_firestore/cloud_firestore.dart';

class FavoritosService {
  final _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _coleccion(String uid) {
    return _firestore.collection('usuarios').doc(uid).collection('favoritos');
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> observar(String uid) {
    return _coleccion(uid).snapshots();
  }

  Future<void> establecer(String uid, String productoId, bool favorito) async {
    final documento = _coleccion(uid).doc(productoId);
    if (favorito) {
      await documento.set({'creadoEn': FieldValue.serverTimestamp()});
    } else {
      await documento.delete();
    }
  }
}
