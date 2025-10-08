import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:idap_configuration_app/data/repository/auth_repository.dart';
import 'package:idap_configuration_app/data/repository/monitoring_location_repository.dart';
import 'package:idap_configuration_app/features/home/screen/summary_dashboard_page.dart';
import 'package:idap_configuration_app/features/home/widgets/rssi_strength_indicator.dart';
import 'package:idap_configuration_app/features/login/screen/login_page.dart';
import 'package:idap_configuration_app/features/notification/screen/notification_page.dart';
import 'package:idap_configuration_app/features/plant/screen/add_device_to_plant_page.dart';
import 'package:idap_configuration_app/features/configuration/screen/configure_device_page.dart';
import 'package:idap_configuration_app/features/plant/screen/map_device_to_location_page.dart';
import 'package:idap_configuration_app/features/plant/screen/plant_selection_page.dart';
import 'package:idap_configuration_app/features/profile/widgets/profile_drawer.dart';
import 'package:idap_configuration_app/localization/app_localizations.dart';
import 'package:idap_configuration_app/model/auth/user.dart';
import 'package:idap_configuration_app/model/device.dart';
import 'package:idap_configuration_app/model/metadata/metadata.dart';
import 'package:idap_configuration_app/model/monitor/monitoring_location.dart';
import 'package:idap_configuration_app/platform/bloc/auth/auth_bloc.dart';
import 'package:idap_configuration_app/platform/screens/qr_code_scanner_page.dart';
import 'package:idap_configuration_app/util/idap_util.dart';
import 'package:platform/platform.dart';
import 'package:idap_configuration_app/data/repository/plant_repository.dart';
import 'package:idap_configuration_app/data/data_provider/plant_data_provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class ConfigurationDashboardPage extends StatefulWidget {
  static const routeName = '/configuration_dashboard';

  User? user;

  ConfigurationDashboardPage({super.key, this.user});

  @override
  State<ConfigurationDashboardPage> createState() => _ConfigurationDashboardPageState();
}

class _ConfigurationDashboardPageState extends State<ConfigurationDashboardPage>  with WidgetsBindingObserver{
  bool _isLoading = false;
  bool _isError = false;
  bool _isBTDialogOpen = false;
  Plant? _selectedPlant;
  List<ScanResult> _scanResults = [];
  List<ScanResult> _filteredResults = [];
  final TextEditingController _searchController = TextEditingController();
  final LocalPlatform _platform = const LocalPlatform();
  final PlantRepository plantRepository = PlantRepository(dataProvider: PlantDataProvider());
  Map<String?, Device> devicesMap = {};
  Map<String?, MonitoringLocation?> locationsWithDeviceMap = {};
  Map<int?, List<MonitoringLocation?>> machineToEmptyLocationsMap = {};
  List<Machine?> machinesWithEmptyLocations = [];
  Metadata? metadata;
  User? _userDetail;
  
  
  
  @override
  void initState() {
   
    super.initState();
    _checkBluetoothState();
    WidgetsBinding.instance.addObserver(this);
    WakelockPlus.enable();
    _searchController.addListener(_filterDevices);
  }

  Future<void> _startScan() async {
    setState(() {
      _isLoading = true;
      _isError = false;
    });


    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
    FlutterBluePlus.scanResults.listen((results) {
      _filterDevices();
      setState(() {
        _scanResults = results;
        _isLoading = false;
      });
    });
  }

  Future<void> _checkBluetoothState() async {
    
    // Get current Bluetooth state
    BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;

    // Check if Bluetooth is off and prompt the user
    if (state == BluetoothAdapterState.off) {
      _showBluetoothDialog();
    }else{
      await _startScan();
    }

    // Listen for changes in Bluetooth state
    FlutterBluePlus.adapterState.listen((BluetoothAdapterState state) {
      if (state == BluetoothAdapterState.off) {
        _showBluetoothDialog();
      }else{
        _startScan();
      }
    });
  }

  void _showBluetoothDialog() async {
    
    if(!_isBTDialogOpen){
      setState(() {
        _isBTDialogOpen = true;
      });

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Bluetooth is Off'),
            content: Text('Please enable Bluetooth to continue using this app.'),
            actions: <Widget>[
              TextButton(
                child: _platform.isAndroid? const Text('Enable') : const Text('Ok'),
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pop();
                  FlutterBluePlus.turnOn();
                  
                },
              ),
            ],
          );
        },
      );
    }

    setState(() {
      _isBTDialogOpen = false;
    });
    
  }

  void _filterDevices() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredResults = _scanResults.where((result) {
        BluetoothDevice device = result.device;
        String deviceName = device.platformName.isNotEmpty ? device.platformName : "Unnamed";
        String deviceId = _getDeviceIdentifier(device.remoteId.str,deviceName);

        if (_platform.isIOS) {
          return deviceName.length == 8 &&( deviceName.toLowerCase().contains(query) ||
            deviceId.toLowerCase().contains(query) ||
            (locationsWithDeviceMap.containsKey(deviceId) && 
              (locationsWithDeviceMap[deviceId]!.machineName!.toLowerCase().contains(query) || 
              (locationsWithDeviceMap[deviceId]!.label!.toLowerCase().contains(query)))));
        }else{
          return deviceName.toLowerCase().contains(query) ||
            deviceId.toLowerCase().contains(query) ||
            (locationsWithDeviceMap.containsKey(deviceId) && 
              (locationsWithDeviceMap[deviceId]!.machineName!.toLowerCase().contains(query) || 
              (locationsWithDeviceMap[deviceId]!.label!.toLowerCase().contains(query))));
        }
        
      }).toList();

      if(_platform.isIOS){
        _filteredResults.sort(_sortDevicesIOS);
      }else{
        _filteredResults.sort(_sortDevices);
      }

      
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
     if (state == AppLifecycleState.resumed) {
      WakelockPlus.enable();
    } else {
      WakelockPlus.disable();
    }
  }

  String _getDeviceIdentifier(String id,String deviceName) {
    if (_platform.isIOS) {
      return _formatMacAddress(deviceName); // Use the unique identifier provided by iOS
    } else if (_platform.isAndroid) {
      return _formatMacAddress(id); // Format MAC address for Android
    } else {
      return id; // Default to the provided id
    }
  }

  String _formatMacAddress(String id) {
  // Remove any non-alphanumeric characters
  id = id.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');

  // Pad the string with 'X' to ensure the length is 12 characters
  id = id.padLeft(12, 'X');

  // Format the string to insert colons after every two characters
  return id.replaceAllMapped(RegExp(r'.{2}'), (match) => "${match.group(0)}:").substring(0, 17);
}

  Future _fetchPlantData(int plantId) async {
    setState(() {
      _isLoading = true;
      _isError = false;
    });
    try {
      final plantData = await plantRepository.fetchPlantData(plantId);
      setState(() {
        devicesMap = plantData['devicesMap'];
        locationsWithDeviceMap = plantData['locationsWithDeviceMap'];
        machineToEmptyLocationsMap = plantData['machineToEmptyLocationsMap'];
        machinesWithEmptyLocations = plantData['machinesWithEmptyLocations'];
        metadata = plantData['metadata'];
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
  void dispose() {
    _searchController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthenticationStatus.unauthenticated) {
          Navigator.of(context).pushNamed(LoginPage.routeName);
        }
      },
      builder: (context, state) {
        _userDetail = context.read<AuthenticationRepository>().getUserDetail();
        List<Plant> plants = IdapUtil.getPlantsForUser(_userDetail!);
        String initials =
            "${_userDetail!.firstName.isNotEmpty ? _userDetail!.firstName.substring(0, 1) : ""}${_userDetail!.lastName.isNotEmpty ? _userDetail!.lastName.substring(0, 1) : ""}";
        String name = '${_userDetail!.firstName} ${_userDetail!.lastName}';
        String email = _userDetail!.email ?? "";
        return Scaffold(
          backgroundColor: Colors.white,
          drawer: ProfileDrawer(
            initials: initials,
            name: name,
            email: email,
            onLogout: _logout,
            loadScreen: (index) {
              Navigator.pop(context);
            },
          ),
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Builder(
                  builder: (BuildContext context) {
                    return IconButton(
                      icon: SvgPicture.asset(
                        "assets/images/menu-alt.svg",
                        height: 24,
                      ),
                      onPressed: () {
                        Scaffold.of(context).openDrawer();
                      },
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.notifications_outlined, color: Colors.black),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationsPage(),
                      ),
                    );
                  },
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () async {
                        final selectedPlant = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PlantSelectionPage(plants: plants),
                          ),
                        );
                        if (selectedPlant != null) {
                          setState(() {
                            _selectedPlant = selectedPlant;
                          });
                          await _fetchPlantData(selectedPlant.id);
                          await _startScan();
                        }
                      },
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.black,
                        size: 15,
                      ),
                      label: Text(
                        _selectedPlant != null ? _selectedPlant!.name! : AppLocalizations.of(context)!.select_plant,
                        style: const TextStyle(color: Colors.black, fontSize: 14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.black),
          ),
          body: _selectedPlant == null
              ? SizedBox(
                  width: double.infinity,
                  height: double.infinity,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/images/plant.svg', // Replace with your SVG file path
                        width: 80, // Adjust the width as needed
                        height: 80, // Adjust the height as needed
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 20), // Space between the image and text
                      const Text(
                        'Select a Plant', // Replace with your desired text
                        style: TextStyle(
                          fontSize: 16, // Adjust the font size as needed
                          fontWeight: FontWeight.bold, // Adjust the font weight as needed
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        _navigateToPage(SummaryDashboardPage(selectedPlant: _selectedPlant), null);
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(left: 0, right: 0, top: 12, bottom: 12),
                              child: Icon(Icons.summarize_outlined),
                            ),
                            Text(
                              "Show Summary",
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                            )
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.search_devices,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          suffixIcon: SizedBox(
                            width: 96, // Set a fixed width to handle both icons
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end, // Align icons to the right
                              mainAxisSize: MainAxisSize.min, // Make sure Row takes minimum space
                              children: [
                                if (_searchController.text.isNotEmpty)
                                  IconButton(
                                    icon: const Icon(Icons.clear_rounded),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {}); // Trigger rebuild to hide the clear button
                                    },
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.qr_code),
                                  onPressed: () {
                                    _navigateToPage(QRCodeScannerPage(), processQrCode);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0, bottom: 10),
                      child: Text(
                        AppLocalizations.of(context)!.refresh_list_hint(_filteredResults.length),
                        style: const TextStyle(fontSize: 14, color: Colors.black),
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _startScan,
                        child: _isLoading
                            ? const Center(
                                child: SpinKitChasingDots(
                                  color: Color.fromRGBO(28, 32, 36, 1),
                                ),
                              )
                            : _isError
                                ? const Center(
                                    child: Text(
                                      'Could not load devices, check your connectivity',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  )
                                : _buildBluetoothDeviceList(),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildBluetoothDeviceList() {
    return ListView.builder(
      itemCount: _filteredResults.length,
      itemBuilder: (context, index) {
        ScanResult result = _filteredResults[index];
        BluetoothDevice device = result.device;
        String deviceName = device.platformName.isNotEmpty ? device.platformName : 'Unnamed Device';
        String deviceIdentifier = _getDeviceIdentifier(device.remoteId.str,deviceName);

        if(_platform.isIOS){
          deviceIdentifier = _determineMacAddressForIOS(deviceIdentifier);
        }

        Color borderColor =  _platform.isAndroid? _determineBorderColor(deviceIdentifier) : _determineBorderColorIOS(deviceIdentifier);
        return Padding(
          padding: const EdgeInsets.only(left: 6.0, right: 6.0),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color.fromRGBO(3, 169, 244, 0.05),
              border: Border(
                left: BorderSide(color: borderColor, width: 5),
                right: BorderSide(color: borderColor, width: 5),
              ),
            ),
            child: ListTile(
              title: Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(_determineDeviceName(deviceIdentifier, deviceName)),
              ),
              subtitle: Text(deviceIdentifier),
              trailing: RssiStrengthIndicator(rssi: result.rssi),
              onTap: () {
                _handleDeviceTap(device);
              },
            ),
          ),
        );
      },
    );
  }

  Future _handleDeviceTap(BluetoothDevice device) async {
    String deviceName = device.platformName.isNotEmpty ? device.platformName : "Unnamed";
    String deviceId = _getDeviceIdentifier(device.remoteId.str,deviceName);

    if(_platform.isIOS){
      deviceId = _determineMacAddressForIOS(deviceId);
    }
     
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          if (!devicesMap.containsKey(deviceId)) {
            // Device is not added to a plant
            return AddDeviceToPlantPage(
              device: device,
              deviceIdentifier: deviceId,
              plant: _selectedPlant,
              plantRepository: context.read<PlantRepository>(),
            );
          } else if (devicesMap.containsKey(deviceId) && !locationsWithDeviceMap.containsKey(deviceId)) {
            // Device is part of the plant but not mapped to a location
            return MapDeviceToLocationPage(
                deviceIdentifier: deviceId,
                plantId: _selectedPlant!.id!,
                plantRepository: context.read<PlantRepository>(),
                machineToEmptyLocationsMap: machineToEmptyLocationsMap,
                machinesWithEmptyLocations: machinesWithEmptyLocations,
                sensorOrientations: metadata?.orientations ?? []);
          } else {
            // Device is mapped to a location
            return ConfigureDevicePage(
              deviceIdentifier: deviceId,
              device: device,
              plantId: _selectedPlant?.id,
              monitoringLocation: locationsWithDeviceMap[deviceId]!,
              monitoringLocationRepository: context.read<MonitoringLocationRepository>(),
              user: _userDetail!,
            );
          }
        },
      ),
    );

    if (result == true) {
      // Refresh plant data on successful save
      if (_selectedPlant != null) {
        await _fetchPlantData(_selectedPlant!.id!);
        await _startScan();
      }
    }

    await _startScan();
  }

  Future<void> _navigateToPage(Widget page, void Function(dynamic)? callback) async {
    final value = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => page),
    );

    if (callback != null) {
      callback(value);
    }
  }

  Color _determineBorderColor(String deviceIdentifier) {
    if (locationsWithDeviceMap.containsKey(deviceIdentifier)) {
      return Colors.green; // Device is mapped to a location
    } else if (devicesMap.containsKey(deviceIdentifier)) {
      return Colors.yellow; // Device is part of the device list but not mapped
    } else {
      return Colors.blue; // Device is not in the device list
    }
  }

  Color _determineBorderColorIOS(String deviceIdentifier) {
    // Extract the last 12 characters of the deviceIdentifier
    String last12Chars = deviceIdentifier.length > 12 ? deviceIdentifier.substring(deviceIdentifier.length - 12) : deviceIdentifier;

    // Check if any key in locationsWithDeviceMap ends with the last 12 characters
    bool isMapped = locationsWithDeviceMap.keys.any((key) => key!.endsWith(last12Chars));

    // Check if any key in devicesMap ends with the last 12 characters
    bool isInDeviceList = devicesMap.keys.any((key) => key!.endsWith(last12Chars));

    // Determine the border color based on the conditions
    if (isMapped) {
      return Colors.green; // Device is mapped to a location
    } else if (isInDeviceList) {
      return Colors.yellow; // Device is part of the device list but not mapped
    } else {
      return Colors.blue; // Device is not in the device list
    }
  }

  String _determineMacAddressForIOS(String deviceIdentifier) {
    // Extract the last 12 characters of the deviceIdentifier
    String last12Chars = deviceIdentifier.length > 12 ? deviceIdentifier.substring(deviceIdentifier.length - 12) : deviceIdentifier;

    // Check if any key in locationsWithDeviceMap ends with the last 12 characters
    String? matchedKey = locationsWithDeviceMap.keys.firstWhere((key) => key!.endsWith(last12Chars), orElse: () => null);

    // If no match found in locationsWithDeviceMap, check in devicesMap
    matchedKey ??= devicesMap.keys.firstWhere((key) => key!.endsWith(last12Chars), orElse: () => null);

    // Return the matched key or null if no match is found
    return matchedKey ?? deviceIdentifier;
  }

  void processQrCode(dynamic value) {
    if (value != null) {
      String scannedValue = value as String;

      if (scannedValue.trim().length >= 6) {
        String processedValue = formatLastSixChars(scannedValue.trim());
        _searchController.text = processedValue;
      }
    }
  }

  


  String formatLastSixChars(String input) {
    String lastSix = input.substring(input.length - 6);

    // Split into pairs of 2 characters and join with ":"
    List<String> pairs = [];
    for (int i = 0; i < lastSix.length; i += 2) {
      pairs.add(lastSix.substring(i, i + 2));
    }

    return pairs.join(':');
  }

  String _determineDeviceName(String deviceIdentifier, String deviceName) {
    if (locationsWithDeviceMap.containsKey(deviceIdentifier)) {
      return '${locationsWithDeviceMap[deviceIdentifier]!.machines!.label!} : (${locationsWithDeviceMap[deviceIdentifier]!.label})'; // Device is mapped to a location
    }

    return deviceName;
  }

  void _logout(BuildContext context) {
    Navigator.pop(context);
    context.read<AuthBloc>().add(AuthenticationLogoutRequested());
  }

  int _sortDevices(ScanResult scanResult1, ScanResult scanResult2) {
    String deviceName1 = scanResult1.device.platformName.isNotEmpty ? scanResult1.device.platformName : "Unnamed";
    String deviceIdentifier1 = _getDeviceIdentifier(scanResult1.device.remoteId.str,deviceName1);

    String deviceName2 = scanResult2.device.platformName.isNotEmpty ? scanResult2.device.platformName : "Unnamed";
    String deviceIdentifier2 = _getDeviceIdentifier(scanResult2.device.remoteId.str,deviceName2);

    if (locationsWithDeviceMap.containsKey(deviceIdentifier1) && !locationsWithDeviceMap.containsKey(deviceIdentifier2)) {
      return -1;
    }

    if (locationsWithDeviceMap.containsKey(deviceIdentifier2) && !locationsWithDeviceMap.containsKey(deviceIdentifier1)) {
      return 1;
    }

    if (locationsWithDeviceMap.containsKey(deviceIdentifier2) && locationsWithDeviceMap.containsKey(deviceIdentifier1)) {
      return deviceIdentifier1.compareTo(deviceIdentifier2);
    }

    if (!locationsWithDeviceMap.containsKey(deviceIdentifier2) && !locationsWithDeviceMap.containsKey(deviceIdentifier1)) {
      if (devicesMap.containsKey(deviceIdentifier1) && !devicesMap.containsKey(deviceIdentifier2)) {
        return -1;
      }

      if (devicesMap.containsKey(deviceIdentifier2) && !devicesMap.containsKey(deviceIdentifier1)) {
        return 1;
      }

      if (devicesMap.containsKey(deviceIdentifier2) && devicesMap.containsKey(deviceIdentifier1)) {
        return deviceIdentifier1.compareTo(deviceIdentifier2);
      }
    }

    return deviceIdentifier1.compareTo(deviceIdentifier2);
  }


  int _sortDevicesIOS(ScanResult scanResult1, ScanResult scanResult2) {
    String deviceName1 = scanResult1.device.platformName.isNotEmpty ? scanResult1.device.platformName : "Unnamed";
    String deviceIdentifier1 = _getDeviceIdentifier(scanResult1.device.remoteId.str,deviceName1);
    String device1Last12Chars = deviceIdentifier1.length > 12 ? deviceIdentifier1.substring(deviceIdentifier1.length - 12) : deviceIdentifier1;
    bool isDevice1Mapped = locationsWithDeviceMap.keys.any((key) => key!.endsWith(device1Last12Chars));
    bool isDevice1InDeviceList = devicesMap.keys.any((key) => key!.endsWith(device1Last12Chars));

    String deviceName2 = scanResult2.device.platformName.isNotEmpty ? scanResult2.device.platformName : "Unnamed";
    String deviceIdentifier2 = _getDeviceIdentifier(scanResult2.device.remoteId.str,deviceName2);
    String device2Last12Chars = deviceIdentifier2.length > 12 ? deviceIdentifier2.substring(deviceIdentifier2.length - 12) : deviceIdentifier2;
    bool isDevice2Mapped = locationsWithDeviceMap.keys.any((key) => key!.endsWith(device2Last12Chars));
    bool isDevice2InDeviceList = devicesMap.keys.any((key) => key!.endsWith(device2Last12Chars));

    

    if (isDevice1Mapped && !isDevice2Mapped) {
      return -1;
    }

    if (isDevice2Mapped && !isDevice1Mapped) {
      return 1;
    }

    if (isDevice2Mapped && isDevice1Mapped) {
      return deviceIdentifier1.compareTo(deviceIdentifier2);
    }

    if (!isDevice2Mapped && !isDevice1Mapped) {
      if (isDevice1InDeviceList && !isDevice2InDeviceList) {
        return -1;
      }

      if (isDevice2InDeviceList && !isDevice1InDeviceList) {
        return 1;
      }

      if (isDevice2InDeviceList && isDevice1InDeviceList) {
        return deviceIdentifier1.compareTo(deviceIdentifier2);
      }
    }

    return deviceIdentifier1.compareTo(deviceIdentifier2);
  }
}

class PlantChangeNotifier extends ChangeNotifier {
  Plant? _plant;
  dynamic _plantData;
  
  Plant? get plant => _plant;
  dynamic get plantData => _plantData;

  void updatePlant(Plant plant,dynamic plantData) {
    _plant = plant;
    _plantData = plantData;
    notifyListeners(); // Notify listeners to rebuild
  }
}
