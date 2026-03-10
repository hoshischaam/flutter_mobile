class Voucher {
  final String id;
  final String kodeVoucher;
  final double nilai;
  final String description;
  final DateTime? expiredAt;

  Voucher({
    required this.id,
    required this.kodeVoucher,
    required this.nilai,
    required this.description,
    this.expiredAt,
  });

  factory Voucher.fromMap(Map<String, dynamic> map) {
    return Voucher(
      id: _readString(map, ['id', 'voucher_id']) ?? '',
      kodeVoucher:
          _readString(map, ['kode_voucher', 'voucherCode', 'code']) ?? '',
      nilai: _readDouble(map, ['nilai', 'amount', 'nominal']) ?? 0,
      description: _readString(map, ['deskripsi', 'description', 'desc']) ?? '',
      expiredAt: _readDateTime(map, [
        'tanggal_kadaluarsa',
        'expired_at',
        'expires_at',
      ]),
    );
  }

  static String? _readString(Map<String, dynamic> source, List<String> keys) {
    for (final key in keys) {
      if (!source.containsKey(key)) continue;
      final value = source[key];
      if (value == null) continue;
      final text = value.toString().trim();
      if (text.isEmpty || text.toLowerCase() == 'null') continue;
      return text;
    }
    return null;
  }

  static double? _readDouble(Map<String, dynamic> source, List<String> keys) {
    for (final key in keys) {
      if (!source.containsKey(key)) continue;
      final value = source[key];
      if (value == null) continue;
      if (value is num) {
        return value.toDouble();
      }
      if (value is String) {
        final sanitized = value
            .replaceAll(RegExp(r'[^0-9,.-]'), '')
            .replaceAll(',', '.');
        final parsed = double.tryParse(sanitized);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static DateTime? _readDateTime(
    Map<String, dynamic> source,
    List<String> keys,
  ) {
    for (final key in keys) {
      if (!source.containsKey(key)) continue;
      final value = source[key];
      if (value == null) continue;
      if (value is DateTime) return value;
      if (value is String && value.trim().isNotEmpty) {
        final parsed = DateTime.tryParse(value);
        if (parsed != null) return parsed;
      }
      if (value is num) {
        return DateTime.fromMillisecondsSinceEpoch(
          value.toInt() * (value < 1e12 ? 1000 : 1),
        );
      }
    }
    return null;
  }
}
