import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:idap_configuration_app/data/data_provider/image_data_provider.dart';
import 'package:idap_configuration_app/data/repository/image_repository.dart';
import 'package:idap_configuration_app/features/monitoring_location_gallery/full_image_view_page.dart';
import 'package:idap_configuration_app/features/monitoring_location_gallery/image_edit_page.dart';
import 'package:idap_configuration_app/features/monitoring_location_gallery/image_upload_page.dart';
import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/model/images/ml/ml_images_response.dart';
import 'package:idap_configuration_app/model/monitor/monitoring_location.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/local_store.dart';

class MonitoringLocationImageGalleryPage extends StatefulWidget {
  final MonitoringLocation monitoringLocation;

  const MonitoringLocationImageGalleryPage({super.key, required this.monitoringLocation});

  @override
  _MonitoringLocationImageGalleryPageState createState() => _MonitoringLocationImageGalleryPageState();
}

class _MonitoringLocationImageGalleryPageState extends State<MonitoringLocationImageGalleryPage> {
  final ImageRepository imageRepository = ImageRepository(dataProvider: ImageDataProvider());
  List<MLImageItem> _images = [];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _accessToken = "";
  String? _tokenType = "";
  
  bool _isDeleting = false;                                                               

  @override
  void initState() {
    super.initState();
    _initAuthTokens();
    _fetchImages();
  }

  void _initAuthTokens() async {
    _accessToken = await LocalStore.getAccessToken();
    _tokenType = await LocalStore.getTokenType();
  }

  Future<void> _fetchImages({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        _isRefreshing = true;
      });
    } else {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      MLImagesData assetImagesData = await imageRepository.fetchMLImages(widget.monitoringLocation.id!);

      setState(() {
        _images = assetImagesData.images;
        _isLoading = false;
        _isRefreshing = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isRefreshing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error loading images. Please try again."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _openFullImageViewPage(BuildContext context, int selectedIndex) async {
    var result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullImageViewPage(
          images: _images,
          initialIndex: selectedIndex,
          headers: {"Authorization": "$_tokenType $_accessToken"},
          onEdit: _openImageEditPage,
          onDelete: (context, imageItem) => showDeleteConfirmationDialog(context, imageItem),
        ),
      ),
    );

    if (result == true) {
       setState(() {
         _fetchImages(isRefresh: true);
       }); 
    }
  }

  Future<void> _openImageUploadPage(BuildContext context) async {
    var result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageUploadPage(
          currentCount: _images.length,
          imageRepository: imageRepository,
          monitoringLocation: widget.monitoringLocation,
        ),
      ),
    );

    if (result == true) {
      setState(() {
        _isLoading = true;
      });
      _fetchImages(isRefresh: true);
    }
  }

  Future<void> _openImageEditPage(BuildContext context, MLImageItem imageItem) async {
    var result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageEditPage(
          imageRepository: imageRepository,
          monitoringLocation: widget.monitoringLocation,
          imageItem: imageItem,
          headers: {"Authorization": "$_tokenType $_accessToken"},
        ),
      ),
    );

    if (result == true) {
      setState(() {
        _isLoading = true;
      });
      _fetchImages(isRefresh: true);
    }
  }

  Future<void> showDeleteConfirmationDialog(BuildContext context, MLImageItem imageItem) async {
    await showDialog(
      context: context,
      barrierDismissible: false, // Prevent accidental dismiss
      builder: (BuildContext context) {
        return StatefulBuilder(
          // Allows updating UI inside dialog
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              backgroundColor: Colors.white,
              title: const Text("Confirm Deletion", textAlign: TextAlign.center),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warning, color: Colors.red, size: 50),
                  const SizedBox(height: 16),
                  const Text("Are you sure you want to delete this image?", textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  if (_isDeleting) // Show progress indicator while deleting
                    const CircularProgressIndicator()
                ],
              ),
              actions: [
                TextButton(
                  onPressed: _isDeleting ? null : () => Navigator.pop(context), // Disable if deleting
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: _isDeleting
                      ? null
                      : () async {
                          setState(() => _isDeleting = true); // Show progress indicator

                          try {
                            await imageRepository.deleteMLImage(imageItem.attachmentId);
                            setState(() => _isDeleting = false); 

                            Navigator.pop(context,true); // Close dialog on success
                            Navigator.pop(context,true);
                            _fetchImages(); // Refresh gallery
                          } catch (e) {
                            setState(() => _isDeleting = false); // Reset on error
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Failed to delete file. Please try again.")),
                            );
                          }
                        },
                  child: const Text("Yes, Delete", style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Gallery', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Upload Image',
            onPressed: () => _openImageUploadPage(context),
          ),
        ],
        backgroundColor: Colors.white,
        elevation: 3,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _fetchImages(isRefresh: true);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: _isLoading
              ? const Center(child: SpinKitChasingDots(
                                  color: Color.fromRGBO(28, 32, 36, 1),
                                ))
              : _images.isEmpty
                  ? const Center(
                      child: Text(
                        "No Images Uploaded",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey),
                      ),
                    )
                  : GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12.0,
                        mainAxisSpacing: 12.0,
                        childAspectRatio: 0.8, // Adjusts image height for a better layout
                      ),
                      itemCount: _images.length,
                      itemBuilder: (context, index) {
                        final image = _images[index];
                        return GestureDetector(
                          onTap: () => _openFullImageViewPage(context, index),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              children: [
                                // Image
                                Positioned.fill(
                                  child: Image.network(
                                    "${IdapProperties.getAll().idapAdminApiBaseUrl}${IdapProperties.getAll().downloadMlImageUrl.replaceAll("{attachmentId}", image.attachmentId.toString())}",
                                    fit: BoxFit.cover,
                                    headers: {"Authorization": "$_tokenType $_accessToken"},
                                  ),
                                ),

                                // Gradient Overlay
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [
                                          Colors.black.withOpacity(0.6),
                                          Colors.black.withOpacity(0.0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                // Image Note Text
                                Positioned(
                                  bottom: 10,
                                  left: 10,
                                  right: 10,
                                  child: Text(
                                    image.note ?? "No description",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ),
    );
  }
}