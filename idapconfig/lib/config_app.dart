import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:idap_configuration_app/data/data_provider/fft_data_provider.dart';
import 'package:idap_configuration_app/data/data_provider/monitoring_location_data_provider.dart';
import 'package:idap_configuration_app/data/data_provider/plant_data_provider.dart';
import 'package:idap_configuration_app/data/repository/auth_repository.dart';
import 'package:idap_configuration_app/data/repository/fft_repository.dart';
import 'package:idap_configuration_app/data/repository/monitoring_location_repository.dart';
import 'package:idap_configuration_app/data/repository/plant_repository.dart';
import 'package:idap_configuration_app/features/home/screen/configuration_dashboard_page.dart';
import 'package:idap_configuration_app/features/login/screen/login_page.dart';
import 'package:idap_configuration_app/localization/app_localizations.dart';
import 'package:idap_configuration_app/localization/model/locale.dart';
import 'package:idap_configuration_app/platform/bloc/auth/auth_bloc.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/vo/idap_prop_config.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/vo/oauth_config.dart';
import 'package:idap_configuration_app/platform/screens/splash.dart';
import 'package:idap_configuration_app/platform/util/rest_client/app_navigator_service.dart';
import 'package:idap_configuration_app/platform/util/rest_client/rest_client.dart';
import 'package:provider/provider.dart';


class IDAPConfigApp extends StatefulWidget {
  const IDAPConfigApp({super.key});

  @override
  State<StatefulWidget> createState() => AppState();
}

class AppState extends State<IDAPConfigApp> {
  late final AuthenticationRepository _authenticationRepository =
      AuthenticationRepository();
  late final PlantRepository _plantRepository;
  late final MonitoringLocationRepository _monitoringLocationRepository;
  late final FftRepository _fftRepository;

  @override
  void initState() {
    loadConfig();
    RestClient.init(_authenticationRepository);
    super.initState();
  }

  void loadConfig() async {
    await IdapPropConfig.load();
    await OauthConfig.load();
    _plantRepository = PlantRepository(dataProvider: PlantDataProvider());
    _monitoringLocationRepository = MonitoringLocationRepository(
        dataProvider: MonitoringLocationDataProvider());
    _fftRepository = FftRepository(dataProvider: FftDataProvider());
  }

  @override
  void dispose() {
    super.dispose();
    _authenticationRepository.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => LocaleModel()),
        ChangeNotifierProvider(create: (context) => PlantChangeNotifier()),
      ],
      child: MultiRepositoryProvider(
        providers: [
          RepositoryProvider(
            create: (context) => _authenticationRepository,
          ),
          RepositoryProvider(
            create: (context) => _plantRepository,
          ),
          RepositoryProvider(
            create: (context) => _monitoringLocationRepository,
          ),
          RepositoryProvider(
            create: (context) => _fftRepository,
          )
        ],
        child: MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (BuildContext context) =>
                    AuthBloc(authRepo: _authenticationRepository),
              ),
            ],
            child:
                Consumer<LocaleModel>(builder: (context, localeModel, child) {
              return MaterialApp(
                locale: localeModel.locale,
                navigatorKey: AppNavigatorService.navigatorKey,
                title: 'Infinite Uptime',
                theme: appTheme(),
                darkTheme: appTheme(),
                home: const SplashScreen(),

                // Providing a restorationScopeId allows the Navigator built by the
                // MaterialApp to restore the navigation stack when a user leaves and
                // returns to the app after it has been killed while running in the
                // background.
                restorationScopeId: 'app',

                // Provide the generated AppLocalizations to the MaterialApp. This
                // allows descendant Widgets to display the correct translations
                // depending on the user's locale.
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: const [
                  Locale('en', '') //English
                ],

                // Use AppLocalizations to configure the correct application title
                // depending on the user's locale.
                //
                // The appTitle is defined in .arb files found in the localization
                // directory.
                onGenerateTitle: (BuildContext context) =>
                    AppLocalizations.of(context)!.appTitle,

                // Define a function to handle named routes in order to support
                // Flutter web url navigation and deep linking.
                onGenerateRoute: (RouteSettings routeSettings) {
                  return MaterialPageRoute<void>(
                    settings: routeSettings,
                    builder: (BuildContext context) {
                      switch (routeSettings.name) {
                        case LoginPage.routeName:
                          return const LoginPage();
                        case ConfigurationDashboardPage.routeName:
                        default:
                          return ConfigurationDashboardPage();
                      }
                    },
                  );
                },
              );
            })),
      ),
    );
  }

  ThemeData appTheme() {
    return ThemeData(
        colorScheme: ColorScheme.fromSeed(
                seedColor: const Color.fromRGBO(8, 128, 234, 1))
            .copyWith(
                primary: const Color.fromRGBO(8, 128, 234, 1),
                onPrimary: Colors.white),
        scaffoldBackgroundColor:
            Colors.white, // Set scaffold background color to white
        appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            elevation: 0, // Removes shadow
            iconTheme: IconThemeData(color: Colors.black), // Icon color
            titleTextStyle: TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
            surfaceTintColor: Colors.transparent),
        useMaterial3: true,
        fontFamily: "Inter");
  }
}