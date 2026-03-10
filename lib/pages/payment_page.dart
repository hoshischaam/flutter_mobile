import 'package:flutter/material.dart';
import 'package:payment/widget/action_button.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PaymentPage extends StatelessWidget {
  const PaymentPage({super.key});

  void _showComingSoon(
    BuildContext context, {
    required String title,
    required String content,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(content, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromRGBO(35, 196, 219, 1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar
      appBar: AppBar(
        backgroundColor: Color.fromRGBO(35, 196, 219, 1),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Pembayaran',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30.0),
            decoration: const BoxDecoration(
              color: Color.fromRGBO(35, 196, 219, 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(bottom: 0.5),
                        child: Container(
                          padding: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: const Text(
                            '',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color.fromRGBO(35, 196, 219, 1),
                            ),
                          ),
                        ),
                      ),
                      const Text(
                        'Pembayaran kebutuhan harian Anda lebih mudah dengan Saldo PLN Mobile',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.all(8.0),
                  child: Image(
                    image: AssetImage('assets/images/atas.png'),
                    width: 150,
                    height: 150,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),

          Container(
            color: Color.fromRGBO(35, 196, 219, 1),
            child: Container(
              padding: const EdgeInsets.all(30.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(35.0),
                  topRight: Radius.circular(35.0),
                ),
              ),

              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ActionButton(
                        iconWidget: SvgPicture.asset(
                          'assets/icons/prepaid.svg',
                          width: 100,
                        ),
                        text: 'PLN Prepaid',
                        onPressed: () {
                          _showComingSoon(
                            context,
                            title: 'PLN Prepaid',
                            content:
                                'Fitur pembayaran PLN Prepaid akan segera tersedia.',
                          );
                        },
                      ),
                      ActionButton(
                        iconWidget: SvgPicture.asset(
                          'assets/icons/postpaid.svg',
                          width: 100,
                        ),
                        text: 'PLN Postpaid',
                        onPressed: () {
                          _showComingSoon(
                            context,
                            title: 'PLN Postpaid',
                            content:
                                'Fitur pembayaran PLN Postpaid akan segera tersedia.',
                          );
                        },
                      ),
                      ActionButton(
                        iconWidget: SvgPicture.asset(
                          'assets/icons/spklu.svg',
                          width: 100,
                        ),
                        text: 'SPKLU',
                        onPressed: () {
                          _showComingSoon(
                            context,
                            title: 'SPKLU',
                            content:
                                'Fitur pembayaran SPKLU sedang dalam pengembangan.',
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // body: Stack(
      //   children: [
      //     Positioned(
      //       top: 0,
      //       left: 0,
      //       right: 0,
      //       height: topSectionHeight,
      // child: Container(
      //   width: double.infinity,
      //   padding: const EdgeInsets.all(30.0),
      //   decoration: const BoxDecoration(
      //     color: Color.fromRGBO(35, 196, 219, 1),
      //   ),
      //   child: Row(
      //     crossAxisAlignment: CrossAxisAlignment.start,
      //     children: [
      //       Expanded(
      //         child: Column(
      //           crossAxisAlignment: CrossAxisAlignment.start,
      //           children: [
      //             Container(
      //               margin: const EdgeInsets.only(bottom: 0.5),
      //               child: Container(
      //                 padding: const EdgeInsets.all(8.0),
      //                 decoration: BoxDecoration(
      //                   borderRadius: BorderRadius.circular(8.0),
      //                 ),
      //                 child: const Text(
      //                   '',
      //                   style: TextStyle(
      //                     fontSize: 16,
      //                     fontWeight: FontWeight.bold,
      //                     color: Color.fromRGBO(35, 196, 219, 1),
      //                   ),
      //                 ),
      //               ),
      //             ),
      //             const Text(
      //               'Pembayaran kebutuhan harian Anda lebih mudah dengan Saldo PLN Mobile',
      //               style: TextStyle(color: Colors.white, fontSize: 16),
      //             ),
      //           ],
      //         ),
      //       ),
      //       const SizedBox(width: 10),
      //       Container(
      //         padding: const EdgeInsets.all(8.0),
      //         child: Image(
      //           image: AssetImage('assets/images/atas.png'),
      //           width: 150,
      //           height: 150,
      //           fit: BoxFit.contain,
      //         ),
      //       ),
      //     ],
      //   ),
      // ),
      //     ),

      //     Positioned(
      //       top: topSectionHeight - 90,
      //       left: 0,
      //       right: 0,
      //       bottom: 0,
      //       child: Container(
      //         padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      //         decoration: BoxDecoration(
      //           color: const Color.fromRGBO(239, 247, 248, 1),
      //           borderRadius: BorderRadius.circular(35.0),
      //         ),
      //         child: Row(
      //           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      //           children: [
      // ActionButton(
      //   iconWidget: SvgPicture.asset('assets/icons/postpaid.svg'),
      //   text: 'Tarik Saldo',
      //   onPressed: () {
      //     Navigator.push(
      //       context,
      //       MaterialPageRoute(
      //         builder: (context) {
      //           return PaymentPage();
      //         },
      //       ),
      //     );
      //   },
      // ),
      //             ActionButton(
      //               iconWidget: SvgPicture.asset('assets/icons/postpaid.svg'),
      //               text: 'Pembayaran',
      //               onPressed: () {
      //                 Navigator.push(
      //                   context,
      //                   MaterialPageRoute(
      //                     builder: (context) {
      //                       return PaymentPage();
      //                     },
      //                   ),
      //                 );
      //               },
      //               iconSize: 40.0,
      //             ),
      //             ActionButton(
      //               iconWidget: SvgPicture.asset('assets/icons/spklu.svg'),
      //               text: 'Pengaturan',
      //               buttonColor: const Color.fromRGBO(35, 196, 219, 1),
      //               iconColor: Colors.white,
      //               onPressed: () {
      //                 ScaffoldMessenger.of(context).showSnackBar(
      //                   const SnackBar(content: Text('Membuka Pengaturan')),
      //                 );
      //               },
      //             ),
      //           ],
      //         ),
      //       ),
      //     ),
      //   ],
      // ),
    );
  }
}
