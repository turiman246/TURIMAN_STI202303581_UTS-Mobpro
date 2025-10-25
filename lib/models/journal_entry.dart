import 'package:hive/hive.dart';

part 'journal_entry.g.dart'; // File ini akan digenerate nanti

@HiveType(typeId: 0)
class JournalEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String text;

  @HiveField(2)
  final String? imagePath; // Diubah dari File ke String

  @HiveField(3)
  final DateTime date;

  JournalEntry({
    required this.id,
    required this.text,
    this.imagePath,
    required this.date,
  });
}
