import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/bank_account_info.dart';
import '../providers/saldo_provider.dart';
import '../widget/bank_account_bottom_sheet.dart';

class TarikSaldoPage extends StatefulWidget {
  const TarikSaldoPage({super.key});

  @override
  State<TarikSaldoPage> createState() => _TarikSaldoPageState();
}

class _TarikSaldoPageState extends State<TarikSaldoPage> {
  static const String _balanceKeyTopUp = 'saldo_topup';
  static const String _balanceKeyEvPoin = 'saldo_refund';
  String _selectedBalanceType = _balanceKeyTopUp;
  final TextEditingController _amountController = TextEditingController();
  bool _tarikSemuaSaldo = false;
  bool _isProcessing = false;
  BankAccountInfo? _selectedBankAccount;

  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  String get _selectedBalanceDisplayName =>
      _selectedBalanceType == _balanceKeyTopUp
      ? 'Saldo Top Up'
      : 'Saldo Claim EV Poin';

  String get _selectedBalanceAsset => _selectedBalanceType == _balanceKeyTopUp
      ? 'assets/images/pendapatan.png'
      : 'assets/images/ic-energi-poin.png';

  double _getCurrentBalance(SaldoProvider provider) {
    return _selectedBalanceType == _balanceKeyTopUp
        ? provider.saldo.saldoPendapatan
        : provider.saldo.saldoRefund;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateAmountBasedOnSelection();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _updateAmountBasedOnSelection() {
    final saldoProvider = Provider.of<SaldoProvider>(context, listen: false);
    final currentSelectedBalance = _getCurrentBalance(saldoProvider);

    if (_tarikSemuaSaldo) {
      _amountController.text = currentSelectedBalance.toInt().toString();
    } else {
      if (double.tryParse(_amountController.text) == currentSelectedBalance) {
        _amountController.clear();
      }
    }
    setState(() {});
  }

  void _showBalanceSelectionDialog(BuildContext context) {
    final saldoProvider = Provider.of<SaldoProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(
            'Pilih Sumber Penarikan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Saldo Top Up'),
                subtitle: Text(
                  'Saldo: ${_currencyFormatter.format(saldoProvider.saldo.saldoPendapatan)}',
                ), // Ambil dari objek saldo
                leading: Image.asset(
                  'assets/images/pendapatan.png',
                  width: 24,
                  height: 24,
                ),
                trailing: Radio<String>(
                  value: _balanceKeyTopUp,
                  groupValue: _selectedBalanceType,
                  onChanged: (String? value) {
                    setState(() {
                      _selectedBalanceType = value ?? _balanceKeyTopUp;
                      _updateAmountBasedOnSelection();
                    });
                    Navigator.of(dialogContext).pop();
                  },
                ),
                onTap: () {
                  setState(() {
                    _selectedBalanceType = _balanceKeyTopUp;
                    _updateAmountBasedOnSelection();
                  });
                  Navigator.of(dialogContext).pop();
                },
              ),
              const Divider(),

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Saldo Claim EV Poin'),
                subtitle: Text(
                  'Saldo: ${_currencyFormatter.format(saldoProvider.saldo.saldoRefund)}',
                ),
                leading: Image.asset(
                  'assets/images/ic-energi-poin.png',
                  width: 24,
                  height: 24,
                ),
                trailing: Radio<String>(
                  value: _balanceKeyEvPoin,
                  groupValue: _selectedBalanceType,
                  onChanged: (String? value) {
                    setState(() {
                      _selectedBalanceType = value ?? _balanceKeyEvPoin;
                      _updateAmountBasedOnSelection();
                    });
                    Navigator.of(dialogContext).pop();
                  },
                ),
                onTap: () {
                  setState(() {
                    _selectedBalanceType = _balanceKeyEvPoin;
                    _updateAmountBasedOnSelection();
                  });
                  Navigator.of(dialogContext).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showBankFormBottomSheet() async {
    final result = await showBankAccountBottomSheet(
      context,
      initialValue: _selectedBankAccount,
    );
    if (!mounted || result == null) return;
    setState(() {
      _selectedBankAccount = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SaldoProvider>(
      builder: (context, saldoProvider, child) {
        final currentSelectedBalance = _getCurrentBalance(saldoProvider);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            title: const Text(
              'Tarik Saldo',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 20.0,
              ),
            ),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Sumber Dana
                const Text(
                  'Pilih Sumber Dana',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _showBalanceSelectionDialog(context),
                  child: Card(
                    color: Colors.white,
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16.0,
                        horizontal: 16.0,
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            _selectedBalanceAsset,
                            width: 24,
                            height: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedBalanceDisplayName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  'Saldo: ${_currencyFormatter.format(currentSelectedBalance)}',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Jumlah Penarikan
                const Text(
                  'Jumlah Penarikan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Card(
                  color: Colors.white,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.0),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8.0,
                      horizontal: 20.0,
                    ),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            prefixText: 'Rp ',
                            hintText: '0',
                            hintStyle: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                            border: InputBorder.none,
                          ),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          enabled: !_tarikSemuaSaldo,
                          onChanged: (value) {},
                        ),
                        const Divider(
                          height: 1,
                          color: Color.fromARGB(255, 206, 205, 205),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Tarik Semua Saldo',
                                style: TextStyle(fontSize: 14),
                              ),
                              Switch(
                                value: _tarikSemuaSaldo,
                                onChanged: (bool value) {
                                  setState(() {
                                    _tarikSemuaSaldo = value;
                                    _updateAmountBasedOnSelection();
                                  });
                                },
                                activeTrackColor: Colors.teal.withValues(
                                  alpha: 0.5,
                                ),
                                activeColor: Color.fromARGB(255, 0, 162, 185),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                //Pilih Akun Bank
                const Text(
                  'Pilih Akun Bank',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Penarikan dana Anda akan ditransfer ke rekening tujuan yang dipilih',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: _showBankFormBottomSheet,
                  child: Card(
                    color: Colors.white,
                    elevation: 0.5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 18.0,
                        horizontal: 20.0,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(32, 179, 202, 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.account_balance_rounded,
                              color: Color.fromRGBO(32, 179, 202, 1),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedBankAccount?.bankName ??
                                      'Tambah Akun Bank',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _selectedBankAccount != null
                                      ? 'No. Rekening: ${_selectedBankAccount!.accountNumber}'
                                      : 'Belum ada rekening yang dipilih',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 13,
                                  ),
                                ),
                                if (_selectedBankAccount != null)
                                  Text(
                                    'a.n ${_selectedBankAccount!.accountHolderName}',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 13,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(),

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
                                double.tryParse(rawText) == 0) {
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Harap masukkan jumlah penarikan yang valid.',
                                  ),
                                ),
                              );
                              return;
                            }

                            final amountToWithdraw = double.parse(rawText);

                            final saldoProviderForValidation =
                                Provider.of<SaldoProvider>(
                                  context,
                                  listen: false,
                                );
                            final currentSelectedBalanceForValidation =
                                _getCurrentBalance(saldoProviderForValidation);

                            if (amountToWithdraw >
                                currentSelectedBalanceForValidation) {
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Jumlah penarikan melebihi saldo yang tersedia.',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              );
                              return;
                            }

                            if (_selectedBankAccount == null) {
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Mohon pilih atau isi data rekening tujuan terlebih dahulu.',
                                  ),
                                ),
                              );
                              return;
                            }

                            setState(() {
                              _isProcessing = true;
                            });

                            final saldoProvider = Provider.of<SaldoProvider>(
                              context,
                              listen: false,
                            );

                            try {
                              final result = await saldoProvider.withdrawSaldo(
                                amount: amountToWithdraw,
                                balanceType: _selectedBalanceType,
                                bankCode: _selectedBankAccount!.bankCode,
                                accountNumber:
                                    _selectedBankAccount!.accountNumber,
                                accountHolderName:
                                    _selectedBankAccount!.accountHolderName,
                                notes:
                                    'Penarikan $_selectedBalanceDisplayName via aplikasi',
                              );
                              await saldoProvider.fetchSaldoData();
                              if (!mounted) return;
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Penarikan ${_currencyFormatter.format(amountToWithdraw)} ke ${_selectedBankAccount!.bankName} sedang diproses (${result.status}).',
                                  ),
                                ),
                              );
                              navigator.pop();
                            } catch (e) {
                              developer.log(
                                'Gagal tarik saldo: $e',
                                name: 'TarikSaldoPage',
                              );
                              if (mounted) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Gagal tarik saldo: ${e.toString()}',
                                    ),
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
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.0),
                      ),
                      backgroundColor: Color.fromRGBO(32, 179, 202, 1),
                      foregroundColor: Colors.white,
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
                            'Tarik Saldo',
                            style: TextStyle(fontSize: 18),
                          ),
                  ),
                ),
              ],
            ),
          ),
          backgroundColor: const Color.fromARGB(250, 255, 255, 255),
        );
      },
    );
  }
}
