import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/riwayat_transaksi_model.dart';
import 'transaction_history_card.dart';

List<Widget> buildTransactionHistorySections({
  required BuildContext context,
  required Iterable<Transaction> transactions,
  NumberFormat? currencyFormatter,
  int? limit,
}) {
  final sortedTransactions = transactions.toList()
    ..sort(
      (a, b) => b.date.compareTo(a.date),
    );

  final iterable =
      limit != null ? sortedTransactions.take(limit) : sortedTransactions;

  final items = <Widget>[];
  final dateFormatter = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
  final headerStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withAlpha(179),
          ) ??
      const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: Color(0xFF4A4A4A),
      );

  DateTime? currentDate;

  for (final transaction in iterable) {
    final normalizedDate = DateTime(
      transaction.date.year,
      transaction.date.month,
      transaction.date.day,
    );

    final previousDate = currentDate;
    final isNewDay =
        previousDate == null || !_isSameDay(previousDate, normalizedDate);

    if (isNewDay) {
      if (items.isNotEmpty) {
        items.add(const SizedBox(height: 12));
      }
      items.add(
        Text(
          dateFormatter.format(transaction.date),
          style: headerStyle,
        ),
      );
      items.add(const SizedBox(height: 8));
      currentDate = normalizedDate;
    }

    items.add(
      TransactionHistoryCard(
        transaction: transaction,
        currencyFormatter: currencyFormatter,
      ),
    );
    items.add(const SizedBox(height: 10));
  }

  if (items.isNotEmpty) {
    items.removeLast();
  }

  return items;
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
