import 'package:flutter/material.dart';
import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/model/images/ml/ml_images_response.dart';

class FullImageViewPage extends StatefulWidget {
  final List<MLImageItem> images;
  final Map<String, String> headers;
  final int initialIndex;
  final Function(BuildContext, MLImageItem)? onDelete;
  final Function(BuildContext, MLImageItem)? onEdit;

  const FullImageViewPage({
    Key? key,
    required this.images,
    required this.headers,
    this.initialIndex = 0,
    this.onDelete,
    this.onEdit,
  }) : super(key: key);

  @override
  _FullImageViewPageState createState() => _FullImageViewPageState();
}

class _FullImageViewPageState extends State<FullImageViewPage> {
  late PageController _pageController;
  int _currentIndex = 0;
  bool _isZoomedIn = false;
  TransformationController _transformationController = TransformationController();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  /// Resets zoom to default scale (1.0)
  void _resetZoom() {
    setState(() {
      _isZoomedIn = false;
      _transformationController.value = Matrix4.identity();
    });
  }

  /// Handles double-tap to toggle zoom without movement
  void _onDoubleTap(TapDownDetails details) {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();

    if (currentScale > 1.0) {
      _resetZoom();
    }
  }

  /// Deletes the currently viewed image
  void _deleteImage(BuildContext context) {
    if (widget.onDelete != null) {
      widget.onDelete!(context, widget.images[_currentIndex]);
    }
  }

  /// Edits the current image
  void _editImage(BuildContext context) {
    if (widget.onEdit != null) {
      widget.onEdit!(context, widget.images[_currentIndex]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final MLImageItem currentImage = widget.images[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Image Viewer'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editImage(context),
            tooltip: "Edit Image",
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteImage(context),
            tooltip: "Delete Image",
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main Image Viewer
          Padding(
            padding: const EdgeInsets.only(bottom: 60),
            child: Expanded(
              child: GestureDetector(
                onDoubleTapDown: _onDoubleTap, // Double tap to toggle zoom
                child: InteractiveViewer(
                  transformationController: _transformationController,
                  panEnabled: true,
                  boundaryMargin: EdgeInsets.zero,
                  minScale: 1.0,
                  maxScale: 4.0,
                  clipBehavior: Clip.none,
                  onInteractionUpdate: (details) {
                    setState(() {
                      _isZoomedIn = _transformationController.value.getMaxScaleOnAxis() > 1.0;
                    });
                  },
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: widget.images.length,
                    physics: _isZoomedIn
                        ? const NeverScrollableScrollPhysics() // Disable swipe if zoomed
                        : const AlwaysScrollableScrollPhysics(),
                    onPageChanged: (index) {
                      setState(() {
                        _currentIndex = index;
                        _resetZoom();
                      });
                    },
                    itemBuilder: (context, index) {
                      return SizedBox.expand(
                        child: Image.network(
                          "${IdapProperties.getAll().idapAdminApiBaseUrl}${IdapProperties.getAll().downloadMlImageUrl.replaceAll("{attachmentId}", widget.images[index].attachmentId.toString())}",
                          headers: widget.headers,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded / (loadingProgress.expectedTotalBytes ?? 1)
                                    : null,
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(Icons.broken_image, size: 50),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          // Image Notes Section
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.02),
                    Colors.black.withOpacity(0.05),
                    Colors.black.withOpacity(0.07),
                    Colors.black.withOpacity(0.1),
                    Colors.black.withOpacity(0.5),
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
              child: Text(
                currentImage.note ?? "No notes available.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
