import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'dart:convert';
import '../widgets/bottom_nav_bar.dart';
import 'folder_detail_screen.dart'; 

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
 
  int _selectedIndex = 1; 
  List<Map<String, dynamic>> folders = [];

  @override
  void initState() {
    super.initState();
    _loadFolders();
  }

 
  Future<void> _loadFolders() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedFolders = prefs.getString('folders');
    if (savedFolders != null) {
      setState(() {
        folders = List<Map<String, dynamic>>.from(json.decode(savedFolders))
            .map((folder) => {
                  ...folder,
                  'generatedContent': (folder['generatedContent'] as List<dynamic>? ?? [])
                      .map((content) => content as Map<String, dynamic>)
                      .toList(),
                })
            .toList();
      });
    }
  }

  Future<void> _saveFolders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('folders', json.encode(folders));
  }
  
  void _updateFolderContent(int folderIndex, List<dynamic> newContent) {
    setState(() {
      folders[folderIndex]['generatedContent'] = newContent;
    });
    _saveFolders();
  }

  //pang navigate
  void _onNavTap(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
    });
    switch (index) {
      case 0: // Home
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 1: // Courses
        break;
    }
  }

  void _showFolderDialog({int? editIndex}) {
    final TextEditingController nameController = TextEditingController(
      text: editIndex != null ? folders[editIndex]['name'] : '',
    );

    Color selectedColor = editIndex != null
        ? Color(folders[editIndex]['color'])
        : Colors.blue;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(editIndex == null ? 'Add Folder' : 'Edit Folder'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Folder Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                StatefulBuilder(
                  builder: (BuildContext context, StateSetter setState) {
                    return ColorPicker(
                      pickerColor: selectedColor,
                      onColorChanged: (color) {
                        setState(() { 
                           selectedColor = color;
                        });
                      },
                      pickerAreaHeightPercent: 0.8,
                      enableAlpha: false,
                      displayThumbColor: true,
                      paletteType: PaletteType.hsvWithHue,
                    );
                  }
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isNotEmpty) {
                  if (editIndex == null) {
                    _addFolder(name, selectedColor);
                  } else {
                    _editFolder(editIndex, name, selectedColor);
                  }
                  Navigator.pop(context);
                }
              },
              child: Text(editIndex == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
  }

  void _addFolder(String name, Color color) {
    setState(() {
      folders.add({'name': name, 'color': color.value, 'generatedContent': <Map<String, dynamic>>[]});
    });
    _saveFolders();
  }

  void _editFolder(int index, String newName, Color newColor) {
    setState(() {
      folders[index]['name'] = newName;
      folders[index]['color'] = newColor.value;
    });
    _saveFolders();
  }

  void _deleteFolder(int index) {
    setState(() {
      folders.removeAt(index);
    });
    _saveFolders();
  }
  
//interface :)))
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,


      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Courses',
                    style: TextStyle(
                      fontSize: 50,
                      fontFamily: 'AppleGaramond',
                      letterSpacing: -1.5,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Container(
                    height: 30,
                    width: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFB3DFFF),
                      border: Border.all(color: Colors.black54),
                    ),
                    child: IconButton(
                      iconSize: 20,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.add, color: Colors.black87),
                      onPressed: () => _showFolderDialog(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Expanded(
                child: folders.isEmpty
                    ? const Center(
                        child: Text(
                          'No folders yet. Tap + to add one!',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                            fontFamily: 'Inter',
                          ),
                        ),
                      )
                    : GridView.builder(
                        itemCount: folders.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1.1,
                        ),
                        itemBuilder: (context, index) {
                          final folder = folders[index];
                          final color = Color(folder['color']);
                          final generatedContent = folder['generatedContent'] ?? []; 
                          
                          return GestureDetector(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => FolderDetailScreen(
                                    folderName: folder['name'],
                                    folderColor: color,
                                    generatedContent: generatedContent, 
                                    onUpdateFolder: (newContent) {
                                      _updateFolderContent(index, newContent);
                                    },
                                  ),
                                ),
                              );
                              _loadFolders();
                            },
                            child: Card(
                              color: color.withOpacity(0.9),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        folder['name'],
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          fontFamily: 'Inter',
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 4,
                                    top: 4,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit,
                                              color: Colors.white, size: 20),
                                          onPressed: () =>
                                              _showFolderDialog(editIndex: index),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete,
                                              color: Colors.white, size: 20),
                                          onPressed: () =>
                                              _deleteFolder(index),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
      ),
    );
  }
}