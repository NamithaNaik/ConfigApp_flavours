import 'package:flutter/material.dart';
import 'package:idap_configuration_app/features/monitoring_location_gallery/full_image_view_page.dart';
import 'package:idap_configuration_app/features/monitoring_location_gallery/image_picker_page.dart';

class MonitorngLocationImageGalleryPage extends StatefulWidget {
  @override
  _MonitorngLocationImageGalleryPageState createState() => _MonitorngLocationImageGalleryPageState();
}

class _MonitorngLocationImageGalleryPageState extends State<MonitorngLocationImageGalleryPage> {
  List<Map<String, String>> _images = [];
  int _currentPage = 1;
  bool _isLoading = true;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _fetchMockImages();
  }

  Future<void> _fetchMockImages() async {
    // Simulate a delay for fetching mock data
    await Future.delayed(const Duration(seconds: 1));

    // Paginate the mock data
    final mockPageSize = 2;
    final startIndex = (_currentPage - 1) * mockPageSize;
    final endIndex = (_currentPage * mockPageSize).clamp(0, mockGalleryData.length);

    if (startIndex < mockGalleryData.length) {
      final newImages = mockGalleryData.sublist(startIndex, endIndex);
      setState(() {
        _images.addAll(newImages);
        _currentPage++;
        _hasMore = endIndex < mockGalleryData.length;
      });
    } else {
      setState(() {
        _hasMore = false;
      });
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _showFullDescription(BuildContext context, String description) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Description'),
          content: Text(description),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Monitoring Location Gallery'), actions: [
        IconButton(
          icon: const Icon(Icons.add),
          tooltip: 'Add',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ImagePickerPage(),
              ),
            );
          },
        ),
      ]),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8.0,
            mainAxisSpacing: 8.0,
          ),
          itemCount: _images.length + (_hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == _images.length) {
              if (_hasMore) {
                _fetchMockImages();
                return const Center(child: CircularProgressIndicator());
              } else {
                return const SizedBox.shrink();
              }
            }
            final image = _images[index];
            return Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FullImageViewPage(
                              imageUrl: image['actual_image_url']!,
                            ),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16.0),
                          topRight: Radius.circular(16.0),
                        ),
                        child: Image.network(
                          image['thumbnail_url']!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            image['description']!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.info_outline),
                          onPressed: () {
                            _showFullDescription(context, image['description']!);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class FullImagePage extends StatelessWidget {
  final String imageUrl;

  const FullImagePage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Full Image')),
      body: Center(
        child: Image.network(imageUrl),
      ),
    );
  }
}

// Mock data
const mockGalleryData = [
  {
    "thumbnail_url": "https://picsum.photos/id/237/150",
    "actual_image_url": "https://picsum.photos/id/237/600",
    "description": "Image 1 description just trying out a very long decription to check it behaves"
  },
  {"thumbnail_url": "https://picsum.photos/id/10/150", "actual_image_url": "https://picsum.photos/id/10/600", "description": "Image 2 description"},
  {"thumbnail_url": "https://picsum.photos/id/19/150", "actual_image_url": "https://picsum.photos/id/19/600", "description": "Image 3 description"},
  {"thumbnail_url": "https://picsum.photos/id/39/150", "actual_image_url": "https://picsum.photos/id/39/600", "description": "Image 4 description"},
  {"thumbnail_url": "https://picsum.photos/id/48/150", "actual_image_url": "https://picsum.photos/id/48/600", "description": "Image 1 description"},
  {"thumbnail_url": "https://picsum.photos/id/58/150", "actual_image_url": "https://picsum.photos/id/58/600", "description": "Image 2 description"},
  {"thumbnail_url": "https://picsum.photos/id/59/150", "actual_image_url": "https://picsum.photos/id/59/600", "description": "Image 3 description"},
  {"thumbnail_url": "https://picsum.photos/id/39/150", "actual_image_url": "https://picsum.photos/id/39/600", "description": "Image 4 description"},
];
