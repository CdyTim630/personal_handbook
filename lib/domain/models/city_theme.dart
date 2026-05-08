import 'package:flutter/cupertino.dart';

class CityTheme {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final int targetCount;

  const CityTheme({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.targetCount,
  });
}
