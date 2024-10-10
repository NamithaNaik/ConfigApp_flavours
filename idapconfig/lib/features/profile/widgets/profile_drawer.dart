import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_svg/svg.dart';
import 'package:idap_configuration_app/features/home/screen/home_page.dart';
import 'package:idap_configuration_app/features/home/screen/summary_dashboard_page.dart';
import 'package:idap_configuration_app/localization/model/locale.dart';
import 'package:provider/provider.dart';

class ProfileDrawer extends StatefulWidget {
  final String name;
  final String email;
  final String initials;
  final void Function(BuildContext context) onLogout;
  final void Function(int index) loadScreen;

  const ProfileDrawer({
    super.key,
    required this.name,
    required this.email,
    required this.initials,
    required this.onLogout, required this.loadScreen,
  });

  @override
  State<ProfileDrawer> createState() => _ProfileDrawerState();
}

class _ProfileDrawerState extends State<ProfileDrawer> {
  @override
  void initState() {
    super.initState();
  }

  void _navigateToPage(Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    Locale? locale = Provider.of<LocaleModel>(context, listen: false).locale ?? const Locale("en");
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
            color: Colors.white,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                widget.name,
                style: const TextStyle(
                  color: Color.fromRGBO(28, 32, 36, 1),
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
              subtitle: Text(
                widget.email,
                style: const TextStyle(
                  color: Color.fromRGBO(96, 100, 108, 1),
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                ),
              ),
              leading: CircleAvatar(
                radius: 30,
                backgroundColor: const Color.fromRGBO(237, 246, 255, 1),
                child: Center(
                  child: Text(
                    widget.initials.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 24,
                      color: Color.fromRGBO(0, 97, 201, 1),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
         /* GestureDetector(
            onTap: () { widget.loadScreen(1);},
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(249, 249, 251, 1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 12.0, right: 15.0, top: 12, bottom: 12),
                    child: Icon(Icons.summarize_outlined),
                  ),
                  Text(
                    "Summary Dashboard",
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  )
                ],
              ),
            ),
          ),*/
          const Spacer(),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 60),
            height: 60, // Set the height of the ListTile
            child: ListTile(
              leading: SvgPicture.asset("assets/images/logout.svg"),
              title: Text(
                AppLocalizations.of(context)!.logout,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
              ),
              onTap: () {
                widget.onLogout(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}
