import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:personal_journal/models/journal_entry.dart';

class DatabaseService {
  static const String _boxName = 'journalBox';

  Future<void> init() async {
    final appDocumentDir = await getApplicationDocumentsDirectory();
    await Hive.initFlutter(appDocumentDir.path);

    if (!Hive.isAdapterRegistered(JournalEntryAdapter().typeId)) {
      Hive.registerAdapter(JournalEntryAdapter());
    }

    await Hive.openBox<JournalEntry>(_boxName);
  }

  Box<JournalEntry> getJournalBox() {
    return Hive.box<JournalEntry>(_boxName);
  }

  // Menambahkan entri baru
  Future<void> addEntry(JournalEntry entry) async {
    final box = getJournalBox();
    await box.add(entry);
  }

  // Memperbarui entri yang sudah ada
  Future<void> updateEntry(int key, JournalEntry entry) async {
    final box = getJournalBox();
    await box.put(key, entry);
  }

  // Menghapus entri
  Future<void> deleteEntry(int key) async {
    final box = getJournalBox();
    final entry = box.get(key);

    // Hapus juga file gambar dari penyimpanan jika ada
    if (entry?.imagePath != null) {
      final imageFile = File(entry!.imagePath!);
      if (await imageFile.exists()) {
        await imageFile.delete();
      }
    }
    await box.delete(key);
  }
}
