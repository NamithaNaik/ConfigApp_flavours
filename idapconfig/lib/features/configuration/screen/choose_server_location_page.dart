import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:idap_configuration_app/platform/framework/bluetooth/device_communicator.dart';

class ChooseServerLocationPage extends StatefulWidget {
  final DeviceCommunicator deviceCommunicator;
  final String ideVersion;
  final bool isPageUnlocked;
  final void Function() passwordUnlocked;

  const ChooseServerLocationPage({super.key, required this.deviceCommunicator, required this.ideVersion,required this.isPageUnlocked, required this.passwordUnlocked});
  @override
  _ChooseServerLocationState createState() => _ChooseServerLocationState();
}

class _ChooseServerLocationState extends State<ChooseServerLocationPage> {
  // MQTT Tab Controllers
  final TextEditingController _mqttAddressController = TextEditingController();
  final TextEditingController _mqttPortController = TextEditingController();
  final TextEditingController _mqttUsernameController = TextEditingController();
  final TextEditingController _mqttPasswordController = TextEditingController();
  bool _mqttSecure = false;

  // HTTP Tab Controllers
  final TextEditingController _httpAddressController = TextEditingController();
  final TextEditingController _httpPortController = TextEditingController();
  final TextEditingController _httpEndpointController = TextEditingController();
  bool _httpSecure = false;

  // Certificate Manager Tab Controllers
  final TextEditingController _certIpController = TextEditingController();
  final TextEditingController _certPortController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();


  bool _isAuthenticated = false;
  bool _showError = false;
  final String _correctPassword = "iu@dmin";


  @override
  void initState() {
    _isAuthenticated = widget.isPageUnlocked;
    super.initState();
  }

  // Save MQTT Configuration
  void _saveMqttConfig() {
    String mqttAddress = _mqttAddressController.text;
    String mqttPort = _mqttPortController.text;
    String mqttUsername = _mqttUsernameController.text;
    String mqttPassword = _mqttPasswordController.text;
    bool mqttSecure = _mqttSecure;
    int firmwareVersion = 0;

    if(widget.ideVersion.isNotEmpty){
       firmwareVersion =  int.parse(widget.ideVersion.replaceAll('.', ''));
    }

    if(!validateMQTTValues()){
          Map<String, dynamic> mqttValues = {
                                        'mqttServerIP': mqttAddress,
                                        'port': mqttPort,
                                        'username': mqttUsername,
                                        'password': mqttPassword,
                                      };

          if(firmwareVersion > 210){
            if(mqttSecure){
              mqttValues['tls'] = 1;

            }else{
               mqttValues['tls'] = 0;

            }
          }

          String jsonString  = jsonEncode({'mqtt':mqttValues});
          widget.deviceCommunicator.sendJsonMessage(jsonString);
          Navigator.pop(context, true);
                              

    }

    

  }

  // Save HTTP Configuration
  void _saveHttpConfig() {
    String httpAddress = _httpAddressController.text;
    String httpPort = _httpPortController.text;
    String httpEndpoint = _httpEndpointController.text;
    bool httpSecure = _httpSecure;

    int firmwareVersion = 0;

    if(widget.ideVersion.isNotEmpty){
       firmwareVersion =  int.parse(widget.ideVersion.replaceAll('.', ''));
    }

    if(!validateHttpValues()){
       Map<String, dynamic> httpValues = {
                                        'host': httpAddress,
                                        'port': httpPort,
                                        'path': httpEndpoint,
                                        'username': "",
                                        'password': "",
                                        'oauth': "",
                                      };

      //This is no longer used
      /*if(firmwareVersion > 210){
        if(httpSecure){
          httpValues['ssl'] = 1;

        }else{
            httpValues['ssl'] = 0;

        }
      }*/

      String jsonString  = jsonEncode({'httpConfig':httpValues});
      widget.deviceCommunicator.sendJsonMessage(jsonString);
      Navigator.pop(context, true);

    }
  }

  // Save Certificate Manager Configuration
  void _saveCertConfig() async {
    String certIp = _certIpController.text;
    String certPort = _certPortController.text;


    if(!validateCertificateValues()){
         
      Map<String, dynamic> cert1Values = {
                                        'host': certIp,
                                        'port': certPort,
                                        'path': '/certificates?deviceIdentifier=',
                                      };
      
       Map<String, dynamic> cert2Values = {
                                        'host': certIp,
                                        'port': certPort,
                                        'path': '/certificates/download-status',
                                      };

      String cert1ValuesJson  = jsonEncode({'certUrl':cert1Values});
      widget.deviceCommunicator.sendJsonMessage(cert1ValuesJson);
      
      String cert2ValuesJson  = jsonEncode({'diagnosticUrl':cert2Values});
      widget.deviceCommunicator.sendJsonMessage(cert2ValuesJson);

      
      Navigator.pop(context, true);


    }

    // Call your function to save the Certificate Manager configuration
    // Replace with your own save logic
    print('Certificate Manager Config: $certIp, $certPort');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Server Location'),
      ),
      body: !_isAuthenticated
          ? _buildPasswordPrompt()
          :DefaultTabController(
        length: 3,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'MQTT'),
                Tab(text: 'HTTP'),
                Tab(text: 'Certificate'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // MQTT Tab
                  SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          CheckboxListTile(
                            title: const Text('Use Secure Channel'),
                            value: _mqttSecure,
                            onChanged: (value) {
                              setState(() {
                                _mqttSecure = value!;
                              });
                            },
                          ),
                          const SizedBox(height: 30),
                          TextField(
                            controller: _mqttAddressController,
                            decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                labelText: 'MQTT Address',
                              )
                          ),
                          const SizedBox(height: 30),
                          TextField(
                            controller: _mqttPortController,
                            decoration: const InputDecoration(border: OutlineInputBorder(),labelText: 'MQTT Port'),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 30),
                          TextField(
                            controller: _mqttUsernameController,
                            decoration: const InputDecoration(border: OutlineInputBorder(),labelText: 'MQTT Username'),
                          ),
                          const SizedBox(height: 30),
                          TextField(
                            controller: _mqttPasswordController,
                            decoration: const InputDecoration(border: OutlineInputBorder(),labelText: 'MQTT Password'),
                            obscureText: true,
                          ),
                          const SizedBox(height: 16),
                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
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
                              onPressed: _saveMqttConfig,
                              child: const Text('Save'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // HTTP Tab
                  SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          CheckboxListTile(
                            title: const Text('Use Secure Channel'),
                            value: _httpSecure,
                            onChanged: (value) {
                              setState(() {
                                _httpSecure = value!;
                              });
                            },
                          ),
                          const SizedBox(height: 30),
                          TextField(
                            controller: _httpAddressController,
                            decoration: const InputDecoration(border: OutlineInputBorder(),labelText: 'HTTP Address'),
                          ),
                          const SizedBox(height: 30),
                          TextField(
                            controller: _httpPortController,
                            decoration: const InputDecoration(border: OutlineInputBorder(),labelText: 'HTTP Port'),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 30),
                          TextField(
                            controller: _httpEndpointController,
                            decoration: const InputDecoration(border: OutlineInputBorder(),labelText: 'HTTP Endpoint'),
                          ),
                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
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
                              onPressed: _saveHttpConfig,
                              child: const Text('Save'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Certificate Manager Tab
                  SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          TextField(
                            controller: _certIpController,
                            decoration: const InputDecoration(border: OutlineInputBorder(),labelText: 'Certificate IP'),
                          ),
                          const SizedBox(height: 30),
                          TextField(
                            controller: _certPortController,
                            decoration: const InputDecoration(border: OutlineInputBorder(),labelText: 'Certificate Port'),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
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
                              onPressed: _saveCertConfig,
                              child: const Text('Save'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordPrompt() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'Enter Password To Access Server Configuration:',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: true, // Hide password input
            decoration: InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _checkPassword,
            child: const Text('Submit'),
          ),
          if (_showError)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: Text(
                'Invalid Credentials. Please try again.',
                style: TextStyle(color: Colors.red, fontSize: 16),
              ),
            ),
        ],
      ),
    );
  }

  void _checkPassword() {
    if (_passwordController.text == _correctPassword) {
      setState(() {
        _isAuthenticated = true;
        widget.passwordUnlocked();
        _showError = false;
      });
    } else {
      setState(() {
        _isAuthenticated = false;
        _showError = true;
      });
    }
  }


  bool validateMQTTValues() {
    
    String mqttAddress = _mqttAddressController.text;
    String mqttPort = _mqttPortController.text;
    String mqttUsername = _mqttUsernameController.text;
    String mqttPassword = _mqttPasswordController.text;
    
    if(mqttAddress.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("MQTT Address Cannot Be Empty."),backgroundColor: Colors.red,),
      );
      return true;
    }

    if(mqttPort.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("MQTT Port Cannot Be Empty."),backgroundColor: Colors.red,),
      );
      return true;
    }

   /* if(mqttUsername.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("MQTT Username Cannot Be Empty."),backgroundColor: Colors.red,),
      );
      return true;
    }

    if(mqttPassword.isEmpty){
     ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("MQTT Password Cannot Be Empty."),backgroundColor: Colors.red,),
      );
      return true;
    }*/

    
    return false;
  }

  bool validateHttpValues() {
    
    String httpAddress = _httpAddressController.text;
    String httpPort = _httpPortController.text;
    String httpEndpoint = _httpEndpointController.text;
    
    if(httpAddress.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("HTTP Address Cannot Be Empty."),backgroundColor: Colors.red,),
      );
      return true;
    }

    if(httpPort.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("HTTP Port Cannot Be Empty."),backgroundColor: Colors.red,),
      );
      return true;
    }

    if(httpEndpoint.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("HTTP End-Point Cannot Be Empty."),backgroundColor: Colors.red,),
      );
      return true;
    }

    return false;
  }

  bool validateCertificateValues() {
   
   String certIp = _certIpController.text;
    String certPort = _certPortController.text;
    
    if(certIp.isEmpty){
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Certificate IP Cannot Be Empty."),backgroundColor: Colors.red,),
      );
      return true;
    }

    if(certPort.isEmpty){
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Certificate Port Cannot Be Empty."),backgroundColor: Colors.red,),
      );
      return true;
    }

    return false;
  }
}