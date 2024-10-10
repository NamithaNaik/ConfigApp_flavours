import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:idap_configuration_app/features/info/widgets/device_property_tile.dart';
import 'package:idap_configuration_app/platform/framework/bluetooth/device_communicator.dart';

class DeviceInfoPage extends StatefulWidget {
  final DeviceCommunicator deviceCommunicator;
  final String bleDeviceMacAddress;
  final String appVersion;
  final String linesOfResolution;
  final String maxFrequency;
  String bleDeviceWIFIMacAddress;
  String firmwareVersion;

  DeviceInfoPage(
      {super.key,
      required this.bleDeviceMacAddress,
      required this.appVersion,
      required this.linesOfResolution,
      required this.maxFrequency,
      required this.deviceCommunicator,
      this.bleDeviceWIFIMacAddress = "-",
      this.firmwareVersion = "-"});

  @override
  State<DeviceInfoPage> createState() => _DeviceInfoPageState();
}

class _DeviceInfoPageState extends State<DeviceInfoPage> {
  @override
  void initState() {
    super.initState();

    if (widget.firmwareVersion == '-') {
      widget.deviceCommunicator.ideVersionController.stream.listen((data) {
        widget.firmwareVersion = data;
        setState(() {});
      });
    }

    if (widget.bleDeviceWIFIMacAddress == '-') {
      widget.deviceCommunicator.wifiMacAddressController.stream.listen((data) {
        widget.bleDeviceWIFIMacAddress = data;
        setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    List<DevicePropertyInfo> deviceProperties = [
      DevicePropertyInfo(propertyName: "IDE+ Bluetooth MAC Address", propertyValue: widget.bleDeviceMacAddress),
      DevicePropertyInfo(propertyName: "IDE+ WiFi MAC Address", propertyValue: widget.bleDeviceWIFIMacAddress),
      DevicePropertyInfo(propertyName: "IDE+ Firmware Version", propertyValue: widget.firmwareVersion),
      DevicePropertyInfo(propertyName: "App Version", propertyValue: widget.appVersion),
      DevicePropertyInfo(propertyName: "Lines Of Resolution", propertyValue: widget.linesOfResolution),
      DevicePropertyInfo(propertyName: "Max Frequency", propertyValue: widget.maxFrequency),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Info'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: deviceProperties.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
                  child: DevicePropertyTile(
                    propertyName: deviceProperties[index].propertyName,
                    propertyValue: deviceProperties[index].propertyValue,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DevicePropertyInfo {
  final String propertyName;
  final String propertyValue;

  DevicePropertyInfo({required this.propertyName, required this.propertyValue});
}
