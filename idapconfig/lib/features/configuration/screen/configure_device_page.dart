import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:geolocator/geolocator.dart';
import 'package:idap_configuration_app/data/repository/fft_repository.dart';
import 'package:idap_configuration_app/data/repository/monitoring_location_repository.dart';
import 'package:idap_configuration_app/features/chart/screen/fft_chart_page.dart';
import 'package:idap_configuration_app/features/chart/widget/fft_chart.dart';
import 'package:idap_configuration_app/features/configuration/screen/choose_server_location_page.dart';
import 'package:idap_configuration_app/features/configuration/screen/configure_wifi_page.dart';
import 'package:idap_configuration_app/features/configuration/screen/device_configuration_page.dart';
import 'package:idap_configuration_app/features/configuration/screen/modbus_confguration_page.dart';
import 'package:idap_configuration_app/features/configuration/screen/update_server_config_page.dart';
import 'package:idap_configuration_app/features/configuration/widgets/feature_status_tile.dart';
import 'package:idap_configuration_app/features/info/screen/device_info_page.dart';
import 'package:idap_configuration_app/features/monitoring_location_gallery/monitoring_location_image_gallery_page.dart';
import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/model/auth/user.dart';
import 'package:idap_configuration_app/model/fft/fft_data.dart';
import 'package:idap_configuration_app/model/ide_feature.dart';
import 'package:idap_configuration_app/model/monitor/monitoring_location.dart';
import 'package:idap_configuration_app/model/monitorlocationfeature/monitor_location_feature.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/local_store.dart';
import 'package:idap_configuration_app/platform/framework/bluetooth/device_communicator.dart';
import 'package:intl/intl.dart';

const STATUS_CONNECTED = "Connected";
const STATUS_DISCONNECTED = "Disconnected";

const IDE_STATUS_IDLE = "Idle";
const IDE_STATUS_OPERATIONAL = "Operational";
const IDE_STATUS_WARNING = "Caution";
const IDE_STATUS_DANGER = "Warning";
const IDE_STATUS_DISCONNECTED = "Disconnected";

class ConfigureDevicePage extends StatefulWidget {
  static const FEATURE_SHOCKWAVE = "Shockwave";
  final String deviceIdentifier;
  final BluetoothDevice device;
  final int? plantId;
  final MonitoringLocation monitoringLocation;
  final MonitoringLocationRepository monitoringLocationRepository;
  final User user;

  const ConfigureDevicePage(
      {super.key,
      required this.deviceIdentifier,
      required this.device,
      required this.plantId,
      required this.monitoringLocation,
      required this.monitoringLocationRepository,
      required this.user});

  @override
  State createState() => _ConfigureDevicePageState();
}

class _ConfigureDevicePageState extends State<ConfigureDevicePage> {
  static const List<String> velocityFeatureCodes = [
    "0002",
    "0003",
    "0004",
    "fftVelocityX",
    "fftVelocityY",
    "fftVelocityZ"
  ];
  static const List<String> temperatureFeatureCodes = ["0005"];
  static const List<String> accelerationFeatureCodes = ["0001", "TA"];

  DateFormat dataFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
  late final DeviceCommunicator _deviceCommunicator;
  bool _isConnected = false;
  List<MonitorLocationFeature> _monitoringLocationFeatures = [];

  List<MonitorLocationFeature> _basicFeatures = [];
  final List<MonitorLocationFeature> _spectralFeatures = [];
  Map<int, List<double>> _parameters = {};
  String ideVersion = "-";
  String? ideStatus = "-";
  String linesOfResolution = "-";
  String maximumFrequency = "-";
  String bleDeviceMacAddress = "-";
  String bleWifiMacAddress = "-";
  String sensorStatus = "-";
  String sensorConnectedStatus = "-";
  String? wifiStatus;
  String? wifiRssi = "-";
  String dataStreamingStatus = "-";
  String modbusStatus = "-";
  String minValue = "-";
  String maxValue = "-";
  String averageValue = "-";

  MonitorLocationFeature? _selectedFeature;
  late Map<String, List<FlSpot>> featureData;
  Map<String, List<IdeFeature>> featureMap = {};
  Map<String, IdeFeature> lastFeature = {};

  double operationalThreshold = 4.0;
  double idleThreshold = 2.0;
  double cautionThreshold = 3.0;

  late StreamSubscription ideVersionSubscription;
  late StreamSubscription wifiMacAddressSubscription;
  late StreamSubscription sensorConnectedStatusSubscription;
  late StreamSubscription wifiStatusStatusSubscription;
  late StreamSubscription rssiSubscription;
  late StreamSubscription dataStreamingSubscription;
  late StreamSubscription modbusStatusSubscription;
  late StreamSubscription deviceDataSubscription;

  bool _isPasswordUnlocked = false;
  bool _isDeviceConnected = false;
  bool _popPageForDeviceNotReachable = false;

  List<double> har_freq = [-1];
  List<double> har_value = [-1];
  List<double> sub_har_freq = [-1];
  List<double> sub_har_value = [-1];
  List<double> inter_har_freq = [-1];
  List<double> inter_har_value = [-1];
  List<double> frequencyVector = [-1];

  List<FlSpot> fftChartData = [];
  String showValues = "";
  String quality = "";
  String fundamentalFrequency = "";
  String time = "";
  bool _showFFT = false;
  bool _noFFTData = false;
  bool _fetchingFFTData = false;

  @override
  void initState() {
    super.initState();

    _getFeatures();
    _getLocation();
    _deviceCommunicator =
        DeviceCommunicator(widget.device, widget.deviceIdentifier);

    ideVersionSubscription =
        _deviceCommunicator.ideVersionController.stream.listen((data) {
      if (data.split(".").length == 3) {
        _isDeviceConnected = true;
        ideVersion = data;
        _deviceCommunicator.ideVersion = data;
        setState(() {});
      }
    });

    wifiMacAddressSubscription =
        _deviceCommunicator.wifiMacAddressController.stream.listen((data) {
      if (data.split(":").length == 6) {
        bleWifiMacAddress = data;

        _deviceCommunicator.bleWifiMacAddress = data;
        setState(() {});
      }
    });

    sensorConnectedStatusSubscription = _deviceCommunicator
        .sensorConnectedStatusController.stream
        .listen((data) {
      if (data.toLowerCase().contains(STATUS_CONNECTED.toLowerCase())) {
        setState(() {
          sensorConnectedStatus = STATUS_CONNECTED;
        });
      }

      if (data.toLowerCase().contains(STATUS_DISCONNECTED.toLowerCase())) {
        setState(() {
          sensorConnectedStatus = STATUS_DISCONNECTED;
          ideStatus = null;
        });
      }

      if (data.toLowerCase().contains(
          DeviceCommunicator.SENSOR_STATUS_UNREACHABLE.toLowerCase())) {
        setState(() {
          _popPageForDeviceNotReachable = true;
          _onWillPop();
        });
      }
    });

    wifiStatusStatusSubscription =
        _deviceCommunicator.wifiStatusController.stream.listen((data) {
      if (data.toLowerCase().contains(STATUS_CONNECTED.toLowerCase())) {
        setState(() {
          wifiStatus = STATUS_CONNECTED;
        });
      }

      if (data.toLowerCase().contains(STATUS_DISCONNECTED.toLowerCase())) {
        setState(() {
          wifiStatus = STATUS_DISCONNECTED;
          wifiRssi = null;
        });
      }
    });

    rssiSubscription = _deviceCommunicator.rssiController.stream.listen((data) {
      if (data.length < 20) {
        setState(() {
          wifiRssi = data;
        });
      }
    });

    dataStreamingSubscription =
        _deviceCommunicator.dataStreamingStatusController.stream.listen((data) {
      if (data.toLowerCase().contains(STATUS_CONNECTED.toLowerCase())) {
        setState(() {
          dataStreamingStatus = STATUS_CONNECTED;
        });
      }

      if (data.toLowerCase().contains(STATUS_DISCONNECTED.toLowerCase())) {
        setState(() {
          dataStreamingStatus = STATUS_DISCONNECTED;
        });
      }
    });

    modbusStatusSubscription =
        _deviceCommunicator.modbusStatusController.stream.listen((data) {
      if (data.toLowerCase().contains(STATUS_CONNECTED.toLowerCase())) {
        setState(() {
          modbusStatus = STATUS_CONNECTED;
        });
      }

      if (data.toLowerCase().contains(STATUS_DISCONNECTED.toLowerCase())) {
        setState(() {
          modbusStatus = STATUS_DISCONNECTED;
        });
      }
    });

    deviceDataSubscription =
        _deviceCommunicator.deviceDataController.stream.listen((data) {
      String deviceStatus = data.split(",")[1];
      String? status;
      if (deviceStatus == DeviceCommunicator.IDE_STATUS_IDLE) {
        status = IDE_STATUS_IDLE;
      } else if (deviceStatus == DeviceCommunicator.IDE_STATUS_NORMAL_CUTTING) {
        status = IDE_STATUS_OPERATIONAL;
      } else if (deviceStatus == DeviceCommunicator.IDE_STATUS_WARNING) {
        status = IDE_STATUS_WARNING;
      } else if (deviceStatus == DeviceCommunicator.IDE_STATUS_DANGER) {
        status = IDE_STATUS_DANGER;
      } else {
        status = null;
      }

      setState(() {
        ideStatus = status;
      });

      _processSerialDataValue(data);
    });

    _initiateConnection();
  }

  Future<void> handleLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission permanently denied. Go to settings.',
      );
    }
  }

  Future<void> _getLocation() async {
    try {
      await handleLocationPermission(); // your own permission logic

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      print(
          'Location: ${position.latitude}, ${position.longitude}, Altitude: ${position.altitude}');

      final lat = position.latitude;
      final lon = position.longitude;

      // Use lat and lon here as needed (save, send, etc.)
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  Future<void> _processSerialDataValue(String value) async {
    List<String> dataArray = value.split(",");

    sensorStatus = dataArray[1];

    List<String> ids = [];

    for (int i = 3; i < 15; i += 2) {
      String featureId = dataArray[i];
      double featureValue = double.parse(dataArray[i + 1]);

      //Transform data base on users units preference (SI/Imperial)
      featureValue = transformData(featureId, featureValue);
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

  Future<void> _getFeatures() async {
    linesOfResolution = widget.monitoringLocation.monitorSpecsJSON
            ?.spectralMonitoring?.linesOfResolution
            .toString() ??
        "-";
    maximumFrequency = widget.monitoringLocation.monitorSpecsJSON
            ?.spectralMonitoring?.maximumFrequency
            .toString() ??
        "-";

    _monitoringLocationFeatures = await widget.monitoringLocationRepository
        .fetchFeatureListByMonitorLocation(widget.monitoringLocation.id!);

    _basicFeatures =
        _monitoringLocationFeatures.where((monitoringLocationFeatures) {
      return !monitoringLocationFeatures.featureDetail!.displayName!
          .startsWith(ConfigureDevicePage.FEATURE_SHOCKWAVE);
    }).toList();

    _selectedFeature = _basicFeatures[0];
    featureData = {};
    for (var feature in _basicFeatures) {
      featureData[feature.featureDetail!.featureCode!] = [];
    }

    _parameters = {};
    for (var basicFeature in _basicFeatures) {
      if (basicFeature.monitorId! != 0) {
        List<double> threshHoldValues = [];
        threshHoldValues.add(basicFeature.idle!);
        threshHoldValues.add(basicFeature.operational!);
        threshHoldValues.add(basicFeature.caution!);
        _parameters[_parameters.length] = threshHoldValues;

        String featurecode = basicFeature.featureDetail!.featureCode!;
        if (featurecode == ("0001") ||
            featurecode == ("0002") ||
            featurecode == ("0003") ||
            featurecode == ("0004") ||
            featurecode == ("0005") ||
            featurecode == ("0006")) {
        } else {
          _spectralFeatures.add(basicFeature);
        }
      }
    }
  }

  Future<void> _fetchFFTData() async {
    setState(() {
      _fetchingFFTData = true;
    });

    String featureCode = _selectedFeature!.featureDetail!.featureCode!;
    String featureDisplayName = _selectedFeature!.featureDetail!.displayName!;
    FftRepository fftRepository = context.read<FftRepository>();

    try {
      FFTData fftData = await fftRepository.getFFTData(
          featureCode.substring(featureCode.length - 1).toUpperCase(),
          featureDisplayName,
          int.parse(widget.monitoringLocation.id.toString()),
          widget.deviceIdentifier);
      har_freq = [-1];
      har_value = [-1];
      sub_har_freq = [-1];
      sub_har_value = [-1];
      inter_har_freq = [-1];
      inter_har_value = [-1];

      List<double> data = [];
      fftChartData = [];

      fundamentalFrequency =
          fftData.data.basicInfo.fundamentalFrequency.toString();

      if (featureDisplayName
          .toLowerCase()
          .contains("Time Waveform".toLowerCase())) {
        data = fftData.data.cleanRawData;
        RawDataStatistics rawDataStatistics = fftData.data.rawDataStatistics;
        showValues =
            "RMS: ${rawDataStatistics.RMS} MAX: ${rawDataStatistics.max} MIN: ${rawDataStatistics.mean} Median:${rawDataStatistics.median} Mode:${rawDataStatistics.mode} Std Dev:${rawDataStatistics.stddev} Mean:${rawDataStatistics.mean}";
      } else if (featureDisplayName
          .toLowerCase()
          .contains("Velocity".toLowerCase())) {
        data = fftData.data.velocityFFTData;
        VelocityFFTAnnotations velocityFFTAnnotations =
            fftData.data.velocityFFTAnnotations;
        quality = velocityFFTAnnotations.quality;
        showValues = "VRMS: ${velocityFFTAnnotations.VRMS}";

        if (quality.toLowerCase() != "UnAnnotable".toLowerCase()) {
          if (velocityFFTAnnotations.harmonics.isNotEmpty) {
            har_freq = [];
            har_value = [];
            for (int i = 0; i < velocityFFTAnnotations.harmonics.length; i++) {
              List<dynamic> values = velocityFFTAnnotations.harmonics[i];
              try {
                har_freq.add(values[0]);
                har_value.add(values[1]);
              } catch (e) {
                print(e);
              }
            }
          }

          if (velocityFFTAnnotations.subharmonics.isNotEmpty) {
            sub_har_freq = [];
            sub_har_value = [];
            for (int i = 0;
                i < velocityFFTAnnotations.subharmonics.length;
                i++) {
              List<dynamic> values = velocityFFTAnnotations.subharmonics[i];
              sub_har_freq.add(values[0]);
              sub_har_value.add(values[1]);
            }
          }

          if (velocityFFTAnnotations.interharmonics.isNotEmpty) {
            inter_har_freq = [];
            inter_har_value = [];
            for (int i = 0;
                i < velocityFFTAnnotations.interharmonics.length;
                i++) {
              List<dynamic> values = velocityFFTAnnotations.interharmonics[i];
              inter_har_freq.add(values[0]);
              inter_har_value.add(values[1]);
            }
          }
        }
      } else {
        data = fftData.data.accelerationFFTData;
        AccelerationFFTAnnotations accelerationFFTAnnotations =
            fftData.data.accelerationFFTAnnotations;
        quality = accelerationFFTAnnotations.quality;
        showValues = "ARMS: ${accelerationFFTAnnotations.ARMS}";

        if (quality.toLowerCase() != "UnAnnotable".toLowerCase()) {
          if (accelerationFFTAnnotations.harmonics.isNotEmpty) {
            for (int i = 0;
                i < accelerationFFTAnnotations.harmonics.length;
                i++) {
              List<dynamic> values = accelerationFFTAnnotations.harmonics[i];
              har_freq[i] = values[0];
              har_value[i] = values[1];
            }
          }

          if (accelerationFFTAnnotations.subharmonics.isNotEmpty) {
            for (int i = 0;
                i < accelerationFFTAnnotations.subharmonics.length;
                i++) {
              List<dynamic> values = accelerationFFTAnnotations.subharmonics[i];
              sub_har_freq[i] = values[0];
              sub_har_value[i] = values[1];
            }
          }

          if (accelerationFFTAnnotations.interharmonics.isNotEmpty) {
            for (int i = 0;
                i < accelerationFFTAnnotations.interharmonics.length;
                i++) {
              List<dynamic> values =
                  accelerationFFTAnnotations.interharmonics[i];
              inter_har_freq[i] = values[0];
              inter_har_value[i] = values[1];
            }
          }
        }
      }

      frequencyVector = fftData.data.frequencyVector;

      if (featureDisplayName.contains("FFT Acceleration") ||
          featureDisplayName.contains("FFT Velocity")) {
        for (int i = 0; i < data.length; i++) {
          fftChartData.add(FlSpot(frequencyVector[i], data[i]));
        }
      } else {
        for (int i = 0; i < data.length; i++) {
          fftChartData.add(FlSpot(double.parse(i.toString()), data[i]));
        }
      }

      DateTime parsedDate = DateTime.parse(fftData.time);
      time = dataFormat.format(parsedDate);

      setState(() {
        _showFFT = true;
        _noFFTData = false;
      });
    } catch (e) {
      setState(() {
        _showFFT = true;
        _noFFTData = true;
      });
    }

    setState(() {
      _fetchingFFTData = false;
    });
  }

  Future<void> _initiateConnection() async {
    await _deviceCommunicator.connect();
    setState(() {
      _isConnected = true;
      bleDeviceMacAddress = widget.deviceIdentifier;
    });
  }

  void _configureWifi(BuildContext context) async {
    if (_isDeviceConnected) {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ConfigureWifiPage()),
      );

      if (result != null) {
        await _deviceCommunicator.configureWifiCredentials(result);
        showCustomSnackBar(context, "Wifi details have been sent to the device",
            SnackBarType.success);
      }
    } else {
      showCustomSnackBar(
          context, "Wait For Device To Be Connected", SnackBarType.info);
    }
  }

  void _enableWifi(BuildContext context) async {
    if (_isDeviceConnected) {
      await _deviceCommunicator.sendUseSavedWifiPasswordCommand();
      showCustomSnackBar(
          context, "Message sent to the device", SnackBarType.success);
    } else {
      showCustomSnackBar(
          context, "Wait For Device To Be Connected", SnackBarType.info);
    }
  }

  void _disableWifi(BuildContext context) async {
    if (_isDeviceConnected) {
      await _deviceCommunicator.disableWifi();
      showCustomSnackBar(
          context, "Message sent to the device", SnackBarType.success);
    } else {
      showCustomSnackBar(
          context, "Wait For Device To Be Connected", SnackBarType.info);
    }
  }

  void _startRecordingFFT(BuildContext context) async {
    if (_isDeviceConnected) {
      await _deviceCommunicator.sendStartRecordingFFTCommand();
      showCustomSnackBar(
          context, "Message sent to the device", SnackBarType.success);
    } else {
      showCustomSnackBar(
          context, "Wait For Device To Be Connected", SnackBarType.info);
    }
  }

  void _stopRecordingFFT(BuildContext context) async {
    if (_isDeviceConnected) {
      await _deviceCommunicator.sendStopRecordingFFTCommand();
      showCustomSnackBar(
          context, "Message sent to the device", SnackBarType.success);
    } else {
      showCustomSnackBar(
          context, "Wait For Device To Be Connected", SnackBarType.info);
    }
  }

  void _rebootIDE(BuildContext context) async {
    if (_isDeviceConnected) {
      await _deviceCommunicator.rebootIDE();
      showCustomSnackBar(
          context, "Message sent to the device", SnackBarType.success);
      await _deviceCommunicator.disconnect();
      await Future.delayed(const Duration(
          seconds: 15)); // Adjust delay based on your device's reboot time
      await _deviceCommunicator.connect();
    } else {
      showCustomSnackBar(
          context, "Wait For Device To Be Connected", SnackBarType.info);
    }
  }

  void _sendModbusConfigurations(
      BuildContext context, String? configurations) async {
    if (configurations != null && configurations.isNotEmpty) {
      await _deviceCommunicator.sendJsonMessage(configurations);

      await LocalStore.setAny(
          ModbusConfgurationPage.MODBUS_CONFIGURATION_KEY, configurations);
      showCustomSnackBar(context, "Modbus configuration sent to the device",
          SnackBarType.success);
    }
  }

  void _viewData() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => FftChartPage(
                basicFeatures: _basicFeatures,
                deviceIdentifier: widget.deviceIdentifier,
                monitoringLocation: widget.monitoringLocation,
                fftRepository: context.read<FftRepository>(),
                deviceCommunicator: _deviceCommunicator,
              )),
    );
  }

  void _showSettingsOverlay() {
    if (_isDeviceConnected) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (BuildContext context) {
          return _buildSettingsMenu();
        },
      );
    } else {
      showCustomSnackBar(
          context, "Wait For Device To Be Connected", SnackBarType.info);
    }
  }

  Widget _buildSettingsMenu() {
    return Stack(
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            color: Colors.black54.withAlpha(0), // Tint color
            height: double.infinity,
            width: double.infinity,
          ),
        ),
        DraggableScrollableSheet(
          initialChildSize: 0.4, // Initial size of the bottom sheet
          minChildSize: 0.1, // Minimum size of the bottom sheet
          maxChildSize: 0.4, // Maximum size of the bottom sheet
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: ListView(
                controller: scrollController,
                children: [
                  ListTile(
                    leading: const Icon(Icons.data_array_rounded),
                    title: const Text('Modbus Configurations'),
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToPage(
                          ModbusConfgurationPage(
                            deviceIdentifier: widget.deviceIdentifier,
                            deviceCommunicator: _deviceCommunicator,
                          ),
                          (context, data) =>
                              _sendModbusConfigurations(context, data));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.location_on_rounded),
                    title: const Text('Choose Server Location'),
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToPage(
                          ChooseServerLocationPage(
                              deviceCommunicator: _deviceCommunicator,
                              ideVersion: ideVersion,
                              isPageUnlocked: _isPasswordUnlocked,
                              passwordUnlocked: () =>
                                  _isPasswordUnlocked = true),
                          (context, data) => showCustomSnackBar(
                              context,
                              "Command Sent To The Device",
                              SnackBarType.success));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.computer_rounded),
                    title: const Text('Update Server Configurations'),
                    onTap: () {
                      Navigator.pop(context, true);
                      _navigateToPage(
                          UpdateServerConfigPage(
                              deviceCommunicator: _deviceCommunicator,
                              ideVersion: ideVersion),
                          (context, data) => showCustomSnackBar(
                              context,
                              "Command Sent To The Device",
                              SnackBarType.success));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.devices_rounded),
                    title: const Text('Device Configuration'),
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToPage(
                          DeviceConfigurationPage(
                              deviceCommunicator: _deviceCommunicator,
                              isPageUnlocked: _isPasswordUnlocked,
                              passwordUnlocked: () =>
                                  _isPasswordUnlocked = true),
                          (context, data) => showCustomSnackBar(
                              context,
                              "Command Sent To The Device",
                              SnackBarType.success));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.photo_library),
                    title: const Text('Image Gallery'),
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToPage(
                          MonitoringLocationImageGalleryPage(
                              monitoringLocation: widget.monitoringLocation),
                          (context, data) => {});
                    },
                  )
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Future<void> _navigateToPage(Widget page,
      void Function(BuildContext context, dynamic)? callback) async {
    final value = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => page),
    );

    if (value != null && callback != null) {
      callback(context, value);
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

    // Calculate min, max, and average

    if (_selectedFeature != null &&
        featureData.containsKey(_selectedFeature?.featureDetail!.featureCode) &&
        featureData[_selectedFeature?.featureDetail!.featureCode]!.length > 0) {
      double? minValueLocal =
          featureData[_selectedFeature?.featureDetail!.featureCode]
              ?.reduce((a, b) => a.y < b.y ? a : b)
              .y;
      double? maxValueLocal =
          featureData[_selectedFeature?.featureDetail!.featureCode]
              ?.reduce((a, b) => a.y > b.y ? a : b)
              .y;
      double averageValueLocal =
          featureData[_selectedFeature?.featureDetail!.featureCode]!
                  .map((spot) => spot.y)
                  .reduce((a, b) => a + b) /
              featureData[_selectedFeature?.featureDetail!.featureCode]!.length;

      minValue = minValueLocal!.toStringAsFixed(4);
      maxValue = maxValueLocal!.toStringAsFixed(4);
      averageValue = averageValueLocal.toStringAsFixed(4);
    } else {
      minValue = '-';
      maxValue = '-';
      averageValue = '-';
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => _onWillPop(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.monitoringLocation.label!),
          actions: [
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => _navigateToPage(
                  DeviceInfoPage(
                    bleDeviceMacAddress: bleDeviceMacAddress,
                    appVersion: IdapProperties.getAll().appVersionNo,
                    linesOfResolution: linesOfResolution,
                    maxFrequency: maximumFrequency,
                    deviceCommunicator: _deviceCommunicator,
                    bleDeviceWIFIMacAddress: bleWifiMacAddress,
                    firmwareVersion: ideVersion,
                  ),
                  null),
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: _showSettingsOverlay,
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: _isConnected
              ? Column(
                  children: [
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity, // Y
                          child: Padding(
                            padding:
                                const EdgeInsets.only(left: 16.0, right: 16.0),
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value:
                                  _selectedFeature?.featureDetail?.featureCode,
                              items: _basicFeatures
                                  .map((MonitorLocationFeature feature) {
                                return DropdownMenuItem<String>(
                                  value: feature.featureDetail!.featureCode,
                                  child: Text(
                                    '${feature.featureDetail!.displayName} (${feature.featureDetail!.unitAbbreviation})',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                setState(() {
                                  _selectedFeature = _basicFeatures
                                      .where((feature) =>
                                          feature.featureDetail!.featureCode ==
                                          newValue)
                                      .first;

                                  if (_basicFeatures
                                          .indexOf(_selectedFeature!) >
                                      5) {
                                    _fetchFFTData();
                                  } else {
                                    _showFFT = false;
                                    _refreshData();
                                  }
                                });
                              },
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: SizedBox(
                            height: 300,
                            child: _showFFT || _fetchingFFTData
                                ? _noFFTData || _fetchingFFTData
                                    ? Container(
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                                color: Colors.black)),
                                        child: Center(
                                          child: _fetchingFFTData
                                              ? const SpinKitChasingDots(
                                                  color: Color.fromRGBO(
                                                      28, 32, 36, 1),
                                                )
                                              : const Text("No Data"),
                                        ),
                                      )
                                    : FftChart(
                                        values: fftChartData,
                                        name: _selectedFeature!
                                            .featureDetail!.displayName!,
                                        fundamentalFreq:
                                            double.parse(fundamentalFrequency),
                                        harmonicFreq: har_freq,
                                        harmonicVal: har_value,
                                        subHarmonicFreq: sub_har_freq,
                                        subHarmonicVal: sub_har_value,
                                        interHarmonicFreq: inter_har_freq,
                                        interHarmonicVal: inter_har_value,
                                        freqUnit: "hz",
                                        quality: quality,
                                        info: showValues,
                                      )
                                : Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: LineChart(
                                      LineChartData(
                                        gridData: const FlGridData(show: false),
                                        titlesData: FlTitlesData(
                                          bottomTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles:
                                                  false, // Show labels only at the bottom
                                              reservedSize: 32,
                                              interval:
                                                  5, // Adjust the interval for better spacing
                                              getTitlesWidget: (value, meta) {
                                                return Text(
                                                  value.toInt().toString(),
                                                  style: const TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 12,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          leftTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles:
                                                  false, // Show labels only on the left
                                              reservedSize: 40,
                                              interval: _selectedFeature !=
                                                          null &&
                                                      _selectedFeature
                                                              ?.caution !=
                                                          null
                                                  ? _selectedFeature!.caution! >
                                                          0
                                                      ? _selectedFeature!
                                                              .caution! /
                                                          10
                                                      : 30
                                                  : 30, // Adjust the interval for better spacing
                                              getTitlesWidget: (value, meta) {
                                                return Text(
                                                  value.toInt().toString(),
                                                  style: const TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 12,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          rightTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: true,
                                              reservedSize: 20,
                                              getTitlesWidget: (value, meta) =>
                                                  const Text(""),
                                              // Hide labels on the right
                                            ),
                                          ),
                                          topTitles: const AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles:
                                                  false, // Hide labels on the top
                                            ),
                                          ),
                                        ),
                                        borderData: FlBorderData(
                                          show: true,
                                          border: Border.all(
                                            color: Colors.black,
                                            width: 1,
                                          ),
                                        ),
                                        minX: 0,
                                        minY: 0,
                                        lineBarsData: [
                                          LineChartBarData(
                                            spots: _selectedFeature
                                                        ?.featureDetail!
                                                        .featureCode !=
                                                    null
                                                ? featureData[_selectedFeature
                                                        ?.featureDetail!
                                                        .featureCode] ??
                                                    []
                                                : [],
                                            isCurved: true,
                                            color: Colors.blue,
                                            barWidth: 4,
                                            belowBarData:
                                                BarAreaData(show: true),
                                            dotData:
                                                const FlDotData(show: true),
                                          ),
                                          LineChartBarData(
                                            spots: [
                                              FlSpot(
                                                  0,
                                                  _selectedFeature
                                                          ?.operational ??
                                                      0),
                                              FlSpot(
                                                  30,
                                                  _selectedFeature
                                                          ?.operational ??
                                                      0)
                                            ],
                                            isCurved: false,
                                            color: const Color.fromRGBO(
                                                255, 192, 0, 1),
                                            barWidth: 2,
                                            belowBarData:
                                                BarAreaData(show: false),
                                            dotData:
                                                const FlDotData(show: false),
                                          ),
                                          LineChartBarData(
                                            spots: [
                                              FlSpot(0,
                                                  _selectedFeature?.idle ?? 0),
                                              FlSpot(30,
                                                  _selectedFeature?.idle ?? 0)
                                            ],
                                            isCurved: false,
                                            color: const Color.fromRGBO(
                                                0, 176, 80, 1),
                                            barWidth: 2,
                                            belowBarData:
                                                BarAreaData(show: false),
                                            dotData:
                                                const FlDotData(show: false),
                                          ),
                                          LineChartBarData(
                                            spots: [
                                              FlSpot(
                                                  0,
                                                  _selectedFeature?.caution ??
                                                      0),
                                              FlSpot(
                                                  30,
                                                  _selectedFeature?.caution ??
                                                      0)
                                            ],
                                            isCurved: false,
                                            color: const Color.fromRGBO(
                                                255, 0, 0, 1),
                                            barWidth: 2,
                                            belowBarData:
                                                BarAreaData(show: false),
                                            dotData:
                                                const FlDotData(show: false),
                                          ),
                                        ],
                                        lineTouchData: LineTouchData(
                                          touchTooltipData:
                                              const LineTouchTooltipData(),
                                          touchCallback: (FlTouchEvent event,
                                              LineTouchResponse?
                                                  touchResponse) {},
                                          handleBuiltInTouches: true,
                                        ),
                                        extraLinesData:
                                            ExtraLinesData(horizontalLines: [
                                          HorizontalLine(
                                            y: _selectedFeature != null &&
                                                    _selectedFeature
                                                            ?.operational !=
                                                        null
                                                ? _selectedFeature!.operational!
                                                : 0,
                                            label: HorizontalLineLabel(
                                              show: true,
                                              alignment: Alignment.centerRight,
                                              labelResolver: (line) =>
                                                  ' ${_selectedFeature?.operational}',
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  backgroundColor:
                                                      Color.fromRGBO(
                                                          255, 192, 0, 1)),
                                              padding: const EdgeInsets.only(
                                                  right: -40),
                                            ),
                                            color: const Color.fromRGBO(
                                                255, 192, 0, 1),
                                            strokeWidth: 2,
                                            dashArray: [8, 2],
                                          ),
                                          HorizontalLine(
                                            y: _selectedFeature != null &&
                                                    _selectedFeature?.idle !=
                                                        null
                                                ? _selectedFeature!.idle!
                                                : 0,
                                            label: HorizontalLineLabel(
                                              show: true,
                                              alignment: Alignment.centerRight,
                                              labelResolver: (line) =>
                                                  ' ${_selectedFeature?.idle} ',
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  backgroundColor:
                                                      Color.fromRGBO(
                                                          0, 176, 80, 1)),
                                              padding: const EdgeInsets.only(
                                                  right: -40),
                                            ),
                                            color: Colors.green,
                                            strokeWidth: 2,
                                            dashArray: [8, 2],
                                          ),
                                          HorizontalLine(
                                            y: _selectedFeature != null &&
                                                    _selectedFeature?.caution !=
                                                        null
                                                ? _selectedFeature!.caution!
                                                : 0,
                                            label: HorizontalLineLabel(
                                              show: true,
                                              alignment: Alignment.centerRight,
                                              labelResolver: (line) =>
                                                  ' ${_selectedFeature?.caution}',
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  backgroundColor:
                                                      Color.fromRGBO(
                                                          255, 0, 0, 1)),
                                              padding: const EdgeInsets.only(
                                                  right: -40),
                                            ),
                                            color: const Color.fromRGBO(
                                                255, 0, 0, 1),
                                            strokeWidth: 2,
                                          ),
                                        ]),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        if (!_showFFT)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Text("Min : $minValue"),
                              Text("Max : $maxValue"),
                              Text("Avg : $averageValue"),
                            ],
                          )
                      ],
                    ),
                    Row(
                      children: [
                        FeatureStatusTile(
                          propertyName: 'Sensor',
                          status: sensorConnectedStatus,
                          value: ideStatus,
                        ),
                        FeatureStatusTile(
                            propertyName: 'Wi-Fi',
                            status: wifiStatus,
                            value: wifiRssi != null
                                ? 'RSSI ($wifiRssi)'
                                : 'RSSI (-)')
                      ],
                    ),
                    Row(
                      children: [
                        FeatureStatusTile(
                          propertyName: "Data Streaming",
                          status: dataStreamingStatus,
                        ),
                        FeatureStatusTile(
                          propertyName: "Modbus",
                          status: modbusStatus,
                        ),
                      ],
                    ),
                    WifiCommandCard(
                      configureWifi: () => _configureWifi(context),
                      enableWifi: () => _enableWifi(context),
                      disableWifi: () => _disableWifi(context),
                    ),
                    DeviceCommandCard(
                      viewData: _viewData,
                      startRecordingFFT: () => _startRecordingFFT(context),
                      stopRecordingFFT: () => _stopRecordingFFT(context),
                      rebootIDE: () => _rebootIDE(context),
                    ),
                  ],
                )
              : ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height,
                  ),
                  child: const Center(
                    child: SpinKitChasingDots(
                      color: Color.fromRGBO(28, 32, 36, 1),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  void showCustomSnackBar(
      BuildContext context, String message, SnackBarType type) {
    if (context.mounted) {
      final color = _getSnackBarColor(type);

      final snackBar = SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior:
            SnackBarBehavior.floating, // Optional: Makes the snack bar float
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      );

      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }

  Color _getSnackBarColor(SnackBarType type) {
    switch (type) {
      case SnackBarType.success:
        return Colors.green;
      case SnackBarType.error:
        return Colors.red;
      case SnackBarType.info:
        return Colors.blue;
    }
  }

  @override
  void dispose() {
    _deviceCommunicator.disconnect();
    _deviceCommunicator.dispose();

    ideVersionSubscription.cancel();
    wifiMacAddressSubscription.cancel();
    sensorConnectedStatusSubscription.cancel();
    wifiStatusStatusSubscription.cancel();
    rssiSubscription.cancel();
    dataStreamingSubscription.cancel();
    modbusStatusSubscription.cancel();
    deviceDataSubscription.cancel();

    super.dispose();
  }

  Future<bool> _onWillPop() async {
    final shouldPop = await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Are you sure?'),
            content: _popPageForDeviceNotReachable
                ? const Text(
                    'Device is not able to connect. Please try again after reconnecting the device.')
                : const Text('Do you want to exit this screen?'),
            actions: <Widget>[
              if (!_popPageForDeviceNotReachable)
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pop(false), // Stay on the page
                  child: const Text('No'),
                ),
              TextButton(
                  onPressed: () {
                    setState(() {
                      Navigator.of(context).pop(true);
                    });

                    //  _deviceCommunicator.dispose();
                  }, // Exit the page
                  child: _popPageForDeviceNotReachable
                      ? const Text('Ok')
                      : const Text('Yes')),
            ],
          ),
        ) ??
        false;

    // If dialog was dismissed or user chose 'No', prevent navigation

    if (shouldPop && _popPageForDeviceNotReachable) {
      Navigator.pop(context);
    }

    return Future.value(shouldPop ?? false);
  }

  double transformData(String featureId, double featureValue) {
    if (widget.user.unitPreference != null &&
        widget.user.unitPreference!.isNotEmpty &&
        widget.user.unitPreference!.toLowerCase() != "si") {
      if (velocityFeatureCodes.contains(featureId)) {
        return featureValue * 0.0393701; // Convert mm/s to inches/s
      } else if (temperatureFeatureCodes.contains(featureId)) {
        return (featureValue * 9 / 5) + 32; // Convert Celsius to Fahrenheit
      } else if (accelerationFeatureCodes.contains(featureId)) {
        return featureValue * 0.010391; // Convert (m/s²)² to (G)²
      } else {
        return featureValue;
      }
    }

    return featureValue;
  }
}

class WifiCommandCard extends StatelessWidget {
  final void Function() configureWifi;
  final void Function() enableWifi;
  final void Function() disableWifi;

  const WifiCommandCard(
      {super.key,
      required this.configureWifi,
      required this.enableWifi,
      required this.disableWifi});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.0),
          ),
          elevation: 4.0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 4.0,
                  horizontal: 8.0,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade600,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(5.0),
                    bottomRight: Radius.circular(10.0),
                  ),
                ),
                child: const Text(
                  'Wi-Fi Commands',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                        height: 20), // Adjusted space for the heading
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5.0),
                              ),
                            ),
                            onPressed: configureWifi,
                            child: const Text(
                              'Configure Wi-Fi',
                              style: TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5.0),
                              ),
                            ),
                            onPressed: disableWifi,
                            child: const Text(
                              'Disable Wi-Fi',
                              style: TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5.0),
                              ),
                            ),
                            onPressed: enableWifi,
                            child: const Text(
                              'Use Saved Credentials',
                              style: TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DeviceCommandCard extends StatelessWidget {
  final void Function() viewData;
  final void Function() startRecordingFFT;
  final void Function() stopRecordingFFT;
  final void Function() rebootIDE;

  const DeviceCommandCard(
      {super.key,
      required this.viewData,
      required this.startRecordingFFT,
      required this.stopRecordingFFT,
      required this.rebootIDE});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.0),
          ),
          elevation: 4.0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 4.0,
                  horizontal: 8.0,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade600,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(5.0),
                    bottomRight: Radius.circular(10.0),
                  ),
                ),
                child: const Text(
                  'Device Commands',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5.0),
                              ),
                            ),
                            onPressed: startRecordingFFT,
                            child: const Text(
                              'Record FFT',
                              style: TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5.0),
                              ),
                            ),
                            onPressed: rebootIDE,
                            child: const Text(
                              'Reboot IDE+',
                              style: TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum SnackBarType {
  success,
  error,
  info,
}
