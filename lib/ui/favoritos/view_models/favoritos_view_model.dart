import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mvvm_app/data/repositories/cuenta_repository.dart';
import 'package:mvvm_app/data/repositories/datos_exception.dart';
import 'package:mvvm_app/data/repositories/favoritos_repository.dart';
import 'package:mvvm_app/data/repositories/productos_repository.dart';
import 'package:mvvm_app/domain/models/producto.dart';
import 'package:mvvm_app/domain/models/usuario.dart';

class FavoritosViewModel extends ChangeNotifier {
  FavoritosViewModel(
    this._cuentaRepository,
    this._productosRepository,
    this._favoritosRepository,
  ) {
    _suscripcionProductos = _productosRepository.observar().listen(
      (lista) {
        productos = lista;
        _notificar();
      },
      onError: (Object error) {
        productos = const [];
        this.error = 'No se pudieron cargar los productos: $error';
        _notificar();
      },
    );
    _suscripcionSesion = _cuentaRepository.sesion().listen(
      _cambiarUsuario,
      onError: (Object error) {
        sesionLista = true;
        this.error = 'No se pudo verificar la sesión: $error';
        _notificar();
      },
    );
  }

  final CuentaRepository _cuentaRepository;
  final ProductosRepository _productosRepository;
  final FavoritosRepository _favoritosRepository;
  late final StreamSubscription<List<Producto>> _suscripcionProductos;
  late final StreamSubscription<Usuario?> _suscripcionSesion;
  StreamSubscription<Set<String>>? _suscripcionFavoritos;
  final Set<String> _idsFavoritos = {};
  final Set<String> _pendientes = {};

  List<Producto>? productos;
  String? error;
  String? _uid;
  bool sesionLista = false;
  bool _cerrado = false;
  int _generacionUsuario = 0;

  bool get autenticado => _uid != null;

  List<Producto>? get favoritos {
    final lista = productos;
    if (lista == null) return null;
    return [
      for (final producto in lista)
        if (esFavorito(producto.id)) producto,
    ];
  }

  bool esFavorito(String productoId) => _idsFavoritos.contains(productoId);

  bool estaActualizando(String productoId) => _pendientes.contains(productoId);

  void _cambiarUsuario(Usuario? usuario) {
    final uid = usuario?.uid;
    final generacion = ++_generacionUsuario;
    final anterior = _suscripcionFavoritos;
    _suscripcionFavoritos = null;
    if (anterior != null) unawaited(anterior.cancel());

    _uid = uid;
    sesionLista = true;
    _idsFavoritos.clear();
    _pendientes.clear();
    error = null;

    if (uid != null) {
      _suscripcionFavoritos = _favoritosRepository
          .observar(uid)
          .listen(
            (ids) {
              if (generacion != _generacionUsuario) return;
              _idsFavoritos
                ..clear()
                ..addAll(ids);
              _notificar();
            },
            onError: (Object error) {
              if (generacion != _generacionUsuario) return;
              this.error = 'No se pudieron cargar los favoritos: $error';
              _notificar();
            },
          );
    }
    _notificar();
  }

  Future<void> alternar(Producto producto) async {
    final uid = _uid;
    if (uid == null) {
      error = 'Inicia sesión para guardar y consultar favoritos';
      _notificar();
      return;
    }
    if (!_pendientes.add(producto.id)) return;

    final generacion = _generacionUsuario;
    final eraFavorito = _idsFavoritos.contains(producto.id);
    final nuevoEstado = !eraFavorito;
    if (nuevoEstado) {
      _idsFavoritos.add(producto.id);
    } else {
      _idsFavoritos.remove(producto.id);
    }
    error = null;
    _notificar();

    try {
      await _favoritosRepository.establecer(uid, producto.id, nuevoEstado);
    } on DatosException catch (e) {
      if (generacion == _generacionUsuario) {
        if (eraFavorito) {
          _idsFavoritos.add(producto.id);
        } else {
          _idsFavoritos.remove(producto.id);
        }
        error = e.codigo == 'permission-denied'
            ? 'No tienes permiso para cambiar favoritos; revisa las reglas de Firestore'
            : 'No se pudo actualizar el favorito: ${e.codigo}';
      }
    } finally {
      if (generacion == _generacionUsuario) {
        _pendientes.remove(producto.id);
        _notificar();
      }
    }
  }

  void _notificar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    unawaited(_suscripcionProductos.cancel());
    unawaited(_suscripcionSesion.cancel());
    final favoritos = _suscripcionFavoritos;
    if (favoritos != null) unawaited(favoritos.cancel());
    super.dispose();
  }
}
