import 'dart:convert';

import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/model/fft/fft_data.dart';
import 'package:idap_configuration_app/platform/util/rest_client/rest_client.dart';

class FftDataProvider {

  Future<FFTData> getFFTData(String axis, String type,int monitorId, String deviceAddress) async{
    final url = '${IdapProperties.getAll().fftUrl}$monitorId&macId=$deviceAddress&selectAxis=$axis&to=2024-09-24T10:21:01.193Z&sendCommand=false';
    
    String? response =  await RestClient.get(url);
    
    if(response != null){
      return FFTData.fromRawJson(response);
    }else{
      throw Exception("Failed to fetch FFTData");
    }
    
  }

  
    
}