import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class BantuanModel {
  final String title;
  final String description;
  final String imageAssets;
  final Color? iconColor;

  BantuanModel({
    required this.title,
    required this.description,
    required this.imageAssets,
    this.iconColor,
  });
}

var bantuanList = [
  BantuanModel(
    title: 'Call Center PLN',
    description: 'Untuk informasi dan pengaduan',
    imageAssets: 'assets/images/phone.png',
    iconColor: Color.fromRGBO(44, 141, 156, 1),
  ),
  BantuanModel(
    title: 'E-Mail PLN',
    description: 'Untuk informasi lebih lanjut',
    imageAssets: 'assets/images/email.png',
    iconColor: Color.fromRGBO(44, 141, 156, 1),
  ),
  BantuanModel(
    title: 'FAQ',
    description: 'Untuk jawaban cepat atas pertanyaan umum',
    imageAssets: 'assets/images/faq.png',
    iconColor: Color.fromRGBO(44, 141, 156, 1),
  ),
];
