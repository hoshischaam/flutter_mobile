import 'package:flutter/material.dart';
import 'package:payment/models/bantuan_model.dart';
import 'package:payment/pages/saldo_pln_page.dart';

class BantuanPage extends StatelessWidget {
  const BantuanPage({super.key});
  @override
  Widget build(BuildContext context) {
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
          'Bantuan',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: ListView.builder(
        itemCount: bantuanList.length,
        itemBuilder: (context, index) {
          final BantuanModel item = bantuanList[index];
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return SaldoPlnPage();
                  },
                ),
              );
            },
            child: Card(
              color: Colors.white,
              margin: const EdgeInsets.all(8.0),
              child: ListTile(
                leading: Image.asset(
                  item.imageAssets,
                  width: 50,
                  height: 50,
                  color: item.iconColor,
                  colorBlendMode: BlendMode.srcIn,
                ),
                title: Text(item.title, style: const TextStyle(fontSize: 18)),
                subtitle: Text(item.description),
              ),
            ),
          );
        },
      ),
      backgroundColor: Colors.white,
    );
  }
}
