import 'package:flutter/material.dart';
import 'package:mvvm_app/ui/cuenta/view_models/cuenta_view_model.dart';

class CuentaPantalla extends StatefulWidget {
  const CuentaPantalla({super.key, required this.viewModel});

  final CuentaViewModel viewModel;

  @override
  State<CuentaPantalla> createState() => _CuentaPantallaState();
}

class _CuentaPantallaState extends State<CuentaPantalla> {
  final correo = TextEditingController();
  final clave = TextEditingController();

  CuentaViewModel get vm => widget.viewModel;

  @override
  void dispose() {
    correo.dispose();
    clave.dispose();
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cuenta')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListenableBuilder(
          listenable: vm,
          builder: (context, _) {
            final usuario = vm.usuario;
            if (usuario != null) {
              return Column(
                children: [
                  Text('Sesión iniciada: ${usuario.correo}'),
                  FilledButton(
                    onPressed: vm.salir,
                    child: const Text('Cerrar sesión'),
                  ),
                ],
              );
            }
            return Column(
              children: [
                TextField(
                  controller: correo,
                  decoration: const InputDecoration(labelText: 'Correo'),
                  keyboardType: TextInputType.emailAddress,
                ),
                TextField(
                  controller: clave,
                  decoration: const InputDecoration(labelText: 'Contraseña'),
                  obscureText: true,
                ),
                if (vm.error != null) Text(vm.error!),
                Row(
                  children: [
                    FilledButton(
                      onPressed: () => vm.registrar(correo.text, clave.text),
                      child: const Text('Registrar'),
                    ),
                    TextButton(
                      onPressed: () => vm.iniciar(correo.text, clave.text),
                      child: const Text('Iniciar sesión'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
