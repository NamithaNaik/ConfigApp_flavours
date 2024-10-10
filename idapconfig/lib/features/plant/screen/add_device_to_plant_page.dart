import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:idap_configuration_app/data/repository/plant_repository.dart';
import 'package:idap_configuration_app/model/auth/user.dart';
import 'package:idap_configuration_app/model/device.dart';

class AddDeviceToPlantPage extends StatefulWidget {
  final String deviceIdentifier;
  final Plant? plant;
  final PlantRepository plantRepository;

  const AddDeviceToPlantPage({
    super.key,
    required this.deviceIdentifier,
    required this.plant,
    required this.plantRepository,
  });

  @override
  _AddDeviceToPlantPageState createState() => _AddDeviceToPlantPageState();
}

class _AddDeviceToPlantPageState extends State<AddDeviceToPlantPage> {
  List<DeviceType> _deviceTypes = [];
  DeviceType? _selectedDeviceType;
  bool _isLoading = true;
  bool _isError = false;
  final TextEditingController _typeAheadController = TextEditingController();
  final TextEditingController _deviceName = TextEditingController();
  final TextEditingController _plantName = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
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

  Future<void> _addDeviceToPlant() async {
    try {
      await widget.plantRepository.addDeviceToPlant(
        deviceIdentifier: widget.deviceIdentifier,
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
      Fluttertoast.showToast(
        msg: "Device could not be added to the plant",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    _plantName.text = widget.plant != null ? widget.plant!.name! : "";
    _deviceName.text = widget.deviceIdentifier;

    if (_selectedDeviceType == null) {
      _focusNode.requestFocus();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Device to Plant'),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _isError
                ? const Center(child: Text('Failed to load device types'))
                : SingleChildScrollView(
                  child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 30),
                          TextField(
                            focusNode: _focusNode,
                            controller: _deviceName,
                            readOnly: true,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              labelText: 'Device Identifier',
                            ),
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
}