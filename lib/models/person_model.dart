import 'package:flutter/material.dart';

class Transaction {
  final String name;
  final String amount;
  final String date;
  final bool isSuccess;

  Transaction({
    required this.name,
    required this.amount, // ✅ Semicolon (;) kadhi ne Comma (,) karyu
    required this.date,
    this.isSuccess = true,
  });
}

class Person {
  final String uid; 
  final String name;
  final String phone;
  final String avatar;
  final double balance; 
  final List<Transaction> transactions; 

  Person({
    required this.uid,
    required this.name,
    required this.phone,
    required this.avatar,
    this.balance = 0.0,
    List<Transaction>? transactions,
  }) : transactions = transactions ?? [];
}