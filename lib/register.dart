// ignore_for_file: use_build_context_synchronously, prefer_const_constructors

import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:musicapp/popup.dart';
import 'package:musicapp/user.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class Register extends StatefulWidget {
  Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final _formKey = GlobalKey<FormState>();
  final myNameController = TextEditingController();
  final mySurnameController = TextEditingController();
  final myUsernameController = TextEditingController();
  final myPasswordController = TextEditingController();
  final FocusNode nameFocusNode = FocusNode();
  final FocusNode surnameFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();
  final FocusNode usernameFocusNode = FocusNode();
  String usernameError = '';
  String passwordHintText = "Password";
  String usernameHintText = "Username";
  String nameHintText = "Name";
  String surnameHintText = "Surname";
  bool passwordVisible = false;

  @override
  void initState() {
    super.initState();
    nameFocusNode.addListener(() {
      if (nameFocusNode.hasFocus) {
        nameHintText = '';
      } else {
        nameHintText = AppLocalizations.of(context)!.nameHintText;
      }
      setState(() {});
    });
    surnameFocusNode.addListener(() {
      if (surnameFocusNode.hasFocus) {
        surnameHintText = '';
      } else {
        surnameHintText = AppLocalizations.of(context)!.surnameHintText;
      }
      setState(() {});
    });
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
    nameFocusNode.dispose();
    surnameFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      AppLocalizations.of(context)!.register,
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyLarge!.color,
                      ),
                    ),
                    SizedBox(height: 56),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.8,
                      child: TextFormField(
                        focusNode: nameFocusNode,
                        controller: myNameController,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                          decorationThickness: 0,
                          decoration: TextDecoration.none,
                        ),
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.nameHintText,
                          labelStyle: (nameFocusNode.hasFocus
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
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color),
                          hintText: nameHintText,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppLocalizations.of(context)!.nameEmptyError;
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(height: 16),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.8,
                      child: TextFormField(
                        focusNode: surnameFocusNode,
                        controller: mySurnameController,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                          decorationThickness: 0,
                          decoration: TextDecoration.none,
                        ),
                        decoration: InputDecoration(
                          labelText:
                              AppLocalizations.of(context)!.surnameHintText,
                          labelStyle: (surnameFocusNode.hasFocus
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
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color),
                          hintText: surnameHintText,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppLocalizations.of(context)!
                                .surnameEmptyError;
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(height: 16),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.8,
                      child: TextFormField(
                        focusNode: usernameFocusNode,
                        onChanged: (text) async {
                          usernameError = '';
                          if (myUsernameController.text.isNotEmpty) {
                            if (await (Connectivity().checkConnectivity()) !=
                                ConnectivityResult.none) {
                              if (await checkIfUsernameExists(
                                  context, myUsernameController.text)) {
                                setState(
                                  () {
                                    usernameError =
                                        AppLocalizations.of(context)!
                                            .usernameTakenError;
                                  },
                                );
                              }
                            } else {
                              showPopup(
                                  context,
                                  AppLocalizations.of(context)!
                                      .noInternetConnectionError);
                            }
                          }
                        },
                        controller: myUsernameController,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                          decorationThickness: 0,
                          decoration: TextDecoration.none,
                        ),
                        decoration: InputDecoration(
                          labelText:
                              AppLocalizations.of(context)!.usernameHintText,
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
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color),
                          hintText: usernameHintText,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppLocalizations.of(context)!
                                .usernameEmptyError;
                          }
                          if (value.length < 3) {
                            return AppLocalizations.of(context)!
                                .usernameTooShortError;
                          }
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
                        obscureText: !passwordVisible,
                        controller: myPasswordController,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                          decorationThickness: 0,
                          decoration: TextDecoration.none,
                        ),
                        decoration: InputDecoration(
                          labelText:
                              AppLocalizations.of(context)!.passwordHintText,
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
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color),
                          hintText: passwordHintText,
                          suffixIcon: IconButton(
                            icon: Icon(
                              passwordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color,
                            ),
                            onPressed: () {
                              setState(() {
                                passwordVisible = !passwordVisible;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppLocalizations.of(context)!
                                .passwordEmptyError;
                          }
                          if (value.length < 5) {
                            return AppLocalizations.of(context)!
                                .passwordTooShortError;
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () async {
                        if (await (Connectivity().checkConnectivity()) !=
                            ConnectivityResult.none) {
                          if (_formKey.currentState!.validate()) {
                            var user = User(
                              name: myNameController.text,
                              surname: mySurnameController.text,
                              username: myUsernameController.text,
                              salt: "",
                              password: myPasswordController.text,
                            );
                            createUser(context, user);
                          }
                        } else {
                          showPopup(
                              context,
                              AppLocalizations.of(context)!
                                  .noInternetConnectionError);
                        }
                      },
                      child: Text(AppLocalizations.of(context)!.register),
                    ),
                    SizedBox(height: 10),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(AppLocalizations.of(context)!.goBack),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
