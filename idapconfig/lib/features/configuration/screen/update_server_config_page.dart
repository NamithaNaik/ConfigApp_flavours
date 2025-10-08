import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/platform/framework/bluetooth/device_communicator.dart';

class UpdateServerConfigPage extends StatefulWidget {
  final DeviceCommunicator deviceCommunicator;
  final String ideVersion;

  const UpdateServerConfigPage(
      {super.key, required this.deviceCommunicator, required this.ideVersion});
  @override
  _UpdateServerConfigPageState createState() => _UpdateServerConfigPageState();
}

class _UpdateServerConfigPageState extends State<UpdateServerConfigPage> {
  bool _isLoading = false;
  bool _isChecked = false;
  String mqttJson = "{}";
  String httpJson = "{}";
  String certificateJson = "{}";
  String certificateDiagnosticJson = "{}";

  Future<void> _handleButtonPressed() async {
    int firmwareVersion = 0;

    if (widget.ideVersion.isNotEmpty) {
      firmwareVersion = int.parse(widget.ideVersion.replaceAll('.', ''));
    }

    if (firmwareVersion > 0) {
      setState(() {
        _isLoading = true;
      });
      if (firmwareVersion > 210) {
        if (_isChecked) {
          mqttJson =
              IdapProperties.getAll().mqttSecureForIdeVersionGreaterThan210;
          httpJson =
              IdapProperties.getAll().httpSecureForIdeVersionGreaterThan210;
          certificateJson = IdapProperties.getAll().cert1;
          certificateDiagnosticJson = IdapProperties.getAll().cert2;
          await sendJsonMessages(
              [certificateJson, certificateDiagnosticJson, mqttJson, httpJson]);
        } else {
          mqttJson =
              IdapProperties.getAll().mqttUnsecureForIdeVersionGreaterThan210;
          httpJson =
              IdapProperties.getAll().httpUnsecureForIdeVersionGreaterThan210;
          await sendJsonMessages([mqttJson, httpJson]);
        }
      } else if (firmwareVersion > 112) {
        mqttJson =
            IdapProperties.getAll().mqttUnsecureForIdeVersionGreaterThan210;
        httpJson =
            IdapProperties.getAll().httpUnsecureForIdeVersionGreaterThan210;
        await sendJsonMessages([mqttJson, httpJson]);
      } else {
        mqttJson = IdapProperties.getAll().mqttForIdeVersionLessThan112;
        httpJson = IdapProperties.getAll().httpForIdeVersionLessThan112;
        await sendJsonMessages([mqttJson, httpJson]);
      }

      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> sendJsonMessages(List<String> messages) async {
    for (String message in messages) {
      await widget.deviceCommunicator.sendJsonMessage(message);
      await Future.delayed(const Duration(seconds: 2));
      // Wait for 2 seconds
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Server Config'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Wrap(
              children: [
                Text(
                  "Do you want to update the server configuration on the device? Please select type of configuration",
                  style: TextStyle(fontSize: 16.0),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: _isChecked,
                  onChanged: (value) {
                    setState(() {
                      _isChecked = value!;
                    });
                  },
                ),
                const Text('Send Secured Configuration'),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              "* Device may restart after configurations are changed",
              style: TextStyle(
                fontSize: 16.0,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            _isLoading
                ? const Center(
                    child: SpinKitChasingDots(
                    color: Color.fromRGBO(28, 32, 36, 1),
                  ))
                : SizedBox(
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
                          borderRadius:
                              BorderRadius.circular(5), // Set the corner radius
                        ),
                      ),
                      onPressed: _handleButtonPressed,
                      child: const Text('Update'),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
