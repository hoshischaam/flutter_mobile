import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/saldo_provider.dart';
import 'package:intl/intl.dart';
import '../widget/transaction_history_section.dart';

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Saldo',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Consumer<SaldoProvider>(
        builder: (context, saldoProvider, child) {
          final riwayat = saldoProvider.riwayatTransaksi;
          final currencyFormatter = NumberFormat.currency(
            locale: 'id_ID',
            symbol: 'Rp ',
            decimalDigits: 0,
          );

          return RefreshIndicator(
            onRefresh: () =>
                Provider.of<SaldoProvider>(context, listen: false)
                    .fetchSaldoData(),
            child: riwayat.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 60.0,
                    ),
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: const Image(
                              image: AssetImage('assets/images/asdf.png'),
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'Anda belum melakukan transaksi di PLN Mobile. Lakukan transaksi menggunakan Saldo PLN Mobile dan rasakan berbagai keuntungan!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16.0),
                    children: buildTransactionHistorySections(
                      context: context,
                      transactions: riwayat,
                      currencyFormatter: currencyFormatter,
                    ),
                  ),
          );
        },
      ),
      backgroundColor: Colors.white,
    );
  }
}
