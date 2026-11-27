import 'package:flutter/material.dart';

import '../../domain/validaciones.dart';
import '../theme/colores.dart';
import 'campo_texto.dart';

/// Diálogo para modificar nombre y correo. [alGuardar] devuelve un mensaje de
/// error (se muestra dentro del diálogo) o null si todo salió bien, y entonces
/// el diálogo se cierra.
Future<void> mostrarDialogoDatosUsuario(
  BuildContext context, {
  required String titulo,
  required String nombreInicial,
  required String correoInicial,
  required Future<String?> Function(String nombre, String correo) alGuardar,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _DialogoDatos(
      titulo: titulo,
      nombreInicial: nombreInicial,
      correoInicial: correoInicial,
      alGuardar: alGuardar,
    ),
  );
}

class _DialogoDatos extends StatefulWidget {
  final String titulo;
  final String nombreInicial;
  final String correoInicial;
  final Future<String?> Function(String nombre, String correo) alGuardar;

  const _DialogoDatos({
    required this.titulo,
    required this.nombreInicial,
    required this.correoInicial,
    required this.alGuardar,
  });

  @override
  State<_DialogoDatos> createState() => _DialogoDatosState();
}

class _DialogoDatosState extends State<_DialogoDatos> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _correo;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nombre = TextEditingController(text: widget.nombreInicial);
    _correo = TextEditingController(text: widget.correoInicial);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _guardando = true;
      _error = null;
    });
    final error = await widget.alGuardar(_nombre.text, _correo.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _guardando = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colores.blanco,
      title: Text(
        widget.titulo,
        style: const TextStyle(
          color: Colores.marino,
          fontWeight: FontWeight.w800,
          fontSize: 18,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CampoTexto(
                key: const Key('datos_nombre'),
                controller: _nombre,
                etiqueta: 'Nombre',
                accion: TextInputAction.next,
                validator: Validaciones.nombre,
              ),
              const SizedBox(height: 12),
              CampoTexto(
                key: const Key('datos_correo'),
                controller: _correo,
                etiqueta: 'Correo',
                tipo: TextInputType.emailAddress,
                accion: TextInputAction.done,
                validator: Validaciones.correo,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  key: const Key('datos_error'),
                  style: const TextStyle(
                    color: Color(0xFFC4442B),
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _guardando ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('datos_guardar'),
          onPressed: _guardando ? null : _guardar,
          style: FilledButton.styleFrom(backgroundColor: Colores.marino),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
