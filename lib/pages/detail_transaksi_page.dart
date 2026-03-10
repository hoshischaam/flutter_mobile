import 'package:flutter/material.dart';

class DetailTransaksiPage extends StatelessWidget {
  final String title;
  final String description;

  const DetailTransaksiPage({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(description, style: const TextStyle(fontSize: 16))],
        ),
      ),
    );
  }
}
