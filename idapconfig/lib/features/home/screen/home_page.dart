import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/svg.dart';
import 'package:idap_configuration_app/data/data_provider/plant_data_provider.dart';
import 'package:idap_configuration_app/data/repository/auth_repository.dart';
import 'package:idap_configuration_app/data/repository/plant_repository.dart';
import 'package:idap_configuration_app/features/configuration/screen/configure_device_page.dart';
import 'package:idap_configuration_app/features/home/screen/configuration_dashboard_page.dart';
import 'package:idap_configuration_app/features/home/screen/summary_dashboard_page.dart';
import 'package:idap_configuration_app/features/login/screen/login_page.dart';
import 'package:idap_configuration_app/features/notification/screen/notification_page.dart';
import 'package:idap_configuration_app/features/plant/screen/plant_selection_page.dart';
import 'package:idap_configuration_app/features/profile/widgets/profile_drawer.dart';
import 'package:idap_configuration_app/model/auth/user.dart';
import 'package:idap_configuration_app/model/device.dart';
import 'package:idap_configuration_app/model/metadata/metadata.dart';
import 'package:idap_configuration_app/model/monitor/monitoring_location.dart';
import 'package:idap_configuration_app/platform/bloc/auth/auth_bloc.dart';
import 'package:idap_configuration_app/util/idap_util.dart';
import 'package:platform/platform.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  static const routeName = '/home';

  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isLoading = false;
  bool _isError = false;
  Plant? _selectedPlant;
  final TextEditingController _searchController = TextEditingController();
  final LocalPlatform _platform = const LocalPlatform();
  final PlantRepository plantRepository = PlantRepository(dataProvider: PlantDataProvider());
  Map<String?, Device> devicesMap = {};
  Map<String?, MonitoringLocation?> locationsWithDeviceMap = {};
  Map<int?, List<MonitoringLocation?>> machineToEmptyLocationsMap = {};
  List<Machine?> machinesWithEmptyLocations = [];
  Metadata? metadata;
  ConfigurationDashboardPage configurationDashboardPage = const ConfigurationDashboardPage();
  SummaryDashboardPage summaryDashboardPage =  SummaryDashboardPage();


  int _selectedIndex = 0;
  final List<Widget?> _pages = [null, null]; 

  @override
  void initState() {
    super.initState();
    _onItemTapped(0); 
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _pages[index] ??= _loadPage(index); 
    });
    
  }

  Widget _loadPage(int index) {
    switch (index) {
      case 0:
        return configurationDashboardPage;
      case 1:
        return summaryDashboardPage;
      default:
        return Container(); // Fallback, should never be hit in this example
    }
  }

  void _logout(BuildContext context) {
    Navigator.pop(context); // Close the drawer
    context.read<AuthBloc>().add(AuthenticationLogoutRequested());
  }

  Future _fetchPlantData(BuildContext context,int plantId) async {
    setState(() {
      _isLoading = true;
      _isError = false;
    });
    try {
      final plantData = await plantRepository.fetchPlantData(plantId);
      
      setState(() {
        devicesMap = plantData['devicesMap'];
        locationsWithDeviceMap = plantData['locationsWithDeviceMap'];
        machineToEmptyLocationsMap = plantData['machineToEmptyLocationsMap'];
        machinesWithEmptyLocations = plantData['machinesWithEmptyLocations'];
        metadata = plantData['metadata'];
        _isLoading = false;
        _isError = false;
      });

      Provider.of<PlantChangeNotifier>(context, listen: false).updatePlant(_selectedPlant!, plantData);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isError = true;
      });

       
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
        String initials =
            "${userDetail.firstName.isNotEmpty ? userDetail.firstName.substring(0, 1) : ""}${userDetail.lastName.isNotEmpty ? userDetail.lastName.substring(0, 1) : ""}";
        String name = '${userDetail.firstName} ${userDetail.lastName}';
        String email = userDetail.email ?? "";

        return Scaffold(
          drawer: ProfileDrawer(
            initials: initials,
            name: name,
            email: email,
            onLogout: _logout,
            loadScreen: _onItemTapped,
          ),
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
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
                IconButton(
                  icon: const Icon(Icons.notifications_outlined, color: Colors.black),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationsPage(),
                      ),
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
                          await _fetchPlantData(context,selectedPlant.id);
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
          body:  _isLoading
                ? const Center(
                    child: SpinKitChasingDots(
                      color: Color.fromRGBO(28, 32, 36, 1),
                    ),
                  )
                : _isError
                  ? const Center(
                      child: Text(
                        'Could not load devices, check your connectivity',
                        style: TextStyle(color: Colors.red),
                      ),
                    )
                  :IndexedStack(
                    index: _selectedIndex,
                    children: _pages.map((page) => page ?? Container()).toList(),
                  ),
        );
      },
    );
  }
}

class PlantChangeNotifier extends ChangeNotifier {
  Plant? _plant;
  dynamic _plantData;
  
  Plant? get plant => _plant;
  dynamic get plantData => _plantData;

  void updatePlant(Plant plant,dynamic plantData) {
    _plant = plant;
    _plantData = plantData;
    notifyListeners(); // Notify listeners to rebuild
  }
}

