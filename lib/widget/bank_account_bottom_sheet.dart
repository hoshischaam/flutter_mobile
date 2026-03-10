import 'package:flutter/material.dart';

import '../models/bank_account_info.dart';

const List<Map<String, String>> kDefaultBankOptions = [
  {'code': 'bca', 'label': 'BCA'},
  {'code': 'bni', 'label': 'BNI'},
  {'code': 'bri', 'label': 'BRI'},
  {'code': 'mandiri', 'label': 'Mandiri'},
  {'code': 'cimb', 'label': 'CIMB Niaga'},
];

Future<BankAccountInfo?> showBankAccountBottomSheet(
  BuildContext context, {
  BankAccountInfo? initialValue,
  List<Map<String, String>> bankOptions = kDefaultBankOptions,
}) {
  return showModalBottomSheet<BankAccountInfo>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
    ),
    builder: (sheetContext) {
      return _BankAccountSheet(
        initialValue: initialValue,
        bankOptions: bankOptions,
      );
    },
  );
}

class _BankAccountSheet extends StatefulWidget {
  const _BankAccountSheet({
    required this.initialValue,
    required this.bankOptions,
  });

  final BankAccountInfo? initialValue;
  final List<Map<String, String>> bankOptions;

  @override
  State<_BankAccountSheet> createState() => _BankAccountSheetState();
}

class _BankAccountSheetState extends State<_BankAccountSheet> {
  late final TextEditingController _accountNumberController;
  late final TextEditingController _accountHolderController;
  late String _selectedCode;
  late String _selectedLabel;

  @override
  void initState() {
    super.initState();
    _selectedCode =
        widget.initialValue?.bankCode ??
        (widget.bankOptions.isNotEmpty
            ? widget.bankOptions.first['code'] ?? ''
            : '');
    _selectedLabel =
        widget.initialValue?.bankName ??
        (widget.bankOptions.isNotEmpty
            ? widget.bankOptions.first['label'] ?? ''
            : '');
    _accountNumberController = TextEditingController(
      text: widget.initialValue?.accountNumber ?? '',
    );
    _accountHolderController = TextEditingController(
      text: widget.initialValue?.accountHolderName ?? '',
    );
  }

  @override
  void dispose() {
    _accountNumberController.dispose();
    _accountHolderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Detail Rekening',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCode.isEmpty ? null : _selectedCode,
                decoration: const InputDecoration(
                  labelText: 'Bank',
                  border: OutlineInputBorder(),
                ),
                items: widget.bankOptions
                    .map(
                      (option) => DropdownMenuItem<String>(
                        value: option['code'],
                        child: Text(option['label'] ?? ''),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  final bank = widget.bankOptions.firstWhere(
                    (element) => element['code'] == value,
                    orElse: () => widget.bankOptions.first,
                  );
                  setState(() {
                    _selectedCode = value;
                    _selectedLabel = bank['label'] ?? value.toUpperCase();
                  });
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _accountNumberController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nomor Rekening',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _accountHolderController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama Pemilik Rekening',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final accountNumber = _accountNumberController.text.trim();
                    final accountHolder = _accountHolderController.text.trim();

                    if (accountNumber.isEmpty || accountHolder.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Nomor rekening dan nama wajib diisi.'),
                        ),
                      );
                      return;
                    }

                    FocusScope.of(context).unfocus();

                    Navigator.of(context).pop(
                      BankAccountInfo(
                        bankCode: _selectedCode,
                        bankName: _selectedLabel,
                        accountNumber: accountNumber,
                        accountHolderName: accountHolder,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromRGBO(35, 196, 219, 1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                  ),
                  child: const Text(
                    'Simpan Rekening',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
