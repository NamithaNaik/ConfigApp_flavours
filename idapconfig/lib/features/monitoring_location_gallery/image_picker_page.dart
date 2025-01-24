import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ImagePickerPage extends StatefulWidget {
  @override
  _ImagePickerPageState createState() => _ImagePickerPageState();
}

class _ImagePickerPageState extends State<ImagePickerPage> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      File originalFile = File(pickedFile.path);
      File? compressedFile = await _compressImage(originalFile);

      setState(() {
        _selectedImage = compressedFile;
      });
    }
  }

  Future<File?> _compressImage(File file) async {
  final tempDir = await getTemporaryDirectory();
  final targetPath = path.join(tempDir.path, "compressed_${path.basename(file.path)}");
  int quality = 90; // Start with high quality
  int step = 1; // Reduce quality in steps to avoid drastic loss

  File? compressedFile = file;

  while (compressedFile != null && await compressedFile.length() > 100 * 1024) {
    final XFile? compressedXFile = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: quality,
      minWidth: 800,
      minHeight: 800,
    );

    compressedFile = compressedXFile != null ? File(compressedXFile.path) : null;

    // Reduce quality for further compression
    quality -= step;

    // Break to prevent endless loop if quality is too low
    if (quality <= 10) {
      break;
    }
  }

  // Return the last valid compressed file
  return compressedFile;
}

 


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Image Picker & Compressor'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _selectedImage != null
                ? Image.file(
                    _selectedImage!,
                    height: 300,
                  )
                : Text('No image selected'),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => _pickImage(ImageSource.camera),
                  child: Text('Camera'),
                ),
                ElevatedButton(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  child: Text('Gallery'),
                ),
               
              ],
            ),
          ],
        ),
      ),
    );
  }
}
