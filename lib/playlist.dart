import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:metadata_god/metadata_god.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class Playlist extends StatefulWidget {
  final String folderName;
  final Map<String, String> songsInformation;

  const Playlist(
      {super.key, required this.songsInformation, required this.folderName});

  @override
  State<Playlist> createState() => _PlaylistState();
}

class _PlaylistState extends State<Playlist> {
  String folderName = '';
  List<String> songNames = [];
  List<Widget> songs = List.empty(growable: true);
  List<Widget> filteredSongs = List.empty(growable: true);
  Map<String, String> songsInformation = {};
  final SearchController mySearchController = SearchController();

  @override
  void initState() {
    super.initState();
    folderName = widget.folderName;
    songsInformation.addAll(widget.songsInformation);
    loadFolderSongs();
    getSongsInformation();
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
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10.0, bottom: 10.0),
              child: Center(
                child: Text(
                  folderName,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    fontSize: 40,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 25.0, right: 25.0, top: 10),
              child: SearchAnchor(
                searchController: mySearchController,
                isFullScreen: false,
                viewBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
                viewSide: BorderSide(
                    color: Theme.of(context).textTheme.bodyLarge!.color!,
                    width: 1.5),
                viewLeading: BackButton(
                  color: Theme.of(context).textTheme.bodyLarge!.color,
                ),
                viewConstraints:
                    const BoxConstraints(maxHeight: 340, minHeight: 100),
                headerTextStyle: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge!.color),
                headerHintStyle: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge!.color),
                viewTrailing: [
                  IconButton(
                    icon: Icon(
                      Icons.search,
                      color: Theme.of(context).textTheme.bodyLarge!.color,
                    ),
                    onPressed: () async {
                      searchPlaylist(mySearchController.text);
                      mySearchController.closeView(null);
                      await Future.delayed(
                        const Duration(milliseconds: 1500),
                      );
                      mySearchController.openView();
                    },
                  ),
                ],
                dividerColor: Theme.of(context).textTheme.bodyLarge!.color,
                builder: (context, controller) {
                  return SearchBar(
                    shape: MaterialStateProperty.resolveWith<OutlinedBorder?>(
                        (Set<MaterialState> states) {
                      if (states.contains(MaterialState.focused)) {
                        return RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10));
                      }
                      return RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10));
                    }),
                    backgroundColor: MaterialStatePropertyAll(
                      Theme.of(context).scaffoldBackgroundColor,
                    ),
                    textStyle: MaterialStateProperty.all(
                      TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge!.color,
                      ),
                    ),
                    elevation: MaterialStateProperty.all(0),
                    side: MaterialStateProperty.all(
                      BorderSide(
                          color: Theme.of(context).textTheme.bodyLarge!.color!,
                          width: 1.5),
                    ),
                    controller: controller,
                    padding: const MaterialStatePropertyAll<EdgeInsets>(
                        EdgeInsets.symmetric(horizontal: 16.0)),
                    onChanged: (text) {
                      searchPlaylist(text);
                    },
                    leading: Icon(
                      Icons.search,
                      color: Theme.of(context).textTheme.bodyLarge!.color,
                    ),
                  );
                },
                suggestionsBuilder: (context, controller) {
                  return List.empty();
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: Column(
                children: songs,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void searchPlaylist(String text) {
    filteredSongs.clear();
    for (var songName in songsInformation.values) {
      if (songName.toLowerCase().contains(text.toLowerCase())) {
        filteredSongs.add(
          ElevatedButton.icon(
            style: ButtonStyle(
              fixedSize: MaterialStateProperty.all(const Size(1000, 60)),
              backgroundColor: MaterialStatePropertyAll(
                Theme.of(context).scaffoldBackgroundColor,
              ),
              side: MaterialStatePropertyAll(
                BorderSide(
                    color: Theme.of(context).textTheme.bodyLarge!.color!),
              ),
            ),
            icon: Icon(
              Icons.music_note,
              color: Theme.of(context).textTheme.bodyLarge!.color,
            ),
            onPressed: () {
              Navigator.pop(context, songName);
            },
            label: Text(
              songName,
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge!.color),
            ),
          ),
        );
        filteredSongs.add(const SizedBox(
          height: 10,
        ));
      }
    }
    setState(() {
      filteredSongs;
    });
  }

  Future<void> loadFolderSongs() async {
    songs.clear();
    songsInformation = await getSongsInformation();
    songsInformation.forEach((key, value) {
      songs.add(
        ElevatedButton.icon(
          style: ButtonStyle(
            fixedSize: MaterialStateProperty.all(const Size(1000, 60)),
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
          onLongPress: () async {
            final SharedPreferences prefs =
                await SharedPreferences.getInstance();
            var username = prefs.getString('username');
            // ignore: use_build_context_synchronously
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  title: Text(AppLocalizations.of(context)!.confirm,
                      style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge!.color)),
                  content: Text(
                    (folderName == 'Local files') ? AppLocalizations.of(context)!.removeSongFromPlaylistConfirmation : AppLocalizations.of(context)!.removeSongFromPlaylistConfirmation,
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
                        if (folderName == 'Local files') {
                          String appPath = await getAppPath();
                          File file = File('$appPath/$key.mp3');
                          try {
                            await file.delete();
                          } catch (e) {
                            print('Error removing song: $e');
                          }
                        } else {
                          try {
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(username)
                                .collection('playlists')
                                .doc(folderName)
                                .update({
                              key: FieldValue.delete(),
                            });
                            setState(() {
                              songsInformation.remove(key);
                            });
                          } catch (e) {
                            print('Error removing song: $e');
                          }
                        }
                        loadFolderSongs();
                        // ignore: use_build_context_synchronously
                        Navigator.pop(context);
                      },
                      child: Text(AppLocalizations.of(context)!.yes,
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
          onPressed: () {
            Navigator.pop(context, {
              'folderName': folderName,
              'songName': value,
              'songId': key,
            });
          },
          label: Text(
            value,
            style:
                TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
          ),
        ),
      );
      songs.add(const SizedBox(
        height: 10,
      ));
    });
    setState(() {
      songs;
      filteredSongs = songs;
    });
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

  Future<Map<String, String>> getSongsInformation() async {
    Map<String, String> songsInformation = {};
    if (folderName == 'Local files') {
      songsInformation = await getLocalSongs();
    } else {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      var username = prefs.getString('username');
      await FirebaseFirestore.instance
          .collection('users')
          .doc(username)
          .collection('playlists')
          .doc(folderName)
          .get()
          .then((DocumentSnapshot documentSnapshot) {
        if (documentSnapshot.exists) {
          songsInformation = Map<String, String>.from(
              documentSnapshot.data() as Map<dynamic, dynamic>);
        } else {
          print('Document does not exist on the database ' +
              folderName +
              " " +
              username!);
        }
      });
    }
    return songsInformation;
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
            .replaceAll(".mp3'", '')] = metadataTitle ?? "Unknown title";
      }
    }
    return songNames;
  }
}
