class Producto {
  const Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.disponible,
    this.pendiente = false,
  });

  final String id;
  final String nombre;
  final int precio;
  final bool disponible;
  final bool pendiente;
}
