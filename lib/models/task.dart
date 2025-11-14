import 'package:hive_flutter/hive_flutter.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  bool isCompleted;

  @HiveField(2)
  DateTime createdAt;

  Task({
    required this.title,
    this.isCompleted = false,
    required this.createdAt,
  });

}