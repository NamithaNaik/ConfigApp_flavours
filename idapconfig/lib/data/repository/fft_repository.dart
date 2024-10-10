import 'package:idap_configuration_app/data/data_provider/fft_data_provider.dart';
import 'package:idap_configuration_app/model/fft/fft_data.dart';

class FftRepository {
  final FftDataProvider dataProvider;

  FftRepository({required this.dataProvider});

  Future<FFTData> getFFTData(String axis, String type,int monitorId, String deviceAddress) async {
    try {
      final features = await dataProvider.getFFTData(axis,type,monitorId, deviceAddress);
      return features;
    } catch (e) {
      throw Exception('Failed to fetch FFTData');
    }
  }
}
   