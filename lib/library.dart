// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:core';
import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:metadata_god/metadata_god.dart';
import 'package:musicapp/playlist.dart';
import 'package:musicapp/popup.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class Library extends StatefulWidget {
  Library({super.key});

  @override
  State<Library> createState() => _LibraryState();
}

class _LibraryState extends State<Library> {
  List<String> allSongNames = [];
  List<Widget> allSongs = List.empty(growable: true);
  List<Widget> filteredSongs = List.empty(growable: true);
  List<Widget> folders = List.empty(growable: true);
  late List<String> playlistNames;
  bool _offlineMode = false;
  bool _darkMode = true;

  @override
  void initState() {
    super.initState();
    loadFolders();
    loadPlaylistNames();

    SharedPreferences.getInstance().then((prefs) {
      setState(() {
        _offlineMode = prefs.getBool('offlineMode') ?? false;
        _darkMode = prefs.getBool('darkMode') ?? true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Padding(
          padding: EdgeInsets.all(8.0),
          child: Text(
            AppLocalizations.of(context)!.appName,
            style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge!.color,
                fontWeight: FontWeight.bold),
          ),
        ),
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        actions: [
          Visibility(
            visible: !_offlineMode,
            child: IconButton(
              onPressed: () async {
                if (await (Connectivity().checkConnectivity()) !=
                    ConnectivityResult.none) {
                  showImportExportDialog(context);
                } else {
                  showPopup(context,
                      AppLocalizations.of(context)!.noInternetConnectionError);
                }
              },
              icon: Icon(
                Icons.import_export_rounded,
                color: Theme.of(context).textTheme.bodyLarge!.color,
                size: 30,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(25.0),
              child: Center(
                child: Text(
                  AppLocalizations.of(context)!.library,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    fontSize: 30,
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(25.0),
              child: Column(
                children: [
                  Column(
                    children: [
                      for (var folder in folders)
                        Column(
                          children: [
                            folder,
                            SizedBox(
                              height: 10,
                            ),
                          ],
                        ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: MaterialStateProperty.all(
            TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
          ),
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        ),
        child: NavigationBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          destinations: [
            NavigationDestination(
                icon: Icon(Icons.home_rounded,
                    color: Theme.of(context).textTheme.bodyLarge!.color),
                label: AppLocalizations.of(context)!.home),
            NavigationDestination(
                icon: Icon(Icons.library_music,
                    color: Theme.of(context).textTheme.bodyLarge!.color),
                label: AppLocalizations.of(context)!.library),
          ],
          onDestinationSelected: (index) {
            if (index == 0) {
              Navigator.pop(context);
            }
          },
          selectedIndex: 1,
        ),
      ),
      floatingActionButton: Visibility(
        visible: !_offlineMode,
        child: FloatingActionButton(
          onPressed: () async {
            if (await (Connectivity().checkConnectivity()) !=
                ConnectivityResult.none) {
              addPlaylist();
            } else {
              showPopup(context,
                  AppLocalizations.of(context)!.noInternetConnectionError);
            }
          },
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          child: Icon(Icons.add,
              color: Theme.of(context).textTheme.bodyLarge!.color),
        ),
      ),
    );
  }

  Future<void> getMp3FileNames() async {
    String appPath = await getAppPath();
    Directory dir = Directory(appPath);
    List<FileSystemEntity> files;
    List<String> songNames = [];
    files = dir.listSync(recursive: true, followLinks: false);
    for (FileSystemEntity entity in files) {
      String path = entity.path;
      if (path.endsWith('.mp3')) {
        songNames.add(entity
            .toString()
            .replaceAll("File: '$appPath/", '')
            .replaceAll(".mp3'", ''));
      }
    }
    await setSongs(songNames);
    allSongNames = songNames;
    setState(() {
      allSongs;
      filteredSongs;
      songNames;
    });
  }

  Future<void> setSongs(List<String> values) async {
    for (var value in values) {
      allSongs.add(
        ElevatedButton.icon(
          style: ButtonStyle(
            fixedSize: MaterialStateProperty.all(Size(1000, 60)),
            backgroundColor: MaterialStatePropertyAll(
              Theme.of(context).scaffoldBackgroundColor,
            ),
            side: MaterialStatePropertyAll(
              BorderSide(color: Theme.of(context).textTheme.bodyLarge!.color!),
            ),
          ),
          icon: Icon(
            Icons.music_note,
            color: Theme.of(context).textTheme.bodyLarge!.color,
          ),
          onPressed: () {
            Navigator.pop(context, value);
          },
          label: Text(
            value,
            style:
                TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
          ),
        ),
      );
      allSongs.add(SizedBox(
        height: 10,
      ));
    }
    filteredSongs = allSongs;
  }

  Future<String> getAppPath() async {
    Directory? externalDir = await getExternalStorageDirectory();
    String directoryName = "musicapp";
    if (externalDir != null) {
      return "${externalDir.path}/$directoryName";
    } else {
      throw Exception('Failed to load app directory');
    }
  }

  Future<Map<String, String>> getLocalSongs() async {
    String appPath = await getAppPath();
    Directory dir = Directory(appPath);
    List<FileSystemEntity> files;
    Map<String, String> songNames = {};
    files = dir.listSync(recursive: true, followLinks: false);
    for (FileSystemEntity entity in files) {
      String path = entity.path;
      if (path.endsWith('.mp3')) {
        Metadata songMetadata = await MetadataGod.readMetadata(file: path);
        String? metadataTitle = songMetadata.title;
        songNames[entity
                .toString()
                .replaceAll("File: '$appPath/", '')
                .replaceAll(".mp3'", '')] =
            metadataTitle ?? AppLocalizations.of(context)!.unknownSongTitle;
      }
    }
    return songNames;
  }

  void loadFolders() async {
    folders.clear();
    var localSongs = await getLocalSongs();
    folders.add(ElevatedButton.icon(
      style: ButtonStyle(
        fixedSize: MaterialStateProperty.all(Size(1000, 60)),
        backgroundColor: MaterialStatePropertyAll(
          Theme.of(context).scaffoldBackgroundColor,
        ),
        side: MaterialStatePropertyAll(
          BorderSide(color: Theme.of(context).textTheme.bodyLarge!.color!),
        ),
      ),
      icon: Icon(
        Icons.snippet_folder_rounded,
        color: Theme.of(context).textTheme.bodyLarge!.color,
      ),
      onPressed: () async {
        var result = await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (BuildContext context) {
              return Playlist(
                  songsInformation: localSongs, folderName: "Local files");
            },
          ),
        );
        if (result != null) {
          Navigator.pop(context, result);
        }
      },
      label: Text(
        AppLocalizations.of(context)!.localFiles,
        style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
      ),
    ));

    if (!_offlineMode) {
      var favoriteSongs = await getFavorites();
      folders.add(ElevatedButton.icon(
        style: ButtonStyle(
          fixedSize: MaterialStateProperty.all(Size(1000, 60)),
          backgroundColor: MaterialStatePropertyAll(
            Theme.of(context).scaffoldBackgroundColor,
          ),
          side: MaterialStatePropertyAll(
            BorderSide(color: Theme.of(context).textTheme.bodyLarge!.color!),
          ),
        ),
        icon: Icon(
          Icons.favorite_rounded,
          color: Theme.of(context).textTheme.bodyLarge!.color,
        ),
        onPressed: () async {
          var result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (BuildContext context) {
                return Playlist(
                    songsInformation: favoriteSongs, folderName: "Favorites");
              },
            ),
          );
          if (result != null) {
            Navigator.pop(context, result);
          }
        },
        label: Text(
          AppLocalizations.of(context)!.favorites,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
        ),
      ));

      loadPlaylists();
    }

    setState(() {
      folders;
    });
  }

  Future<Map<String, String>> getFavorites() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var username = prefs.getString('username');
    final DocumentSnapshot userDocument = await FirebaseFirestore.instance
        .collection('users')
        .doc(username)
        .collection('playlists')
        .doc('Favorites')
        .get();
    if (userDocument.exists) {
      Map<String, dynamic> data = userDocument.data() as Map<String, dynamic>;
      return data.map((key, value) => MapEntry(key, value as String));
    } else {
      return {};
    }
  }

  Future<void> loadPlaylists() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var username = prefs.getString('username');
    final QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(username)
        .collection('playlists')
        .get();
    Map<String, Map<String, String>> playlists = {};
    for (var doc in querySnapshot.docs) {
      var data = doc.data() as Map<String, dynamic>;
      playlists[doc.id] =
          data.map((key, value) => MapEntry(key, value.toString()));
    }
    for (var playlist in playlists.keys) {
      if (playlist != 'Favorites') {
        folders.add(ElevatedButton.icon(
          style: ButtonStyle(
            fixedSize: MaterialStateProperty.all(Size(1000, 60)),
            backgroundColor: MaterialStatePropertyAll(
              Theme.of(context).scaffoldBackgroundColor,
            ),
            side: MaterialStatePropertyAll(
              BorderSide(color: Theme.of(context).textTheme.bodyLarge!.color!),
            ),
          ),
          icon: Icon(
            Icons.playlist_play_rounded,
            color: Theme.of(context).textTheme.bodyLarge!.color,
          ),
          onLongPress: () async {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  title: Text(AppLocalizations.of(context)!.deletePlaylist,
                      style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge!.color)),
                  content: Text(
                    AppLocalizations.of(context)!.deletePlaylistConfirmation,
                    style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge!.color),
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(AppLocalizations.of(context)!.cancel,
                          style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyLarge!
                                  .color)),
                    ),
                    TextButton(
                      onPressed: () async {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(username)
                            .collection('playlists')
                            .doc(playlist)
                            .delete();
                        loadFolders();
                        setState(() {
                          playlistNames.remove(playlist);
                        });
                        Navigator.pop(context);
                      },
                      child: Text(AppLocalizations.of(context)!.delete,
                          style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyLarge!
                                  .color)),
                    ),
                  ],
                );
              },
            );
          },
          onPressed: () async {
            var result = await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (BuildContext context) {
                  return Playlist(
                      songsInformation:
                          playlists[playlist] as Map<String, String>,
                      folderName: playlist);
                },
              ),
            );
            if (result != null) {
              Navigator.pop(context, result);
            }
          },
          label: Text(
            playlist,
            style:
                TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
          ),
        ));
      }
    }
    setState(() {
      folders;
    });
  }

  void addPlaylist() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final TextEditingController playlistNameController =
            TextEditingController();
        final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

        return AlertDialog(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          title: Text(AppLocalizations.of(context)!.addPlaylist,
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge!.color)),
          content: Form(
            key: _formKey,
            child: TextFormField(
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge!.color),
              cursorColor: Theme.of(context).textTheme.bodyLarge!.color,
              controller: playlistNameController,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.playlistName,
                hintStyle: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium!.color),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                      color: Theme.of(context).textTheme.bodyLarge!.color!),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return AppLocalizations.of(context)!.playlistNameEmptyError;
                }
                if (value.toLowerCase() == 'local files') {
                  return AppLocalizations.of(context)!.playlistLocalFilesError;
                }
                if (value.toLowerCase() == 'favorites') {
                  return AppLocalizations.of(context)!.playlistFavoritesError;
                }
                if (playlistNames.contains(value)) {
                  return AppLocalizations.of(context)!.playlistNameTakenError;
                }
                setState(() {
                  playlistNames.add(value);
                });
                return null;
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.cancel,
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge!.color)),
            ),
            TextButton(
              onPressed: () async {
                if (_formKey.currentState?.validate() ?? false) {
                  final SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  var username = prefs.getString('username');
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(username)
                      .collection('playlists')
                      .doc(playlistNameController.text)
                      .set({});
                  loadFolders();
                  Navigator.pop(context);
                }
              },
              child: Text(AppLocalizations.of(context)!.add,
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge!.color)),
            ),
          ],
        );
      },
    );
  }

  Future<void> loadPlaylistNames() async {
    if (!_offlineMode) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      var username = prefs.getString('username');
      final QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(username)
          .collection('playlists')
          .get();
      List<String> playlistNames = [];
      for (var doc in querySnapshot.docs) {
        playlistNames.add(doc.id);
      }
      setState(() {
        this.playlistNames = playlistNames;
      });
    }
  }

  Future<void> removeSongFromPlaylist(String songId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var username = prefs.getString('username');
    await FirebaseFirestore.instance
        .collection('users')
        .doc(username)
        .collection('playlists')
        .doc('Favorites')
        .update({songId: FieldValue.delete()});
  }

  void showImportExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          title: Text(AppLocalizations.of(context)!.importExportPlaylists,
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge!.color)),
          content: Text(AppLocalizations.of(context)!.importExportPlaylistsPick,
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge!.color)),
          actions: <Widget>[
            TextButton(
              child: Text(AppLocalizations.of(context)!.import,
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge!.color)),
              onPressed: () {
                Navigator.of(context).pop();
                importPlaylists();
              },
            ),
            TextButton(
              child: Text(AppLocalizations.of(context)!.export,
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge!.color)),
              onPressed: () {
                Navigator.of(context).pop();
                exportPlaylists();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> exportPlaylists() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var username = prefs.getString('username');
    Map<String, Map<String, String>> sampleMap = {};

    for (var playlistName in playlistNames) {
      sampleMap[playlistName] = await FirebaseFirestore.instance
          .collection('users')
          .doc(username)
          .collection('playlists')
          .doc(playlistName)
          .get()
          .then((DocumentSnapshot userDocument) {
        Map<String, dynamic> data = userDocument.data() as Map<String, dynamic>;
        return data.map((key, value) => MapEntry(key, value as String));
      });
    }

    for (var key in sampleMap.keys) {
      if (sampleMap[key] == null) {
        sampleMap.remove(key);
      }
    }

    String jsonPlaylists = jsonEncode(sampleMap);
    Uint8List bytes = Uint8List.fromList(utf8.encode(jsonPlaylists));
    var result = await FilePicker.platform
        .saveFile(bytes: bytes, fileName: 'playlists.json');

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            content: Text(
                '${AppLocalizations.of(context)!.playlistsExportedTo} $result',
                style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge!.color)),
            duration: const Duration(seconds: 5)),
      );
    }
  }

  void importPlaylists() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null) {
      File file = File(result.files.single.path!);
      String content = await file.readAsString();
      Map<String, dynamic> playlists = jsonDecode(content);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      var username = prefs.getString('username');
      playlists.forEach((key, value) async {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(username)
            .collection('playlists')
            .doc(key)
            .set(value);
      });

      loadFolders();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                AppLocalizations.of(context)!.playlistsImportedSuccessfully,
                style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge!.color)),
            duration: Duration(seconds: 5)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)!.importCanceled,
                style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge!.color)),
            duration: Duration(seconds: 5)),
      );
    }
  }
}
