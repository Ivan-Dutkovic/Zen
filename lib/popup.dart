import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

void showPopup(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color), AppLocalizations.of(context)!.message),
        content: Text(style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color), message),
        actions: <Widget>[
          TextButton(
            child: Text(style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color), 'OK'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}
