import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'dart:convert';

class GenerationSummaryScreen extends StatefulWidget {
  
  final String contentSummary;

  const GenerationSummaryScreen({
    super.key,
    required this.contentSummary,
   
  });

  @override
  State<GenerationSummaryScreen> createState() => _GenerationSummaryScreenState();
}




//eto ung page after ma generate ung sa AI, choices kung saan issave na folder and change ng label

class _GenerationSummaryScreenState extends State<GenerationSummaryScreen> {
  final TextEditingController _labelController = TextEditingController();
  
  String? _selectedFolderName;
 
  Color _selectedFolderColor = const Color(0xFFDCDFE4); 
  
  List<Map<String, dynamic>> _folders = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFolders(initialLoad: true);
    
    _labelController.text = widget.contentSummary;
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _loadFolders({bool initialLoad = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedFolders = prefs.getString('folders');
    if (savedFolders != null) {
      setState(() {
        _folders = List<Map<String, dynamic>>.from(json.decode(savedFolders));
      });
      
      if (initialLoad && _folders.isNotEmpty && _selectedFolderName == null) {
      
        _updateSelectedFolder(_folders.first['name']);
      }
    }
  }

  void _updateSelectedFolder(String folderName) {
    
    final folder = _folders.firstWhere(
      (f) => f['name'] == folderName,
     
      orElse: () => {'color': const Color(0xFFDCDFE4).value}, 
    );
    setState(() {
      _selectedFolderName = folderName;
      _selectedFolderColor = Color(folder['color']);
    });
  }
  
  Future<void> _showCreateFolderDialog() async {
    final TextEditingController nameController = TextEditingController();
    Color selectedColor = Colors.blue;

    final String? newFolderName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Folder'),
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
                  builder: (context, setState) {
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
              onPressed: () async {
                final name = nameController.text.trim();
                if (name.isNotEmpty) {
                  await _addFolderAndSave(name, selectedColor);
                  Navigator.pop(context, name); 
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    if (newFolderName != null) {
      await _loadFolders(); 
      _updateSelectedFolder(newFolderName);
    }
  }

  Future<void> _addFolderAndSave(String name, Color color) async {
    final newFolder = {
      'name': name, 
      'color': color.value, 
      'generatedContent': [],
    };
   
    setState(() {
      _folders.add(newFolder);
    });
    
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('folders', json.encode(_folders));
  }


  void _saveGeneratedContent() async {
    final label = _labelController.text.trim();
    if (_selectedFolderName == null || label.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_selectedFolderName == null ? 'Please select a folder to save.' : 'Please label the content.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> currentFolders = _folders;
    
    
    final folderIndex = currentFolders.indexWhere((f) => f['name'] == _selectedFolderName);

    if (folderIndex != -1) {
      final newGeneratedItem = {
        'name': label,
        'timestamp': DateTime.now().toIso8601String().substring(0, 10),
        'reviewer_content': 'AI summary of your notes: $label',
        'flashcard_data': [
          {'question': 'What is the main topic of $label?', 'answer': 'The topic is $label.'},
          {'question': 'Define a key term from the text.', 'answer': 'Key Term = AI Generation.'},
        ],
      };

      if (currentFolders[folderIndex]['generatedContent'] == null) {
        currentFolders[folderIndex]['generatedContent'] = [];
      }
      currentFolders[folderIndex]['generatedContent'].add(newGeneratedItem);
      
      await prefs.setString('folders', json.encode(currentFolders));
    }
    
    setState(() {
      _isLoading = false;
    });

    Navigator.popUntil(context, (route) => route.isFirst);
    Navigator.pushReplacementNamed(context, '/courses');
  }

  @override
  Widget build(BuildContext context) {
    
    final List<String> folderNames = _folders.map((f) => f['name'] as String).toList();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generated Contents'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              
              TextField(
                controller: _labelController,
                decoration: InputDecoration(
                  labelText: 'Name/Label for this Reviewer',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.drive_file_rename_outline),
                ),
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 30),
              
             

             
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _selectedFolderColor.withOpacity(0.8), 
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Preview: "${_labelController.text}"',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),



                    // reviewer na button
                    ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Viewing Reviewer (Summary)')),
                        );
                      },
                      icon: const Icon(Icons.notes),
                      label: const Text('Reviewer (Summary)'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                    const SizedBox(height: 10),



                    // flash card
                    ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Viewing Flash Cards (Quiz)')),
                        );
                      },
                      icon: const Icon(Icons.quiz),
                      label: const Text('Flash Cards (Quiz)'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              
              // pang select kung saan na folder i ssave
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Select Folder',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.folder_open),
                ),
               
                initialValue: folderNames.contains(_selectedFolderName) ? _selectedFolderName : null,
                hint: const Text('Choose a Course Folder to save'),
                items: [
                  ...folderNames.map((String folderName) {
                    return DropdownMenuItem<String>(
                      value: folderName,
                      child: Text(folderName),
                    );
                  }).toList(),
                  const DropdownMenuItem<String>(
                    value: 'New Folder',
                    child: Text('Create New Folder...', style: TextStyle(fontStyle: FontStyle.italic)),
                  ),
                ],
                onChanged: (String? newValue) {
                  if (newValue == 'New Folder') {
                   
                    setState(() { _selectedFolderName = null; }); 
                    _showCreateFolderDialog(); 
                  } else if (newValue != null) {
                    _updateSelectedFolder(newValue);
                  }
                },
              ),
              const SizedBox(height: 30),
              
              //save button
              ElevatedButton(
                onPressed: _isLoading || _selectedFolderName == null || _labelController.text.trim().isEmpty ? null : _saveGeneratedContent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB3DFFF),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.black)
                    : const Text(
                        'Save to Folder',
                        style: TextStyle(fontSize: 18, fontFamily: 'AppleGaramond'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}