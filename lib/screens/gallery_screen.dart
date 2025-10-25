import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:personal_journal/models/journal_entry.dart';
import 'package:personal_journal/screens/journal_detail_screen.dart';
import 'package:personal_journal/services/database_service.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: DatabaseService().getJournalBox().listenable(),
      builder: (context, Box<JournalEntry> box, _) {
        final imageEntries = box.values
            .where((entry) => entry.imagePath != null)
            .toList()
            .cast<JournalEntry>();

        if (imageEntries.isEmpty) {
          return const Center(
            child: Text(
              'Galeri masih kosong.',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(8.0),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8.0,
            mainAxisSpacing: 8.0,
          ),
          itemCount: imageEntries.length,
          itemBuilder: (context, index) {
            final entry = imageEntries[index];
            return GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => JournalDetailScreen(entry: entry),
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: Image.file(
                  File(entry.imagePath!),
                  fit: BoxFit.cover,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
