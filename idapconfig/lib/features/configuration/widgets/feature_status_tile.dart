import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

const STATUS_CONNECTED = "Connected";
const STATUS_DISCONNECTED = "Disconnected";

class FeatureStatusTile extends StatelessWidget {
  final String propertyName;
  String? status;
  final String? value;
  

  FeatureStatusTile({
    super.key,
    required this.propertyName,
    this.status,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: 60,
          ),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.grey.shade600.withAlpha(10),
            border: Border.all(
              color: Colors.grey.shade400, // Border color
              width: 0.5, // Border width
            ),
            borderRadius: const BorderRadius.all(Radius.circular(5.0)),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(3.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly, // Align children to the start
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 0, left: 10, right: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            propertyName,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if(value != null) 
                           Text(
                             value!,
                             style: TextStyle(
                               color: Colors.grey.shade800,
                               fontSize: 12,
                               fontWeight: FontWeight.bold,
                             ),
                           )
                         
                        ],
                      ),
                    ),
                  ),
                   Center(child: _buildStatusIndicator(status)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

   Widget _buildStatusIndicator(String? status) {
    bool isOn;
    switch (status) {
      case STATUS_CONNECTED:
        isOn = true;
        break;
      case STATUS_DISCONNECTED:
        isOn = false;
        break;
      default:
        isOn = false;
    }

    return Switch(
      
      value: isOn,
      activeColor: Colors.blueGrey,
      onChanged: (bool value) {
  
      },
    );
    /*return Container(
      width: 15,
      height: 15,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );*/
  }
}