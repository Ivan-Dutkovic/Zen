// ignore_for_file: use_build_context_synchronously, prefer_const_constructors

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:musicapp/home.dart';
import 'package:musicapp/popup.dart';
import 'package:musicapp/register.dart';
import 'package:musicapp/user.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final myUsernameController = TextEditingController();
  final myPasswordController = TextEditingController();
  final FocusNode usernameFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();
  String usernameError = '';
  String passwordError = '';
  String passwordHintText = "Password";
  String usernameHintText = "Username";
  bool passwordVisible = false;

  @override
  void initState() {
    super.initState();
    usernameFocusNode.addListener(() {
      if (usernameFocusNode.hasFocus) {
        usernameHintText = '';
      } else {
        usernameHintText = AppLocalizations.of(context)!.usernameHintText;
      }
      setState(() {});
    });
    passwordFocusNode.addListener(() {
      if (passwordFocusNode.hasFocus) {
        passwordHintText = '';
      } else {
        passwordHintText = AppLocalizations.of(context)!.passwordHintText;
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    myPasswordController.dispose();
    myUsernameController.dispose();
    usernameFocusNode.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(0),
                child: Column(
                  children: [
                    Image(
                        alignment: Alignment.topCenter,
                        image: AssetImage('assets/appLogoSmallTransparent.png'),
                        width: 200,
                        height: 150),
                    Text(
                      AppLocalizations.of(context)!.appName,
                      style: TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyLarge!.color,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 50),
                    Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.always,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.8,
                              child: TextFormField(
                                focusNode: usernameFocusNode,
                                onChanged: (text) async {
                                  usernameError = '';
                                },
                                controller: myUsernameController,
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .color,
                                  decorationThickness: 0,
                                  decoration: TextDecoration.none,
                                ),
                                decoration: InputDecoration(
                                  labelText: AppLocalizations.of(context)!
                                      .usernameHintText,
                                  labelStyle: (usernameFocusNode.hasFocus
                                      ? TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyLarge!
                                              .color)
                                      : TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .color)),
                                  border: OutlineInputBorder(),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .color!),
                                  ),
                                  hintStyle: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyLarge!
                                          .color),
                                  hintText: usernameHintText,
                                ),
                                validator: (value) {
                                  if (usernameError.isNotEmpty) {
                                    return usernameError;
                                  }
                                  return null;
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.8,
                              child: TextFormField(
                                focusNode: passwordFocusNode,
                                onChanged: (text) async {
                                  passwordError = '';
                                },
                                obscureText: !passwordVisible,
                                controller: myPasswordController,
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .color,
                                  decorationThickness: 0,
                                  decoration: TextDecoration.none,
                                ),
                                decoration: InputDecoration(
                                  labelText: AppLocalizations.of(context)!
                                      .passwordHintText,
                                  labelStyle: (passwordFocusNode.hasFocus
                                      ? TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyLarge!
                                              .color)
                                      : TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .color)),
                                  border: OutlineInputBorder(),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .color!),
                                  ),
                                  hintStyle: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyLarge!
                                          .color),
                                  hintText: passwordHintText,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      passwordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyLarge!
                                          .color,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        passwordVisible = !passwordVisible;
                                      });
                                    },
                                  ),
                                ),
                                validator: (value) {
                                  if (passwordError.isNotEmpty) {
                                    return passwordError;
                                  }
                                  return null;
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () async {
                                setState(() {
                                  usernameError = '';
                                  passwordError = '';
                                });
                                if (_formKey.currentState!.validate()) {
                                  if (myUsernameController.text.isEmpty) {
                                    setState(
                                      () {
                                        usernameError =
                                            AppLocalizations.of(context)!
                                                .usernameEmptyError;
                                      },
                                    );
                                  }
                                  if (myPasswordController.text.isEmpty) {
                                    setState(
                                      () {
                                        passwordError =
                                            AppLocalizations.of(context)!
                                                .passwordEmptyError;
                                      },
                                    );
                                  } else {
                                    if (await (Connectivity()
                                            .checkConnectivity()) !=
                                        ConnectivityResult.none) {
                                      String answer =
                                          await checkUsernameAndPassword(
                                              context,
                                              myUsernameController.text,
                                              myPasswordController.text);
                                      if (await checkIfUsernameExists(context,
                                              myUsernameController.text) ==
                                          false) {
                                        setState(
                                          () {
                                            usernameError =
                                                AppLocalizations.of(context)!
                                                    .usernameUnknownError;
                                          },
                                        );
                                      }
                                      if (answer.contains('password')) {
                                        setState(() {
                                          passwordError = answer;
                                        });
                                      }
                                      if (answer.contains('Success')) {
                                        SharedPreferences prefs =
                                            await SharedPreferences
                                                .getInstance();
                                        prefs.setString('username',
                                            myUsernameController.text);
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => WillPopScope(
                                              onWillPop: () async {
                                                return false;
                                              },
                                              child: const Home(),
                                            ),
                                          ),
                                        );
                                      }
                                    } else {
                                      showPopup(
                                          context,
                                          AppLocalizations.of(context)!
                                              .noInternetConnectionError);
                                    }
                                  }
                                }
                              },
                              child: Text(AppLocalizations.of(context)!.signIn),
                            ),
                            SizedBox(height: 10),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (BuildContext context) {
                                        return Register();
                                      },
                                    ),
                                  );
                                },
                                child: Text(
                                    AppLocalizations.of(context)!.register),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 50),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 15,
              right: 15,
              child: TextButton(
                onPressed: () async {
                  SharedPreferences.getInstance().then((prefs) {
                    prefs.setBool('offlineMode', true);
                  });
                  SharedPreferences.getInstance().then((prefs) {
                    prefs.remove('username');
                  });
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WillPopScope(
                        onWillPop: () async {
                          return false;
                        },
                        child: const Home(),
                      ),
                    ),
                  );
                },
                child: Text(AppLocalizations.of(context)!.offlineMode),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
