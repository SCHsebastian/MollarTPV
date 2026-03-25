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

  // Parse header row — first column is "key", rest are locale codes.
  final header = rows.first.map((e) => e.toString()).toList();
  if (header.length < 2 || header[0] != 'key') {
    stderr.writeln('Error: CSV header must start with "key"');
    exit(1);
  }

  final locales = header.sublist(1);
  final placeholderPattern = RegExp(r'\{(\w+)\}');

  for (final locale in locales) {
    final colIndex = header.indexOf(locale);
    final arb = <String, dynamic>{'@@locale': locale};
    final seenKeys = <String>{};

    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.length <= colIndex) continue;

      final key = row[0].toString().trim();
      final value = row[colIndex].toString();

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
    final arbFile = File('l10n/app_$locale.arb');
    arbFile.writeAsStringSync('${encoder.convert(arb)}\n');

    stdout.writeln('Generated ${seenKeys.length} keys to l10n/app_$locale.arb');
  }
}
