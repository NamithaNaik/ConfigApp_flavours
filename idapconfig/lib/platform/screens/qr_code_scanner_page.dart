import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';



 
 
class QRCodeScannerPage extends StatefulWidget {
  static const String VALUE_TYPE_DISPLAY = "display";
  static const String VALUE_TYPE_RAW = "raw";

  String? valueType;

  QRCodeScannerPage({super.key,this.valueType});

  @override
  _QrCodeScannerPageState createState() => _QrCodeScannerPageState();
}

class _QrCodeScannerPageState extends State<QRCodeScannerPage> {
  late MobileScannerController _controller;
  bool _isTorchOn = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleTorch() {
    setState(() {
      _isTorchOn = !_isTorchOn;
      _controller.toggleTorch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Scanner'),
        actions: [
          IconButton(
            icon: Icon(_isTorchOn ? Icons.flash_on : Icons.flash_off),
            onPressed: _toggleTorch,
          ),
        ],
      ),
      body: MobileScanner(
        controller: _controller,
        onDetect: (barcode) {
          String? code;
          if (barcode.raw != null) {

            if(barcode.barcodes.isNotEmpty){
                if(widget.valueType == QRCodeScannerPage.VALUE_TYPE_RAW){
                  code = barcode.barcodes[0].rawValue;
                }else{
                  code = barcode.barcodes[0].displayValue;
                }
                
            }else{
              code = "";
            }
            
            
            _controller.stop(); // Stop the scanner once a code is found
            Navigator.pop(context, code); // Pass the scanned code back
          }
        },
      ),
    );
  }
}