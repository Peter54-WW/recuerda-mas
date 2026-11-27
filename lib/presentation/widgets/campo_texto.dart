import 'package:flutter/material.dart';

import '../theme/colores.dart';

/// Campo de formulario con el estilo de las maquetas.
class CampoTexto extends StatelessWidget {
  final TextEditingController controller;
  final String etiqueta;
  final String? pista;
  final String? Function(String?)? validator;
  final bool oculto;
  final TextInputType? tipo;
  final TextInputAction? accion;
  final ValueChanged<String>? onSubmitted;

  /// Líneas visibles (más de una para notas). Se ignora en campos ocultos.
  final int maxLines;

  const CampoTexto({
    super.key,
    required this.controller,
    required this.etiqueta,
    this.pista,
    this.validator,
    this.oculto = false,
    this.tipo,
    this.accion,
    this.onSubmitted,
    this.maxLines = 1,
  });

  OutlineInputBorder _borde([Color color = Colors.transparent]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: 1.5),
      );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: oculto,
      maxLines: oculto ? 1 : maxLines,
      minLines: oculto ? 1 : maxLines.clamp(1, 3),
      keyboardType: tipo,
      textInputAction: accion,
      onFieldSubmitted: onSubmitted,
      validator: validator,
      style: const TextStyle(color: Colores.marino, fontSize: 15),
      decoration: InputDecoration(
        labelText: etiqueta,
        hintText: pista,
        labelStyle: const TextStyle(color: Colores.textoSuave),
        hintStyle: const TextStyle(color: Colores.textoSuave),
        filled: true,
        fillColor: Colores.superficie,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        border: _borde(),
        enabledBorder: _borde(),
        focusedBorder: _borde(Colores.marino),
        errorBorder: _borde(Colores.coral),
        focusedErrorBorder: _borde(Colores.coral),
        errorStyle: const TextStyle(color: Color(0xFFC4442B)),
      ),
    );
  }
}
