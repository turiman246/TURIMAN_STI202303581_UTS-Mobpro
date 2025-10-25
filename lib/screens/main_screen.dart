import 'package:flutter/material.dart';
import 'package:personal_journal/screens/add_note_screen.dart';
import 'package:personal_journal/screens/gallery_screen.dart';
import 'package:personal_journal/screens/home_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    HomeScreen(),
    SizedBox.shrink(), // Placeholder for the FAB
    GalleryScreen(),
  ];

  static const List<String> _titles = <String>[
    'Personal Journal',
    'Tambah Catatan',
    'Galeri',
  ];

  void _onItemTapped(int index) {
    if (index == 1) return; // Ignore tap on the placeholder index
    setState(() {
      _selectedIndex = index;
    });
  }

  void _navigateToAddNote() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AddNoteScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHomePage = _selectedIndex == 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isHomePage ? _titles[0] : _titles[_selectedIndex],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1.0,
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddNote,
        backgroundColor: Colors.blueAccent,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              _buildNavItem(Icons.home, 'Beranda', 0),
              const SizedBox(width: 40), // Placeholder for FAB
              _buildNavItem(Icons.photo_library, 'Galeri', 2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return IconButton(
      icon: Icon(
        icon,
        color: isSelected ? Colors.blueAccent : Colors.grey,
        size: 30,
      ),
      onPressed: () => _onItemTapped(index),
      tooltip: label,
    );
  }
}
