import 'package:flutter/material.dart';
import 'package:mollar_design_system/src/atoms/mollar_currency_field.dart';
import 'package:mollar_design_system/src/previews/app_preview.dart';

@AppPreview()
Widget mollarCurrencyFieldPreview() => const Padding(
      padding: EdgeInsets.all(16),
      child: SizedBox(
        width: 200,
        child: MollarCurrencyField(label: 'Precio Unitario', value: '4.50'),
      ),
    );

@AppPreview()
Widget mollarCurrencyFieldError() => const Padding(
      padding: EdgeInsets.all(16),
      child: SizedBox(
        width: 200,
        child: MollarCurrencyField(
          label: 'Precio Unitario',
          value: '0',
          errorText: 'El precio no puede ser 0.',
        ),
      ),
    );
