import 'package:flutter/material.dart';
import 'package:mollar_tpv/core/design_system/organisms/mollar_summary_card.dart';
import 'package:mollar_tpv/core/design_system/previews/app_preview.dart';

@AppPreview()
Widget mollarSummaryCardPreview() => SizedBox(
      width: 350,
      child: MollarSummaryCard(
        subtotal: '€19.91',
        taxLines: const [
          (label: 'IVA (21%)', amount: '€2.39'),
        ],
        total: '€22.30',
        actionLabel: 'FINALIZAR VENTA',
        onAction: () {},
      ),
    );

@AppPreview()
Widget mollarSummaryCardMultiTax() => SizedBox(
      width: 350,
      child: MollarSummaryCard(
        subtotal: '€85.00',
        taxLines: const [
          (label: 'IVA 21%', amount: '€12.60'),
          (label: 'IVA 10%', amount: '€2.50'),
        ],
        total: '€100.10',
        actionLabel: 'COBRAR',
        onAction: () {},
      ),
    );
