// import 'package:flutter/material.dart';

class Transaction {
  final String id;
  final String type;
  final double amount;
  final DateTime date;
  final String description;
  final String status;
  final String? balanceType;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.description,
    this.status = 'SUCCESS',
    this.balanceType,
  });
}
