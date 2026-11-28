import 'package:flutter/material.dart';
import 'package:mvvm_app/domain/models/producto.dart';
import 'package:mvvm_app/ui/favoritos/view_models/favoritos_view_model.dart';
import 'package:mvvm_app/ui/productos/view_models/productos_view_model.dart';

class ProductosPantalla extends StatefulWidget {
  const ProductosPantalla({
    super.key,
    required this.viewModel,
    required this.favoritosViewModel,
  });

  final ProductosViewModel viewModel;
  final FavoritosViewModel favoritosViewModel;

  @override
  State<ProductosPantalla> createState() => _ProductosPantallaState();
}

class _ProductosPantallaState extends State<ProductosPantalla> {
  final nombre = TextEditingController();
  final precio = TextEditingController();

  ProductosViewModel get vm => widget.viewModel;
  FavoritosViewModel get favoritosVm => widget.favoritosViewModel;

  void agregar() {
    if (vm.agregar(nombre.text, precio.text)) {
      nombre.clear();
      precio.clear();
    }
  }

  @override
  void dispose() {
    nombre.dispose();
    precio.dispose();
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Productos en la nube')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListenableBuilder(
          listenable: Listenable.merge([vm, favoritosVm]),
          builder: (context, _) {
            final lista = vm.productos;
            return Column(
              children: [
                TextField(
                  controller: nombre,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                TextField(
                  controller: precio,
                  decoration: const InputDecoration(labelText: 'Precio'),
                  keyboardType: TextInputType.number,
                ),
                FilledButton(onPressed: agregar, child: const Text('Agregar')),
                if (vm.error != null) Text(vm.error!),
                if (favoritosVm.error != null) Text(favoritosVm.error!),
                Expanded(
                  child: lista == null
                      ? const Center(child: CircularProgressIndicator())
                      : ListView(children: [for (final p in lista) filaDe(p)]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget filaDe(Producto p) {
    return ListTile(
      leading: Switch(
        value: p.disponible,
        onChanged: (v) => vm.cambiarDisponible(p.id, v),
      ),
      title: Text(p.nombre),
      subtitle: Text(
        p.pendiente ? '\$${p.precio} (sin enviar)' : '\$${p.precio}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: favoritosVm.esFavorito(p.id)
                ? 'Quitar de favoritos'
                : 'Agregar a favoritos',
            icon: Icon(
              favoritosVm.esFavorito(p.id)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: favoritosVm.esFavorito(p.id) ? Colors.red : null,
            ),
            onPressed: favoritosVm.estaActualizando(p.id)
                ? null
                : () => favoritosVm.alternar(p),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => vm.borrar(p.id),
          ),
        ],
      ),
    );
  }
}
