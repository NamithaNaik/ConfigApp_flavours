import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idap_configuration_app/data/repository/auth_repository.dart';
import 'package:idap_configuration_app/features/login/widget/login_form.dart';
import 'package:idap_configuration_app/localization/app_localizations.dart';
import 'package:idap_configuration_app/model/auth/idap_properties.dart';
import 'package:idap_configuration_app/platform/bloc/auth/auth_bloc.dart';

class LoginPage extends StatefulWidget {
  static const routeName = '/login';

  const LoginPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return LoginPageState();
  }
}

class LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isUsernameEmpty = false;
  bool _isPasswordEmpty = false;
  bool _showPassword = false;

  

  void _validateAndLogin(BuildContext context) {

     FocusScope.of(context).unfocus();
    
    setState(() {
      _isUsernameEmpty = _usernameController.text.isEmpty;
      _isPasswordEmpty = _passwordController.text.isEmpty;
    });

    if (!_isUsernameEmpty && !_isPasswordEmpty) {
      context.read<AuthBloc>().add(AuthInitiated(username: _usernameController.text, password: _passwordController.text, stayLoggedIn: true, loginType: AuthenticationRepository.NORMAL_LOGIN));
    }
  }

  

  @override
  Widget build(BuildContext context) {

    //_usernameController.text ="shiv.techlab@infinite-uptime.com";
    //_passwordController.text ="Welcome@123#";

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(top: 90),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo.png', // Replace with your image asset path
                  height: 80,
                ),
                 const SizedBox(height: 20),
                Text(
              "(Version ${IdapProperties.getAll().appVersionNo})",
              style:  TextStyle(
                fontSize: 14,
                color: Colors.grey.shade800,
                fontFamily: "Roboto",
                fontStyle: FontStyle.normal,
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.none
              ),
            ),
               const SizedBox(height: 30),
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.person),
                    hintText: AppLocalizations.of(context)!.username,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        width: 2,
                        color: _isUsernameEmpty ? Colors.red : Colors.blue,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        width: 1.5,
                        color: _isUsernameEmpty ? Colors.red : Colors.grey,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _passwordController,
                  obscureText: !_showPassword,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock),
                    hintText: AppLocalizations.of(context)!.password,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        width: 2,
                        color: _isPasswordEmpty ? Colors.red : Colors.blue,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        width: 1.5,
                        color: _isPasswordEmpty ? Colors.red : Colors.grey,
                      ),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(_showPassword ? Icons.visibility : Icons.visibility_off),
                      onPressed: () { 
                        setState(() {
                          _showPassword = !_showPassword;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const SizedBox(height: 20),
                LoginForm(
                  formAlignment: FormAlignment.center,
                  onLoginPressed: () => _validateAndLogin(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
  }
}