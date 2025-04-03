import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:idap_configuration_app/data/repository/image_repository.dart';
import 'package:idap_configuration_app/model/monitor/monitoring_location.dart';
import 'package:idap_configuration_app/util/idap_util.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ImageUploadPage extends StatefulWidget {
  final ImageRepository imageRepository;
  final int currentCount;
  final MonitoringLocation monitoringLocation;

  const ImageUploadPage({
    super.key,
    required this.currentCount,
    required this.imageRepository,
    required this.monitoringLocation,
  });
  
  @override
  _ImagePickerPageState createState() => _ImagePickerPageState();
}

class _ImagePickerPageState extends State<ImageUploadPage> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _imageNameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final int maxNoteCharCount = 100;
  final int maxNameCharCount = 50;

  int _noteCharCount = 0;
  int _nameCharCount = 0;
  String? _originalFileName;
  bool _isCompressing = false;
  bool _isUploading = false;
  int count = 0;

  @override
  void initState() {
    super.initState();
    count = widget.currentCount;

  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      File originalFile = File(pickedFile.path);

      _originalFileName = IdapUtil.formatMonitoringLocationLabel(widget.monitoringLocation.label!, count,maxNameCharCount);
      
      
      setState(() {
        _isCompressing = true;
        _selectedImage = null; // Hide previous image while compressing
      });

      File? compressedFile = await _compressImage(originalFile);

      setState(() {
        _selectedImage = compressedFile;
        _imageNameController.text = _originalFileName ?? "";
        _nameCharCount = _imageNameController.text.length;
        _isCompressing = false;
      });
    }
  }

  Future<File?> _compressImage(File file) async {
    return IdapUtil.compressFile(file, 100 * 1024);
  }
 
  void _uploadImage() async{

    setState(() {
      _isUploading = true; // Start showing upload indicator
    });

    try{
        await widget.imageRepository.uploadMeasurementLocationImage(widget.monitoringLocation.id!, _selectedImage!.path, _imageNameController.text, _noteController.text);
        count++;
        _showSuccessDialog();
    }catch(e){
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not upload image. Please try again later.")),
      );
    }finally{
      setState(() {
        _isUploading = false; // Stop showing upload indicator
      });
    }
      
    
  }

  void _showSuccessDialog() {
  showDialog(
    context: context,
    barrierDismissible: false, // Prevent accidental dismiss
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: Colors.white,
        content: SingleChildScrollView( // Prevent overflow by making it scrollable
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Green Checkmark Icon
              Container(
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                padding: EdgeInsets.all(5),
                child: Icon(Icons.check_circle, color: Colors.green, size: 60),
              ),

              SizedBox(height: 16),

              // Success Message
              Text(
                "Upload Successful",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 16),

              // Action Buttons (Wrapped in Row)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Upload Another Button
                  Flexible(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context); // Close dialog
                        _resetState(); // Reset state for a new upload
                      },
                      child: Text("Upload Another",style: TextStyle(fontSize: 12),),
                    ),
                  ),

                  // Go to Gallery Button
                  Flexible(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        Navigator.pop(context); // Close dialog
                        Navigator.pop(context,true); // Navigate back
                      },
                      child: Text("Gallery", style: TextStyle(color: Colors.white,fontSize: 12)),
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


  void _resetState() {
    setState(() {
      _selectedImage = null;
      _imageNameController.clear();
      _noteController.clear();
      _noteCharCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus(); // Hide keyboard when tapping outside
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text('Upload Image'),
          backgroundColor: Colors.white,
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(), // Add smooth bounce scrolling
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              children: [
                // Buttons Row at the top
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: Icon(Icons.camera_alt, color: Colors.grey[800]),
                        label: Text('Camera', style: TextStyle(color: Colors.grey[800])),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        icon: Icon(Icons.photo, color: Colors.grey[800]),
                        label: Text('Gallery', style: TextStyle(color: Colors.grey[800])),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        ),
                      ),
                    ),
                  ],
                ),

                // Image Display & Animation
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _selectedImage != null
                          ? Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                              ),
                              child: Image.file(
                                _selectedImage!,
                                width: double.infinity,
                                fit: BoxFit.contain, // Maintain aspect ratio
                              ),
                            )
                          : Container(
                              height: 200,
                              width: double.infinity,
                              color: Colors.grey[300],
                              child: Center(
                                child: !_isCompressing ? Text('No image selected', style: TextStyle(fontSize: 18)) : Text('', style: TextStyle(fontSize: 18)) // Only show image if it's not compressing,
                              ),
                            ),

                      // Show "Compressing..." message with animation
                      if (_isCompressing)
                        Positioned.fill(
                          child: Container(
                            color: Colors.black.withOpacity(0.5),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(color: Colors.white),
                                SizedBox(height: 10),
                                AnimatedOpacity(
                                  opacity: _isCompressing ? 1.0 : 0.0,
                                  duration: Duration(milliseconds: 500),
                                  child: Text(
                                    "Compressing file...",
                                    style: TextStyle(color: Colors.white, fontSize: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Hide fields until an image is selected
                if (_selectedImage != null) ...[
                  SizedBox(height: 10),

                  // Editable Image Name
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: TextField(
                      controller: _imageNameController,
                      readOnly: _isUploading,
                      maxLength: maxNameCharCount,
                      canRequestFocus: !_isUploading,
                      onChanged: (text) {
                      setState(() {
                        _nameCharCount = text.length;
                      });
                    },
                    decoration: InputDecoration(
                      labelText: "Descriptive Name",
                      border: OutlineInputBorder(),
                      helperText: "Max $maxNameCharCount characters ($_nameCharCount/$maxNameCharCount)"
                    ),
                    ),
                  ),

                  SizedBox(height: 10),

                  // Note Section with Character Counter
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: TextField(
                      controller: _noteController,
                      readOnly: _isUploading,
                      canRequestFocus: !_isUploading,
                      maxLength: maxNoteCharCount,
                      maxLines: 3,
                      onChanged: (text) {
                        setState(() {
                          _noteCharCount = text.length;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: "Note",
                        border: OutlineInputBorder(),
                        helperText: "Max $maxNoteCharCount characters ($_noteCharCount/$maxNoteCharCount)",
                      ),
                    ),
                  ),

                  SizedBox(height: 20),

                  // Upload Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _uploadImage,
                        icon: _isUploading
                            ? const SizedBox(
                                width: 25, // Set the width
                                height: 25, // Set the height
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 3, // Optional: Adjust thickness
                                ),
                              )
                            : Icon(Icons.cloud_upload,color: Colors.white,size: 20,),
                        label: _isUploading ? Text("Uploading", style: TextStyle(color: Colors.white, fontSize: 16)):Text("Upload", style: TextStyle(color: Colors.white, fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding: EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Extra scrollable space
                  SizedBox(height: 200),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
