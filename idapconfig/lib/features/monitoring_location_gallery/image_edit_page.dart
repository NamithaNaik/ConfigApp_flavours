import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:idap_configuration_app/data/repository/image_repository.dart';
import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/model/images/ml/ml_images_response.dart';
import 'package:idap_configuration_app/model/monitor/monitoring_location.dart';
import 'package:idap_configuration_app/util/idap_util.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ImageEditPage extends StatefulWidget {
  final ImageRepository imageRepository;
  final MLImageItem imageItem;
  final Map<String, String> headers;
  final MonitoringLocation monitoringLocation;
  
  const ImageEditPage({
    super.key,
    required this.imageRepository,
    required this.imageItem,
    required this.headers,
    required this.monitoringLocation,
  });

  @override
  _ImageEditPageState createState() => _ImageEditPageState();
}

class _ImageEditPageState extends State<ImageEditPage> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _descriptiveNameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final int maxNoteCharCount = 100;
  final int maxNameCharCount = 50;

  int _noteCharCount = 0;
  int _nameCharCount = 0;
  
  bool _isCompressing = false;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _descriptiveNameController.text = widget.imageItem.descriptiveFileName ?? "";
    _noteController.text = widget.imageItem.note ?? "";
    _noteCharCount = _noteController.text.length;
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      File originalFile = File(pickedFile.path);

      setState(() {
        _isCompressing = true;
        _selectedImage = null;
      });

      File? compressedFile = await _compressImage(originalFile);

      setState(() {
        _selectedImage = compressedFile;
        _isCompressing = false;
      });
    }
  }

  Future<File?> _compressImage(File file) async {
    return IdapUtil.compressFile(file, 100 * 1024);
  }

  void _updateImage() async {
    setState(() {
      _isUploading = true;
    });

    try {
      await widget.imageRepository.updateMeasurementLocationImage(
        widget.imageItem.attachmentId,
        _selectedImage?.path ?? "",
        _descriptiveNameController.text,
        _noteController.text,
      );
      _showSuccessDialog();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not update image. Please try again later.")),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: Colors.white,
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(5),
                  child: const Icon(Icons.check_circle, color: Colors.green, size: 60),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Update Successful",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Flexible(
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context,true);
                          Navigator.pop(context,true);
                          Navigator.pop(context,true);
                        },
                        child: const Text("OK", style: TextStyle(fontSize: 14)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Edit Image'),
          backgroundColor: Colors.white,
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              children: [
                // Image Selection Buttons
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: Icon(Icons.camera_alt, color: Colors.grey[800]),
                        label: Text('Camera', style: TextStyle(color: Colors.grey[800])),
                        style: TextButton.styleFrom(backgroundColor: Colors.white),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        icon: Icon(Icons.photo, color: Colors.grey[800]),
                        label: Text('Gallery', style: TextStyle(color: Colors.grey[800])),
                        style: TextButton.styleFrom(backgroundColor: Colors.white),
                      ),
                    ),
                  ],
                ),

                // Image Display
                Padding(
                  padding: const EdgeInsets.only(bottom: 30,left: 15,right: 15),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _selectedImage != null
                          ? Image.file(_selectedImage!, width: double.infinity, fit: BoxFit.contain)
                          : Image.network(
                            "${IdapProperties.getAll().idapAdminApiBaseUrl}${IdapProperties.getAll().downloadMlImageUrl.replaceAll("{attachmentId}", widget.imageItem.attachmentId.toString())}", 
                            headers: widget.headers,
                            width: double.infinity, 
                            fit: BoxFit.contain),
                      if (_isCompressing)
                        Positioned.fill(
                          child: Container(
                            color: Colors.black.withOpacity(0.5),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(color: Colors.white),
                                SizedBox(height: 10),
                                Text("Compressing file...", style: TextStyle(color: Colors.white, fontSize: 16)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Editable Descriptive Name
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: TextField(
                    controller: _descriptiveNameController,
                    readOnly: _isUploading,
                    maxLength: maxNameCharCount,
                    onChanged: (text) {
                      setState(() {
                        _nameCharCount = text.length;
                      });
                    },
                    decoration: InputDecoration(
                      labelText: "Descriptive Name",
                      border: const OutlineInputBorder(),
                      helperText: "Max $maxNameCharCount characters ($_nameCharCount/$maxNameCharCount)"
                    )
                    
                  ),
                ),

                const SizedBox(height: 20),

                // Editable Note
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: TextField(
                    controller: _noteController,
                    readOnly: _isUploading,
                    maxLength: maxNoteCharCount,
                    maxLines: 3,
                    onChanged: (text) {
                      setState(() {
                        _noteCharCount = text.length;
                      });
                    },
                    decoration: InputDecoration(
                      labelText: "Note",
                      border: const OutlineInputBorder(),
                      helperText: "Max $maxNoteCharCount characters ($_noteCharCount/$maxNoteCharCount)",
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Update Button
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _updateImage,
                        icon: _isUploading
                            ? const SizedBox(
                                width: 25, // Set the width
                                height: 25, // Set the height
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 3, // Optional: Adjust thickness
                                ),
                              )
                            : const Icon(Icons.save_rounded,color: Colors.white,size: 20,),
                        label: _isUploading ? const Text("Update", style: TextStyle(color: Colors.white, fontSize: 16)):const Text("Update", style: TextStyle(color: Colors.white, fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 200),
              ],
            ),
          ),
        ),
      ),
    );
  }
}