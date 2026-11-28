import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:mvvm_app/data/repositories/cuenta_repository.dart';
import 'package:mvvm_app/data/repositories/favoritos_repository.dart';
import 'package:mvvm_app/data/repositories/productos_repository.dart';
import 'package:mvvm_app/data/services/auth_service.dart';
import 'package:mvvm_app/data/services/favoritos_service.dart';
import 'package:mvvm_app/data/services/productos_service.dart';
import 'package:mvvm_app/firebase_options.dart';
import 'package:mvvm_app/ui/cuenta/view_models/cuenta_view_model.dart';
import 'package:mvvm_app/ui/cuenta/widgets/cuenta_pantalla.dart';
import 'package:mvvm_app/ui/favoritos/view_models/favoritos_view_model.dart';
import 'package:mvvm_app/ui/favoritos/widgets/favoritos_pantalla.dart';
import 'package:mvvm_app/ui/productos/view_models/productos_view_model.dart';
import 'package:mvvm_app/ui/productos/widgets/productos_pantalla.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MaterialApp(
      home: MainApp(
        productos: ProductosRepository(ProductosService()),
        cuenta: CuentaRepository(AuthService()),
        favoritos: FavoritosRepository(FavoritosService()),
      ),
    ),
  );
}

class MainApp extends StatefulWidget {
  const MainApp({
    super.key,
    required this.productos,
    required this.cuenta,
    required this.favoritos,
  });

  final ProductosRepository productos;
  final CuentaRepository cuenta;
  final FavoritosRepository favoritos;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final FavoritosViewModel favoritosViewModel;

  @override
  void initState() {
    super.initState();
    favoritosViewModel = FavoritosViewModel(
      widget.cuenta,
      widget.productos,
      widget.favoritos,
    );
  }

  @override
  void dispose() {
    favoritosViewModel.dispose();
    super.dispose();
  }

  void abrir(BuildContext context, Widget pantalla) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('mvvm_app')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Cuenta'),
            onTap: () => abrir(
              context,
              CuentaPantalla(viewModel: CuentaViewModel(widget.cuenta)),
            ),
          ),
          ListTile(
            title: const Text('Productos en la nube'),
            onTap: () => abrir(
              context,
              ProductosPantalla(
                viewModel: ProductosViewModel(widget.productos),
                favoritosViewModel: favoritosViewModel,
              ),
            ),
          ),
          ListTile(
            title: const Text('Mis favoritos'),
            onTap: () => abrir(
              context,
              FavoritosPantalla(viewModel: favoritosViewModel),
            ),
          ),
        ],
      ),
    );
  }
}
