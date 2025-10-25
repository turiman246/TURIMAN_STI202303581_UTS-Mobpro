import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:personal_journal/models/journal_entry.dart';
import 'package:personal_journal/services/database_service.dart';
import 'package:uuid/uuid.dart';
import 'package:path/path.dart' as p;

class AddNoteScreen extends StatefulWidget {
  final JournalEntry? entryToEdit;
  final int? entryKey;

  const AddNoteScreen({super.key, this.entryToEdit, this.entryKey});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final _textController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final DatabaseService _dbService = DatabaseService();

  String? _imagePath;
  DateTime _selectedDate = DateTime.now();
  bool get _isEditing => widget.entryToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _textController.text = widget.entryToEdit!.text;
      _imagePath = widget.entryToEdit!.imagePath;
      _selectedDate = widget.entryToEdit!.date;
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      // PERBAIKAN BUG: Salin file ke direktori permanen
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = const Uuid().v4() + p.extension(pickedFile.path);
      final savedImage =
          await File(pickedFile.path).copy('${appDir.path}/$fileName');

      setState(() {
        _imagePath = savedImage.path;
      });
    }
  }

  Future<void> _selectDateAndTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      if (pickedTime != null) {
        setState(() {
          _selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  Future<void> _saveEntry() async {
    if (_textController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Teks catatan tidak boleh kosong!')),
      );
      return;
    }

    final newEntry = JournalEntry(
      id: const Uuid().v4(),
      text: _textController.text,
      date: _selectedDate,
      imagePath: _imagePath,
    );

    if (_isEditing) {
      await _dbService.updateEntry(widget.entryKey!, newEntry);
    } else {
      await _dbService.addEntry(newEntry);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Catatan berhasil disimpan!')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah Catatan' : 'Tambah Catatan Baru'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveEntry,
            tooltip: 'Simpan',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildDateTimeField(),
            const SizedBox(height: 20),
            _buildImagePreview(),
            const SizedBox(height: 20),
            TextField(
              controller: _textController,
              maxLines: 15,
              decoration: InputDecoration(
                hintText: 'Tuliskan ceritamu di sini...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimeField() {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.calendar_today, color: Colors.blueAccent),
        title: const Text('Tanggal & Waktu Catatan'),
        subtitle: Text(DateFormat('EEEE, d MMM yyyy, HH:mm', 'id_ID')
            .format(_selectedDate)),
        onTap: _selectDateAndTime,
      ),
    );
  }

  Widget _buildImagePreview() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: _imagePath != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: Image.file(
                  File(_imagePath!),
                  fit: BoxFit.cover,
                ),
              )
            : const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('Ketuk untuk menambah gambar'),
                  ],
                ),
              ),
      ),
    );
  }
}
