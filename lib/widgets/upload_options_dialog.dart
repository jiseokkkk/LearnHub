import 'package:flutter/material.dart';

class UploadOptionsDialog extends StatelessWidget {
  final VoidCallback onCameraScan;
  final VoidCallback onFileUpload;

  const UploadOptionsDialog({
    super.key,
    required this.onCameraScan,
    required this.onFileUpload,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Generate Study Material',
        style: TextStyle(
          fontFamily: 'AppleGaramond',
          fontSize: 24,
          letterSpacing: -0.5,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined),
            title: const Text('Scan Notes with Camera'),
            onTap: () {
              Navigator.pop(context);
              onCameraScan();
            },
          ),
          ListTile(
            leading: const Icon(Icons.insert_drive_file_outlined),
            title: const Text('Upload File (PDF, DOCS, PPT, etc.)'),
            onTap: () {
              Navigator.pop(context);
              onFileUpload();
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}