import 'package:flutter/material.dart';

class WifiRssiStrengthIndicator extends StatelessWidget {
  const WifiRssiStrengthIndicator({
    super.key,
    required this.rssi,
  });

  final int rssi;

  @override
  Widget build(BuildContext context) {
    String assetName;
    if (rssi >= -50) {
      assetName = 'assets/images/signal_3.png';
    } else if (rssi >= -60) {
      assetName = 'assets/images/signal_2.png';
    } else if (rssi >= -70) {
      assetName = 'assets/images/signal_1.png';
    } else {
      assetName = 'assets/images/signal_0.png';
    }
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Image.asset(assetName, height: 30, width: 30),
    ); // Adjust height and width as needed
  }

}