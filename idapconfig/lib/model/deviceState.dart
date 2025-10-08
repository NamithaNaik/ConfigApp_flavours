class DeviceState {
  final String? ideVersion;
  final bool isDeviceConnected;
  final String? wifiMacAddress;
  final String sensorConnectedStatus;
  final bool popPageForDeviceNotReachable;
  final String? wifiStatus;
  final String? wifiRssi;
  final String? dataStreamingStatus;
  final String? modbusStatus;
  final String? ideStatus;

  const DeviceState({
    this.ideVersion,
    this.isDeviceConnected = false,
    this.wifiMacAddress,
    this.sensorConnectedStatus = '',
    this.popPageForDeviceNotReachable = false,
    this.wifiStatus,
    this.wifiRssi,
    this.dataStreamingStatus,
    this.modbusStatus,
    this.ideStatus,
  });

  DeviceState copyWith({
    String? ideVersion,
    bool? isDeviceConnected,
    String? wifiMacAddress,
    String? sensorConnectedStatus,
    bool? popPageForDeviceNotReachable,
    String? wifiStatus,
    String? wifiRssi,
    String? dataStreamingStatus,
    String? modbusStatus,
    String? ideStatus,
  }) {
    return DeviceState(
      ideVersion: ideVersion ?? this.ideVersion,
      isDeviceConnected: isDeviceConnected ?? this.isDeviceConnected,
      wifiMacAddress: wifiMacAddress ?? this.wifiMacAddress,
      sensorConnectedStatus:
          sensorConnectedStatus ?? this.sensorConnectedStatus,
      popPageForDeviceNotReachable:
          popPageForDeviceNotReachable ?? this.popPageForDeviceNotReachable,
      wifiStatus: wifiStatus ?? this.wifiStatus,
      wifiRssi: wifiRssi ?? this.wifiRssi,
      dataStreamingStatus: dataStreamingStatus ?? this.dataStreamingStatus,
      modbusStatus: modbusStatus ?? this.modbusStatus,
      ideStatus: ideStatus ?? this.ideStatus,
    );
  }
}
