import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mvvm_app/data/repositories/cuenta_repository.dart';
import 'package:mvvm_app/data/repositories/datos_exception.dart';
import 'package:mvvm_app/data/repositories/favoritos_repository.dart';
import 'package:mvvm_app/data/repositories/productos_repository.dart';
import 'package:mvvm_app/domain/models/producto.dart';
import 'package:mvvm_app/domain/models/usuario.dart';
import 'package:mvvm_app/ui/favoritos/view_models/favoritos_view_model.dart';

class CuentaFalsa implements CuentaRepository {
  final sesionControl = StreamController<Usuario?>.broadcast();

  @override
  Stream<Usuario?> sesion() => sesionControl.stream;

  @override
  Future<void> iniciar(String correo, String clave) async {}

  @override
  Future<void> registrar(String correo, String clave) async {}

  @override
  Future<void> salir() async {}
}

class ProductosFalsos implements ProductosRepository {
  final productosControl = StreamController<List<Producto>>.broadcast();

  @override
  Stream<List<Producto>> observar() => productosControl.stream;

  @override
  Future<void> agregar(String nombre, int precio) async {}

  @override
  Future<void> cambiarDisponible(String id, bool disponible) async {}

  @override
  Future<void> borrar(String id) async {}
}

class FavoritosFalsos implements FavoritosRepository {
  final controles = <String, StreamController<Set<String>>>{};
  final cambios = <(String, String, bool)>[];
  DatosException? fallo;

  StreamController<Set<String>> _control(String uid) {
    return controles.putIfAbsent(
      uid,
      () => StreamController<Set<String>>.broadcast(),
    );
  }

  @override
  Stream<Set<String>> observar(String uid) => _control(uid).stream;

  @override
  Future<void> establecer(String uid, String productoId, bool favorito) async {
    if (fallo != null) throw fallo!;
    cambios.add((uid, productoId, favorito));
  }
}

Future<void> esperar() => Future<void>.delayed(Duration.zero);

void main() {
  late CuentaFalsa cuenta;
  late ProductosFalsos productos;
  late FavoritosFalsos favoritos;
  late FavoritosViewModel viewModel;

  setUp(() {
    cuenta = CuentaFalsa();
    productos = ProductosFalsos();
    favoritos = FavoritosFalsos();
    viewModel = FavoritosViewModel(cuenta, productos, favoritos);
  });

  tearDown(() async {
    viewModel.dispose();
    await esperar();
    await cuenta.sesionControl.close();
    await productos.productosControl.close();
    for (final control in favoritos.controles.values) {
      await control.close();
    }
  });

  test(
    'quitar un favorito lo elimina inmediatamente y persiste por usuario',
    () async {
      const producto = Producto(
        id: 'producto-1',
        nombre: 'Papa criolla',
        precio: 2500,
        disponible: true,
      );
      cuenta.sesionControl.add(
        const Usuario(uid: 'usuario-1', correo: 'a@b.co'),
      );
      productos.productosControl.add(const [producto]);
      await esperar();
      favoritos.controles['usuario-1']!.add({'producto-1'});
      await esperar();

      expect(viewModel.favoritos, [producto]);

      final actualizacion = viewModel.alternar(producto);
      expect(viewModel.favoritos, isEmpty);
      await actualizacion;

      expect(favoritos.cambios, [('usuario-1', 'producto-1', false)]);
    },
  );

  test('no permite guardar favoritos sin iniciar sesión', () async {
    const producto = Producto(
      id: 'producto-1',
      nombre: 'Papa criolla',
      precio: 2500,
      disponible: true,
    );
    cuenta.sesionControl.add(null);
    productos.productosControl.add(const [producto]);
    await esperar();

    await viewModel.alternar(producto);

    expect(favoritos.cambios, isEmpty);
    expect(viewModel.error, 'Inicia sesión para guardar y consultar favoritos');
  });

  test(
    'revierte el cambio optimista si Firestore rechaza la escritura',
    () async {
      const producto = Producto(
        id: 'producto-1',
        nombre: 'Papa criolla',
        precio: 2500,
        disponible: true,
      );
      cuenta.sesionControl.add(
        const Usuario(uid: 'usuario-1', correo: 'a@b.co'),
      );
      productos.productosControl.add(const [producto]);
      await esperar();
      favoritos.controles['usuario-1']!.add({'producto-1'});
      await esperar();
      favoritos.fallo = const DatosException('permission-denied');

      await viewModel.alternar(producto);

      expect(viewModel.favoritos, [producto]);
      expect(viewModel.error, contains('reglas de Firestore'));
    },
  );
}
