import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:idap_configuration_app/data/repository/auth_repository.dart';
import 'package:idap_configuration_app/features/home/screen/configuration_dashboard_page.dart';
import 'package:idap_configuration_app/features/home/screen/summary_dashboard_page.dart';
import 'package:idap_configuration_app/localization/app_localizations.dart';
import 'package:idap_configuration_app/model/auth/user.dart';
import 'package:idap_configuration_app/platform/bloc/auth/auth_bloc.dart';
import 'package:idap_configuration_app/util/idap_util.dart';

class LoginForm extends StatelessWidget {
  final FormAlignment formAlignment;
  final VoidCallback onLoginPressed;

  const LoginForm({
    super.key,
    required this.formAlignment,
    required this.onLoginPressed,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (BuildContext context, AuthState state) {
        if (state.status == AuthenticationStatus.authenticated) {
          User? userDetail = context.read<AuthenticationRepository>().getUserDetail();

          if (userDetail != null) {
            List<Plant> plants = IdapUtil.getPlantsForConfiguration(userDetail);

            if (plants.isNotEmpty) {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (context) => ConfigurationDashboardPage(
                        user: userDetail,
                      )));
            } else {
              Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => SummaryDashboardPage()));
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(AppLocalizations.of(context)!.login_failed),
              showCloseIcon: true,
              duration: const Duration(seconds: 2),
            ));
          }
        }
        if (state.status == AuthenticationStatus.failedAuth) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(AppLocalizations.of(context)!.login_failed),
            showCloseIcon: true,
            duration: const Duration(seconds: 2),
          ));
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state.status == AuthenticationStatus.unknown || state.status == AuthenticationStatus.authenticated) {
            // Show loading animation and initiate session check
            context.read<AuthBloc>().add(CheckForExistingSession());
            return SizedBox(
              height: 50,
              width: 50,
              child: SpinKitChasingDots(
                color: Theme.of(context).colorScheme.primary.withOpacity(1),
              ),
            );
          } else if (state.status == AuthenticationStatus.sessionReset) {
            context.read<AuthBloc>().add(SSOAuthInitiated());
            return SizedBox(
              height: 50,
              width: 50,
              child: SpinKitChasingDots(
                color: Theme.of(context).colorScheme.primary.withOpacity(1),
              ),
            );
          } else {
            return getLoginFormWhenUnauthenticated(context, state.status);
          }
        },
      ),
    );
  }

  Widget getLoginFormWhenUnauthenticated(BuildContext context, AuthenticationStatus status) {
    return Column(
      crossAxisAlignment: formAlignment.value,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (status == AuthenticationStatus.sessionExpired) Text(AppLocalizations.of(context)!.session_expired),
        if (status == AuthenticationStatus.unauthenticated) Text(AppLocalizations.of(context)!.logout_successful),
        const SizedBox(
          height: 10,
        ),
        const SizedBox(
          height: 20,
        ),
        if (status != AuthenticationStatus.ssoAuthInitiated && status != AuthenticationStatus.authenticating)
          Column(
            children: [
              ElevatedButton(
                onPressed: onLoginPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(1),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 40), // Button width and height
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5), // Set the corner radius
                  ),
                ),
                child: Text(AppLocalizations.of(context)!.login),
              ),
              const SizedBox(height: 40),
              const Text('OR'),
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: () {
                  context.read<AuthBloc>().add(SSOAuthInitiated());
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color.fromRGBO(8, 128, 234, 1),
                  minimumSize: const Size(double.infinity, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  side: const BorderSide(color: Colors.blue),
                ),
                child: Text(AppLocalizations.of(context)!.login_sso),
              ),
            ],
          ),
        const SizedBox(
          height: 20,
        ),
        if (status == AuthenticationStatus.ssoAuthInitiated || status == AuthenticationStatus.authenticating)
          SpinKitChasingDots(
            color: Theme.of(context).colorScheme.primary.withOpacity(1),
          ),
      ],
    );
  }
}

enum FormAlignment {
  center(alignment: CrossAxisAlignment.center),
  right(alignment: CrossAxisAlignment.start),
  left(alignment: CrossAxisAlignment.end);

  const FormAlignment({
    required this.alignment,
  });

  final CrossAxisAlignment alignment;
  CrossAxisAlignment get value => alignment;
}
