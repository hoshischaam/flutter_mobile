import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/voucher_model.dart';

class EvVoucher extends StatefulWidget {
  final VoidCallback onClose;
  final Function(String voucherCode) onSubmit;
  final List<Voucher> vouchers;

  const EvVoucher({
    super.key,
    required this.onClose,
    required this.onSubmit,
    this.vouchers = const [],
  });

  @override
  State<EvVoucher> createState() => _EvVoucherState();
}

class _EvVoucherState extends State<EvVoucher> {
  final TextEditingController _voucherCodeController = TextEditingController();
  bool _isLoading = false;
  late final NumberFormat _currencyFormatter;

  @override
  void dispose() {
    _voucherCodeController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
  }

  void _submitVoucher() async {
    final voucherCode = _voucherCodeController.text.trim();
    if (voucherCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kode voucher tidak boleh kosong!')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    await widget.onSubmit(voucherCode);

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),

      child: Column(
        mainAxisSize:
            MainAxisSize.min, // Penting agar bottom sheet hanya setinggi konten
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Klaim Voucher EV',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: widget.onClose, // Panggil onClose dari SaldoPlnPage
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Masukkan kode voucher',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _voucherCodeController,
            decoration: InputDecoration(
              hintText: ' Kode Voucher',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[200],
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (widget.vouchers.isNotEmpty) ...[
            const Text(
              'Voucher Tersedia',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.vouchers.length,
              separatorBuilder: (context, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final voucher = widget.vouchers[index];
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  tileColor: Colors.white,
                  title: Text(
                    voucher.kodeVoucher,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currencyFormatter.format(voucher.nilai),
                        style: const TextStyle(fontSize: 14),
                      ),
                      if (voucher.description.isNotEmpty)
                        Text(
                          voucher.description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      if (voucher.expiredAt != null)
                        Text(
                          'Berlaku hingga: ${DateFormat('d MMM yyyy').format(voucher.expiredAt!)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ),
                  onTap: () {
                    setState(() {
                      _voucherCodeController.text = voucher.kodeVoucher;
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 20),
          ] else ...[
            const Text(
              'Belum ada voucher yang tersedia saat ini.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 20),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitVoucher,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromRGBO(35, 196, 219, 1),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : const Text(
                      'Klaim Voucher',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
