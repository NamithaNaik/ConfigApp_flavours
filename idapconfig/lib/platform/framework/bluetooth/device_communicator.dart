import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:idap_configuration_app/features/configuration/screen/configure_device_page.dart';
import 'package:idap_configuration_app/model/ide_feature.dart';
import 'package:idap_configuration_app/util/gatt_attributes.dart';
import 'package:intl/intl.dart';

class DeviceCommunicator {
  static const int IDE_TYPE_IDE = 0;
  static const int IDE_TYPE_PLUS = 1;

  static const String IDE_STATUS_NONE = "";
  static const String IDE_STATUS_IDLE = '00';
  static const String IDE_STATUS_NORMAL_CUTTING = '01';
  static const String IDE_STATUS_WARNING = '02';
  static const String IDE_STATUS_DANGER = '03';

  static const int BUFFER_COUNT = 30;

  static const int gIDEType = IDE_TYPE_PLUS;

  static const String WIFI_GET_MAC_CMD = "WIFI-GET-MAC";
  static const String IDE_GET_VERSION_CMD = "IDE-GET-VERSION";
  static const String IDE_GET_MODBUS_CMD = "GET_MODBUS_CONFIG";
  static const String WIFI_DISABLE_CMD = "WIFI-DISABLE";
  static const String WIFI_USE_SAVED_CMD = "WIFI-USE-SAVED";
  static const String REBOOT_IDE_PLUS_CMD = "IDE-HARDRESET";
  static const String WIFI_SSID_CMD = "WIFI-SSID-%s-DISS-IFIW";
  static const String WIFI_PW_CMD = "WIFI-PW-%s-WP-IFIW";
  static const String RECORD_START_CMD = "3000000000000000000";
  static const String RECORD_STOP_CMD = "4000000000000000000";
  static const String GET_ERROR_CMD = "5000000000000000000";

  static const String IDE_VERSION_PREFIX = "IDE-VERSION-";
  static const String WIFI_MAC_ADDRESS_PREFIX = "WIFI-MAC-";
  static const String WIFI_STATUS_PREFIX = "WIFI-";
  static const String MQTT_STATUS_PREFIX = "MQTT-";
  static const String MODBUS_STATUS_PREFIX = "MODBUS-";
  static const String RSSI_PREFIX = "RSSI-";

  static const String SENSOR_STATUS_CONNECTED = "Connected";
  static const String SENSOR_STATUS_DISCONNECTED = "Disconnected";
  static const String SENSOR_STATUS_UNREACHABLE = "Unreachable";

  late StreamController<String> ideVersionController;
  late StreamController<String> wifiStatusController;
  late StreamController<String> modbusStatusController;
  late StreamController<String> dataStreamingStatusController;
  late StreamController<String> sensorConnectedStatusController;
  late StreamController<String> wifiMacAddressController;
  late StreamController<String> rssiController;
  late StreamController<String> deviceDataController;

  Random random = Random();

  final List<String> _dataQueue = [];
  String _buffer = ''; // Buffer to store incomplete data
  BluetoothDevice? connectedDevice;
  List<BluetoothService>? _services;
  BluetoothCharacteristic? _rxCharacteristic;
  BluetoothService? _service;
  UartChar? _uartChar;

  Timer? _heartbeatTimer;

  String sensorStatus = IDE_STATUS_NONE;
  String bleWifiMacAddress = "";
  String ideVersion = "";
  String _deviceId = "";
  
  DateTime _lastReceivedDataOn = DateTime.now();
  final int _dataTimeOutInMinutes = 2;

  DeviceCommunicator(BluetoothDevice device,String deviceId) {
    _deviceId = deviceId;
    connectedDevice = device;
    ideVersionController = StreamController<String>.broadcast();
    wifiStatusController = StreamController<String>.broadcast();
    modbusStatusController = StreamController<String>.broadcast();
    dataStreamingStatusController = StreamController<String>.broadcast();
    sensorConnectedStatusController = StreamController<String>.broadcast();
    wifiMacAddressController = StreamController<String>.broadcast();
    rssiController = StreamController<String>.broadcast();
    deviceDataController = StreamController<String>.broadcast();
  }


  Future<void> connect() async {
    try {
      
        await connectedDevice!.connect();

        if (connectedDevice != null && connectedDevice!.isConnected) {
          // Listen to the connection state changes
          await onDeviceConnected();
          await startKeepAlive();
        } else {
          setSensorConnectionStatus(SENSOR_STATUS_DISCONNECTED);
          await reconnect();
        }

            

      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
    } catch (e) {
      print("Failed to connect: $e");
    }
  }

  

  Future<void> onDeviceDisconnected() async{
    setSensorConnectionStatus(SENSOR_STATUS_DISCONNECTED);

  }

  Future<void> onDeviceConnected() async{
    setSensorConnectionStatus(SENSOR_STATUS_CONNECTED);
    _services = await connectedDevice!.discoverServices();
    await startReadingDataFromDevice(_services!);

    // This has to be called after startReadingDataFromDevice()
     _manageSubscription(connectedDevice!.connectionState, (state) async {
      if (state == BluetoothConnectionState.disconnected) {
        await onDeviceDisconnected();
        await disconnect();
      } else if (state == BluetoothConnectionState.connected) {
        setSensorConnectionStatus(SENSOR_STATUS_CONNECTED);
      }
    });


    await sendTimestamp();
    await sendHeartBeat();

    if (bleWifiMacAddress.isEmpty) {
      await sendGetWifiAddress();
    }

    if (ideVersion.isEmpty) {
      await sendGetIDEFirmwareVersion();
    }

  
  }

   

  Future<void> _requestMtu(int mtuSize) async {
    if (connectedDevice == null) return;

    try {
      final requestedMtu = await connectedDevice?.requestMtu(mtuSize);
      print('Requested MTU size: $requestedMtu');
    } catch (e) {
      print('Failed to request MTU size: $e');
    }
  }

  Future<void> reconnect({int maxRetries = 3}) async {
    int retryCount = 0;

    if(!connectedDevice!.isConnected){
      while (retryCount < maxRetries) {
        try {
          await connectedDevice!.connect();
          if (connectedDevice!.isConnected) {
            await onDeviceConnected();
            return; // Exit once reconnected
          }
        } catch (e) {
          print("Reconnection attempt $retryCount failed: $e");
        }
        retryCount++;
        await Future.delayed(Duration(seconds: 2)); // Delay between retries
      }
      setSensorConnectionStatus(SENSOR_STATUS_DISCONNECTED);
      print("Failed to reconnect after $maxRetries attempts.");
    }
    

    
  }

  Future<void> startKeepAlive() async {
    
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      Duration difference = DateTime.now().difference(_lastReceivedDataOn);
      if(difference > Duration(minutes: _dataTimeOutInMinutes)){

        if(sensorStatus != SENSOR_STATUS_UNREACHABLE){
          setSensorConnectionStatus(SENSOR_STATUS_UNREACHABLE);
        }
        
      }

      if (connectedDevice != null && connectedDevice!.isConnected) {
        try {
          await sendHeartBeat();
        } catch (e) {
          print("Failed to send heartbeat: $e");
        }
      } else {
        await reconnect(); // Stop the keep-alive if the device is disconnected
      }
    });
  }

  Future<void> rebootIDE() async {
    await sendRebootIDE();
  }

  Future<void> disableWifi() async {
    await sendWifiDisable();
  }

  Future<void> startStreaming() async {}

  Future<void> disconnect() async {
    await connectedDevice?.disconnect();
    cancelSubscription();
  }

  Future<void> startReadingDataFromDevice(List<BluetoothService> services) async {
    cancelSubscription();
    for (BluetoothService btService in services) {
      String uuid = btService.uuid.str128;
      List<BluetoothCharacteristic> characteristicList = btService.characteristics;

      if (GattAttributes.UUID_POSTURE_SENSING_SERVICE == uuid.trim()) {
        for (BluetoothCharacteristic characteristic in characteristicList) {
          String characterUUID = characteristic.uuid.str128;

          if (GattAttributes.UUID_HM10_UART_RX_TX == characterUUID.trim()) {
            try {
              int uartIndex = GattAttributes.isUartCharacteristic(characteristic.uuid);
              if (uartIndex >= 0) {
                UartChar uartChar = GattAttributes.uarts[uartIndex];
                _service = btService;
                _uartChar = uartChar;

                _rxCharacteristic = _service!.characteristics.firstWhere((characteristic) => characteristic.uuid.str128 == _uartChar!.rxChar);

                _manageSubscription(_rxCharacteristic!.onValueReceived, (value) async {
                  String receivedString = utf8.decode(value);
                  await receiveData(receivedString);
                  // Handle the received value here
                });

                await enableTXNotification(btService, uartChar);
              }
            } catch (e) {
              print("Error: $e");
            }

            return;
          }
        }
      } else if (GattAttributes.UUID_POSTURE_SENSING_SERVICE1 == uuid.trim()) {
        for (BluetoothCharacteristic characteristic in characteristicList) {
          String characterUUID = characteristic.uuid.str128;

          if (GattAttributes.UUID_HM10_UART_TX1 == characterUUID.trim()) {
            try {
              int uartIndex = GattAttributes.isUartCharacteristic(characteristic.uuid);
              if (uartIndex >= 0) {
                UartChar uartChar = GattAttributes.uarts[uartIndex];
                _service = btService;
                _uartChar = uartChar;

                _rxCharacteristic = _service!.characteristics.firstWhere((characteristic) => characteristic.uuid.str128 == _uartChar!.rxChar);
                _manageSubscription(characteristic.onValueReceived, (value) {
                  String receivedString = utf8.decode(value);
                  if (receivedString.isNotEmpty) {
                    dev.log('Processingf value ${value.toString()}');
                    receiveData(receivedString);
                  }
                });

                await enableTXNotification(btService, uartChar);
              }
            } catch (e) {
              print("Error: $e");
            }
            return;
          }
        }
      }
    }
  }

  Future<void> enableTXNotification(BluetoothService service, UartChar uartChar) async {
    BluetoothCharacteristic characteristic = service.characteristics.firstWhere((characteristic) => characteristic.uuid.str128 == uartChar.txChar);
    await characteristic.setNotifyValue(true);

    BluetoothDescriptor descriptor =
        characteristic.descriptors.firstWhere((descriptor) => descriptor.uuid.str128 == GattAttributes.UUID_CLIENT_CHARACTERISTIC_CONFIG.str128);
    await descriptor.write([0x01, 0x00]);
  }

  Future<void> sendTimestamp() async {
    try {
      final now = DateTime.now().toUtc();
      final milliseconds = now.millisecondsSinceEpoch;
      final stime = '${milliseconds.toString().substring(0, 10)}.${milliseconds.toString().substring(10, 13)}000';
      final time = '1:$stime';
      await sendCommand(time);
    } catch (e) {
      sendNormalErrorMessage('App Exception sendTimestamp : ${e.toString()}');
    }
  }

  Future<void> sendHeartBeat() async {
    try {
      String heartBeatCommond = "H:";
      await sendCommand(heartBeatCommond);
      await sendGetWifiAddress();
      await sendGetIDEFirmwareVersion();
    } catch (e) {
      sendNormalErrorMessage('App Exception sendTimestamp : ${e.toString()}');
    }
  }

  Future<void> sendGetWifiAddress() async {
    try {
      String getWifiCommand = WIFI_GET_MAC_CMD;
      await sendCommand(getWifiCommand);
    } catch (e) {
      sendNormalErrorMessage('App Exception sendTimestamp : ${e.toString()}');
    }
  }

  Future<void> sendGetIDEFirmwareVersion() async {
    try {
      String sendGetIDEFirmwareVersionCommand = IDE_GET_VERSION_CMD;
      await sendCommand(sendGetIDEFirmwareVersionCommand);
    } catch (e) {
      sendNormalErrorMessage('App Exception sendTimestamp : ${e.toString()}');
    }
  }

  Future<void> sendRebootIDE() async {
    try {
      String sendRebootIDEPlusCommand = REBOOT_IDE_PLUS_CMD;
      await sendCommand(sendRebootIDEPlusCommand);
    } catch (e) {
      sendNormalErrorMessage('App Exception sendTimestamp : ${e.toString()}');
    }
  }

  Future<void> sendWifiDisable() async {
    try {
      String sendWifiDisableCommand = WIFI_DISABLE_CMD;
      await sendCommand(sendWifiDisableCommand);
    } catch (e) {
      sendNormalErrorMessage('App Exception sendTimestamp : ${e.toString()}');
    }
  }

  Future<bool> sendWifiSSID(String ssid) async {
    try {
      String sendWifiSSIDCommand = WIFI_SSID_CMD.replaceFirst("%s", ssid);
      await sendCommand(sendWifiSSIDCommand);
      return Future.value(true);
    } catch (e) {
      sendNormalErrorMessage('App Exception sendWifiSSID : ${e.toString()}');
      return Future.value(false);
    }
  }

  Future<bool> sendWifiPassword(String password) async {
    try {
      String sendWifiPasswordCommand = WIFI_PW_CMD.replaceFirst("%s", password);
      await sendCommand(sendWifiPasswordCommand);
      return Future.value(true);
    } catch (e) {
      sendNormalErrorMessage('App Exception sendWifiPassword : ${e.toString()}');
      return Future.value(false);
    }
  }

  Future<bool> sendUseSavedWifiPasswordCommand() async {
    try {
      String useSavedWifiPasswordCommand = WIFI_USE_SAVED_CMD;
      await sendCommand(useSavedWifiPasswordCommand);
      return Future.value(true);
    } catch (e) {
      sendNormalErrorMessage('App Exception sendUseSavedWifiPasswordCommand : ${e.toString()}');
      return Future.value(false);
    }
  }

  Future<bool> sendStartRecordingFFTCommand() async {
    try {
      String startRecordingFFTCommand = RECORD_START_CMD;
      await sendCommand(startRecordingFFTCommand);
      return Future.value(true);
    } catch (e) {
      sendNormalErrorMessage('App Exception sendStartRecordingFFTCommand : ${e.toString()}');
      return Future.value(false);
    }
  }

  Future<bool> sendStopRecordingFFTCommand() async {
    try {
      String stopRecordingFFTCommand = RECORD_STOP_CMD;
      await sendCommand(stopRecordingFFTCommand);
      return Future.value(true);
    } catch (e) {
      sendNormalErrorMessage('App Exception sendStopRecordingFFTCommand : ${e.toString()}');
      return Future.value(false);
    }
  }

  Future<bool> sendGetErrorCommand() async {
    try {
      String getErrorCommand = GET_ERROR_CMD;
      await sendCommand(getErrorCommand);
      return Future.value(true);
    } catch (e) {
      sendNormalErrorMessage('App Exception sendGetErrorCommand : ${e.toString()}');
      return Future.value(false);
    }
  }

  Future<bool> sendNoiseOffsetCommand(String offset) async {
    try {
      String sendOffsetCmd = "5000:$offset";
      await sendCommand(sendOffsetCmd);
      return Future.value(true);
    } catch (e) {
      sendNormalErrorMessage('App Exception sendNoiseOffsetCommand : ${e.toString()}');
      return Future.value(false);
    }
  }

  Future<bool> sendTemperatureOffsetCommand(String offset) async {
    try {
      String sendOffsetCmd = "4000:$offset";
      await sendCommand(sendOffsetCmd);
      return Future.value(true);
    } catch (e) {
      sendNormalErrorMessage('App Exception sendTemperatureOffsetCommand : ${e.toString()}');
      return Future.value(false);
    }
  }

  Future<bool> configureWifiCredentials(Map<String, dynamic> requestObject) async {
    try {
      String jsonString = jsonEncode(requestObject);
      await sendJsonMessage(jsonString);
      return Future.value(true);
    } catch (e) {
      sendNormalErrorMessage('App Exception configureWifiCredentials : ${e.toString()}');
      return Future.value(false);
    }
  }

  void sendNormalErrorMessage(String message) {
    // Implement your error message handling logic here.
    print(message);
  }

  Future<void> sendCommand(String command) async {
    String commandForDevice = "";
    if (gIDEType == IDE_TYPE_PLUS) {
      commandForDevice += "$command;";
    } else {
      commandForDevice = command;
    }

    final bytes = utf8.encode(commandForDevice);
    return await _rxCharacteristic!.write(bytes);
  }

// Simulate receiving data from the Bluetooth device
  Future<void> receiveData(String data) async {
    print("Received value: $data");
    try {
      _buffer += data;
      print("Buffer value: $_buffer, data:$data");
    } catch (e) {
      print(e.toString());
    }
    await _processBuffer();
  }

// Add data to the buffer
  void _addToBuffer(String data) {
    try {
      _buffer += data;
      print("Buffer value: $_buffer, data:$data");
    } catch (e) {
      print(e.toString());
    }
  }

// Process the buffer to extract complete values
  Future<void> _processBuffer() async {
    while (_buffer.contains(';')) {
      int semicolonIndex = _buffer.indexOf(';');
      String value = _buffer.substring(0, semicolonIndex);
      _dataQueue.add(value);
      _buffer = _buffer.substring(semicolonIndex + 1); // Remove processed data from the buffer
      print("123 Processed value: $value");
      print("123 Remaining buffer: $_buffer");
    }
    await _processQueue();
  }

// Process the queue and remove the processed items
  Future<void> _processQueue() async {
    while (_dataQueue.isNotEmpty) {
      String value = _dataQueue.removeAt(0);
      await _processValue(value);
    }
  }

// Placeholder for processing the value
  Future<void> _processValue(String value) async {
    List<int> filteredValue = value.runes.where((element) => element != 0).toList();
    String processedValue = String.fromCharCodes(filteredValue);

    dev.log('Processingf value $processedValue');
    if (processedValue.contains(IDE_VERSION_PREFIX)) {
      ideVersionController
          .add(processedValue.substring(processedValue.indexOf(IDE_VERSION_PREFIX) + IDE_VERSION_PREFIX.length, processedValue.length));
    } else if (processedValue.contains(WIFI_STATUS_PREFIX) && !processedValue.contains(WIFI_MAC_ADDRESS_PREFIX)) {
      wifiStatusController
          .add(processedValue.substring(processedValue.indexOf(WIFI_STATUS_PREFIX) + WIFI_STATUS_PREFIX.length, processedValue.length));
    } else if (processedValue.contains(MODBUS_STATUS_PREFIX)) {
      modbusStatusController
          .add(processedValue.substring(processedValue.indexOf(MODBUS_STATUS_PREFIX) + MODBUS_STATUS_PREFIX.length, processedValue.length));
    } else if (processedValue.contains(MQTT_STATUS_PREFIX)) {
      dataStreamingStatusController
          .add(processedValue.substring(processedValue.indexOf(MQTT_STATUS_PREFIX) + MQTT_STATUS_PREFIX.length, processedValue.length));
    } else if (processedValue.contains(WIFI_MAC_ADDRESS_PREFIX)) {
      wifiMacAddressController
          .add(processedValue.substring(processedValue.indexOf(WIFI_MAC_ADDRESS_PREFIX) + WIFI_MAC_ADDRESS_PREFIX.length, processedValue.length));
    } else if (processedValue.contains(RSSI_PREFIX)) {
      rssiController.add(processedValue.substring(processedValue.indexOf(RSSI_PREFIX) + RSSI_PREFIX.length, processedValue.length));
    } else if (processedValue.startsWith(_deviceId)) {
      dev.log('Processingf value length ${processedValue.substring(processedValue.lastIndexOf(_deviceId)).split(",").length}');
      int arrayLength = processedValue.substring(processedValue.lastIndexOf(_deviceId)).split(",").length;

      if (arrayLength >= 16) {
        _lastReceivedDataOn = DateTime.now();
        deviceDataController.add(processedValue);
      }
    }else if(processedValue.length > 15 ){
        String maskedMacId = "XX:XX${processedValue.substring(5,17)}";

        if(maskedMacId.toLowerCase() == _deviceId.toLowerCase()){
          deviceDataController.add(processedValue.substring(0,17));
        }

    }
  }

  void setSensorConnectionStatus(String status) {
    if (status == SENSOR_STATUS_DISCONNECTED) {
      wifiStatusController.add(STATUS_DISCONNECTED);
      modbusStatusController.add(STATUS_DISCONNECTED);
      dataStreamingStatusController.add(STATUS_DISCONNECTED);
    }
    sensorStatus = status;

    sensorConnectedStatusController.add(status);
  }

  Future<void> sendJsonMessage(String json) async {
    int bufferSize = 20; // buffer size we are having for sending data in BLE
    int sequencingInfoBytes = 4; // bytes using for sequencing
    int segmentSize = (bufferSize - sequencingInfoBytes); //segment size left
    int messageId = 1;
    int segmentCount = 0;

    String message = json;

    // Calculate the segment count
    if (message.length % segmentSize == 0) {
      segmentCount = message.length ~/ segmentSize;
    } else {
      segmentCount = (message.length ~/ segmentSize) + 1;
    }
    print('segmentCount: $segmentCount');

    // Init Message
    Uint8List messageSegment = Uint8List(8);
    messageSegment[0] = 'M'.codeUnitAt(0);
    messageSegment[1] = messageId;
    messageSegment[2] = segmentCount;
    String init = 'INIT;';
    print('write init: ${messageSegment[1]};;;;${messageSegment[2]}');
    for (int i = 0; i < init.length; i++) {
      messageSegment[i + 3] = init.codeUnitAt(i);
    }

    String val = String.fromCharCodes(messageSegment);
    dev.log('Processingf value sent: $val');
    await _rxCharacteristic!.write(messageSegment);
    await Future.delayed(const Duration(seconds: 1));

    for (int i = 0; i < segmentCount; i++) {
      int segmentStart = i * segmentSize;
      int segmentEnd = min(segmentStart + segmentSize, message.length);
      Uint8List messageSegment1 = Uint8List(3 + segmentEnd - segmentStart + 1);
      messageSegment1[0] = 'm'.codeUnitAt(0);
      messageSegment1[1] = messageId;
      messageSegment1[2] = i;
      for (int j = segmentStart; j < segmentEnd; j++) {
        messageSegment1[(j - segmentStart) + 3] = message.codeUnitAt(j);
      }
      messageSegment1[segmentEnd - segmentStart + 3] = ';'.codeUnitAt(0);
      dev.log('Processingf value sent: ${messageSegment1.toString()}');
      await _rxCharacteristic!.write(messageSegment1);
      await Future.delayed(const Duration(milliseconds: 500));
    }

    // Hash Code
    try {
      String plaintext = json;
      Digest digest = md5.convert(utf8.encode(plaintext));
      String hashText = '${digest.toString().substring(0, 16)};';
      print('hash text: $hashText');

      Uint8List messageSegment3 = Uint8List(20);
      messageSegment3[0] = 'm'.codeUnitAt(0);
      messageSegment3[1] = messageId;
      messageSegment3[2] = 127;
      for (int i = 0; i < hashText.length; i++) {
        messageSegment3[i + 3] = hashText.codeUnitAt(i);
      }
      dev.log('Processingf value sent: ${messageSegment3.toString()}');
      await _rxCharacteristic!.write(messageSegment3);
    } catch (e) {
      print(e);
    }

    await Future.delayed(const Duration(seconds: 1));

    Uint8List messageSegment2 = Uint8List(12);
    messageSegment2[0] = 'M'.codeUnitAt(0);
    messageSegment2[1] = messageId;
    messageSegment2[2] = segmentCount;
    String init1 = 'FINISHED;';
    for (int i = 0; i < init1.length; i++) {
      messageSegment2[i + 3] = init1.codeUnitAt(i);
    }
    await _rxCharacteristic!.write(messageSegment2);

    await Future.delayed(const Duration(seconds: 2));

    //await sendGetErrorCommand();
  }

  final List<StreamSubscription> _subscriptions = [];

  void _manageSubscription<T>(Stream<T> stream, void Function(T) onData) {
    final subscription = stream.listen(onData);
    _subscriptions.add(subscription);
  }

  void  cancelSubscription() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }

  void dispose() async {
    _heartbeatTimer?.cancel();
    await connectedDevice?.disconnect();
    connectedDevice = null;
    cancelSubscription();

    
  }
}
