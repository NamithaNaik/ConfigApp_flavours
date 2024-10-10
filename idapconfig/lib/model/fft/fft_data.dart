import 'dart:convert';
import 'package:json_annotation/json_annotation.dart';

part 'fft_data.g.dart';

@JsonSerializable(explicitToJson: true)
class FFTData {
  final VibrationData data; // The nested data parsed as VibrationData
  final String time;
  final int rpm;

  FFTData({
    required this.data,
    required this.time,
    required this.rpm,
  });

  factory FFTData.fromJson(Map<String, dynamic> json) => _$FFTDataFromJson(json);
  Map<String, dynamic> toJson() => _$FFTDataToJson(this);

  // Custom method to parse the nested 'data' field from a JSON string
  static FFTData fromRawJson(String str) {
    final Map<String, dynamic> jsonData = jsonDecode(str);

    // Parsing 'data' from string into a Map, then converting to VibrationData
    final nestedDataJson = jsonDecode(jsonData['data']);
    jsonData['data'] = nestedDataJson;

    return FFTData.fromJson(jsonData);
  }
}

@JsonSerializable(explicitToJson: true)
class VibrationData {
  final AccelerationFFTAnnotations accelerationFFTAnnotations;
  final List<double> accelerationFFTData;
  final BasicInfo basicInfo;
  final List<double> cleanRawData;
  final List<double> frequencyVector;
  final RawDataStatistics rawDataStatistics;
  final int rpm;

  @JsonKey(name: 'time_series')
  final List<double> timeSeries;
  final VelocityFFTAnnotations velocityFFTAnnotations;
  final List<double> velocityFFTData;
  final VelocityRawDataStatistics velocityRawDataStatistics;
  @JsonKey(name: 'velocityWaveformP-P')
  final List<double> velocityWaveformPP;

  VibrationData({
    required this.accelerationFFTAnnotations,
    required this.accelerationFFTData,
    required this.basicInfo,
    required this.cleanRawData,
    required this.frequencyVector,
    required this.rawDataStatistics,
    required this.rpm,
    required this.timeSeries,
    required this.velocityFFTAnnotations,
    required this.velocityFFTData,
    required this.velocityRawDataStatistics,
    required this.velocityWaveformPP,
  });

  factory VibrationData.fromJson(Map<String, dynamic> json) =>
      _$VibrationDataFromJson(json);
  Map<String, dynamic> toJson() => _$VibrationDataToJson(this);
}

@JsonSerializable()
class AccelerationFFTAnnotations {
  final double ARMS;
  final List<List<dynamic>> harmonics;
  final List<dynamic> interharmonics;
  final String quality;
  final List<dynamic> subharmonics;

  AccelerationFFTAnnotations({
    required this.ARMS,
    required this.harmonics,
    required this.interharmonics,
    required this.quality,
    required this.subharmonics,
  });

  factory AccelerationFFTAnnotations.fromJson(Map<String, dynamic> json) =>
      _$AccelerationFFTAnnotationsFromJson(json);
  Map<String, dynamic> toJson() => _$AccelerationFFTAnnotationsToJson(this);
}

@JsonSerializable()
class BasicInfo {
  final int blockSize;
  final double cutOffFrequency;
  final String firmwareVersion;
  final double fmax;
  final double frequencyResolution;
  final double fundamentalFrequency;
  final int lor;
  final int samplingRate;

  BasicInfo({
    required this.blockSize,
    required this.cutOffFrequency,
    required this.firmwareVersion,
    required this.fmax,
    required this.frequencyResolution,
    required this.fundamentalFrequency,
    required this.lor,
    required this.samplingRate,
  });

  factory BasicInfo.fromJson(Map<String, dynamic> json) =>
      _$BasicInfoFromJson(json);
  Map<String, dynamic> toJson() => _$BasicInfoToJson(this);
}

@JsonSerializable()
class RawDataStatistics {
  final double RMS;
  final double kurtosis;
  final double max;
  final double mean;
  final double median;
  final double min;
  final double mode;
  final double stddev;

  RawDataStatistics({
    required this.RMS,
    required this.kurtosis,
    required this.max,
    required this.mean,
    required this.median,
    required this.min,
    required this.mode,
    required this.stddev,
  });

  factory RawDataStatistics.fromJson(Map<String, dynamic> json) =>
      _$RawDataStatisticsFromJson(json);
  Map<String, dynamic> toJson() => _$RawDataStatisticsToJson(this);
}

@JsonSerializable()
class VelocityFFTAnnotations {
  final double VRMS;
  final List<List<dynamic>> harmonics;
  final List<List<dynamic>> interharmonics;
  final String quality;
  final List<dynamic> subharmonics;

  VelocityFFTAnnotations({
    required this.VRMS,
    required this.harmonics,
    required this.interharmonics,
    required this.quality,
    required this.subharmonics,
  });

  factory VelocityFFTAnnotations.fromJson(Map<String, dynamic> json) =>
      _$VelocityFFTAnnotationsFromJson(json);
  Map<String, dynamic> toJson() => _$VelocityFFTAnnotationsToJson(this);
}

@JsonSerializable()
class VelocityRawDataStatistics {
  final double RMS;
  final double max;
  final double min;

  VelocityRawDataStatistics({
    required this.RMS,
    required this.max,
    required this.min,
  });

  factory VelocityRawDataStatistics.fromJson(Map<String, dynamic> json) =>
      _$VelocityRawDataStatisticsFromJson(json);
  Map<String, dynamic> toJson() => _$VelocityRawDataStatisticsToJson(this);
}