import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/svg.dart';
import 'package:idap_configuration_app/data/data_provider/plant_data_provider.dart';
import 'package:idap_configuration_app/data/repository/auth_repository.dart';
import 'package:idap_configuration_app/data/repository/plant_repository.dart';
import 'package:idap_configuration_app/features/login/screen/login_page.dart';
import 'package:idap_configuration_app/features/plant/screen/plant_selection_page.dart';
import 'package:idap_configuration_app/features/profile/widgets/profile_drawer.dart';
import 'package:idap_configuration_app/model/auth/user.dart';
import 'package:idap_configuration_app/model/summary/summary_info.dart';
import 'package:idap_configuration_app/platform/bloc/auth/auth_bloc.dart';
import 'package:idap_configuration_app/util/idap_util.dart';
import 'package:intl/intl.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SummaryDashboardPage extends StatefulWidget {
  static const routeName = '/home';
  Plant? selectedPlant;

  SummaryDashboardPage({super.key, this.selectedPlant});

  @override
  State<SummaryDashboardPage> createState() => _SummaryDashboardPageState();
}

class _SummaryDashboardPageState extends State<SummaryDashboardPage> {
  final PlantRepository plantRepository = PlantRepository(dataProvider: PlantDataProvider());
  Plant? _selectedPlant;
  bool _isLoading = false;
  bool _isError = false;
  SummaryInfo? plantSummaryInfo;
  final TextEditingController _searchController = TextEditingController();
  List<MachineInfo>? _filteredResults = [];

  @override
  void initState() {
    _selectedPlant = widget.selectedPlant;
    if (_selectedPlant != null) {
      _fetchPlantSummaryData(_selectedPlant!.id!);
    }

    _searchController.addListener(_filterMachines);
    super.initState();
  }

  void _filterMachines() {
    String query = _searchController.text.toLowerCase();

    if(query.isNotEmpty){
      setState(() {
      _filteredResults = plantSummaryInfo?.machines?.where((result) {
          return result.label != null && result.label!.toLowerCase().contains(query);
        }).toList();

      });
    }else{
      _filteredResults = plantSummaryInfo?.machines;
    }
    
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthenticationStatus.unauthenticated) {
          Navigator.of(context).pushNamed(LoginPage.routeName);
        }
      },
      builder: (context, state) {
        User? userDetail = context.read<AuthenticationRepository>().getUserDetail();
        List<Plant> plants = IdapUtil.getPlantsForUser(userDetail!);
        bool showBackButton = IdapUtil.getPlantsForConfiguration(userDetail).isNotEmpty;
        String initials =
            "${userDetail.firstName.isNotEmpty ? userDetail.firstName.substring(0, 1) : ""}${userDetail.lastName.isNotEmpty ? userDetail.lastName.substring(0, 1) : ""}";
        String name = '${userDetail.firstName} ${userDetail.lastName}';
        String email = userDetail.email ?? "";

        return Scaffold(
          drawer: showBackButton ? null:
          ProfileDrawer(
            initials: initials,
            name: name,
            email: email,
            onLogout: _logout,
            loadScreen: (index) {
              Navigator.pop(context);
            },
          ),
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                showBackButton ?  Builder(
                  builder: (BuildContext context) {
                    return IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    );
                  },
                ):
                Builder(
                  builder: (BuildContext context) {
                    return IconButton(
                      icon: SvgPicture.asset(
                        "assets/images/menu-alt.svg",
                        height: 24,
                      ),
                      onPressed: () {
                        Scaffold.of(context).openDrawer();
                      },
                    );
                  },
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () async {
                        final selectedPlant = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PlantSelectionPage(plants: plants),
                          ),
                        );
                        if (selectedPlant != null) {
                          setState(() {
                            _selectedPlant = selectedPlant;
                          });

                          await _fetchPlantSummaryData(selectedPlant.id);
                        }
                      },
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.black,
                        size: 15,
                      ),
                      label: Text(
                        _selectedPlant != null ? _selectedPlant!.name! : AppLocalizations.of(context)!.select_plant,
                        style: const TextStyle(color: Colors.black, fontSize: 14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.black),
          ),
          body: _selectedPlant == null
              ? _buildNoPlantSelectedView()
              : _isLoading
                  ? const Center(
                      child: SpinKitChasingDots(
                        color: Color.fromRGBO(28, 32, 36, 1),
                      ),
                    )
                  : _isError
                      ? _buildErrorView()
                      : _buildMachineListView(),
        );
      },
    );
  }

  Widget _buildNoPlantSelectedView() {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/images/plant.svg', // Replace with your SVG file path
            width: 80,
            height: 80,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 20),
          const Text(
            'Select a Plant',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return const Center(
      child: Text(
        'Could not load devices, check your connectivity',
        style: TextStyle(color: Colors.red),
      ),
    );
  }

  Widget _buildMachineListView() {
    return Column(
      children: [
        const SizedBox(height: 10,),
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text("Total Equipment: ${plantSummaryInfo?.count?.machineGroupCount}",style: const TextStyle(fontWeight: FontWeight.bold)),
                Text("Total Assets: ${plantSummaryInfo?.count?.machineCount}",style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10,),
            Text("Total Measurement Locations: ${plantSummaryInfo?.count?.monitorCount}",style: const TextStyle(fontWeight: FontWeight.bold),),
            const SizedBox(height: 10,),
          ],
        ),

        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: "Search Asset",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {}); // Trigger rebuild to hide the clear button
                      },
                    )
                  : null,
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView.builder(
              itemCount: _filteredResults?.length,
              itemBuilder: (context, index) {
                final machine = _filteredResults?[index];

                if (machine == null) return Container();

                int lowestMonitorStatus = _getMachinesStatus(machine);
                int remainingDays = _calculateRemainingSubscriptionDays(machine.subscriptionEnd);

                return Column(
                  children: [
                    Card(
                      elevation: 2,
                      child: ExpansionTile(
                        shape: const Border(),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    machine.label ?? "",
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    softWrap: true, // Ensure the machine name wraps
                                  ),
                                  Text('Renewal Due In: ${remainingDays > 0 ? remainingDays : 0} Days'),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                _buildStatusIndicator(lowestMonitorStatus),
                              ],
                            ),
                          ],
                        ),
                        children: machine.monitors!.map((monitor) {
                          int monitorRemainingDays = _calculateRemainingSubscriptionDays(monitor.subscriptionEnd);

                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                ListTile(
                                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                                  tileColor: Colors.white,
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(maxWidth: 240),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              monitor.monitorName ?? "",
                                              softWrap: true,
                                              maxLines: 2,
                                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                            ),
                                            Text('Renewal Due In: ${monitorRemainingDays > 0 ? monitorRemainingDays : 0} Days',
                                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.normal)),
                                          ],
                                        ),
                                      ),
                                      _buildStatusIndicator(monitor.status ?? 0),
                                    ],
                                  ),
                                  subtitle: const Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Text('Area: ${monitor.areaName}'),
                                      // Text('Group: ${monitor.machineGroupName}'),
                                    ],
                                  ),
                                  onTap: () => _showMonitorDetailsDialog(
                                    context,
                                    monitor.observation == null || monitor.observation!.isEmpty ? "NA" : monitor.observation!,
                                    monitor.diagnostic == null || monitor.diagnostic!.isEmpty ? "NA" : monitor.diagnostic!,
                                    monitor.recommendation == null || monitor.recommendation!.isEmpty ? "NA" : monitor.recommendation!,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  /// Show dialog with observation, diagnostic, and recommendation
  void _showMonitorDetailsDialog(BuildContext context, String observation, String diagnostic, String recommendation) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Monitor Details'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Observation:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(observation, softWrap: true),
                const SizedBox(height: 10),
                const Text('Diagnostic:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(diagnostic, softWrap: true),
                const SizedBox(height: 10),
                const Text('Recommendation:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(recommendation, softWrap: true),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> setPlant(Plant? selectedPlant) async {
    if (selectedPlant != null) {
      setState(() {
        _selectedPlant = selectedPlant;
      });
      await _fetchPlantSummaryData(selectedPlant.id!);
    }
  }

  Future<void> _fetchPlantSummaryData(int plantId) async {
    setState(() {
      _isLoading = true;
      _isError = false;
    });
    try {
      plantSummaryInfo = await plantRepository.fetchPlantSummaryInfo(plantId: plantId);
      _filterMachines();
      setState(() {
        _isLoading = false;
        _isError = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isError = true;
      });
    }
  }

  void _logout(BuildContext context) {
    context.read<AuthBloc>().add(AuthenticationLogoutRequested());
  }

  /// Calculate remaining subscription days
  int _calculateRemainingSubscriptionDays(int? subscriptionEnd) {
    if (subscriptionEnd == null) return 0;
    DateTime endDate = DateTime.fromMillisecondsSinceEpoch(subscriptionEnd);
    return endDate.difference(DateTime.now()).inDays+1;
  }

  /// Get the lowest monitor status
  int _getMachinesStatus(MachineInfo machine) {
    Map<int,bool> statusMap = {};
    for (var monitor in machine.monitors!) {
      statusMap.putIfAbsent(monitor.status!, ()=> true);
    }
    
    if(statusMap.containsKey(4)){
      return 4;
    }

    if(statusMap.containsKey(3)){
      return 3;
    }

    if(statusMap.containsKey(2)){
      return 2;
    }

    if(statusMap.containsKey(1)){
      return 1;
    }

    return 5;
  }

  

 /// Build colored status indicator
  Widget _buildStatusIndicator(int status) {
    Color color;
    switch (status) {
      case 1:
        color = Colors.blue;
        break;
      case 2:
        color = Colors.green;
        break;
      case 3:
        color = Colors.orange;
        break;
      case 4:
        color = Colors.red;
        break;
      case 5:
        color = Colors.grey;
        break;
      case 6:
        color = Colors.purple;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
