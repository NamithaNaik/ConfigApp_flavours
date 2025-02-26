import 'package:idap_configuration_app/data/data_provider/image_data_provider.dart';
import 'package:idap_configuration_app/model/images/ml/ml_images_response.dart';

class ImageRepository {
  final ImageDataProvider dataProvider;

  ImageRepository({required this.dataProvider});

  Future<MLImagesData> fetchMLImages(int measurementLocationId) async {
    try {
      final mlImagesResponse = await dataProvider.fetchMLImages(measurementLocationId);
      return mlImagesResponse.data;
    } catch (e) {
      throw Exception('Failed to fetch asset images');
    }
  }

  Future<void> uploadMeasurementLocationImage(
    int measurmentLocationId,String imageFilePath,String name, String note
  ) async {
    try {
      await dataProvider.uploadMeasurementLocationImage(measurmentLocationId, imageFilePath, name,note);
    } catch (e) {
      throw Exception('Failed to upload ML image');
    }
  }

  Future<void> updateMeasurementLocationImage(int attachmentId, String imageFilePath, String name, String note) async {
    try {
      await dataProvider.updateMeasurementLocationImage(attachmentId, imageFilePath, name,note);
    } catch (e) {
      throw Exception('Failed to update ML image');
    }
  }

  Future<void> deleteMLImage(int attachmentId) async {
    try {
      await dataProvider.deleteMLImage(attachmentId);
    } catch (e) {
      throw Exception('Failed to delete ML image');
    }
  }

}
