import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;

  Stream<User?> sesion() => _auth.authStateChanges();

  Future<void> registrar(String correo, String clave) {
    return _auth.createUserWithEmailAndPassword(email: correo, password: clave);
  }

  Future<void> iniciar(String correo, String clave) {
    return _auth.signInWithEmailAndPassword(email: correo, password: clave);
  }

  Future<void> salir() => _auth.signOut();
}
