import 'package:flutter/material.dart';

class NotificationsPage extends StatelessWidget {
  static const routeName = '/notifications';

  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy notification list for demonstration
    final List<String> notifications = [
      "Notification 1",
      "Notification 2",
      "Notification 3",
      // Add more notifications here
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: Center(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 100),
            child: Text("No Notifications To Display",style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    )),
          )  ,
      )
    );
  }
}