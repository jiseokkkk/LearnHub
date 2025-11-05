import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/upload_options_dialog.dart';
import 'generation_summary_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  List<Map<String, dynamic>> tasks = [];
  String displayName = "User"; //default if wala nilagay sa sign up

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await _loadTasks();
      _loadDisplayName();
    });
  }

  
  void _loadDisplayName() {
    final user = FirebaseAuth.instance.currentUser;
    setState(() {
      displayName = user?.displayName ?? user?.email?.split('@').first ?? 'User';
    });
  }

 
  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final String userKey = 'tasks_$uid';
    final String? storedTasks = prefs.getString(userKey);

    if (storedTasks != null) {
      setState(() {
        tasks = List<Map<String, dynamic>>.from(jsonDecode(storedTasks));
      });
    } else {
      setState(() {
        tasks = [];
      });
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final String userKey = 'tasks_$uid';
    prefs.setString(userKey, jsonEncode(tasks));
  }

  void _addTask(String taskName) {
    setState(() {
      tasks.add({'name': taskName, 'isDone': false});
    });
    _saveTasks();
  }

  void _toggleTaskDone(int index) {
    setState(() {
      tasks[index]['isDone'] = !tasks[index]['isDone'];
    });
    _saveTasks();
  }

  void _deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
    _saveTasks();
  }


//simple task list maker


  void _showAddTaskDialog() {
    final TextEditingController _taskController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add a Task"),
          content: TextField(
            controller: _taskController,
            decoration: const InputDecoration(hintText: "Enter task name"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (_taskController.text.trim().isNotEmpty) {
                  _addTask(_taskController.text.trim());
                  Navigator.pop(context);
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  //action nung floating button

  void _onUploadTapped() async {
    showDialog(
      context: context,
      builder: (context) => UploadOptionsDialog(
        onCameraScan: () {
          _simulateAIGeneration('Handwritten Notes');
        },
        onFileUpload: () {
          _simulateAIGeneration('Uploaded File');
        },
      ),
    );
  }


//fake AI generation (pang placeholder lang/demo)
  void _simulateAIGeneration(String type) {
    Navigator.pop(context);
    final String simulatedSummary = type.contains('Notes')
        ? 'Calculus Chapter 3 Notes'
        : 'Theories of Relativity PDF';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            GenerationSummaryScreen(contentSummary: simulatedSummary),
      ),
    );
  }

//logout function sa homescreen
  void _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  void _onNavTap(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    switch (index) {
      case 1:
        Navigator.pushReplacementNamed(context, '/courses');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String dateString = DateFormat('MMMM d, EEEE').format(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Colors.black),
            onPressed: _handleLogout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onUploadTapped,
        tooltip: 'Capture or Upload Notes',
        backgroundColor: const Color.fromARGB(255, 220, 225, 228),
        child: const Icon(Icons.camera_alt_outlined, color: Colors.black),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 1),
              Text(
                'Hello, $displayName',
                style: const TextStyle(
                  fontSize: 50,
                  fontFamily: 'AppleGaramond',
                  letterSpacing: -1.5,
                ),
              ),
              Text(
                dateString,
                style: const TextStyle(fontSize: 12, fontFamily: 'Inter'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'To-do',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 30,
                    height: 30,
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
                      onPressed: _showAddTaskDialog,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: tasks.isEmpty
                    ? const Center(
                        child: Text(
                          'No task at the moment\nTap the + to add.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: IconButton(
                                icon: Icon(
                                  task['isDone']
                                      ? Icons.check_circle
                                      : Icons.circle_outlined,
                                  color: task['isDone']
                                      ? const Color.fromARGB(255, 101, 119, 155)
                                      : Colors.grey,
                                ),
                                onPressed: () => _toggleTaskDone(index),
                              ),
                              title: Text(
                                task['name'],
                                style: TextStyle(
                                  fontSize: 16,
                                  decoration: task['isDone']
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                color:
                                    const Color.fromARGB(255, 61, 61, 61),
                                onPressed: () => _deleteTask(index),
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
        onTap: (index) {
          if (index != 3) _onNavTap(index);
        },
      ),
    );
  }
}
