// core/mollar_l10n/tools/csv_to_arb.dart
import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';

void main() {
  final csvFile = File('l10n/strings.csv');
  if (!csvFile.existsSync()) {
    stderr.writeln('Error: l10n/strings.csv not found');
    exit(1);
  }

  final csvString = csvFile.readAsStringSync();
  final rows = const CsvToListConverter().convert(csvString, eol: '\n');

  if (rows.isEmpty) {
    stderr.writeln('Error: CSV is empty');
    exit(1);
  }

  // Skip header row
  final header = rows.first.map((e) => e.toString()).toList();
  if (header.length < 2 || header[0] != 'key' || header[1] != 'es') {
    stderr.writeln('Error: CSV header must be "key,es"');
    exit(1);
  }

  final arb = <String, dynamic>{'@@locale': 'es'};
  final seenKeys = <String>{};
  final placeholderPattern = RegExp(r'\{(\w+)\}');

  for (var i = 1; i < rows.length; i++) {
    final row = rows[i];
    if (row.length < 2) continue;

    final key = row[0].toString().trim();
    final value = row[1].toString();

    if (key.isEmpty) {
      stderr.writeln('Warning: empty key at row ${i + 1}, skipping');
      continue;
    }

    if (seenKeys.contains(key)) {
      stderr.writeln('Error: duplicate key "$key" at row ${i + 1}');
      exit(1);
    }
    seenKeys.add(key);

    arb[key] = value;

    // Detect placeholders like {name}, {count}
    final matches = placeholderPattern.allMatches(value);
    if (matches.isNotEmpty) {
      final placeholders = <String, dynamic>{};
      for (final match in matches) {
        final paramName = match.group(1)!;
        placeholders[paramName] = {'type': 'String'};
      }
      arb['@$key'] = {'placeholders': placeholders};
    }
  }

  final encoder = const JsonEncoder.withIndent('  ');
  final arbFile = File('l10n/app_es.arb');
  arbFile.writeAsStringSync('${encoder.convert(arb)}\n');

  stdout.writeln('Generated ${seenKeys.length} keys to l10n/app_es.arb');
}
