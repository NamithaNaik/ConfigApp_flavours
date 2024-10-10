import 'package:flutter/material.dart';

class DevicePropertyTile extends StatelessWidget {
  final String propertyName;
  final String propertyValue;

  
  const DevicePropertyTile({
    super.key, required this.propertyName, required this.propertyValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.grey.shade600.withAlpha(10),
        border: Border.all(
          color: Colors.grey.shade400, // Border color
          width: 0.5, // Border width
        ),
        borderRadius: const BorderRadius.all(Radius.circular(5.0))
       ),
      child: SingleChildScrollView(
        child: Column(
          children: [
              Padding(
                padding: const EdgeInsets.only(top: 10, left: 10, right: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    propertyName,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),)
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 5 , left: 10, right: 10,bottom: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(propertyValue,
                  style: TextStyle(
                    color: Colors.grey.shade800,
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                  ),
                  )
                ),
              )
          ],),
      ),
    
    );
  }
}