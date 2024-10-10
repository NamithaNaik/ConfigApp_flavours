import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:idap_configuration_app/data/repository/fft_repository.dart';
import 'package:idap_configuration_app/model/fft/fft_data.dart';
import 'package:idap_configuration_app/model/ide_feature.dart';
import 'package:idap_configuration_app/model/monitor/monitoring_location.dart';
import 'package:idap_configuration_app/model/monitorlocationfeature/monitor_location_feature.dart';
import 'package:idap_configuration_app/platform/framework/bluetooth/device_communicator.dart';
import 'package:intl/intl.dart';

class FftChartPage extends StatefulWidget {
  final List<MonitorLocationFeature> basicFeatures;
  final FftRepository fftRepository;
  final MonitoringLocation monitoringLocation;
  final String deviceIdentifier;
  final DeviceCommunicator deviceCommunicator;

  const FftChartPage(
      {super.key,
      required this.basicFeatures,
      required this.fftRepository,
      required this.monitoringLocation,
      required this.deviceIdentifier,
      required this.deviceCommunicator});

  @override
  _FftChartPageState createState() => _FftChartPageState();
}

class _FftChartPageState extends State<FftChartPage> {
  MonitorLocationFeature? _selectedFeature;
  late Map<String, List<FlSpot>> featureData;
  Map<String, List<IdeFeature>> featureMap = {};
  Map<String, IdeFeature> lastFeature = {};
  String sensorStatus = DeviceCommunicator.IDE_STATUS_NONE;
  StreamSubscription<String>? _subscription;

  double operationalThreshold = 4.0;
  double idleThreshold = 2.0;
  double cautionThreshold = 3.0;

  @override
  void initState() {
    super.initState();

    _subscription  = widget.deviceCommunicator.deviceDataController.stream.listen((data) {
      _processSerialDataValue(data);
    });

    _selectedFeature = widget.basicFeatures[0];

    featureData = {};
    for (var feature in widget.basicFeatures) {
      featureData[feature.featureDetail!.featureCode!] = [];
    }

    // _fetchFFTData();
  }

  Future<void> _fetchFFTData() async {
    String featureCode = _selectedFeature!.featureDetail!.featureCode!;
    String featureDisplayName = _selectedFeature!.featureDetail!.displayName!;
    FFTData fftData =  await widget.fftRepository.getFFTData(
        featureCode.substring(featureCode.length - 1).toUpperCase(), featureDisplayName, 246, 'AC:0B:FB:68:FF:4E');
    print(fftData.toString());  
  }

  Future<void> _processSerialDataValue(String value) async {
    List<String> dataArray = value.split(",");

    String stime = "${dataArray[15].substring(0, 10)}${dataArray[15].substring(11, 13)}0";
    int timestamp = int.parse(stime);
    DateTime date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    String time = DateFormat('yyyy-MM-dd HH:mm:ss').format(date);

    sensorStatus = dataArray[1];

    List<String> ids = [];

    for (int i = 3; i < 15; i += 2) {
      String featureId = dataArray[i];
      double featureValue = double.parse(dataArray[i + 1]);
      IdeFeature? ideFeature;

      if (featureMap[featureId] == null) {
        //TODO
        // AppData.setFeatureStartTime(this, featureId, DateTime.now().millisecondsSinceEpoch);
      }

      ideFeature = IdeFeature(
          deviceName: widget.deviceIdentifier,
          deviceAddress: widget.deviceIdentifier,
          receivedDeviceAddress: widget.deviceIdentifier,
          status: sensorStatus,
          featureId: featureId,
          featureValue: featureValue,
          startTime: DateTime.now().toUtc().millisecondsSinceEpoch,
          endTime: DateTime.now().toUtc().microsecondsSinceEpoch);

      List<IdeFeature>? featureList = featureMap[featureId];
      if (featureList == null) {
        featureList = [];
        featureMap[featureId] = featureList;
      }

      featureList.add(ideFeature);

      if (featureList.length > DeviceCommunicator.BUFFER_COUNT) {
        featureList.removeAt(0);
      }

      ids.add(featureId);
      lastFeature[featureId] = ideFeature;

      _refreshData();
    }

    _refreshData();
    List<String> keys = lastFeature.keys.toList();
    for (String key in keys) {
      bool isExist = false;

      for (String id in ids) {
        if (key == id) {
          isExist = true;
          break;
        }
      }

      if (!isExist) {
        lastFeature.remove(key);
      }
    }
  }

  Future<void> _refreshData() async {


   
    for (String key in featureMap.keys) {
      int i = -1;
      List<IdeFeature> idefeatureData = featureMap[key]!;

      featureData[key] = idefeatureData.map((data) {
        i++;
        return FlSpot(double.parse(i.toString()), data.featureValue);
      }).toList();
    
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feature Line Chart'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButton<String>(
              value: _selectedFeature!.featureDetail!.featureCode,
              items: widget.basicFeatures.map((MonitorLocationFeature feature) {
                return DropdownMenuItem<String>(
                  value: feature.featureDetail!.featureCode,
                  child: Text(feature.featureDetail!.displayName!),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {


                  _selectedFeature = widget.basicFeatures.where((feature) => feature.featureDetail!.featureCode == newValue).first;
                 
                  if(widget.basicFeatures.indexOf(_selectedFeature!) > 5){
                      _fetchFFTData();
                  }else{
                    _refreshData();
                  }


                   
                });
              },
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: true),
                    titlesData: const FlTitlesData(show: true),
                    borderData: FlBorderData(
                      show: true,
                      border: Border.all(
                        color: Colors.black,
                        width: 1,
                      ),
                    ),
                    minX: 0,
                    maxX: 30, // Adjust based on your data range
                    minY: 0,
                    lineBarsData: [
                      LineChartBarData(
                        spots: featureData[_selectedFeature!.featureDetail!.featureCode] ?? [],
                        isCurved: true,
                        color: Colors.blue,
                        barWidth: 4,
                        belowBarData: BarAreaData(show: true),
                        dotData: const FlDotData(show: false),
                      ),
                      LineChartBarData(
                        spots: [FlSpot(0, _selectedFeature?.operational ?? 0), FlSpot(30, _selectedFeature?.operational ?? 0)],
                        isCurved: false,
                        color: Colors.green,
                        barWidth: 2,
                        belowBarData: BarAreaData(show: false),
                        dotData: const FlDotData(show: false),
                      ),
                      LineChartBarData(
                        spots: [FlSpot(0,  _selectedFeature?.idle ?? 0), FlSpot(30,  _selectedFeature?.idle ?? 0)],
                        isCurved: false,
                        color: Colors.yellow,
                        barWidth: 2,
                        belowBarData: BarAreaData(show: false),
                        dotData: const FlDotData(show: false),
                      ),
                      LineChartBarData(
                        spots: [FlSpot(0, _selectedFeature?.caution ?? 0), FlSpot(30,  _selectedFeature?.caution ?? 0)],
                        isCurved: false,
                        color: Colors.red,
                        barWidth: 2,
                        belowBarData: BarAreaData(show: false),
                        dotData: const FlDotData(show: false),
                      ),
                    ],
                    lineTouchData: LineTouchData(
                      touchTooltipData: const LineTouchTooltipData(),
                      touchCallback: (FlTouchEvent event, LineTouchResponse? touchResponse) {},
                      handleBuiltInTouches: true,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
  _subscription?.cancel(); 
  super.dispose();
}
}
