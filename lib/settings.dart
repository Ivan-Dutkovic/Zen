import 'dart:core';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:musicapp/main.dart';
import 'package:musicapp/popup.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Settings extends StatefulWidget {
  Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  String _selectedLanguage = 'en';
  bool _offlineMode = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      setState(() {
        _offlineMode = prefs.getBool('offlineMode') ?? false;
        _selectedLanguage = prefs.getString('languageCode') ?? 'en';
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios,
              color: Theme.of(context).textTheme.bodyLarge!.color),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.appName,
          style: TextStyle(
              color: Theme.of(context).textTheme.bodyLarge!.color,
              fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: FutureBuilder<String>(
        future: SharedPreferences.getInstance()
            .then((value) => value.getString('languageCode') ?? 'en'),
        builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else {
            return Column(
              children: <Widget>[
                const SizedBox(height: 20),
                Text(
                  AppLocalizations.of(context)!.settings,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                    fontSize: 30,
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  title: Text(
                    AppLocalizations.of(context)!.darkMode,
                    style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge!.color),
                  ),
                  trailing: Consumer<ThemeNotifier>(
                    builder: (context, themeNotifier, child) {
                      return Switch(
                        value: themeNotifier.isDarkMode,
                        onChanged: (value) {
                          themeNotifier.toggleTheme();
                        },
                        activeTrackColor:
                            Theme.of(context).textTheme.bodyMedium!.color,
                        activeColor:
                            Theme.of(context).textTheme.bodyLarge!.color,
                        inactiveTrackColor:
                            Theme.of(context).textTheme.bodySmall!.color,
                        inactiveThumbColor:
                            Theme.of(context).textTheme.bodyMedium!.color,
                      );
                    },
                  ),
                ),
                ListTile(
                  title: Text(
                    AppLocalizations.of(context)!.offlineMode,
                    style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge!.color),
                  ),
                  trailing: Switch(
                    value: _offlineMode,
                    onChanged: (bool value) {
                      setOfflineMode(value);
                    },
                    activeTrackColor:
                        Theme.of(context).textTheme.bodyMedium!.color,
                    activeColor: Theme.of(context).textTheme.bodyLarge!.color,
                    inactiveTrackColor:
                        Theme.of(context).textTheme.bodySmall!.color,
                    inactiveThumbColor:
                        Theme.of(context).textTheme.bodyMedium!.color,
                  ),
                ),
                ListTile(
                  title: Text(
                    AppLocalizations.of(context)!.language,
                    style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge!.color),
                  ),
                  trailing: DropdownButton<String>(
                    value: _selectedLanguage,
                    dropdownColor: Theme.of(context).scaffoldBackgroundColor,
                    style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge!.color),
                    icon: Icon(Icons.arrow_drop_down,
                        color: Theme.of(context).textTheme.bodyLarge!.color),
                    items: [
                      DropdownMenuItem(
                        value: "en",
                        child: Text(
                          AppLocalizations.of(context)!.english,
                          style: TextStyle(
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color,
                              fontSize: 16),
                        ),
                      ),
                      DropdownMenuItem(
                        value: "fr",
                        child: Text(
                          AppLocalizations.of(context)!.french,
                          style: TextStyle(
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color,
                              fontSize: 16),
                        ),
                      ),
                      DropdownMenuItem(
                        value: "es",
                        child: Text(
                          AppLocalizations.of(context)!.spanish,
                          style: TextStyle(
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color,
                              fontSize: 16),
                        ),
                      ),
                      DropdownMenuItem(
                        value: "de",
                        child: Text(
                          AppLocalizations.of(context)!.german,
                          style: TextStyle(
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color,
                              fontSize: 16),
                        ),
                      ),
                    ],
                    onChanged: (String? newValue) {
                      setLanguage(newValue!);
                    },
                  ),
                ),
                ListTile(
                  title: Text(
                    AppLocalizations.of(context)!.logout,
                    style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge!.color),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                  ),
                  onTap: () {
                    logout();
                  },
                ),
              ],
            );
          }
        },
      ),
    );
  }

  Future<void> setOfflineMode(bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if ((value == false && prefs.getString('username') == null)) {
      // ignore: use_build_context_synchronously
      Navigator.pop(context, 'logout');
    }
    if(value == false) {
      var connectivityResult = await (Connectivity().checkConnectivity());
      if (connectivityResult == ConnectivityResult.none) {
        // ignore: use_build_context_synchronously
        showPopup(context, AppLocalizations.of(context)!.noInternetConnectionError);
        return;
      }
    }
    prefs.setBool('offlineMode', value);
    setState(() {
      _offlineMode = value;
    });
  }

  Future<void> setLanguage(String languageCode) async {
    MyApp.setLocale(context, Locale(languageCode));
    setState(() {
      _selectedLanguage = languageCode;
    });
  }

  Future<void> logout() async {
    Navigator.pop(context, 'logout');
  }
}
