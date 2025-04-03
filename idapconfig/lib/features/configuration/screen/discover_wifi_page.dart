import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:idap_configuration_app/features/home/widgets/wifi_rssi_strength_indicator.dart';
import 'package:idap_configuration_app/platform/screens/qr_code_scanner_page.dart';
import 'package:wifi_scan/wifi_scan.dart';
import 'package:permission_handler/permission_handler.dart';

class DiscoverWifiPage extends StatefulWidget {
  const DiscoverWifiPage({super.key});

  @override
  State createState() => _ConfigureWifiPageState();
}

class _ConfigureWifiPageState extends State<DiscoverWifiPage>  {
  List<WiFiAccessPoint> _wifiNetworks = [];
  WiFiAccessPoint? _selectedNetwork;
  bool _showPassword = false;
  final TextEditingController _passwordController = TextEditingController();
  bool _isScanning = false;
  
  String? _ssid;
  String? _password;
  bool _passwordVisible = false;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    var status = await Permission.locationWhenInUse.status;
    if (!status.isGranted) {
      status = await Permission.locationWhenInUse.request();
    }

    if (status.isGranted) {
      _initiateScan();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Location permission is required to scan Wi-Fi networks.")),
      );
    }
  }

  Future<void> _refreshList() async {
    setState(() {
      _passwordController.text = "";
      _selectedNetwork = null;
    });
    _initiateScan();
  }

  Future<void> _initiateScan() async {
    try {
      setState(() {
        _isScanning = true;
      });
      final canStartScan = await WiFiScan.instance.canStartScan();
      if (canStartScan == CanStartScan.yes) {
        await WiFiScan.instance.startScan();
        await Future.delayed(const Duration(seconds: 4));
        final networks = await WiFiScan.instance.getScannedResults();

        // Group by SSID and frequency, and pick the network with the highest RSSI
        Map<String, WiFiAccessPoint> groupedNetworks = {};
        for (var network in networks.where((network) => network.ssid.isNotEmpty)) {
          String key = network.ssid;
          if (!groupedNetworks.containsKey(key) || network.level > groupedNetworks[key]!.level) {
            groupedNetworks[key] = network;
          }
        }

        setState(() {
          _wifiNetworks = groupedNetworks.values.toList();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Cannot start WiFi scan: $canStartScan")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to load WiFi networks")),
      );
    } finally {
      setState(() {
        _isScanning = false;
      });
    }
  }

  void _selectNetwork(WiFiAccessPoint network) {
    setState(() {
      _selectedNetwork = network;
    });
  }

  void _connect() {
    if (_selectedNetwork != null) {
      Navigator.pop(context, {"ssid": _selectedNetwork?.ssid, "password": _passwordController.text});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a network and enter the password")),
      );
    }
  }

 Widget _buildStaticIPTab() {
  // Controllers for all input fields
  final TextEditingController ssidController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController ipController1 = TextEditingController();
  final TextEditingController ipController2 = TextEditingController();
  final TextEditingController ipController3 = TextEditingController();
  final TextEditingController ipController4 = TextEditingController();
  final TextEditingController gatewayController = TextEditingController();
  final TextEditingController subnetMaskController = TextEditingController();
  final TextEditingController dns1Controller = TextEditingController();
  final TextEditingController dns2Controller = TextEditingController();

  // Method to construct IP address from 4 parts
  String getFullIPAddress() {
    return '${ipController1.text}.${ipController2.text}.${ipController3.text}.${ipController4.text}';
  }

  return Padding(
    padding: const EdgeInsets.all(16.0),
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Static IP Configuration", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // SSID
          TextField(
            controller: ssidController,
            decoration: InputDecoration(
              labelText: 'SSID',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
            ),
          ),
          const SizedBox(height: 16),

          // Password
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
            ),
          ),
          const SizedBox(height: 16),

          // IP Address (Split into 4 parts)
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ipController1,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'IP',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: ipController2,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: ' ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: ipController3,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: ' ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: ipController4,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: ' ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Gateway
          TextField(
            controller: gatewayController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Gateway',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
            ),
          ),
          const SizedBox(height: 16),

          // Subnet Mask
          TextField(
            controller: subnetMaskController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Subnet Mask',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
            ),
          ),
          const SizedBox(height: 16),

          // DNS1
          TextField(
            controller: dns1Controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'DNS1',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
            ),
          ),
          const SizedBox(height: 16),

          // DNS2
          TextField(
            controller: dns2Controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'DNS2',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
            ),
          ),
          const SizedBox(height: 16),

          // Connect Button
          ElevatedButton(
            onPressed: () {
              String ssid = ssidController.text;
              String password = passwordController.text;
              String staticIP = getFullIPAddress();
              String gateway = gatewayController.text;
              String subnetMask = subnetMaskController.text;
              String dns1 = dns1Controller.text;
              String dns2 = dns2Controller.text;

              Map<String, String> wifiConfig = {
                "ssid": ssid,
                "password": password,
                "auth_type": "STATIC-WPA-PSK",
                "static": staticIP,
                "gateway": gateway,
                "subnet": subnetMask,
                "dns1": dns1,
                "dns2": dns2
              };

              print(wifiConfig); // Handle the JSON object as per your logic
            },
            child: const Text("Connect"),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildQRCodeTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_ssid != null && _password != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'SSID',
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(8.0),
                  filled: true,
                  fillColor: Colors.grey[200],
                ),
                controller: TextEditingController(text: _ssid),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                readOnly: true,
                obscureText: !_passwordVisible,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(8.0),
                  filled: true,
                  fillColor: Colors.grey[200],
                  suffixIcon: IconButton(
                    icon: Icon(
                      _passwordVisible ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _passwordVisible = !_passwordVisible;
                      });
                    },
                  ),
                ),
                controller: TextEditingController(text: _password),
              ),
            ),
            const SizedBox(height: 16),
          ],
          ElevatedButton.icon(
            icon: const Icon(Icons.qr_code),
            label: const Text("Start Scan"),
            onPressed: _startQRCodeScan,
          ),
        ],
      ),
    );
  }

  void _startQRCodeScan() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => QRCodeScannerPage()), // Use the QR Code scanner page here
    );

    if (result != null) {
      // Assuming result contains the SSID and password in a format like "SSID,PASSWORD"
      final data = result.split(',');
      setState(() {
        _ssid = data[0];
        _password = data[1];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configure WiFi'),
      ),
      body: RefreshIndicator(
      onRefresh: _refreshList,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Select a Wi-Fi network:"),
            const SizedBox(height: 16),
            Expanded(
              child: _isScanning
                  ? const Center(child: SpinKitChasingDots(
                                  color: Color.fromRGBO(28, 32, 36, 1),
                                ))
                  : _wifiNetworks.isEmpty
                      ? const Center(child: Text("No Wi-Fi networks found"))
                      : ListView.builder(
                          itemCount: _wifiNetworks.length,
                          itemBuilder: (context, index) {
                            final network = _wifiNetworks[index];
                            return ListTile(
                              title: Text(network.ssid),
                              subtitle: Text('RSSI: ${network.level.toString()}',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  )),
                              leading: WifiRssiStrengthIndicator(rssi: network.level),
                              selected: _selectedNetwork?.bssid == network.bssid,
                              onTap: () => _selectNetwork(network),
                            );
                          },
                        ),
            ),
            if (_selectedNetwork != null) ...[
              Text("Enter Password for \"${_selectedNetwork?.ssid}\" :"),
              TextField(
                controller: _passwordController,
                obscureText: !_showPassword,
                decoration: InputDecoration(
                  suffixIcon: IconButton(
                    icon: Icon(_showPassword ? Icons.visibility : Icons.visibility_off),
                    onPressed: () {
                      setState(() {
                        _showPassword = !_showPassword;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _connect,
                child: const Text("Connect"),
              ),
            ],
          ],
        ),
      ),
    ),
    );
  }
}