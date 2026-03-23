import 'package:flutter/material.dart';
import 'package:mollar_design_system/src/molecules/mollar_product_card.dart';
import 'package:mollar_design_system/src/previews/app_preview.dart';

@AppPreview()
Widget mollarProductCardPreview() => SizedBox(
      width: 200,
      child: MollarProductCard(
        title: 'Aceite de Oliva Extra',
        subtitle: 'Picual • 500ml',
        price: '€12.50',
        image: const Icon(
          Icons.local_dining,
          size: 48,
          color: Colors.green,
        ),
        onTap: () {},
      ),
    );
