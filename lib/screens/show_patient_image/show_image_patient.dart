import 'package:flutter/material.dart';

import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:path/path.dart' as path;

class ImagePickerScreen extends StatefulWidget {
  final String patientId;

  const ImagePickerScreen({Key? key, required this.patientId}) : super(key: key);

  @override
  _ImagePickerScreenState createState() => _ImagePickerScreenState();
}

class _ImagePickerScreenState extends State<ImagePickerScreen> {
  List<File> _images = [];
  int _currentImageIndex = 0;
  String? _folderPath;

  // Placeholder for getting the patient's name
  Future<String> getPatientName(String patientId) async {
    // You will provide the code for this function
    return "";
  }

  Future<void> _pickAndSaveImage() async {
    // FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image);
    //
    // if (result != null) {
    //   PlatformFile file = result.files.first;
    //   File imageFile = File(file.path!);
    //
    //   // Step 1: Get or create the patient's folder
    //   Directory appDocumentsDirectory = await getApplicationDocumentsDirectory();
    //   String patientFolder = path.join(appDocumentsDirectory.path, "Patients", widget.patientId);
    //   Directory folder = Directory(patientFolder);
    //
    //   if (!await folder.exists()) {
    //     await folder.create(recursive: true);
    //   }
    //
    //   // Step 2: Copy the selected image to the patient's folder
    //   String fileName = path.basename(imageFile.path);
    //   File newImage = await imageFile.copy(path.join(folder.path, fileName));
    //
    //   // Step 3: Update the UI
    //   setState(() {
    //     _folderPath = folder.path;
    //     _images.add(newImage);
    //     _currentImageIndex = _images.length - 1; // Show the latest image
    //   });
    // }
  }

  Future<void> _loadPatientImages() async {
    Directory appDocumentsDirectory = await getApplicationDocumentsDirectory();
    String patientFolder = path.join(appDocumentsDirectory.path, "Patients", widget.patientId);
    Directory folder = Directory(patientFolder);

    if (await folder.exists()) {
      List<FileSystemEntity> files = folder.listSync();
      List<File> images = files
          .where((file) => file is File && _isImage(file.path))
          .map((file) => File(file.path))
          .toList();

      setState(() {
        _folderPath = folder.path;
        _images = images;
        _currentImageIndex = _images.isNotEmpty ? 0 : -1;
      });
    }
  }

  bool _isImage(String filePath) {
    final extensions = ['.jpg', '.jpeg', '.png', '.gif'];
    return extensions.any((ext) => filePath.toLowerCase().endsWith(ext));
  }

  @override
  void initState() {
    super.initState();
    _loadPatientImages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('صور المريض'), // Patient Images -> صور المريض
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_images.isNotEmpty && _currentImageIndex >= 0)
            Expanded(
              child: Image.file(
                _images[_currentImageIndex],
                width: double.infinity,
                fit: BoxFit.contain,
              ),
            )
          else
            Expanded(child: Center(child: Text('لا توجد صورة متاحة.'))), // No image available. -> لا توجد صورة متاحة.

          SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_images.length > 1)
                IconButton(
                  icon: Icon(Icons.arrow_back),
                  onPressed: () {
                    setState(() {
                      _currentImageIndex = (_currentImageIndex - 1) % _images.length;
                    });
                  },
                ),

              Text(_images.isNotEmpty
                  ? "صورة ${_currentImageIndex + 1} / ${_images.length}" // Image X / Y -> صورة X / Y
                  : "لا توجد صور"), // No Images -> لا توجد صور

              if (_images.length > 1)
                IconButton(
                  icon: Icon(Icons.arrow_forward),
                  onPressed: () {
                    setState(() {
                      _currentImageIndex = (_currentImageIndex + 1) % _images.length;
                    });
                  },
                ),
            ],
          ),

          SizedBox(height: 10),

          ElevatedButton(
            onPressed: _pickAndSaveImage,
            child: Text('اختر واحفظ الصورة'), // Pick and Save Image -> اختر واحفظ الصورة
          ),

          SizedBox(height: 10),

          if (_folderPath != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('تم حفظ الصور في: $_folderPath'), // Images saved in: -> تم حفظ الصور في:
            ),
        ],
      ),
    );
  }
}
