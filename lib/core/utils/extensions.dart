import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension FileExtensions on File {
  Future<String> toBase64() async {
    List<int> imageBytes = await readAsBytes();
    return base64Encode(imageBytes);
  }
}

extension StringExtensions on String {
  DateTime? toDateTime() {
    return DateTime.tryParse(this);
  }

  Image get asBase64Image {
    return Image.memory(base64Decode(this));
  }

  // Helper to get formatted currency
  String get asCurrency {
    final format = NumberFormat.simpleCurrency(name: 'GHS');
    return format.format(double.tryParse(this) ?? 0);
  }
}

extension DateTimeExtensions on DateTime {
  String get formattedDate {
    return DateFormat('MMM dd, yyyy').format(this);
  }

  String get formattedDateTime {
    return DateFormat('MMM dd, yyyy HH:mm').format(this);
  }
}

extension DoubleExtensions on double {
  String get asCurrency {
    final format = NumberFormat.simpleCurrency(name: 'GHS', decimalDigits: 2);
    return format.format(this);
  }
}
