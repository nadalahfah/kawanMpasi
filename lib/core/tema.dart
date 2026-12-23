import 'package:flutter/material.dart';

const latar = Color(0xFFFAF6F5), garis = Color(0xFFEFE6E4);
const mawar = Color(0xFFC46D7B), mawarMuda = Color(0xFFF8EBEE);
const hijau = Color(0xFF3E6B5C), hijauTua = Color(0xFF2F5247), hijauMuda = Color(0xFFEAF2EF);
const tinta = Color(0xFF2B2426), abu = Color(0xFF6E6265);

final _dasar = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: mawar).copyWith(primary: mawar, onSurface: tinta),
  scaffoldBackgroundColor: latar,
  cardTheme: CardThemeData(
    elevation: 0,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24), side: const BorderSide(color: garis)),
  ),
  chipTheme: const ChipThemeData(
      shape: StadiumBorder(), side: BorderSide(color: garis), backgroundColor: latar, selectedColor: mawar, showCheckmark: false),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
  ),
);

final tema = _dasar;
