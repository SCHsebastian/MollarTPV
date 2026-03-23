import 'package:flutter/material.dart';
import 'package:mollar_tpv/core/design_system/molecules/mollar_order_line_item.dart';
import 'package:mollar_tpv/core/design_system/previews/app_preview.dart';

@AppPreview()
Widget mollarOrderLineItemPreview() => const SizedBox(
      width: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MollarOrderLineItem(
            title: 'Tapa de Jamón Ibérico',
            subtitle: 'Cocina • Mesa 04',
            price: '€8.90',
            quantity: 2,
            icon: Icons.restaurant_menu,
          ),
          MollarOrderLineItem(
            title: 'Copa de Albariño',
            subtitle: 'Bar • Mesa 04',
            price: '€4.50',
            quantity: 1,
            icon: Icons.wine_bar,
          ),
        ],
      ),
    );
