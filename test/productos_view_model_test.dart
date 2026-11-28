import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mvvm_app/data/repositories/datos_exception.dart';
import 'package:mvvm_app/data/repositories/productos_repository.dart';
import 'package:mvvm_app/domain/models/producto.dart';
import 'package:mvvm_app/ui/productos/view_models/productos_view_model.dart';

class RepositorioFalso implements ProductosRepository {
  final lista = StreamController<List<Producto>>();
  final agregados = <(String, int)>[];
  DatosException? fallo;

  @override
  Stream<List<Producto>> observar() => lista.stream;

  @override
  Future<void> agregar(String nombre, int precio) async {
    if (fallo != null) throw fallo!;
    agregados.add((nombre, precio));
  }

  @override
  Future<void> cambiarDisponible(String id, bool disponible) async {
    if (fallo != null) throw fallo!;
  }

  @override
  Future<void> borrar(String id) async {
    if (fallo != null) throw fallo!;
  }
}

Future<void> esperar() => Future<void>.delayed(Duration.zero);

void main() {
  late RepositorioFalso repo;
  late ProductosViewModel vm;

  setUp(() {
    repo = RepositorioFalso();
    vm = ProductosViewModel(repo);
  });

  tearDown(() => vm.dispose());

  test('empieza cargando y muestra la lista cuando llega', () async {
    expect(vm.productos, isNull);
    repo.lista.add(const [
      Producto(id: '1', nombre: 'Panela', precio: 3500, disponible: true),
    ]);
    await esperar();
    expect(vm.productos!.single.nombre, 'Panela');
  });

  test('rechaza un precio que no es mayor que cero', () async {
    expect(vm.agregar('Papa criolla', '0'), isFalse);
    expect(vm.agregar('Papa criolla', 'abc'), isFalse);
    expect(vm.agregar('  ', '2000'), isFalse);
    expect(vm.error, 'Escribe un nombre y un precio mayor que cero');
    await esperar();
    expect(repo.agregados, isEmpty);
  });

  test('agrega un producto valido y limpia el error', () async {
    vm.agregar('Papa criolla', 'x');
    expect(vm.agregar(' Papa criolla ', '2500'), isTrue);
    await esperar();
    expect(repo.agregados.single, ('Papa criolla', 2500));
    expect(vm.error, isNull);
  });

  test('traduce permission-denied a un mensaje para el usuario', () async {
    repo.fallo = const DatosException('permission-denied');
    await vm.borrar('1');
    expect(vm.error, 'Inicia sesión para guardar cambios');
  });

  test('otros errores muestran su codigo', () async {
    repo.fallo = const DatosException('unavailable');
    await vm.cambiarDisponible('1', false);
    expect(vm.error, 'Error: unavailable');
  });

  test('un error al leer deja la lista vacia y avisa', () async {
    repo.lista.addError('boom');
    await esperar();
    expect(vm.productos, isEmpty);
    expect(vm.error, 'No se pudo leer los productos');
  });
}
