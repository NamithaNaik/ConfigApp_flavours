import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:idap_configuration_app/platform/framework/bluetooth/device_communicator.dart';

class DeviceConfigurationPage extends StatefulWidget {
  final DeviceCommunicator deviceCommunicator;
  final bool isPageUnlocked;
  final void Function() passwordUnlocked;

  const DeviceConfigurationPage({super.key, required this.deviceCommunicator,required this.isPageUnlocked, required this.passwordUnlocked});

  @override
  _DeviceConfigurationPageState createState() => _DeviceConfigurationPageState();
}

class _DeviceConfigurationPageState extends State<DeviceConfigurationPage> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _noiseOffsetController = TextEditingController();
  final TextEditingController _temperatureOffsetController = TextEditingController();

  final String _correctPassword = "iu@dmin";

  String _noiseOperation = 'add';
  String _temperatureOperation = 'add';
  bool _isAuthenticated = false;
  bool _showError = false;

  @override
  void initState() {
    _isAuthenticated = widget.isPageUnlocked;
    super.initState();
  }

  void _saveNoiseConfig() async {
    String noiseOperation = _noiseOperation;
    String noiseOffset = _noiseOffsetController.text;

    if (noiseOffset.isNotEmpty) {
      if (noiseOperation == 'subtract') {
        noiseOffset = '-$noiseOffset';
      }

      _noiseOffsetController.text = "";
      await widget.deviceCommunicator.sendNoiseOffsetCommand(noiseOffset);
      Navigator.pop(context, true);
    }else{
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Offset Cannot Be Empty."),backgroundColor: Colors.red,),
      );
    }
  }

  void _saveTemperatureConfig() async {
    String temperatureOperation = _temperatureOperation;
    String temperatureOffset = _temperatureOffsetController.text;

    if (temperatureOffset.isNotEmpty) {
      if (temperatureOperation == 'subtract') {
        temperatureOffset = '-$temperatureOffset';
      }
      _temperatureOffsetController.text = "";
      await widget.deviceCommunicator.sendTemperatureOffsetCommand(temperatureOffset);
      Navigator.pop(context, true);
    }else{
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Offset Cannot Be Empty."),backgroundColor: Colors.red,),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Configuration'),
      ),
      body: !_isAuthenticated
          ? _buildPasswordPrompt() // Show the actual content if authenticated
          : DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  const TabBar(
                    tabs: [
                      Tab(text: 'Noise'),
                      Tab(text: 'Temperature'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        // Noise Tab
                        SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                // Radio Button Group for Noise with equal spacing
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _noiseOperation = 'add';
                                        });
                                      },
                                      child: Row(
                                        children: [
                                          Radio<String>(
                                            value: 'add',
                                            groupValue: _noiseOperation,
                                            onChanged: (value) {
                                              setState(() {
                                                _noiseOperation = value!;
                                              });
                                            },
                                          ),
                                          const Text('Add'),
                                        ],
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _noiseOperation = 'subtract';
                                        });
                                      },
                                      child: Row(
                                        children: [
                                          Radio<String>(
                                            value: 'subtract',
                                            groupValue: _noiseOperation,
                                            onChanged: (value) {
                                              setState(() {
                                                _noiseOperation = value!;
                                              });
                                            },
                                          ),
                                          const Text('Subtract'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 30),
                                // Offset Value Text Field for Noise
                                TextField(
                                  controller: _noiseOffsetController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly, // Allow only digits
                                    LengthLimitingTextInputFormatter(2),    // Allow up to 2 digits
                                  ],
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    labelText: 'Noise Offset Value',
                                  ),
                                ),
                                const SizedBox(height: 30),
                                // Send Button for Noise
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.all(15),
                                      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(1),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                    onPressed: _saveNoiseConfig,
                                    child: const Text('Send'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Temperature Tab
                        SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                // Radio Button Group for Temperature with equal spacing
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _temperatureOperation = 'add';
                                        });
                                      },
                                      child: Row(
                                        children: [
                                          Radio<String>(
                                            value: 'add',
                                            groupValue: _temperatureOperation,
                                            onChanged: (value) {
                                              setState(() {
                                                _temperatureOperation = value!;
                                              });
                                            },
                                          ),
                                          const Text('Add'),
                                        ],
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _temperatureOperation = 'subtract';
                                        });
                                      },
                                      child: Row(
                                        children: [
                                          Radio<String>(
                                            value: 'subtract',
                                            groupValue: _temperatureOperation,
                                            onChanged: (value) {
                                              setState(() {
                                                _temperatureOperation = value!;
                                              });
                                            },
                                          ),
                                          const Text('Subtract'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 30),
                                // Offset Value Text Field for Temperature
                                TextField(
                                  controller: _temperatureOffsetController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly, // Allow only digits
                                    LengthLimitingTextInputFormatter(2),    // Allow up to 2 digits
                                  ],
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    labelText: 'Temperature Offset Value',
                                  ),
                                ),
                                const SizedBox(height: 30),
                                // Send Button for Temperature
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.all(15),
                                      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(1),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                    onPressed: _saveTemperatureConfig,
                                    child: const Text('Send'),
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
            'Enter password to access configuration:',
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
        _showError = false;
        widget.passwordUnlocked();
      });
    } else {
      setState(() {
        _isAuthenticated = false;
        _showError = true;
      });
    }
  }
}
