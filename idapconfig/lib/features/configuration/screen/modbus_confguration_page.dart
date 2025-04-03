import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:idap_configuration_app/model/modbusconfig/modbus_config.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/local_store.dart';
import 'package:idap_configuration_app/platform/framework/bluetooth/device_communicator.dart';




const List<String> _baudRateValues = [
    '4800',
    '9600',
    '14400',
    '19200',
    '38400',
    '57600',
    '115200'
  ];

const List<String> _dataBitValues = ['8'];
const List<String> _parityBitValues = ['NONE','EVEN'];
const List<String> _stopBitValues = ['1'];

class ModbusConfgurationPage extends StatefulWidget {

  static String MODBUS_CONFIGURATION_KEY = "MODBUS_CONFIGURATION";

  final String deviceIdentifier;
  final DeviceCommunicator deviceCommunicator;
  
  const ModbusConfgurationPage({
    super.key,
    required this.deviceIdentifier,
    required this.deviceCommunicator,
  });

  @override
  _ModbusConfgurationPageState createState() =>
      _ModbusConfgurationPageState();
}

class _ModbusConfgurationPageState extends State<ModbusConfgurationPage> {
  final bool _isLoading = false;
  final bool _isError = false;

  final TextEditingController _slaveIdTextController = TextEditingController();
  final TextEditingController _baudRateTextController = TextEditingController();
  final TextEditingController _dataBitTextController = TextEditingController();
  final TextEditingController _parityTextController = TextEditingController();
  final TextEditingController _stopBitTextController = TextEditingController();
  
  late String? baudRateValue;
  late String? dataBitValue;
  late String? parityValue;
  late String? stopBitValue;
  late String? slaveId;
  
  
  @override
  void initState() {

    setDefaultValues();
    

    

    super.initState();
    
  }

  Future<void> setDefaultValues() async {

    String? config = await LocalStore.getAny(ModbusConfgurationPage.MODBUS_CONFIGURATION_KEY);

    if(config != null){
        ModbusConfig modbusConfig = ModbusConfig.fromJson(jsonDecode(config));
        
        setState(() {
          baudRateValue = modbusConfig.modbusSlaveConfig.baudrate;
          _baudRateTextController.text = modbusConfig.modbusSlaveConfig.baudrate;

          dataBitValue = modbusConfig.modbusSlaveConfig.databit;
          _dataBitTextController.text = modbusConfig.modbusSlaveConfig.databit;

          parityValue = modbusConfig.modbusSlaveConfig.parity;
          _parityTextController.text = modbusConfig.modbusSlaveConfig.parity;

          stopBitValue = modbusConfig.modbusSlaveConfig.stopbit;
          _stopBitTextController.text = modbusConfig.modbusSlaveConfig.stopbit;

          _slaveIdTextController.text = modbusConfig.modbusSlaveConfig.slaveid;
        });

    }else{
        setState(() {
          baudRateValue = _baudRateValues[3];
          _baudRateTextController.text = _baudRateValues[3];

          dataBitValue = _dataBitValues[0];
          _dataBitTextController.text = _dataBitValues[0];

          parityValue = _parityBitValues[0];
          _parityTextController.text = _parityBitValues[0];

          stopBitValue = _stopBitValues[0];
          _stopBitTextController.text = _stopBitValues[0];

          _slaveIdTextController.text = "99";
        });
    }

    

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modbus Configurations'),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: _isLoading
            ? const Center(child: SpinKitChasingDots(
                                  color: Color.fromRGBO(28, 32, 36, 1),
                                ))
            : _isError
                ? const Center(child: Text('Failed to load data'))
                : SingleChildScrollView(
                  child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TypeAheadField<String?>(
                            controller: _baudRateTextController,
                            suggestionsCallback: (search) =>
                                searchBaudRates(search),
                            builder: (context, controller, focusNode) {
                              return TextField(
                                readOnly: true,
                                controller: controller,
                                focusNode: focusNode,
                                autofocus: false,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  labelText: 'Baud Rate',
                                ),
                              );
                            },
                            itemBuilder: (context, buadRate) {
                              return ListTile(
                                title: Text(buadRate!),
                              );
                            },
                            onSelected: (buadRate) {
                              setState(() {
                                baudRateValue = buadRate;
                                _baudRateTextController.text = buadRate!;
                              });
                            },
                          ),
                          const SizedBox(height: 30),
                          TypeAheadField<String?>(
                            controller: _dataBitTextController,
                            suggestionsCallback: (search) =>
                                searchDataBits(search),
                            builder: (context, controller, focusNode) {
                              return TextField(
                                readOnly: true,
                                controller: controller,
                                focusNode: focusNode,
                                autofocus: false,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  labelText: 'Databit',
                                ),
                              );
                            },
                            itemBuilder: (context, dataBit) {
                              return ListTile(
                                title: Text(dataBit!),
                              );
                            },
                            onSelected: (dataBit) {
                              setState(() {
                                dataBitValue = dataBit;
                                _dataBitTextController.text = dataBit!;
                              });
                            },
                          ),
                          const SizedBox(height: 30),
                          TypeAheadField<String?>(
                            controller: _parityTextController,
                            suggestionsCallback: (search) =>
                                searchParity(search),
                            builder: (context, controller, focusNode) {
                              return TextField(
                                readOnly: true,
                                controller: controller,
                                focusNode: focusNode,
                                autofocus: false,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  labelText: 'Parity',
                                ),
                              );
                            },
                            itemBuilder: (context, parity) {
                              return ListTile(
                                title: Text(parity!),
                              );
                            },
                            onSelected: (parity) {
                              setState(() {
                                parityValue = parity;
                                _parityTextController.text = parity!;
                              });
                            },
                          ),
                          const SizedBox(height: 30),
                          TypeAheadField<String?>(
                            controller: _stopBitTextController,
                            suggestionsCallback: (search) =>
                                searchStopBits(search),
                            builder: (context, controller, focusNode) {
                              return TextField(
                                readOnly: true,
                                controller: controller,
                                focusNode: focusNode,
                                autofocus: false,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  labelText: 'Stopbit',
                                ),
                              );
                            },
                            itemBuilder: (context, stopBit) {
                              return ListTile(
                                title: Text(stopBit!),
                              );
                            },
                            onSelected: (stopBit) {
                              setState(() {
                                stopBitValue = stopBit;
                                _stopBitTextController.text = stopBit!;
                              });
                            },
                          ),
                          const SizedBox(height: 30),
                          TextField(
                            controller: _slaveIdTextController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              labelText: 'Slave ID',
                            ),
                          ),
                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _saveModbusConfig,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.all(15),
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withOpacity(1),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      5), // Set the corner radius
                                ),
                              ),
                              child: const Text("Save"),
                            ),
                          ),
                        ],
                      ),
                    ),
                ),
      ),
    );
  }

  void _saveModbusConfig() {

    if(!validate()){
          Map<String, String> modbusValues = {
                                        'baudrate': baudRateValue!,
                                        'databit': dataBitValue!,
                                        'stopbit': stopBitValue!,
                                        'parity': parityValue!,
                                        'slaveid': _slaveIdTextController.text, 
                                      };
          String jsonString  = jsonEncode({'modbusSlaveConfig':modbusValues});
          Navigator.pop(context, jsonString);
                              

    }

  }

  FutureOr<List<String?>> searchBaudRates(String search) async {
    return Future.value(
      _baudRateValues,
    );
  }

  FutureOr<List<String?>> searchDataBits(String search) async {
    return Future.value(
      _dataBitValues,
    );
  }

  FutureOr<List<String?>> searchParity(String search) async {
    return Future.value(
      _parityBitValues,
    );
  }

  FutureOr<List<String?>> searchStopBits(String search) async {
    return Future.value(
      _stopBitValues,
    );
  }

  
  
  bool validate() {
    bool hasError = false;
    String errorMessage = "";
    
    if(baudRateValue == null){
      errorMessage = "Baud Rate Cannot Be Empty";
      hasError = true;
    }

    if(dataBitValue == null){
      errorMessage = "Data Bit Cannot Be Empty";
      hasError = true;
    }

    if(parityValue == null){
      errorMessage = "Parity Cannot Be Empty";
      hasError = true;
    }

    if(stopBitValue == null){
      errorMessage = "Stop Bit Cannot Be Empty";
      hasError = true;
    }

    if(_slaveIdTextController.text.isEmpty){
      errorMessage = "Slave Id Cannot Be Empty";
      hasError = true;
    }

    if(hasError){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage),backgroundColor: Colors.red,),
      );
    }
   

    
    return hasError;
  }
}
