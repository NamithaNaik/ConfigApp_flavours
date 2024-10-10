// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fft_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FFTData _$FFTDataFromJson(Map<String, dynamic> json) => FFTData(
      data: VibrationData.fromJson(json['data'] as Map<String, dynamic>),
      time: json['time'] as String,
      rpm: (json['rpm'] as num).toInt(),
    );

Map<String, dynamic> _$FFTDataToJson(FFTData instance) => <String, dynamic>{
      'data': instance.data.toJson(),
      'time': instance.time,
      'rpm': instance.rpm,
    };

VibrationData _$VibrationDataFromJson(Map<String, dynamic> json) =>
    VibrationData(
      accelerationFFTAnnotations: AccelerationFFTAnnotations.fromJson(
          json['accelerationFFTAnnotations'] as Map<String, dynamic>),
      accelerationFFTData: (json['accelerationFFTData'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      basicInfo: BasicInfo.fromJson(json['basicInfo'] as Map<String, dynamic>),
      cleanRawData: (json['cleanRawData'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      frequencyVector: (json['frequencyVector'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      rawDataStatistics: RawDataStatistics.fromJson(
          json['rawDataStatistics'] as Map<String, dynamic>),
      rpm: (json['rpm'] as num).toInt(),
      timeSeries: (json['time_series'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      velocityFFTAnnotations: VelocityFFTAnnotations.fromJson(
          json['velocityFFTAnnotations'] as Map<String, dynamic>),
      velocityFFTData: (json['velocityFFTData'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      velocityRawDataStatistics: VelocityRawDataStatistics.fromJson(
          json['velocityRawDataStatistics'] as Map<String, dynamic>),
      velocityWaveformPP: (json['velocityWaveformP-P'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
    );

Map<String, dynamic> _$VibrationDataToJson(VibrationData instance) =>
    <String, dynamic>{
      'accelerationFFTAnnotations':
          instance.accelerationFFTAnnotations.toJson(),
      'accelerationFFTData': instance.accelerationFFTData,
      'basicInfo': instance.basicInfo.toJson(),
      'cleanRawData': instance.cleanRawData,
      'frequencyVector': instance.frequencyVector,
      'rawDataStatistics': instance.rawDataStatistics.toJson(),
      'rpm': instance.rpm,
      'time_series': instance.timeSeries,
      'velocityFFTAnnotations': instance.velocityFFTAnnotations.toJson(),
      'velocityFFTData': instance.velocityFFTData,
      'velocityRawDataStatistics': instance.velocityRawDataStatistics.toJson(),
      'velocityWaveformP-P': instance.velocityWaveformPP,
    };

AccelerationFFTAnnotations _$AccelerationFFTAnnotationsFromJson(
        Map<String, dynamic> json) =>
    AccelerationFFTAnnotations(
      ARMS: (json['ARMS'] as num).toDouble(),
      harmonics: (json['harmonics'] as List<dynamic>)
          .map((e) => e as List<dynamic>)
          .toList(),
      interharmonics: json['interharmonics'] as List<dynamic>,
      quality: json['quality'] as String,
      subharmonics: json['subharmonics'] as List<dynamic>,
    );

Map<String, dynamic> _$AccelerationFFTAnnotationsToJson(
        AccelerationFFTAnnotations instance) =>
    <String, dynamic>{
      'ARMS': instance.ARMS,
      'harmonics': instance.harmonics,
      'interharmonics': instance.interharmonics,
      'quality': instance.quality,
      'subharmonics': instance.subharmonics,
    };

BasicInfo _$BasicInfoFromJson(Map<String, dynamic> json) => BasicInfo(
      blockSize: (json['blockSize'] as num).toInt(),
      cutOffFrequency: (json['cutOffFrequency'] as num).toDouble(),
      firmwareVersion: json['firmwareVersion'] as String,
      fmax: (json['fmax'] as num).toDouble(),
      frequencyResolution: (json['frequencyResolution'] as num).toDouble(),
      fundamentalFrequency: (json['fundamentalFrequency'] as num).toDouble(),
      lor: (json['lor'] as num).toInt(),
      samplingRate: (json['samplingRate'] as num).toInt(),
    );

Map<String, dynamic> _$BasicInfoToJson(BasicInfo instance) => <String, dynamic>{
      'blockSize': instance.blockSize,
      'cutOffFrequency': instance.cutOffFrequency,
      'firmwareVersion': instance.firmwareVersion,
      'fmax': instance.fmax,
      'frequencyResolution': instance.frequencyResolution,
      'fundamentalFrequency': instance.fundamentalFrequency,
      'lor': instance.lor,
      'samplingRate': instance.samplingRate,
    };

RawDataStatistics _$RawDataStatisticsFromJson(Map<String, dynamic> json) =>
    RawDataStatistics(
      RMS: (json['RMS'] as num).toDouble(),
      kurtosis: (json['kurtosis'] as num).toDouble(),
      max: (json['max'] as num).toDouble(),
      mean: (json['mean'] as num).toDouble(),
      median: (json['median'] as num).toDouble(),
      min: (json['min'] as num).toDouble(),
      mode: (json['mode'] as num).toDouble(),
      stddev: (json['stddev'] as num).toDouble(),
    );

Map<String, dynamic> _$RawDataStatisticsToJson(RawDataStatistics instance) =>
    <String, dynamic>{
      'RMS': instance.RMS,
      'kurtosis': instance.kurtosis,
      'max': instance.max,
      'mean': instance.mean,
      'median': instance.median,
      'min': instance.min,
      'mode': instance.mode,
      'stddev': instance.stddev,
    };

VelocityFFTAnnotations _$VelocityFFTAnnotationsFromJson(
        Map<String, dynamic> json) =>
    VelocityFFTAnnotations(
      VRMS: (json['VRMS'] as num).toDouble(),
      harmonics: (json['harmonics'] as List<dynamic>)
          .map((e) => e as List<dynamic>)
          .toList(),
      interharmonics: (json['interharmonics'] as List<dynamic>)
          .map((e) => e as List<dynamic>)
          .toList(),
      quality: json['quality'] as String,
      subharmonics: json['subharmonics'] as List<dynamic>,
    );

Map<String, dynamic> _$VelocityFFTAnnotationsToJson(
        VelocityFFTAnnotations instance) =>
    <String, dynamic>{
      'VRMS': instance.VRMS,
      'harmonics': instance.harmonics,
      'interharmonics': instance.interharmonics,
      'quality': instance.quality,
      'subharmonics': instance.subharmonics,
    };

VelocityRawDataStatistics _$VelocityRawDataStatisticsFromJson(
        Map<String, dynamic> json) =>
    VelocityRawDataStatistics(
      RMS: (json['RMS'] as num).toDouble(),
      max: (json['max'] as num).toDouble(),
      min: (json['min'] as num).toDouble(),
    );

Map<String, dynamic> _$VelocityRawDataStatisticsToJson(
        VelocityRawDataStatistics instance) =>
    <String, dynamic>{
      'RMS': instance.RMS,
      'max': instance.max,
      'min': instance.min,
    };
