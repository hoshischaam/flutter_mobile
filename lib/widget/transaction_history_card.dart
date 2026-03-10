import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/riwayat_transaksi_model.dart';

class TransactionHistoryCard extends StatelessWidget {
  TransactionHistoryCard({
    super.key,
    required this.transaction,
    NumberFormat? currencyFormatter,
  }) : currencyFormatter =
           currencyFormatter ??
           NumberFormat.currency(
             locale: 'id_ID',
             symbol: 'Rp ',
             decimalDigits: 0,
           );

  final Transaction transaction;
  final NumberFormat currencyFormatter;

  static final DateFormat _timeFormatter = DateFormat('HH:mm', 'id_ID');

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final visualStyle = _resolveVisualStyle(colorScheme);
    final statusStyle = _resolveStatusStyle(colorScheme);

    final iconBackground =
        visualStyle.iconBackground ?? const Color(0xFFE0F7FA);
    final resolvedIconColor = visualStyle.iconColor ?? const Color(0xFF00ACC1);
    final resolvedIsCredit = visualStyle.isCredit ?? transaction.amount >= 0;
    final amountPrefix = resolvedIsCredit ? '+' : '-';
    final amountColor = resolvedIsCredit
        ? const Color(0xFF2E7D32)
        : const Color(0xFFC62828);
    final balanceLabel = visualStyle.balanceLabel ?? 'Saldo Pendapatan';

    final formattedAmount = currencyFormatter
        .format(transaction.amount.abs())
        .trim();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Card(
        margin: EdgeInsets.zero,
        color: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: visualStyle.assetPath != null
                    ? Padding(
                        padding: const EdgeInsets.all(6),
                        child: Image.asset(
                          visualStyle.assetPath!,
                          fit: BoxFit.contain,
                        ),
                      )
                    : Icon(
                        visualStyle.iconData,
                        color: resolvedIconColor,
                        size: 22,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusStyle.backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          statusStyle.label,
                          style:
                              textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: statusStyle.textColor,
                              ) ??
                              TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: statusStyle.textColor,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      visualStyle.title,
                      style:
                          textTheme.titleSmall?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ) ??
                          TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _timeFormatter.format(transaction.date),
                      style:
                          textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withAlpha(128),
                          ) ??
                          TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurface.withAlpha(128),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$amountPrefix$formattedAmount',
                    style:
                        textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: amountColor,
                        ) ??
                        TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: amountColor,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    balanceLabel,
                    style:
                        textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withAlpha(115),
                        ) ??
                        TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurface.withAlpha(115),
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  _TransactionVisualStyle _resolveVisualStyle(ColorScheme colorScheme) {
    final typeText = _normalizeText(transaction.type);
    final descriptionText = _normalizeText(transaction.description);
    final balanceTypeText = _normalizeText(transaction.balanceType);
    final referenceTexts = <String>[typeText, descriptionText, balanceTypeText];

    final isRefundSource = _containsKeywords(referenceTexts, const [
      'refund',
      'redeem',
      'ev poin',
      'ev point',
      'evpoin',
    ]);
    final isWithdraw = _containsKeywords(
      [typeText, descriptionText],
      const ['tarik', 'withdraw', 'penarikan'],
    );
    if (isWithdraw) {
      final isRefundWithdraw = isRefundSource;
      return _TransactionVisualStyle(
        title: 'Penarikan Dana',
        assetPath: isRefundWithdraw
            ? 'assets/images/ic-energi-poin.png'
            : 'assets/images/pendapatan.png',
        iconBackground: isRefundWithdraw
            ? const Color(0xFFFFF8E1)
            : const Color(0xFFE0F7FA),
        isCredit: false,
        balanceLabel: isRefundWithdraw ? 'Saldo Refund' : 'Saldo Pendapatan',
      );
    }

    final isTopUp = _containsKeywords(referenceTexts, const [
      'top up',
      'topup',
      'top-up',
      'deposit',
      'saldo topup',
    ]);
    if (isTopUp) {
      return const _TransactionVisualStyle(
        title: 'Dana Masuk',
        assetPath: 'assets/images/pendapatan.png',
        iconBackground: Color(0xFFE0F7FA),
        isCredit: true,
        balanceLabel: 'Saldo Pendapatan',
      );
    }

    if (_containsKeywords(referenceTexts, const ['pembayaran', 'payment'])) {
      return const _TransactionVisualStyle(
        title: 'Pembayaran',
        iconData: Icons.receipt_long_rounded,
        iconColor: Color(0xFF1E88E5),
        iconBackground: Color(0xFFE3F2FD),
        isCredit: false,
      );
    }

    if (_containsKeywords(referenceTexts, const [
      'klaim',
      'ev poin',
      'evpoint',
    ])) {
      return const _TransactionVisualStyle(
        title: 'Redeem EV Poin',
        assetPath: 'assets/images/ic-energi-poin.png',
        iconBackground: Color(0xFFFFF8E1),
        isCredit: true,
        balanceLabel: 'Saldo Refund',
      );
    }

    final isCredit = transaction.amount >= 0;
    return _TransactionVisualStyle(
      title: transaction.type,
      iconData: Icons.account_balance_wallet_rounded,
      iconColor: colorScheme.primary,
      iconBackground: colorScheme.primary.withAlpha(31),
      isCredit: isCredit,
      balanceLabel: isRefundSource ? 'Saldo Refund' : 'Saldo Pendapatan',
    );
  }

  _TransactionStatusStyle _resolveStatusStyle(ColorScheme colorScheme) {
    final status = transaction.status.toUpperCase();
    switch (status) {
      case 'SUCCESS':
        return const _TransactionStatusStyle(
          label: 'Berhasil',
          backgroundColor: Color(0xFFE7F6EC),
          textColor: Color(0xFF2E7D32),
        );
      case 'FAILED':
        return const _TransactionStatusStyle(
          label: 'Gagal',
          backgroundColor: Color(0xFFFDECEC),
          textColor: Color(0xFFC62828),
        );
      default:
        return _TransactionStatusStyle(
          label: status.isEmpty ? 'Status' : status,
          backgroundColor: colorScheme.surfaceContainerHighest.withAlpha(102),
          textColor: colorScheme.onSurfaceVariant,
        );
    }
  }
}

class _TransactionVisualStyle {
  const _TransactionVisualStyle({
    required this.title,
    this.iconData,
    this.iconColor,
    this.iconBackground,
    this.assetPath,
    this.isCredit,
    this.balanceLabel,
  });

  final String title;
  final IconData? iconData;
  final Color? iconColor;
  final Color? iconBackground;
  final String? assetPath;
  final bool? isCredit;
  final String? balanceLabel;
}

class _TransactionStatusStyle {
  const _TransactionStatusStyle({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
}

String _normalizeText(String? input) {
  if (input == null) return '';
  return input
      .toLowerCase()
      .replaceAll(RegExp(r'[_\-]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

bool _containsKeywords(List<String> texts, List<String> keywords) {
  for (final text in texts) {
    if (text.isEmpty) continue;
    for (final keyword in keywords) {
      if (text.contains(keyword)) {
        return true;
      }
    }
  }
  return false;
}
