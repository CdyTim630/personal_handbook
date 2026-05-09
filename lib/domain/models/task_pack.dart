import 'package:flutter/cupertino.dart';

class TaskPack {
  final String id;
  final String name;
  final String tagline;
  final String description;
  final IconData icon;
  final Color color;
  final List<TaskPackItem> tasks;
  final TaskPackPrice price;
  final String? districtFocus;
  final String estimatedDuration;
  final List<String> highlights;

  const TaskPack({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.icon,
    required this.color,
    required this.tasks,
    required this.price,
    this.districtFocus,
    required this.estimatedDuration,
    required this.highlights,
  });

  bool get isFree => price.amount == 0;
}

class TaskPackItem {
  final String title;
  final String hint;
  final String? themeId;

  const TaskPackItem({
    required this.title,
    required this.hint,
    this.themeId,
  });
}

class TaskPackPrice {
  final int amount;
  final String currency;

  const TaskPackPrice({required this.amount, this.currency = 'NT\$'});

  static const free = TaskPackPrice(amount: 0);

  String get display => amount == 0 ? '免費' : '$currency$amount';
}
