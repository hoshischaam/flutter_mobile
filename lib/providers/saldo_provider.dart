import 'package:flutter/material.dart';
import '../models/saldo_model.dart';
import '../models/riwayat_transaksi_model.dart';
import '../models/voucher_model.dart';
import '../models/midtrans_payment_model.dart';
import '../models/bank_account_info.dart';
import 'dart:developer' as developer;
import '../services/api_service.dart';

class SaldoProvider extends ChangeNotifier {
  // --- TAMBAHKAN INI ---
  final ApiService _apiService;

  // --- UBAH CONSTRUCTOR ---
  SaldoProvider(this._apiService);
  // --- SELESAI UBAH CONSTRUCTOR ---

  Saldo _saldo = Saldo(
    totalSaldo: 0.0,
    evPoin: 0,
    saldoPendapatan: 0.0,
    saldoRefund: 0.0,
  );

  final List<Transaction> _riwayatTransaksi = [];
  final List<Voucher> _availableVouchers = [];

  Saldo get saldo => _saldo;
  List<Transaction> get riwayatTransaksi =>
      List.unmodifiable(_riwayatTransaksi);
  List<Voucher> get availableVouchers => List.unmodifiable(_availableVouchers);

  Future<void> fetchSaldoData() async {
    developer.log("Memulai fetchSaldoData...", name: 'SaldoProvider');
    try {
      final userId = await _apiService.resolveUserId();
      if (userId == null || userId.isEmpty) {
        throw Exception('User belum login');
      }

      bool hasChanges = false;

      try {
        final data = await _apiService.getWalletSummary(userId);
        if (data != null) {
          _saldo = _saldo.copyWith(
            totalSaldo: _parseDouble(data, const [
              'total_saldo',
              'totalSaldo',
              'saldo_total',
              'saldo',
            ]),
            evPoin: _parseInt(data, const [
              'ev_poin',
              'evPoin',
              'ev_point',
              'evpoint',
            ]),
            saldoPendapatan: _parseDouble(data, const [
              'saldo_deposit',
              'saldoDeposit',
              'deposit',
              'saldo_pendapatan',
              'pendapatan',
              'saldo_topup',
              'saldoTopup',
            ]),
            saldoRefund: _parseDouble(data, const [
              'saldo_redeem',
              'saldoRedeem',
              'redeem',
              'saldo_refund',
              'refund',
            ]),
          );
          hasChanges = true;
        }
      } catch (e) {
        developer.log("Gagal memuat summary saldo: $e", name: 'SaldoProvider');
      }

      try {
        final transaksiData = await _apiService.getWalletTransactions(userId);
        _riwayatTransaksi
          ..clear()
          ..addAll(transaksiData.map((item) => _mapTransaction(item)));
        hasChanges = true;
      } catch (e) {
        developer.log(
          "Gagal memuat riwayat transaksi: $e",
          name: 'SaldoProvider',
        );
      }

      if (hasChanges) {
        notifyListeners();
      }
    } catch (e) {
      developer.log("Error fetchSaldoData: $e", name: 'SaldoProvider');
    }
  }

  Future<void> claimEvPoin(String voucherCode) async {
    developer.log("Mengklaim EV Poin: $voucherCode", name: 'SaldoProvider');
    try {
      final userId = await _apiService.resolveUserId();
      if (userId == null || userId.isEmpty) {
        throw Exception('User belum login');
      }

      final previousLength = _riwayatTransaksi.length;
      final previousEvPoin = _saldo.evPoin;

      final responseData = await _apiService.claimVoucher(
        voucherCode: voucherCode,
        userId: userId,
      );

      final message = responseData != null
          ? _parseString(responseData, const [
              'message',
              'msg',
              'detail',
              'status',
            ])
          : null;

      await fetchSaldoData();
      try {
        await fetchAvailableVouchers();
      } catch (_) {}

      final delta = _saldo.evPoin - previousEvPoin;

      if (_riwayatTransaksi.length == previousLength && delta != 0) {
        _addLocalTransaction(
          type: 'Klaim EV Poin',
          amount: delta.toDouble(),
          description:
              message ??
              'Catatan sementara klaim voucher $voucherCode (belum tersinkron).',
          balanceType: 'saldo_refund',
        );
      }
    } catch (e) {
      developer.log("Error claimEvPoin: $e", name: 'SaldoProvider');
      rethrow;
    }
  }

  Future<MidtransWithdrawResult> withdrawSaldo({
    required double amount,
    required String balanceType,
    required String bankCode,
    required String accountNumber,
    required String accountHolderName,
    String? email,
    String? phone,
    String? notes,
  }) async {
    if (amount <= 0) {
      throw Exception('Jumlah penarikan tidak valid');
    }

    final userId = await _apiService.resolveUserId();
    if (userId == null || userId.isEmpty) {
      throw Exception('User belum login');
    }

    final lowercaseType = balanceType.toLowerCase();
    final isRefund =
        lowercaseType.contains('refund') ||
        lowercaseType.contains('redeem') ||
        lowercaseType.contains('ev');
    final legacyType = isRefund ? 'refund' : 'pendapatan';
    final mappedType = isRefund ? 'saldo_refund' : 'saldo_topup';

    final previousLength = _riwayatTransaksi.length;

    final result = await _apiService.withdrawWallet(
      userId: userId,
      amount: amount,
      balanceType: mappedType,
      bankCode: bankCode,
      accountNumber: accountNumber,
      accountHolderName: accountHolderName,
      legacyBalanceType: legacyType,
      balanceTypeAliases: isRefund
          ? const [
              'saldo_refund',
              'saldoRedeem',
              'saldo_redeem',
              'saldoRefund',
              'redeem',
              'refund',
              'ev_poin',
              'evpoin',
              'ev point',
            ]
          : const [
              'saldo_topup',
              'saldoTopup',
              'saldo_top_up',
              'topup',
              'top up',
              'deposit',
              'pendapatan',
            ],
      legacyBalanceTypeAliases: isRefund
          ? const ['refund', 'redeem', 'saldo_redeem', 'saldo_refund']
          : const ['pendapatan', 'topup', 'deposit', 'saldo_topup'],
      email: email,
      phone: phone,
      notes: notes,
    );

    await fetchSaldoData();
    if (_riwayatTransaksi.length == previousLength) {
      _addLocalTransaction(
        type: 'Tarik Saldo',
        amount: amount,
        description:
            'Catatan penarikan saldo ${isRefund ? 'Refund' : 'Pendapatan'} sedang diproses.',
        balanceType: mappedType,
      );
    }
    return result;
  }

  Future<MidtransTopupIntent> topupSaldo(
    double amount, {
    String channel = 'manual',
    String? note,
    BankAccountInfo? bankInfo,
  }) async {
    if (amount <= 0) {
      throw Exception('Jumlah top up tidak valid');
    }

    final userId = await _apiService.resolveUserId();
    if (userId == null || userId.isEmpty) {
      throw Exception('User belum login');
    }

    final previousLength = _riwayatTransaksi.length;

    final intent = await _apiService.topupWallet(
      userId: userId,
      amount: amount,
      channel: channel,
      note: note,
      bankCode: bankInfo?.bankCode,
      bankName: bankInfo?.bankName,
      accountNumber: bankInfo?.accountNumber,
      accountHolderName: bankInfo?.accountHolderName,
    );

    if (_riwayatTransaksi.length == previousLength) {
      _addLocalTransaction(
        type: 'Top Up',
        amount: amount,
        description:
            'Menunggu pembayaran Midtrans untuk top up melalui ${bankInfo?.bankName ?? 'Midtrans'}.',
        balanceType: 'saldo_topup',
      );
    }

    return intent;
  }

  Future<MidtransPaymentStatus> fetchPaymentStatus(String orderId) async {
    final status = await _apiService.getPaymentStatus(orderId);
    if (status.status == 'SETTLEMENT' || status.status == 'SUCCESS') {
      await fetchSaldoData();
    }
    return status;
  }

  Future<List<Voucher>> fetchAvailableVouchers({int limit = 50}) async {
    try {
      final userId = await _apiService.resolveUserId();
      if (userId == null || userId.isEmpty) {
        throw Exception('User belum login');
      }
      final data = await _apiService.getAvailableVouchers(
        userId: userId,
        limit: limit,
      );
      final vouchers = data.map((map) => Voucher.fromMap(map)).toList();
      _availableVouchers
        ..clear()
        ..addAll(vouchers);
      notifyListeners();
      return _availableVouchers;
    } catch (e) {
      developer.log('Gagal memuat daftar voucher: $e', name: 'SaldoProvider');
      rethrow;
    }
  }

  Transaction _mapTransaction(Map<String, dynamic> source) {
    final type =
        _parseString(source, const [
          'type',
          'transaction_type',
          'kategori',
          'category',
          'action',
          'jenis',
        ]) ??
        'Transaksi';
    final amount = _parseDouble(source, const [
      'amount',
      'nominal',
      'value',
      'jumlah',
      'total',
    ]);
    final description =
        _parseString(source, const [
          'description',
          'desc',
          'keterangan',
          'note',
          'message',
        ]) ??
        type;
    final id =
        _parseString(source, const [
          'id',
          'transaction_id',
          'uuid',
          'reference',
          'ref',
        ]) ??
        DateTime.now().microsecondsSinceEpoch.toString();
    final date = _parseDateTime(source, const [
      'date',
      'created_at',
      'createdAt',
      'timestamp',
      'time',
      'transaction_date',
      'tanggal',
    ]);
    final status =
        _parseString(source, const [
          'status',
          'transaction_status',
          'state',
          'result',
        ])?.toUpperCase() ??
        'SUCCESS';
    final balanceType = _parseString(source, const [
      'balance_type',
      'balanceType',
      'wallet_type',
      'walletType',
      'balance',
      'balance_source',
      'source_balance',
      'wallet_source',
      'fund_source',
      'wallet',
      'account_type',
    ]);

    return Transaction(
      id: id,
      type: type,
      amount: amount,
      date: date,
      description: description,
      status: status,
      balanceType: balanceType,
    );
  }

  double _parseDouble(Map<String, dynamic> source, List<String> keys) {
    for (final key in keys) {
      if (!source.containsKey(key)) continue;
      final value = source[key];
      final parsed = _convertToDouble(value);
      if (parsed != null) {
        return parsed;
      }
    }
    return 0.0;
  }

  int _parseInt(Map<String, dynamic> source, List<String> keys) {
    for (final key in keys) {
      if (!source.containsKey(key)) continue;
      final value = source[key];
      final parsed = _convertToInt(value);
      if (parsed != null) {
        return parsed;
      }
    }
    return 0;
  }

  String? _parseString(Map<String, dynamic> source, List<String> keys) {
    for (final key in keys) {
      if (!source.containsKey(key)) continue;
      final value = source[key];
      if (value == null) continue;
      final asString = value.toString().trim();
      if (asString.isNotEmpty && asString.toLowerCase() != 'null') {
        return asString;
      }
    }
    return null;
  }

  DateTime _parseDateTime(Map<String, dynamic> source, List<String> keys) {
    for (final key in keys) {
      if (!source.containsKey(key)) continue;
      final value = source[key];
      if (value == null) continue;

      if (value is DateTime) {
        return value;
      }

      if (value is int) {
        if (value > 1000000000000) {
          return DateTime.fromMillisecondsSinceEpoch(value);
        }
        return DateTime.fromMillisecondsSinceEpoch(value * 1000);
      }

      if (value is num) {
        final millis = value >= 1000000000000
            ? value.toInt()
            : (value * 1000).toInt();
        return DateTime.fromMillisecondsSinceEpoch(millis);
      }

      if (value is String) {
        final trimmed = value.trim();
        if (trimmed.isEmpty) continue;
        final parsed = DateTime.tryParse(trimmed);
        if (parsed != null) {
          return parsed;
        }
        final numeric = double.tryParse(trimmed);
        if (numeric != null) {
          final millis = numeric >= 1000000000000
              ? numeric.toInt()
              : (numeric * 1000).toInt();
          return DateTime.fromMillisecondsSinceEpoch(millis);
        }
      }
    }

    return DateTime.now();
  }

  double? _convertToDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      String sanitized = value.trim();
      sanitized = sanitized.replaceAll(RegExp(r'[^0-9,.\-]'), '');

      final commaCount = sanitized.split(',').length - 1;
      final dotCount = sanitized.split('.').length - 1;

      if (commaCount > 1 || dotCount > 1) {
        sanitized = sanitized.replaceAll(RegExp(r'[,\.]'), '');
      } else if (commaCount == 1 && dotCount == 0) {
        sanitized = sanitized.replaceAll('.', '');
        sanitized = sanitized.replaceAll(',', '.');
      } else {
        sanitized = sanitized.replaceAll(',', '');
      }

      return double.tryParse(sanitized);
    }
    return null;
  }

  int? _convertToInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      final sanitized = value.replaceAll(RegExp(r'[^0-9\-]'), '');
      return int.tryParse(sanitized);
    }
    return null;
  }

  void _addLocalTransaction({
    required String type,
    required double amount,
    required String description,
    String status = 'SUCCESS',
    String? balanceType,
  }) {
    _riwayatTransaksi.insert(
      0,
      Transaction(
        id: 'local-${DateTime.now().microsecondsSinceEpoch}',
        type: type,
        amount: amount,
        date: DateTime.now(),
        description: description,
        status: status,
        balanceType: balanceType,
      ),
    );
    notifyListeners();
  }
}
