class MidtransTopupIntent {
  MidtransTopupIntent({
    required this.orderId,
    required this.snapToken,
    required this.redirectUrl,
  });

  final String orderId;
  final String snapToken;
  final String redirectUrl;

  factory MidtransTopupIntent.fromMap(Map<String, dynamic> map) {
    return MidtransTopupIntent(
      orderId: _readString(
            map,
            const ['order_id', 'orderId', 'order'],
          ) ??
          '',
      snapToken: _readString(
            map,
            const ['snap_token', 'snapToken', 'token'],
          ) ??
          '',
      redirectUrl: _readString(
            map,
            const ['redirect_url', 'redirectUrl', 'url'],
          ) ??
          '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'order_id': orderId,
      'snap_token': snapToken,
      'redirect_url': redirectUrl,
    };
  }
}

class MidtransPaymentStatus {
  MidtransPaymentStatus({
    required this.orderId,
    required this.status,
    required this.amount,
    required this.userId,
    this.updatedAt,
  });

  final String orderId;
  final String status;
  final double amount;
  final String userId;
  final DateTime? updatedAt;

  factory MidtransPaymentStatus.fromMap(Map<String, dynamic> map) {
    return MidtransPaymentStatus(
      orderId:
          _readString(map, const ['order_id', 'orderId', 'order']) ?? '',
      status: (_readString(
            map,
            const ['status', 'transaction_status', 'state'],
          ) ??
          '')
          .toUpperCase(),
      amount: _readDouble(
        map,
        const ['amount', 'gross_amount', 'nominal', 'value'],
      ),
      userId:
          _readString(map, const ['user_id', 'userId', 'uid']) ?? '',
      updatedAt: _readDate(
        map,
        const ['updated_at', 'updatedAt', 'timestamp', 'time'],
      ),
    );
  }
}

class MidtransWithdrawResult {
  MidtransWithdrawResult({
    required this.orderId,
    required this.status,
    this.rawResponse,
  });

  final String orderId;
  final String status;
  final Map<String, dynamic>? rawResponse;

  factory MidtransWithdrawResult.fromMap(Map<String, dynamic> map) {
    return MidtransWithdrawResult(
      orderId:
          _readString(map, const ['order_id', 'orderId', 'withdraw_id']) ?? '',
      status:
          (_readString(map, const ['status', 'state']) ?? 'PENDING')
              .toUpperCase(),
      rawResponse: map,
    );
  }
}

String? _readString(Map<String, dynamic> source, List<String> keys) {
  for (final key in keys) {
    if (!source.containsKey(key)) continue;
    final value = source[key];
    if (value == null) continue;
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) return trimmed;
    } else if (value is num || value is bool) {
      return value.toString();
    }
  }
  return null;
}

double _readDouble(Map<String, dynamic> source, List<String> keys) {
  for (final key in keys) {
    if (!source.containsKey(key)) continue;
    final value = source[key];
    if (value == null) continue;
    if (value is num) return value.toDouble();
    if (value is String) {
      final sanitized = value.replaceAll(RegExp(r'[^0-9.,-]'), '');
      final normalized = sanitized.replaceAll(',', '.');
      final parsed = double.tryParse(normalized);
      if (parsed != null) return parsed;
    }
  }
  return 0;
}

DateTime? _readDate(Map<String, dynamic> source, List<String> keys) {
  for (final key in keys) {
    if (!source.containsKey(key)) continue;
    final value = source[key];
    if (value == null) continue;
    if (value is DateTime) return value;
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }
  }
  return null;
}
