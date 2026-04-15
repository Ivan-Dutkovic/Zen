// ignore_for_file: use_build_context_synchronously
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:musicapp/home.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:musicapp/popup.dart';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class User {
  String name;
  String surname;
  String username;
  String salt;
  String password;

  User({
    required this.name,
    required this.surname,
    required this.username,
    required this.salt,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'surname': surname,
        'username': username,
        'salt': salt,
        'password': password,
      };

  static User fromJson(Map<String, dynamic> json) => User(
        name: json['name'],
        surname: json['surname'],
        username: json['username'],
        salt: json['salt'],
        password: json['password'],
      );
}

Stream<List<User>> readUsers() =>
    FirebaseFirestore.instance.collection('users').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => User.fromJson(doc.data())).toList());

Future<User?> readUser(String username) async {
  final docUser = FirebaseFirestore.instance.collection('users').doc(username);
  final snapshot = await docUser.get();
  if (snapshot.exists) {
    return User.fromJson(snapshot.data()!);
  }
  return null;
}

Future createUser(BuildContext context, User user) async {
  user.salt = generateSalt();
  user.password = encryptPassword(user.password, user.salt);
  final docUser =
      FirebaseFirestore.instance.collection('users').doc(user.username);
  final json = user.toJson();
  await docUser.set(json);
  FirebaseFirestore.instance
      .collection('users')
      .doc(user.username)
      .collection('playlists')
      .doc('Favorites')
      .set({});
  SharedPreferences prefs = await SharedPreferences.getInstance();
  prefs.setString('username', user.username);
  prefs.setBool('offlineMode', false);

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => Home(),
    ),
  );

  showPopup(context, AppLocalizations.of(context)!.successfulAccountCreation);
}

Future<String> checkUsernameAndPassword(
    BuildContext context, String username, String password) async {
  try {
    final DocumentSnapshot userDocument = await FirebaseFirestore.instance
        .collection('users')
        .doc(username)
        .get();

    if (userDocument.exists) {
      String encryptedPassword = userDocument['password'];
      String salt = userDocument['salt'];
      if (verifyPassword(password, encryptedPassword, salt)) {
        return 'Success';
      } else {
        return 'Incorrect password';
      }
    } else {
      return "Username doesn't exist";
    }
  } catch (e) {
    return 'Error checking user credentials: $e';
  }
}

Future<bool> checkIfUsernameExists(BuildContext context, username) async {
  try {
    final DocumentSnapshot userDocument = await FirebaseFirestore.instance
        .collection('users')
        .doc(username)
        .get();

    if (userDocument.exists) {
      return true;
    } else {
      return false;
    }
  } catch (e) {
    showPopup(context, 'Error checking user credentials: $e');
    return false;
  }
}

String encryptPassword(String password, String salt) {
  final bytes = utf8.encode(password + salt);
  final digest = sha256.convert(bytes);
  return digest.toString();
}

bool verifyPassword(String enteredPassword, String storedHashedPassword, String salt) {
  final enteredHashedPassword = encryptPassword(enteredPassword, salt);
  return enteredHashedPassword == storedHashedPassword;
}

String generateSalt() {
    const characters =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();
    return List.generate(
            16, (index) => characters[random.nextInt(characters.length)])
        .join();
  }
