class IdeFeature {
  int? id;
  String deviceName;
  String deviceAddress;
  String receivedDeviceAddress;
  String status;
  String featureId;
  double featureValue;
  int startTime;
  int endTime;
  int duration;
  bool isRedDot;

  IdeFeature({
    this.id,
    required this.deviceName,
    required this.deviceAddress,
    required this.receivedDeviceAddress,
    required this.status,
    required this.featureId,
    required this.featureValue,
    required this.startTime,
    required this.endTime,
    this.duration = 0,
    this.isRedDot = false,
  }) {
    duration = endTime - startTime;
  }

  // Additional constructor to set only a subset of values
  IdeFeature.withId(
    this.id, {
    required this.deviceName,
    required this.deviceAddress,
    required this.receivedDeviceAddress,
    required this.status,
    required this.featureId,
    required this.featureValue,
    required this.startTime,
    required this.endTime,
  }) : duration = endTime - startTime, isRedDot = false;

  
  
  void setEndTime(int newEndTime) {
    endTime = newEndTime;
    duration = endTime - startTime;
  }
}