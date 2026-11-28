import 'package:flutter/material.dart';
import 'package:mvvm_app/domain/models/producto.dart';
import 'package:mvvm_app/ui/favoritos/view_models/favoritos_view_model.dart';

class FavoritosPantalla extends StatelessWidget {
  const FavoritosPantalla({super.key, required this.viewModel});

  final FavoritosViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis favoritos')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final favoritos = viewModel.favoritos;
          return Column(
            children: [
              if (viewModel.error != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    viewModel.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              Expanded(child: _contenido(favoritos)),
            ],
          );
        },
      ),
    );
  }

  Widget _contenido(List<Producto>? favoritos) {
    if (!viewModel.sesionLista ||
        (viewModel.autenticado && favoritos == null)) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!viewModel.autenticado) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Inicia sesión desde Cuenta para guardar y consultar tus favoritos.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (favoritos == null || favoritos.isEmpty) {
      return const Center(child: Text('Aún no tienes productos favoritos'));
    }

    return ListView(
      children: [for (final producto in favoritos) _filaDe(producto)],
    );
  }

  Widget _filaDe(Producto producto) {
    return ListTile(
      title: Text(producto.nombre),
      subtitle: Text('\$${producto.precio}'),
      trailing: IconButton(
        tooltip: 'Quitar de favoritos',
        icon: const Icon(Icons.favorite, color: Colors.red),
        onPressed: viewModel.estaActualizando(producto.id)
            ? null
            : () => viewModel.alternar(producto),
      ),
    );
  }
}
