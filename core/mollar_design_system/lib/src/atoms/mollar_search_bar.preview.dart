import 'package:flutter/material.dart';
import 'package:mollar_design_system/src/atoms/mollar_search_bar.dart';
import 'package:mollar_design_system/src/previews/app_preview.dart';

@AppPreview()
Widget mollarSearchBarPreview() => const Padding(
      padding: EdgeInsets.all(16),
      child: MollarSearchBar(hint: 'Buscar producto o SKU...'),
    );
