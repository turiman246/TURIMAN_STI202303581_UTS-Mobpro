import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:personal_journal/models/journal_entry.dart';
import 'package:personal_journal/services/database_service.dart';
import 'package:personal_journal/widgets/journal_entry_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _dbService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _dbService.getJournalBox().listenable(),
      builder: (context, Box<JournalEntry> box, _) {
        final entries = box.values.toList().cast<JournalEntry>();
        final keys = box.keys.toList().cast<int>();

        if (entries.isEmpty) {
          return const Center(
            child: Text(
              'Belum ada catatan.\nTekan tombol + untuk memulai.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }

        // Urutkan catatan dari yang terbaru
        final sortedMap = Map.fromIterables(keys, entries);
        final sortedKeys = sortedMap.keys.toList(growable: false)
          ..sort(
              (k1, k2) => sortedMap[k2]!.date.compareTo(sortedMap[k1]!.date));

        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: sortedKeys.length,
          itemBuilder: (context, index) {
            final key = sortedKeys[index];
            final entry = sortedMap[key]!;
            return JournalEntryCard(entry: entry, entryKey: key);
          },
        );
      },
    );
  }
}
