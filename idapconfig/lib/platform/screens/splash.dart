// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:idap_configuration_app/features/home/screen/configuration_dashboard_page.dart';
import 'package:idap_configuration_app/features/home/screen/summary_dashboard_page.dart';
import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/model/auth/user.dart';
import 'package:idap_configuration_app/util/idap_util.dart';
import 'package:provider/provider.dart';

import 'package:idap_configuration_app/data/repository/auth_repository.dart';
import 'package:idap_configuration_app/features/login/screen/login_page.dart';
import 'package:idap_configuration_app/localization/model/locale.dart';
import 'package:idap_configuration_app/platform/bloc/auth/auth_bloc.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/local_store.dart';
import 'package:idap_configuration_app/platform/framework/auth/token_management/token_creator.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<StatefulWidget> createState() => SplashState();
}

class SplashState extends State<SplashScreen> {
  bool showLoginPage = false;
  SplashState();
  double padding = 0;

  @override
  void initState() {
    super.initState();
    TokenCreator.resolveOauthConfig();

    LocalStore.getAny(LocalStore.LANGGUAGE_CODE).then((value) => {
          if (value != null) {Provider.of<LocaleModel>(context, listen: false).set(Locale(value))}
        });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(listener: (BuildContext context, AuthState state) {
      if (state.status == AuthenticationStatus.authenticated) {
        User? userDetail = context.read<AuthenticationRepository>().getUserDetail();

        if (userDetail == null) {
          context.read<AuthBloc>().add(CheckForExistingSession());
        } else {
          List<Plant> plants = IdapUtil.getPlantsForConfiguration(userDetail!);

          if (plants.isNotEmpty) {
            Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => ConfigurationDashboardPage(user: userDetail)));
          } else {
            Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => SummaryDashboardPage()));
          }
        }
      }
    }, child: BlocBuilder<AuthBloc, AuthState>(builder: (context, state) {
      if (state.status == AuthenticationStatus.unknown || state.status == AuthenticationStatus.authenticated) {
        //show loading animation and initiate session check
        context.read<AuthBloc>().add(CheckForExistingSession());
      } else if (state.status == AuthenticationStatus.sessionReset) {
        context.read<AuthBloc>().add(SSOAuthInitiated());
      } else {
        Future.delayed(const Duration(milliseconds: 1000)).then((value) {
          LocalStore.getAny(LocalStore.ONBOARDING_COMPLETE).then((value) => {
                if (value != null)
                  {Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const LoginPage()))}
                else
                  {
                    //An Onboarding Screens if needed can be shown here
                    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const LoginPage()))
                  }
              });
        });
      }

      return const SplashView();
    }));
  }
}

class SplashView extends StatelessWidget {
  const SplashView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Directionality(
                textDirection: TextDirection.ltr, // Add this to avoid warnings
                child: Text(
                  "Version ${IdapProperties.getAll().appVersionNo}",
                  style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade800,
                      fontFamily: "Roboto",
                      fontStyle: FontStyle.normal,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.none),
                ),
              ),
            ),
            const SizedBox(height: 16), // Add some space between the text and the loader
            const SpinKitChasingDots(
              color: Color.fromRGBO(28, 32, 36, 1),
            ),
          ],
        ),
      ),
    );
  }
}
