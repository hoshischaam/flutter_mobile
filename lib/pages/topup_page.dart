import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/saldo_provider.dart';
import 'midtrans_payment_page.dart';

class TopupPage extends StatefulWidget {
  const TopupPage({super.key});

  @override
  State<TopupPage> createState() => _TopupPageState();
}

class _TopupPageState extends State<TopupPage> {
  final TextEditingController _amountController = TextEditingController();
  bool _isProcessing = false;
  int? _selectedQuickAmount;
  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _selectQuickAmount(int amount) {
    setState(() {
      _selectedQuickAmount = amount;
      _amountController.text = amount.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(35, 196, 219, 1),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Top Up',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(233, 247, 253, 1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Top Up Saldo',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color.fromRGBO(22, 81, 104, 1),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      prefixText: 'Rp ',
                      hintText: 'Masukkan nominal',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    onChanged: (_) {
                      setState(() {
                        _selectedQuickAmount = null;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [10000, 50000, 100000, 200000, 500000]
                        .map(
                          (amount) => ChoiceChip(
                            label: Text(_currencyFormatter.format(amount)),
                            selected: _selectedQuickAmount == amount,
                            onSelected: (_) => _selectQuickAmount(amount),
                            selectedColor:
                                const Color.fromRGBO(35, 196, 219, 1),
                            labelStyle: TextStyle(
                              color: _selectedQuickAmount == amount
                                  ? Colors.white
                                  : Colors.black87,
                              fontWeight: FontWeight.w600,
                            ),
                            backgroundColor: Colors.white,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xffe0f2f1)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(35, 196, 219, 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.shield_rounded,
                        color: Color.fromRGBO(35, 196, 219, 1),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Pembayaran oleh Midtrans',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Pilih metode seperti VA bank, GoPay, atau QRIS langsung di halaman Midtrans. Setelah pembayaran berhasil, saldo otomatis bertambah.',
                            style: TextStyle(
                              color: Colors.black54,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing
                    ? null
                    : () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final navigator = Navigator.of(context);
                        final rawText = _amountController.text.replaceAll(
                          RegExp(r'[^0-9]'),
                          '',
                        );
                        if (rawText.isEmpty ||
                            double.tryParse(rawText) == null ||
                            double.tryParse(rawText)! <= 0) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Harap masukkan nominal top up yang valid.',
                              ),
                            ),
                          );
                          return;
                        }

                        final amount = double.parse(rawText);
                        final provider = Provider.of<SaldoProvider>(
                          context,
                          listen: false,
                        );

                        setState(() {
                          _isProcessing = true;
                        });

                        try {
                          final intent = await provider.topupSaldo(
                            amount,
                            channel: 'midtrans_snap',
                            note: 'Top up melalui Midtrans',
                          );
                          if (!mounted) return;

                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Membuka pembayaran Midtrans...'),
                            ),
                          );

                          final result = await navigator.push<bool>(
                            MaterialPageRoute(
                              builder: (_) =>
                                  MidtransPaymentPage(intent: intent),
                            ),
                          );

                          await provider.fetchSaldoData();
                          if (!mounted) return;

                          if (result == true) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Top up sebesar ${_currencyFormatter.format(amount)} berhasil diproses. Saldo akan bertambah otomatis.',
                                ),
                              ),
                            );
                            navigator.pop();
                          } else {
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Transaksi sedang diproses atau dibatalkan. Cek riwayat untuk status terbaru.',
                                ),
                              ),
                            );
                          }
                        } catch (e) {
                          developer.log('Gagal top up: $e', name: 'TopupPage');
                          if (mounted) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Gagal top up: ${e.toString()}'),
                              ),
                            );
                          }
                        } finally {
                          if (mounted) {
                            setState(() {
                              _isProcessing = false;
                            });
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromRGBO(35, 196, 219, 1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.0),
                  ),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Top Up Sekarang',
                        style: TextStyle(fontSize: 18),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
