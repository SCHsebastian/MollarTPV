import 'package:flutter/material.dart';
import 'package:mollar_tpv/core/design_system/atoms/mollar_button.dart';
import 'package:mollar_tpv/core/design_system/previews/app_preview.dart';

@AppPreview()
Widget mollarButtonPrimary() => Padding(
      padding: const EdgeInsets.all(16),
      child: MollarButton(
        label: 'COBRAR TOTAL',
        onPressed: () {},
      ),
    );

@AppPreview()
Widget mollarButtonPrimaryDisabled() => const Padding(
      padding: EdgeInsets.all(16),
      child: MollarButton(
        label: 'PROCESANDO...',
        onPressed: null,
      ),
    );

@AppPreview()
Widget mollarButtonTonal() => Padding(
      padding: const EdgeInsets.all(16),
      child: MollarButton(
        label: 'NUEVO PRODUCTO',
        onPressed: () {},
        variant: MollarButtonVariant.tonal,
        icon: Icons.add,
      ),
    );

@AppPreview()
Widget mollarButtonOutlined() => Padding(
      padding: const EdgeInsets.all(16),
      child: MollarButton(
        label: 'IMPRIMIR TICKET',
        onPressed: () {},
        variant: MollarButtonVariant.outlined,
        icon: Icons.print,
      ),
    );
