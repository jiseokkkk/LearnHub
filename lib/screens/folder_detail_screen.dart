import 'package:flutter/material.dart';


typedef FolderUpdateCallback = void Function(List<dynamic> newContent);

class FolderDetailScreen extends StatefulWidget {
  final String folderName;
  final Color folderColor;
  final List<dynamic> generatedContent;
  
  final FolderUpdateCallback onUpdateFolder;

  const FolderDetailScreen({
    super.key,
    required this.folderName,
    required this.folderColor,
    required this.generatedContent,
    required this.onUpdateFolder, 
  });



//ung laman ng folder na ginawa


  @override
  State<FolderDetailScreen> createState() => _FolderDetailScreenState();
}

class _FolderDetailScreenState extends State<FolderDetailScreen> {
 
  late List<Map<String, dynamic>> _content;

  @override
  void initState() {
    super.initState();
    
    _content = List<Map<String, dynamic>>.from(widget.generatedContent.map((item) => Map<String, dynamic>.from(item)));
  }

  void _saveChanges() {
    setState(() {}); 

    widget.onUpdateFolder(_content);
  }

  void _deleteContentItem(int index) {
    setState(() {
      _content.removeAt(index);
    });
    _saveChanges();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Content deleted.')),
    );
  }

  Future<void> _showEditLabelDialog(int index) async {
    final TextEditingController nameController =
        TextEditingController(text: _content[index]['name']);

    await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Label'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'New Label',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final newName = nameController.text.trim();
                if (newName.isNotEmpty) {
                  setState(() {
                    _content[index]['name'] = newName;
                  });
                  _saveChanges();
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.folderName,
          style: const TextStyle(
            fontSize: 28,
            fontFamily: 'AppleGaramond',
            letterSpacing: -1.5,
          ),
        ),
        centerTitle: true,
      ),
      body: _content.isEmpty
          ? const Center(
              child: Text(
                'Nothing to see here (yet 😜)\nCapture or upload notes at Home!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color.fromARGB(255, 192, 192, 192),
                  fontSize: 15,
                  fontFamily: 'Inter',
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _content.length,
              itemBuilder: (context, index) {
                final item = _content[index];
                final String contentName = item['name'] ?? 'Untitled Content';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: widget.folderColor.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                contentName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // edit button
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.white, size: 20),
                              onPressed: () => _showEditLabelDialog(index),
                            ),
                            // delete Button
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.white, size: 20),
                              onPressed: () => _deleteContentItem(index),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Generated on: ${item['timestamp'] ?? 'N/A'}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 15),

                        // review btton
                        ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Viewing Reviewer for: $contentName')),
                            );
                          },
                          icon: const Icon(Icons.notes),
                          label: const Text('Reviewer (Summary)'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // flashcard button
                        ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Viewing Flash Cards for: $contentName')),
                            );
                          },
                          icon: const Icon(Icons.quiz),
                          label: const Text('Flash Cards (Quiz)'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}