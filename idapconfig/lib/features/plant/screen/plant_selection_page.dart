import 'package:flutter/material.dart';
import 'package:idap_configuration_app/localization/app_localizations.dart';
import 'package:idap_configuration_app/model/auth/user.dart';

class PlantSelectionPage extends StatefulWidget {
  final List<Plant> plants;

  const PlantSelectionPage({super.key, required this.plants});

  @override
  _PlantSelectionPageState createState() => _PlantSelectionPageState();
}

class _PlantSelectionPageState extends State<PlantSelectionPage> {
  List<Plant> _filteredPlants = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredPlants = widget.plants;
    _searchController.addListener(_filterPlants);
  }

  void _filterPlants() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredPlants = widget.plants
          .where((plant) =>
              plant.name!.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(AppLocalizations.of(context)!.select_plant),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.search_plant,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredPlants.length,
              itemBuilder: (context, index) {
                final plant = _filteredPlants[index];
                return ListTile(
                  title: Text(plant.name!),
                  onTap: () {
                    Navigator.pop(context, plant);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}