import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:idap_configuration_app/data/repository/plant_repository.dart';
import 'package:idap_configuration_app/features/monitoring_location_gallery/monitoring_location_image_gallery_page.dart';
import 'package:idap_configuration_app/model/monitor/monitoring_location.dart';
import 'package:idap_configuration_app/model/metadata/metadata.dart'
    as metadata;
import 'package:idap_configuration_app/util/idap_util.dart';

class MapDeviceToLocationPage extends StatefulWidget {
  final String deviceIdentifier;
  final int plantId;
  final PlantRepository plantRepository;
  final List<Machine?> machinesWithEmptyLocations;
  final Map<int?, List<MonitoringLocation?>> machineToEmptyLocationsMap;
  final List<metadata.Orientation> sensorOrientations;

  const MapDeviceToLocationPage({
    super.key,
    required this.deviceIdentifier,
    required this.plantId,
    required this.plantRepository,
    required this.machinesWithEmptyLocations,
    required this.machineToEmptyLocationsMap,
    required this.sensorOrientations,
  });

  @override
  _MapDeviceToLocationPageState createState() =>
      _MapDeviceToLocationPageState();
}

class _MapDeviceToLocationPageState extends State<MapDeviceToLocationPage> {
  Machine? _selectedMachine;
  MonitoringLocation? _selectedLocation;
  metadata.Orientation? _selectedOrientation;
  String? _selectedMountingPosition;
  bool _isLoading = false;
  bool _isError = false;
  List<Machine?>? machinesWithEmptyLocations;
  Map<int?, List<MonitoringLocation?>>? machineToEmptyLocationsMap;

  final TextEditingController _machineTextController = TextEditingController();
  final TextEditingController _monitoringLocationTextController =
      TextEditingController();
  final TextEditingController _orientationTextController =
      TextEditingController();
  final TextEditingController _mountingPositionController =
      TextEditingController();

  final List<String> _mountingPositions = [
    '1 O\'clock',
    '2 O\'clock',
    '3 O\'clock',
    '4 O\'clock',
    '5 O\'clock',
    '6 O\'clock',
    '7 O\'clock',
    '8 O\'clock',
    '9 O\'clock',
    '10 O\'clock',
    '11 O\'clock',
    '12 O\'clock'
  ];

  @override
  void initState() {
    machineToEmptyLocationsMap = widget.machineToEmptyLocationsMap;
    machinesWithEmptyLocations = widget.machinesWithEmptyLocations;
    _fetchPlantData(widget.plantId);
    super.initState();
    
  }
  

  Future<void> _mapDeviceToLocation() async {

    setState(() {
      _isLoading = true;
    });

    bool hasError = validate();

    try {
      if (!hasError) {
        await widget.plantRepository.mapDeviceToLocation(
          deviceIdentifier: widget.deviceIdentifier,
          machineId: _selectedMachine!.id!,
          monitorlocationId: _selectedLocation!.id!,
          monitorlocationLabel: _selectedLocation!.label!,
          specs: IdapUtil.yamlToJson(_selectedLocation!.specs!),
          orientationCode: _selectedOrientation!.code!,
          mountingPosition: _selectedMountingPosition!,
        );
        Fluttertoast.showToast(
          msg: "Device mapped successfully",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        Navigator.pop(context, true); // Pass true to indicate success
      }else{
        setState(() {
          _isLoading = false;
        });
        Fluttertoast.showToast(
          msg: "Please fill all the fields",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Device could not be mapped to the location",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  Future _fetchPlantData(int plantId) async {
    setState(() {
      _isLoading = true;
      _isError = false;
    });
    try {
      final plantData = await widget.plantRepository.fetchPlantData(plantId);
      setState(() {
        machineToEmptyLocationsMap = plantData['machineToEmptyLocationsMap'];
        machinesWithEmptyLocations = plantData['machinesWithEmptyLocations'];
        _isLoading = false;
        _isError = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Map Device to Location'),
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
                          Row(
                            children: [
                              Expanded(
                                child: TypeAheadField<Machine?>(
                                  controller: _machineTextController,
                                  suggestionsCallback: (search) =>
                                      searchMachines(search),
                                  builder: (context, controller, focusNode) {
                                    return TextField(
                                      controller: controller,
                                      focusNode: focusNode,
                                      autofocus: false,
                                      decoration: InputDecoration(
                                        border: const OutlineInputBorder(),
                                        labelText: 'Asset',
                                        suffixIcon: IconButton(
                                          icon: const Icon(Icons.clear),
                                          onPressed: ()  {
                                              _selectedLocation = null; // Reset location
                                              _selectedMachine = null;
                                              _monitoringLocationTextController.text = "";
                                              _machineTextController.text = "";
                                              focusNode.requestFocus();
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                  itemBuilder: (context, machine) {
                                    return ListTile(
                                      title: Text(machine!.label!),
                                    );
                                  },
                                  onSelected: (machine) {
                                    setState(() {
                                      _selectedMachine = machine;
                                      _machineTextController.text = machine!.label!;
                                      _selectedLocation = null; // Reset location
                                      _monitoringLocationTextController.text = "";
                                    });
                                  },
                                ),
                              ),
                              
                            ],
                          ),
                          
                          const SizedBox(height: 30),
                          Row(
                            children: [
                              Expanded(
                                child: TypeAheadField<MonitoringLocation?>(
                                  controller: _monitoringLocationTextController,
                                  suggestionsCallback: (search) =>
                                      searchMonitortingLocations(search),
                                  builder: (context, controller, focusNode) {
                                    return TextField(
                                      controller: controller,
                                      focusNode: focusNode,
                                      autofocus: false,
                                      decoration: InputDecoration(
                                        border: const OutlineInputBorder(),
                                        labelText: 'Measurement Location',
                                        suffixIcon: IconButton(
                                          icon: const Icon(Icons.clear),
                                           onPressed: ()  {
                                            _monitoringLocationTextController.text = "";
                                            _selectedLocation = null;
                                          }
                                        ),
                                      ),
                                    );
                                  },
                                  itemBuilder: (context, monitoringLocation) {
                                    return ListTile(
                                      title: Text(monitoringLocation!.label!),
                                    );
                                  },
                                  onSelected: (monitoringLocation) {
                                    setState(() {
                                      _selectedLocation = monitoringLocation;
                                      _monitoringLocationTextController.text = monitoringLocation!.label!;
                                    });
                                  },
                                ),
                              ),
                              if(_selectedLocation != null)const SizedBox(width: 8.0),
                              if(_selectedLocation != null)  IconButton(
                                icon: const Icon(Icons.photo_library),
                                tooltip: 'Open Asset Gallery',
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          MonitoringLocationImageGalleryPage(monitoringLocation: _selectedLocation!),
                                    ),
                                  ).then((selectedMachine) {
                                    // Update the selected machine when returning from the gallery
                                    if (selectedMachine != null &&
                                        selectedMachine is Machine) {
                                      setState(() {
                                        _selectedMachine = selectedMachine;
                                        _machineTextController.text =
                                            selectedMachine.label!;
                                      });
                                    }
                                  });
                                },
                        ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          TypeAheadField<metadata.Orientation?>(
                            controller: _orientationTextController,
                            suggestionsCallback: (search) =>
                                searchOrientations(search),
                            builder: (context, controller, focusNode) {
                              return TextField(
                                controller: controller,
                                focusNode: focusNode,
                                autofocus: false,
                                decoration: InputDecoration(
                                  border: const OutlineInputBorder(),
                                  labelText: 'Sensor Orientation',
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: ()  {
                                      _orientationTextController.text = "";
                                      _selectedOrientation = null;
                                    },
                                  ),
                                ),
                              );
                            },
                            itemBuilder: (context, orientation) {
                              return ListTile(
                                title: Text(orientation!.displayLabel!),
                              );
                            },
                            onSelected: (orientation) {
                              setState(() {
                                _selectedOrientation = orientation;
                                _orientationTextController.text = orientation!.displayLabel!;
                              });
                            },
                          ),
                          const SizedBox(height: 30),
                          TypeAheadField<String?>(
                            controller: _mountingPositionController,
                            suggestionsCallback: (search) =>
                                searchMountingPositions(search),
                            builder: (context, controller, focusNode) {
                              return TextField(
                                controller: controller,
                                focusNode: focusNode,
                                autofocus: false,
                                decoration: InputDecoration(
                                  border: const OutlineInputBorder(),
                                  labelText: 'Mounting Position',
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: ()  {
                                      _mountingPositionController.text = "";
                                      _selectedMountingPosition = null;
                                    },
                                  ),
                                ),
                              );
                            },
                            itemBuilder: (context, mountingPosition) {
                              return ListTile(
                                title: Text(mountingPosition!),
                              );
                            },
                            onSelected: (mountingPosition) {
                              setState(() {
                                _selectedMountingPosition = mountingPosition;
                                _mountingPositionController.text = mountingPosition!;
                              });
                            },
                          ),
                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _mapDeviceToLocation,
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

  FutureOr<List<Machine?>> searchMachines(String search) async {
    return Future.value(
      machinesWithEmptyLocations!
          .where((machine) =>
              machine != null &&
              (machine.label == null ||
                  machine.label!.toLowerCase().contains(search.toLowerCase())))
          .toList(),
    );
  }

  FutureOr<List<MonitoringLocation?>> searchMonitortingLocations(String search) async {
    return Future.value(

      _selectedMachine != null ?
      machineToEmptyLocationsMap![_selectedMachine?.id!]!
          .where((monitoringLocation) =>
              monitoringLocation != null &&
              (monitoringLocation.label == null ||
                  monitoringLocation.label!.toLowerCase().contains(search.toLowerCase())))
          .toList():[],
    );
  }

  FutureOr<List<metadata.Orientation?>> searchOrientations(String search) async {
    return Future.value(
      widget.sensorOrientations
          .where((orientation) =>
              (orientation.displayLabel == null ||
                  orientation.displayLabel!.toLowerCase().contains(search.toLowerCase())))
          .toList(),
    );
  }

  FutureOr<List<String?>> searchMountingPositions(String search) async {
    return Future.value(
         _mountingPositions
          .where((mountingPosition) =>
              mountingPosition.toLowerCase().contains(search.toLowerCase()))
          .toList(),
    );
  }
  
  bool validate() {
    bool hasError = false;
    
    if(_selectedMachine == null){
      hasError = true;
    }

    if(_selectedLocation == null){
      hasError = true;
    }

    if(_selectedOrientation == null){
      hasError = true;
    }

    if(_selectedMountingPosition == null){
      hasError = true;
    }

    return hasError;
  }
}
