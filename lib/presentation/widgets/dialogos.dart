import 'package:flutter/material.dart';

import '../theme/colores.dart';
import 'campo_texto.dart';

const _rojo = Color(0xFFC4442B);

/// Pide confirmación antes de una acción delicada (eliminar, archivar...).
/// Devuelve true solo si la persona confirma.
Future<bool> confirmarAccion(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  String confirmar = 'Eliminar',
  bool destructiva = true,
}) async {
  final resultado = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colores.blanco,
      title: Text(
        titulo,
        style: const TextStyle(
          color: Colores.marino,
          fontWeight: FontWeight.w800,
          fontSize: 18,
        ),
      ),
      content: Text(
        mensaje,
        style: const TextStyle(color: Colores.marino, fontSize: 14),
      ),
      actions: [
        TextButton(
          key: const Key('dialogo_cancelar'),
          onPressed: () => Navigator.of(ctx).pop(false),
          style: TextButton.styleFrom(foregroundColor: Colores.textoSuave),
          child: const Text('Cancelar'),
        ),
        TextButton(
          key: const Key('dialogo_confirmar'),
          onPressed: () => Navigator.of(ctx).pop(true),
          style: TextButton.styleFrom(
            foregroundColor: destructiva ? _rojo : Colores.marino,
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
          ),
          child: Text(confirmar),
        ),
      ],
    ),
  );
  return resultado ?? false;
}

/// Pide un texto corto (nombre de un paso, contraseña...). Devuelve el texto
/// sin espacios sobrantes, o null si se cancela.
Future<String?> pedirTexto(
  BuildContext context, {
  required String titulo,
  required String etiqueta,
  String inicial = '',
  String? Function(String?)? validator,
  String botonGuardar = 'Guardar',
  bool oculto = false,
  String? mensaje,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _DialogoTexto(
      titulo: titulo,
      etiqueta: etiqueta,
      inicial: inicial,
      validator: validator,
      botonGuardar: botonGuardar,
      oculto: oculto,
      mensaje: mensaje,
    ),
  );
}

class _DialogoTexto extends StatefulWidget {
  final String titulo;
  final String etiqueta;
  final String inicial;
  final String? Function(String?)? validator;
  final String botonGuardar;
  final bool oculto;
  final String? mensaje;

  const _DialogoTexto({
    required this.titulo,
    required this.etiqueta,
    required this.inicial,
    required this.validator,
    required this.botonGuardar,
    required this.oculto,
    required this.mensaje,
  });

  @override
  State<_DialogoTexto> createState() => _DialogoTextoState();
}

class _DialogoTextoState extends State<_DialogoTexto> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _texto = TextEditingController(
    text: widget.inicial,
  );

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(_texto.text.trim());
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
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.mensaje != null) ...[
              Text(
                widget.mensaje!,
                style: const TextStyle(color: Colores.marino, fontSize: 14),
              ),
              const SizedBox(height: 12),
            ],
            CampoTexto(
              key: const Key('dialogo_campo'),
              controller: _texto,
              etiqueta: widget.etiqueta,
              oculto: widget.oculto,
              validator: widget.validator,
              accion: TextInputAction.done,
              onSubmitted: (_) => _guardar(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('dialogo_cancelar'),
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(foregroundColor: Colores.textoSuave),
          child: const Text('Cancelar'),
        ),
        TextButton(
          key: const Key('dialogo_guardar'),
          onPressed: _guardar,
          style: TextButton.styleFrom(
            foregroundColor: Colores.coral,
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
          ),
          child: Text(widget.botonGuardar),
        ),
      ],
    );
  }
}
