import 'package:meta/meta.dart';

/// A Spanish province with its INE two-digit code.
///
/// Unlike [SpanishTaxId], this uses nullable returns (not Either) because
/// it represents a finite lookup set, not parsed user input.
@immutable
class Province {
  const Province._(this.code, this.name);

  /// Two-digit INE code ("01" – "52").
  final String code;

  /// Official province name.
  final String name;

  /// All 52 Spanish provinces sorted alphabetically by name.
  static const List<Province> values = [
    Province._('15', 'A Coruña'),
    Province._('01', 'Álava'),
    Province._('02', 'Albacete'),
    Province._('03', 'Alicante'),
    Province._('04', 'Almería'),
    Province._('33', 'Asturias'),
    Province._('05', 'Ávila'),
    Province._('06', 'Badajoz'),
    Province._('08', 'Barcelona'),
    Province._('48', 'Bizkaia'),
    Province._('09', 'Burgos'),
    Province._('10', 'Cáceres'),
    Province._('11', 'Cádiz'),
    Province._('39', 'Cantabria'),
    Province._('12', 'Castellón'),
    Province._('51', 'Ceuta'),
    Province._('13', 'Ciudad Real'),
    Province._('14', 'Córdoba'),
    Province._('16', 'Cuenca'),
    Province._('20', 'Gipuzkoa'),
    Province._('17', 'Girona'),
    Province._('18', 'Granada'),
    Province._('19', 'Guadalajara'),
    Province._('21', 'Huelva'),
    Province._('22', 'Huesca'),
    Province._('07', 'Illes Balears'),
    Province._('23', 'Jaén'),
    Province._('26', 'La Rioja'),
    Province._('35', 'Las Palmas'),
    Province._('24', 'León'),
    Province._('25', 'Lleida'),
    Province._('27', 'Lugo'),
    Province._('28', 'Madrid'),
    Province._('29', 'Málaga'),
    Province._('52', 'Melilla'),
    Province._('30', 'Murcia'),
    Province._('31', 'Navarra'),
    Province._('32', 'Ourense'),
    Province._('34', 'Palencia'),
    Province._('36', 'Pontevedra'),
    Province._('37', 'Salamanca'),
    Province._('38', 'Santa Cruz de Tenerife'),
    Province._('40', 'Segovia'),
    Province._('41', 'Sevilla'),
    Province._('42', 'Soria'),
    Province._('43', 'Tarragona'),
    Province._('44', 'Teruel'),
    Province._('45', 'Toledo'),
    Province._('46', 'Valencia'),
    Province._('47', 'Valladolid'),
    Province._('49', 'Zamora'),
    Province._('50', 'Zaragoza'),
  ];

  static final Map<String, Province> _byCode = {
    for (final p in values) p.code: p,
  };

  /// Lookup by INE code. Returns null if not found.
  static Province? fromCode(String code) => _byCode[code];

  /// Lookup by name (case-insensitive). For migration from free-text data.
  static Province? fromName(String name) {
    final lower = name.toLowerCase();
    for (final p in values) {
      if (p.name.toLowerCase() == lower) return p;
    }
    return null;
  }

  @override
  bool operator ==(Object other) => other is Province && code == other.code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => '$name ($code)';
}
