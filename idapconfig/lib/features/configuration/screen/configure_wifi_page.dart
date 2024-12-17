import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:idap_configuration_app/features/configuration/screen/discover_wifi_page.dart';
import 'package:idap_configuration_app/platform/screens/qr_code_scanner_page.dart';
import 'package:platform/platform.dart';

const String NETWORK_TYPE_OPEN = "OPEN";
const String NETWORK_TYPE_PSK = "PSK";

class ConfigureWifiPage extends StatefulWidget {
  const ConfigureWifiPage({super.key});

  @override
  State createState() => _ConfigureWifiPageState();
}

class _ConfigureWifiPageState extends State<ConfigureWifiPage> {
  final List<String> _passwordTypes = [NETWORK_TYPE_PSK, NETWORK_TYPE_OPEN];
  String? _ssid;
  String? _password;
  bool _passwordVisible = false;
  bool _isStaticIPChecked = false;
  String? selectedPasswordType; // Added to toggle static IP fields
  final LocalPlatform _platform = const LocalPlatform();

  // Controllers for all input fields
  final TextEditingController ssidController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController ipController = TextEditingController();
  final TextEditingController gatewayController = TextEditingController();
  final TextEditingController subnetMaskController = TextEditingController();
  final TextEditingController dns1Controller = TextEditingController();
  final TextEditingController dns2Controller = TextEditingController();
  final TextEditingController _networkTypeController = TextEditingController();

  bool _hidePasswordField = false;

  @override
  void initState() {
    super.initState();
    setState(() {
      selectedPasswordType = _passwordTypes[0];
      _networkTypeController.text = _passwordTypes[0];
    });
  }

  void _startQRCodeScan() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => QRCodeScannerPage(
                valueType: QRCodeScannerPage.VALUE_TYPE_RAW,
              )),
    );

    if (result != null) {
      final ssidRegex = RegExp(r'S:([^;]+);');
      final passwordRegex = RegExp(r'P:([^;]+);');

      final ssidMatch = ssidRegex.firstMatch(result);
      final passwordMatch = passwordRegex.firstMatch(result);

      String ssid = ssidMatch != null ? ssidMatch.group(1) ?? "" : "";
      String password = passwordMatch != null ? passwordMatch.group(1) ?? "" : "";

      if (ssid.isEmpty && password.isEmpty) {
        final data = result.split(' ');
        ssid = data[0];
        password = data[1];
      }

      setState(() {
        _ssid = ssid;
        _password = password;
        ssidController.text = _ssid!;
        passwordController.text = _password!;
      });
    }
  }

  void _startWifiScan() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const DiscoverWifiPage()),
    );

    if (result != null) {
      final data = result;
      setState(() {
        _ssid = data['ssid'];
        _password = data['password'];
        ssidController.text = _ssid!;
        passwordController.text = _password!;
      });
    }
  }

  bool _validateFields() {
    // Check if network type and SSID are not empty
    if (selectedPasswordType == null || ssidController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Network Type and SSID cannot be empty."),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    // Check if password is required and not provided
    if (selectedPasswordType != NETWORK_TYPE_OPEN && passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password cannot be empty for PSK type.")),
      );
      return false;
    }

    // If Static IP is checked, ensure all related fields are not empty
    if (_isStaticIPChecked) {
      if (ipController.text.isEmpty ||
          gatewayController.text.isEmpty ||
          subnetMaskController.text.isEmpty ||
          dns1Controller.text.isEmpty ||
          dns2Controller.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Static IP fields cannot be empty."),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }
    }

    // If all validations pass
    return true;
  }

  void _saveWifiConfig() {
    Map<String, String?> wifiConfig = {};

    if (_validateFields()) {
      String networkType = _networkTypeController.text;
      String ssid = ssidController.text;
      String password = passwordController.text;
      String staticIP = ipController.text;
      String gateway = gatewayController.text;
      String subnetMask = subnetMaskController.text;
      String dns1 = dns1Controller.text;
      String dns2 = dns2Controller.text;

      if (_isStaticIPChecked) {
        wifiConfig = {
          "ssid": ssid,
          if (networkType != NETWORK_TYPE_OPEN) "password": password,
          "auth_type": networkType == NETWORK_TYPE_OPEN ? "STATIC-NONE" : "STATIC-WPA-PSK",
          "static": staticIP,
          "gateway": gateway,
          "subnet": subnetMask,
          "dns1": dns1,
          "dns2": dns2,
        };
      } else {
        wifiConfig = {
          "ssid": ssid,
          if (networkType != NETWORK_TYPE_OPEN) "password": password,
          "auth_type": networkType == NETWORK_TYPE_OPEN ? "NONE" : "WPA-PSK",
        };
      }

      Navigator.pop(context, wifiConfig);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configure WiFi'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Wifi Configuration", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_platform.isAndroid)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.wifi),
                          label: const Text(
                            "Scan Networks",
                            style: TextStyle(fontSize: 12),
                          ),
                          onPressed: _startWifiScan,
                        ),
                      ),
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.qr_code),
                        label: const Text("Scan QR", style: TextStyle(fontSize: 12)),
                        onPressed: _startQRCodeScan,
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 25),
              TypeAheadField<String>(
                controller: _networkTypeController,
                suggestionsCallback: (search) => _passwordTypes,
                builder: (context, controller, focusNode) {
                  return TextField(
                    readOnly: true,
                    controller: controller,
                    focusNode: focusNode,
                    autofocus: false,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Network Type',
                    ),
                  );
                },
                itemBuilder: (context, pType) {
                  return ListTile(
                    title: Text(pType),
                  );
                },
                onSelected: (pType) {
                  setState(() {
                    if (pType == NETWORK_TYPE_OPEN) {
                      _hidePasswordField = true;
                    } else {
                      _hidePasswordField = false;
                    }
                    _networkTypeController.text = pType;
                    selectedPasswordType = pType;
                  });
                },
              ),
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
              if (!_hidePasswordField)
                TextField(
                  controller: passwordController,
                  obscureText: !_passwordVisible,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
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
                ),
              const SizedBox(height: 16),

              // Static IP Checkbox
              Row(
                children: [
                  Checkbox(
                    value: _isStaticIPChecked,
                    onChanged: (bool? value) {
                      setState(() {
                        _isStaticIPChecked = value ?? false;
                      });
                    },
                  ),
                  const Text("Use Static IP"),
                ],
              ),

              // Conditional Static IP fields based on checkbox value
              if (_isStaticIPChecked) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: ipController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'IP',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: gatewayController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Gateway',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: subnetMaskController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Subnet Mask',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: dns1Controller,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'DNS1',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: dns2Controller,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'DNS2',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                  ),
                ),
              ],

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveWifiConfig,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(15),
                    backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5), // Set the corner radius
                    ),
                  ),
                  child: const Text("Save"),
                ),
              )

              // Connect Button
            ],
          ),
        ),
      ),
    );
  }
}
