import 'package:flutter/material.dart';
import 'app_en.dart';
import 'app_ar.dart';

// Global locale notifier
final localeNotifier = ValueNotifier<Locale>(const Locale('en'));

// Get strings based on current locale
dynamic get S {
  if (localeNotifier.value.languageCode == 'ar') {
    return AppStringsAr;
  }
  return AppStrings;
}

bool get isArabic => localeNotifier.value.languageCode == 'ar';
