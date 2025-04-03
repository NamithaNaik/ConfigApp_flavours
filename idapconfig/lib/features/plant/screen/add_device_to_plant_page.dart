import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:idap_configuration_app/data/repository/plant_repository.dart';
import 'package:idap_configuration_app/model/auth/user.dart';
import 'package:idap_configuration_app/model/device.dart';
import 'package:idap_configuration_app/platform/framework/bluetooth/device_communicator.dart';
import 'package:platform/platform.dart';

class AddDeviceToPlantPage extends StatefulWidget {
  final String deviceIdentifier;
  final BluetoothDevice device;
  final Plant? plant;
  final PlantRepository plantRepository;

  const AddDeviceToPlantPage({
    super.key,
    required this.device,
    required this.deviceIdentifier,
    required this.plant,
    required this.plantRepository,
  });

  @override
  _AddDeviceToPlantPageState createState() => _AddDeviceToPlantPageState();
}

class _AddDeviceToPlantPageState extends State<AddDeviceToPlantPage> {
  List<DeviceType> _deviceTypes = [];
  late DeviceCommunicator _deviceCommunicator;
  DeviceType? _selectedDeviceType;
  bool _isLoading = true;
  bool _isError = false;
  final TextEditingController _typeAheadController = TextEditingController();
  final LocalPlatform _platform = const LocalPlatform();
  final TextEditingController _deviceName = TextEditingController();
  final TextEditingController _plantName = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late StreamSubscription deviceDataSubscription;

  bool fetchingMacId = false;

  String? deviceId;

  @override
  void initState() {

    deviceId = widget.deviceIdentifier;

    if(_platform.isIOS){
       _deviceCommunicator = DeviceCommunicator(widget.device, widget.deviceIdentifier);
    
       deviceDataSubscription = _deviceCommunicator.deviceDataController.stream.listen((data) {
      

        setState(() {
          _deviceCommunicator.disconnect();
          fetchingMacId =false;
          deviceId = data;
        });
      });


    }
    
   
    super.initState();
    _fetchDeviceTypes();
  }

  Future<void> _fetchDeviceTypes() async {
    try {
      final deviceTypes = await widget.plantRepository.fetchDeviceTypes();
      setState(() {
        _deviceTypes = deviceTypes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isError = true;
        _isLoading = false;
      });
    }
  }

  bool validate() {
    bool hasError = false;
    
    if(deviceId == null){
      hasError = true;
    }

    if(_selectedDeviceType == null){
      hasError = true;
    }

    return hasError;
  }

  Future<void> _addDeviceToPlant() async {
    setState(() {
      _isLoading = true;
    });

    if(!validate()){
      FocusManager.instance.primaryFocus?.unfocus();
      try {
        await widget.plantRepository.addDeviceToPlant(
          deviceIdentifier: deviceId!,
          plantId: widget.plant?.id ?? 0,
          deviceTypeId: _selectedDeviceType?.id ?? 0,
        );
        Fluttertoast.showToast(
          msg: "Device added successfully",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        Navigator.pop(context, true); // Pass true to indicate success
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        Fluttertoast.showToast(
          msg: "Device could not be added to the plant",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    }else {
      setState(() {
        _isLoading = false;
      });
      Fluttertoast.showToast(
        msg: "Please fill all the fields",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
    
  }

  Future<void> _fetchMacId() async {
    try {
      setState(() {
        fetchingMacId = true;
      });
      
      _deviceCommunicator.connect(); // Pass true to indicate success
    } catch (e) {
     
    }
  }

  @override
  Widget build(BuildContext context) {
    _plantName.text = widget.plant != null ? widget.plant!.name! : "";
    _deviceName.text = deviceId!;

    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Device to Plant'),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: _isLoading
            ? const Center(child: SpinKitChasingDots(
                                  color: Color.fromRGBO(28, 32, 36, 1),
                                ))
            : _isError
                ? const Center(child: Text('Failed to load device types'))
                : SingleChildScrollView(
                  child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 30),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  autofocus: false,
                                  controller: _deviceName,
                                  readOnly: _platform.isAndroid? true : false,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    labelText: 'Device Identifier',
                                  ),
                                ),
                              ),
                              if(_platform.isIOS) Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: !fetchingMacId ?
                                ElevatedButton(
                                onPressed: _fetchMacId,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.all(15),
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withOpacity(1),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5), // Set the corner radius
                                  ),
                                ),
                                child: const Text("Fetch MAC ID"),)
                                : const Padding(
                                  padding: EdgeInsets.only(left: 20.0, right: 20.0),
                                  child: SpinKitChasingDots(
                                  color: Color.fromRGBO(28, 32, 36, 1),
                                ),
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 30),
                          TextField(
                            controller: _plantName,
                            readOnly: true,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              labelText: 'Plant Name',
                            ),
                          ),
                          const SizedBox(height: 30),
                          TypeAheadField<DeviceType>(
                            focusNode: _focusNode,
                            controller: _typeAheadController,
                            suggestionsCallback: (search) => _deviceTypes
                                .where((deviceType) => deviceType.name!
                                    .toLowerCase()
                                    .contains(search.toLowerCase()))
                                .toList(),
                            builder: (context, controller, focusNode) {
                              return TextField(
                                controller: controller,
                                focusNode: focusNode,
                                autofocus: false,
                                decoration: InputDecoration(
                                  border: const OutlineInputBorder(),
                                  labelText: 'Device Type',
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: ()  {
                                      _typeAheadController.text = "";
                                      _selectedDeviceType = null;
                                    },
                                  ),
                                ),
                              );
                            },
                            itemBuilder: (context, deviceType) {
                              return ListTile(
                                title: Text(deviceType.name!),
                              );
                            },
                            onSelected: (deviceType) {
                              onDeviceSelect(deviceType);
                            },
                          ),
                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _addDeviceToPlant,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.all(15),
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withOpacity(1),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5), // Set the corner radius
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

  void onDeviceSelect(DeviceType deviceType) {
    return setState(() {
      _selectedDeviceType = deviceType;
      _typeAheadController.text = deviceType.name!;
    });
  }

  @override
  void dispose() {
    super.dispose();

    if(_platform.isIOS){
     _deviceCommunicator.disconnect();
     _deviceCommunicator.dispose();
     deviceDataSubscription.cancel();
    }
     
  }
}