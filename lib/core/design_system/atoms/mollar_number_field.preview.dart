import 'package:flutter/material.dart';
import 'package:mollar_tpv/core/design_system/atoms/mollar_number_field.dart';
import 'package:mollar_tpv/core/design_system/previews/app_preview.dart';

@AppPreview()
Widget mollarNumberFieldPreview() => const Padding(
      padding: EdgeInsets.all(16),
      child: SizedBox(
        width: 150,
        child: MollarNumberField(label: 'Cantidad', value: '12'),
      ),
    );

@AppPreview()
Widget mollarNumberFieldError() => const Padding(
      padding: EdgeInsets.all(16),
      child: SizedBox(
        width: 150,
        child: MollarNumberField(
          label: 'Cantidad',
          value: '99',
          errorText: 'Stock insuficiente. Solo quedan 3.',
        ),
      ),
    );
