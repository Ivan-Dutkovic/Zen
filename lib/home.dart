// ignore_for_file: use_build_context_synchronously, avoid_print

import 'dart:typed_data';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:metadata_god/metadata_god.dart';
import 'package:musicapp/library.dart';
import 'package:musicapp/login.dart';
import 'package:musicapp/popup.dart';
import 'package:musicapp/settings.dart' as appSettings;
import 'package:musicapp/video_item.dart';
import 'dart:async';
import 'dart:ui' as ui;
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:spotify/spotify.dart' as spotifyPackage;
import 'package:image/image.dart' as img;

class Home extends StatefulWidget {
  const Home({
    Key? key,
  }) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  String channelTitle = "";
  String songName = "";
  Uint8List songImage = Uint8List(0);
  String songId = "";
  final audioPlayer = AudioPlayer();
  bool isPlaying = false;
  Duration duration = Duration.zero;
  Duration postion = Duration.zero;
  List<Widget> titles = List.empty();
  late List<VideoItem> videoList;
  final SearchController mySearchController = SearchController();
  bool isDownloaded = false;
  bool isFavorited = false;
  late VideoItem currentSongVideoItem;
  bool _offlineMode = false;
  bool _darkMode = true;
  bool isLoadingFavorite = false;
  bool isLoadingDownload = false;
  bool isLoadingNext = false;
  bool isLoadingPrevious = false;
  bool isLoadingSong = false;
  bool isSongPlaying = false;
  String? currentFolder;
  bool isPlayingFromPlaylist = false;
  List<String> previousSongRecommendationIds = List.empty(growable: true);
  Map<String, String>? folderSongsInformationMap;
  int _nextMediaId = 0;
  final rapidApiKey = dotenv.env['RAPID_API_KEY']!;
  final spotifyClientId = dotenv.env['SPOTIFY_CLIENT_ID']!;
  final spotifyClientSecret = dotenv.env['SPOTIFY_CLIENT_SECRET']!;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    createDirectoryInExternalStorage();

    SharedPreferences.getInstance().then((prefs) {
      setState(() {
        _offlineMode = prefs.getBool('offlineMode') ?? false;
        _darkMode = prefs.getBool('darkMode') ?? true;
      });
    });

    audioPlayer.playerStateStream.listen((playerState) {
      setState(() {
        isPlaying = playerState.playing;
        if (playerState.processingState == ProcessingState.completed) {
          postion = duration;
        }
      });
    });

    audioPlayer.durationStream.listen((newDuration) {
      setState(() {
        duration = newDuration ?? Duration.zero;
      });
    });

    audioPlayer.positionStream.listen((newPosition) {
      setState(() {
        postion = newPosition;
      });
    });

    audioPlayer.positionStream.listen((event) {
      if (event.inSeconds == duration.inSeconds) {
        audioPlayer.stop();
        nextSong();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    audioPlayer.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      audioPlayer.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              AppLocalizations.of(context)!.appName,
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge!.color,
                  fontWeight: FontWeight.bold),
            ),
          ),
          automaticallyImplyLeading: false,
          elevation: 0,
          actions: [
            IconButton(
              onPressed: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (BuildContext context) {
                      return appSettings.Settings();
                    },
                  ),
                );
                if (result != null) {
                  if (result == 'logout') {
                    audioPlayer.stop();
                    final SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    await prefs.remove('username');
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const Login()),
                    );
                  }
                }
                setState(() {
                  SharedPreferences.getInstance().then((prefs) {
                    setState(() {
                      _offlineMode = prefs.getBool('offlineMode') ?? false;
                      _darkMode = prefs.getBool('darkMode') ?? true;
                    });
                  });
                });
              },
              icon: Padding(
                padding: const EdgeInsets.only(right: 5.0),
                child: Icon(
                  Icons.settings_rounded,
                  color: Theme.of(context).textTheme.bodyLarge!.color,
                ),
              ),
            ),
          ],
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              children: [
                Visibility(
                  visible: !_offlineMode,
                  child: SearchAnchor(
                    searchController: mySearchController,
                    isFullScreen: false,
                    viewBackgroundColor:
                        Theme.of(context).scaffoldBackgroundColor,
                    viewSide: BorderSide(
                        color: Theme.of(context).textTheme.bodyLarge!.color!,
                        width: 2.5),
                    viewLeading: BackButton(
                      color: Theme.of(context).textTheme.bodyLarge!.color,
                    ),
                    viewConstraints:
                        const BoxConstraints(maxHeight: 373, minHeight: 100),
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
                          if (await (Connectivity().checkConnectivity()) !=
                              ConnectivityResult.none) {
                            updateList(mySearchController.text);
                            mySearchController.closeView(null);
                            await Future.delayed(
                              const Duration(milliseconds: 1500),
                            );
                            mySearchController.openView();
                          } else {
                            showPopup(
                                context,
                                AppLocalizations.of(context)!
                                    .noInternetConnectionError);
                          }
                        },
                      ),
                    ],
                    dividerColor: Theme.of(context).textTheme.bodyLarge!.color,
                    builder: (context, controller) {
                      return SearchBar(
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
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color!,
                              width: 2.5),
                        ),
                        controller: controller,
                        padding: const MaterialStatePropertyAll<EdgeInsets>(
                            EdgeInsets.symmetric(horizontal: 16.0)),
                        onTap: () async {
                          if (await (Connectivity().checkConnectivity()) !=
                              ConnectivityResult.none) {
                            controller.openView();
                          } else {
                            showPopup(
                                context,
                                AppLocalizations.of(context)!
                                    .noInternetConnectionError);
                          }
                        },
                        onChanged: (_) async {
                          if (await (Connectivity().checkConnectivity()) !=
                              ConnectivityResult.none) {
                            controller.openView();
                          } else {
                            showPopup(
                                context,
                                AppLocalizations.of(context)!
                                    .noInternetConnectionError);
                          }
                        },
                        onSubmitted: (_) async {
                          if (await (Connectivity().checkConnectivity()) !=
                              ConnectivityResult.none) {
                            updateList(mySearchController.text);
                            mySearchController.closeView(null);
                            await Future.delayed(
                              const Duration(milliseconds: 1500),
                            );
                            mySearchController.openView();
                          } else {
                            showPopup(
                                context,
                                AppLocalizations.of(context)!
                                    .noInternetConnectionError);
                          }
                        },
                        leading: Icon(
                          Icons.search,
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                        ),
                      );
                    },
                    suggestionsBuilder: (context, controller) {
                      return titles;
                    },
                  ),
                ),
                const SizedBox(
                  height: 50,
                ),
                Visibility(
                  visible: (isLoadingSong == true && isSongPlaying == false),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 230),
                    child: SizedBox(
                      width: 100,
                      height: 100,
                      child: CircularProgressIndicator(
                        strokeWidth: 5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).textTheme.bodyLarge!.color!,
                        ),
                      ),
                    ),
                  ),
                ),
                songImage.isEmpty
                    ? const SizedBox.shrink()
                    : AspectRatio(
                        aspectRatio: 1.55,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color!,
                              width: 2.5,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: songImage.isEmpty
                              ? null
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(7),
                                  child: songImage.isNotEmpty
                                      ? Image.memory(
                                          songImage,
                                          fit: BoxFit.cover,
                                        )
                                      : Icon(
                                          Icons.question_mark,
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyLarge!
                                              .color,
                                          size: 250,
                                        ),
                                ),
                        ),
                      ),
                const SizedBox(
                  height: 25,
                ),
                Text(
                  textAlign: TextAlign.center,
                  songName,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                Stack(
                  children: [
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Text(
                        channelTitle,
                        style: TextStyle(
                            fontSize: 14,
                            color:
                                Theme.of(context).textTheme.bodyLarge!.color),
                      ),
                    ),
                    Align(
                      alignment: Alignment.topRight,
                      child: Visibility(
                        visible:
                            ((songName == '') || _offlineMode) ? false : true,
                        child: IconButton(
                          icon: Icon(
                            Icons.add_circle_outline_rounded,
                            color: Theme.of(context).textTheme.bodyLarge!.color,
                          ),
                          iconSize: 35,
                          onPressed: () async {
                            if (await (Connectivity().checkConnectivity()) !=
                                ConnectivityResult.none) {
                              addSongToPlaylist(songId);
                            } else {
                              showPopup(
                                  context,
                                  AppLocalizations.of(context)!
                                      .noInternetConnectionError);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                Visibility(
                  visible: (duration == Duration.zero) ? false : true,
                  child: Slider(
                    min: 0,
                    max: duration.inSeconds.toDouble(),
                    value: postion.inSeconds.toDouble(),
                    onChanged: (value) async {
                      final position = Duration(seconds: value.toInt());
                      await audioPlayer.seek(position);
                    },
                  ),
                ),
                Visibility(
                  visible: (duration == Duration.zero) ? false : true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatTime(postion),
                          style: TextStyle(
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color),
                        ),
                        Text(
                          formatTime(duration),
                          style: TextStyle(
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 17,
                ),
                Visibility(
                  visible: (duration == Duration.zero) ? false : true,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Visibility(
                        visible: !_offlineMode,
                        child: isLoadingDownload
                            ? Padding(
                                padding: const EdgeInsets.only(
                                    left: 9.0, right: 9.0),
                                child: SizedBox(
                                  width: 35,
                                  height: 35,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 4,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Theme.of(context)
                                          .textTheme
                                          .bodyLarge!
                                          .color!,
                                    ),
                                  ),
                                ),
                              )
                            : IconButton(
                                icon: Icon(
                                  isDownloaded
                                      ? Icons.download_done_rounded
                                      : Icons.download_rounded,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .color,
                                ),
                                iconSize: 37,
                                onPressed: () async {
                                  if (await (Connectivity()
                                          .checkConnectivity()) !=
                                      ConnectivityResult.none) {
                                    await changeSongDownloaded(songId);
                                  } else {
                                    showPopup(
                                        context,
                                        AppLocalizations.of(context)!
                                            .noInternetConnectionError);
                                  }
                                },
                              ),
                      ),
                      isLoadingPrevious
                          ? Padding(
                              padding: const EdgeInsets.only(
                                  left: 10.0, right: 11.0),
                              child: SizedBox(
                                width: 35,
                                height: 35,
                                child: CircularProgressIndicator(
                                  strokeWidth: 4,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color!,
                                  ),
                                ),
                              ),
                            )
                          : IconButton(
                              icon: Icon(
                                Icons.skip_previous_rounded,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge!
                                    .color,
                              ),
                              iconSize: 40,
                              onPressed: () async {
                                if (await (Connectivity()
                                            .checkConnectivity()) !=
                                        ConnectivityResult.none ||
                                    currentFolder == "Local files") {
                                  if (isLoadingNext == false) {
                                    await previousSong();
                                  }
                                } else {
                                  showPopup(
                                      context,
                                      AppLocalizations.of(context)!
                                          .noInternetConnectionError);
                                }
                              },
                            ),
                      CircleAvatar(
                        radius: 32,
                        backgroundColor:
                            Theme.of(context).textTheme.bodyLarge!.color,
                        child: CircleAvatar(
                          radius: 28.5,
                          backgroundColor:
                              Theme.of(context).scaffoldBackgroundColor,
                          child: IconButton(
                            icon: Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color,
                            ),
                            iconSize: 40,
                            onPressed: () async {
                              if (isPlaying) {
                                await audioPlayer.pause();
                              } else {
                                await audioPlayer.play();
                              }
                            },
                          ),
                        ),
                      ),
                      isLoadingNext
                          ? Padding(
                              padding: const EdgeInsets.only(
                                  left: 10.0, right: 11.0),
                              child: SizedBox(
                                width: 35,
                                height: 35,
                                child: CircularProgressIndicator(
                                  strokeWidth: 4,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Theme.of(context)
                                        .textTheme
                                        .bodyLarge!
                                        .color!,
                                  ),
                                ),
                              ),
                            )
                          : IconButton(
                              icon: Icon(
                                Icons.skip_next_rounded,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge!
                                    .color,
                              ),
                              iconSize: 40,
                              onPressed: () async {
                                if (await (Connectivity()
                                            .checkConnectivity()) !=
                                        ConnectivityResult.none ||
                                    currentFolder == "Local files") {
                                  if (isLoadingPrevious == false) {
                                    await nextSong();
                                  }
                                } else {
                                  showPopup(
                                      context,
                                      AppLocalizations.of(context)!
                                          .noInternetConnectionError);
                                }
                              },
                            ),
                      Visibility(
                        visible: !_offlineMode,
                        child: isLoadingFavorite
                            ? Padding(
                                padding: const EdgeInsets.only(
                                    left: 9.0, right: 9.0),
                                child: SizedBox(
                                  width: 35,
                                  height: 35,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 4,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Theme.of(context)
                                          .textTheme
                                          .bodyLarge!
                                          .color!,
                                    ),
                                  ),
                                ),
                              )
                            : IconButton(
                                icon: Icon(
                                  isFavorited
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_outline_rounded,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .color,
                                ),
                                iconSize: 37,
                                onPressed: () async {
                                  if (await (Connectivity()
                                          .checkConnectivity()) !=
                                      ConnectivityResult.none) {
                                    setState(() {
                                      isLoadingFavorite = true;
                                    });
                                    await changeSongFavorite(songId, songName);
                                    setState(() {
                                      isLoadingFavorite = false;
                                    });
                                  } else {
                                    showPopup(
                                        context,
                                        AppLocalizations.of(context)!
                                            .noInternetConnectionError);
                                  }
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
            onDestinationSelected: (index) async {
              if (index == 1) {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (BuildContext context) {
                      return Library();
                    },
                  ),
                );
                if (result != null) {
                  setState(() {
                    isLoadingNext = true;
                  });
                  previousSongRecommendationIds.clear();
                  var resultSongId = result['songId'];
                  currentFolder = result['folderName'];
                  await loadPlaylistSongsInformation(result['folderName']);
                  await findAndPlaySong(resultSongId);
                  setState(() {
                    isLoadingNext = false;
                  });
                }
              }
            },
          ),
        ),
      ),
    );
  }

  Future<void> setAudio(String filePath, String songId) async {
    await audioPlayer.stop();
    final metadata = await MetadataGod.readMetadata(file: filePath);
    final appPath = await getAppPath();
    final tempFileImage = File('$appPath/$songId.jpg');
    await tempFileImage.writeAsBytes(metadata.picture?.data ?? Uint8List(0));
    final tempFileAudioBytes = await File('$appPath/$songId.mp3').readAsBytes();

    final mediaItem = MediaItem(
        id: '${_nextMediaId++}',
        title: metadata.title ?? "Unknown Title",
        artUri: Uri.file(tempFileImage.path),
        artist: metadata.artist ?? "Unknown Artist");

    await audioPlayer
        .setAudioSource(MyJABytesSource(tempFileAudioBytes, tag: mediaItem));
    audioPlayer.play();
    deleteFile(tempFileImage.path);
  }

  Future<void> deleteFile(String path) async {
    final tempFileImage = File(path);
    await Future.delayed(const Duration(milliseconds: 1000));
    tempFileImage.delete();
  }

  String formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));

    return [
      if (duration.inHours > 0) hours,
      minutes,
      seconds,
    ].join(':');
  }

  Future<void> updateList(String query) async {
    videoList = await fetchVideos(query);
    setState(() {
      titles = videoList.map((video) {
        return Container(
          height: 62,
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: ListTile(
            title: Text(video.title),
            textColor: Theme.of(context).textTheme.bodyLarge!.color,
            style: ListTileStyle.drawer,
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(5.0),
              child: Image.network(
                video.thumbnailDefaultUrl,
                height: 50,
              ),
            ),
            onTap: () async {
              setState(() {
                isLoadingNext = true;
              });
              previousSongRecommendationIds.clear();
              isPlayingFromPlaylist = false;
              mySearchController.closeView('');
              String title = video.title;
              String titleNoColon = title;
              titleNoColon = titleNoColon.replaceAll(": ", " ");
              titleNoColon = titleNoColon.replaceAll(":", " ");
              await findAndPlaySong(video.videoId);
              setState(() {
                isLoadingNext = false;
              });
            },
          ),
        );
      }).toList();
    });
  }

  Future<String> fetchAudioLink(String? title, String? id) async {
    if (title != null) {
      List<VideoItem> items = videoList;
      for (var item in items) {
        if (item.title == title) {
          id = item.videoId;
          break;
        }
      }
    }
    final uri = "https://youtube-mp36.p.rapidapi.com/dl?id=$id";
    Map<String, String> headers = {
      'X-RapidAPI-Key': rapidApiKey,
      'X-RapidAPI-Host': 'youtube-mp36.p.rapidapi.com'
    };
    final response = await http.get(Uri.parse(uri), headers: headers);
    if (response.statusCode == 200) {
      Map<String, dynamic> data = json.decode(response.body);
      return data["link"];
    } else {
      throw Exception('Failed to load videos');
    }
  }

  Future<String> fetchAudioLinkFromId(String? id) async {
    final uri = "https://youtube-mp36.p.rapidapi.com/dl?id=$id";
    Map<String, String> headers = {
      'X-RapidAPI-Key': rapidApiKey,
      'X-RapidAPI-Host': 'youtube-mp36.p.rapidapi.com'
    };
    final response = await http.get(Uri.parse(uri), headers: headers);
    if (response.statusCode == 200) {
      Map<String, dynamic> data = json.decode(response.body);
      return data["link"];
    } else {
      throw Exception('Failed to load videos');
    }
  }

  Future<String> getAppPath() async {
    Directory? externalDir = await getExternalStorageDirectory();
    String directoryName = "musicapp";
    if (externalDir != null) {
      return "${externalDir.path}/$directoryName/";
    } else {
      throw Exception('Failed to load app directory');
    }
  }

  Future<void> createDirectoryInExternalStorage() async {
    if (Platform.isAndroid || Platform.isIOS) {
      String appPath = await getAppPath();

      if (!await Directory(appPath).exists()) {
        await Directory(appPath).create(recursive: true);
      }
    }
  }

  Future<void> downloadFile(String url, VideoItem videoItem) async {
    String appPath = await getAppPath();

    final taskId = await FlutterDownloader.enqueue(
      showNotification: true,
      url: url,
      savedDir: appPath,
      fileName: "${videoItem.videoId}.mp3",
    );

    bool downloadComplete = false;
    while (downloadComplete == false) {
      final tasks = await FlutterDownloader.loadTasks();
      for (var task in tasks!) {
        if (task.taskId == taskId) {
          if (task.status == DownloadTaskStatus.complete) {
            downloadComplete = true;
            break;
          } else {}
        }
      }
      await Future.delayed(const Duration(milliseconds: 200));
    }

    Uint8List imageData = await _fetchImageData(videoItem.thumbnailDefaultUrl);
    await MetadataGod.writeMetadata(
      file: "$appPath${videoItem.videoId}.mp3",
      metadata: Metadata(
        title: videoItem.title,
        artist: videoItem.channelTitle,
        albumArtist: videoItem.channelTitle,
        picture: Picture(
          data: imageData,
          mimeType: 'image/jpg',
        ),
      ),
    );
  }

  Future<bool> saveSongLocally(String id) async {
    if (await checkFirebaseStorageFileExists(id)) {
      final storageRef = FirebaseStorage.instance.ref();
      final songRef = storageRef.child("$id.mp3");
      try {
        final Uint8List? data = await songRef.getData(1000000000000);
        var appPath = await getAppPath();
        File localSong = File('$appPath/$id.mp3');
        await localSong.writeAsBytes(data!);
        return true;
      } catch (e) {
        print("error trying to get the song from storage $e");
        return false;
      }
    } else {
      try {
        var video = await fetchVideoById(id);
        if (video != null) {
          String audioLink = await fetchAudioLinkFromId(id);
          downloadFile(audioLink, video);
          return true;
        }
        return false;
      } catch (e) {
        print("error trying to download song $e");
        return false;
      }
    }
  }

  Future<Uint8List> _fetchImageData(String imageUrl) async {
    final response = await http.get(Uri.parse(imageUrl));
    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw Exception('Failed to load image');
    }
  }

  Future<bool> uploadFile(String videoId) async {
    String appPath = await getAppPath();
    File file = File("$appPath/$videoId.mp3");
    Reference storageRef = FirebaseStorage.instance.ref().child("$videoId.mp3");
    UploadTask uploadTask = storageRef.putFile(file);
    uploadTask.whenComplete(() {
      storageRef.getDownloadURL().then((fileUrl) {
        return true;
      });
      // ignore: body_might_complete_normally_catch_error
    }).catchError((error) {
      print("File upload failed: $error");
    });
    return false;
  }

  Future<bool> checkFirebaseStorageFileExists(String id) async {
    try {
      Reference storageRef = FirebaseStorage.instance.ref().child("$id.mp3");
      await storageRef.getMetadata();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> pictureToFile(ui.Picture picture, String fileName) async {
    ui.Image image = await picture.toImage(500, 500);

    ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    if (byteData != null) {
      Uint8List pngBytes = byteData.buffer.asUint8List();

      Directory directory = await getApplicationDocumentsDirectory();
      String filePath = '${directory.path}/$fileName.png';

      File imgFile = File(filePath);
      await imgFile.writeAsBytes(pngBytes);
    }
  }

  Future<void> changeSongFavorite(
      String currentSongId, String currentSongName) async {
    setState(() {
      isLoadingFavorite = true;
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var username = prefs.getString('username');
    var result = await FirebaseFirestore.instance
        .collection('users')
        .doc(username)
        .collection('playlists')
        .doc('Favorites')
        .get();
    if (result.data()!.keys.contains(currentSongId)) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(username)
          .collection('playlists')
          .doc('Favorites')
          .update({currentSongId: FieldValue.delete()});
      setState(() {
        isFavorited = false;
      });
    } else {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(username)
          .collection('playlists')
          .doc('Favorites')
          .set({currentSongId: currentSongName}, SetOptions(merge: true));
      setState(() {
        isFavorited = true;
      });
    }
    setState(() {
      isLoadingFavorite = false;
    });
  }

  checkSongFavorited(String currentSongId) async {
    bool isFavoritedLocal = false;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var username = prefs.getString('username');
    DocumentSnapshot document = await FirebaseFirestore.instance
        .collection('users')
        .doc(username)
        .collection('playlists')
        .doc('Favorites')
        .get();
    if (document.exists) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      if (data.containsKey(currentSongId)) {
        isFavoritedLocal = true;
      } else {
        isFavoritedLocal = false;
      }
    } else {
      isFavoritedLocal = false;
    }
    setState(() {
      isFavorited = isFavoritedLocal;
    });
  }

  checkSongDownloaded(String currentSongId) async {
    bool isDownloadedLocal = false;
    String appPath = await getAppPath();
    File file = File("$appPath$currentSongId.mp3");
    isDownloadedLocal = await file.exists();
    setState(() {
      isDownloaded = isDownloadedLocal;
    });
  }

  Future<void> changeSongDownloaded(String currentSongId) async {
    bool isDownloadedLocal = false;
    String appPath = await getAppPath();
    File file = File("$appPath$currentSongId.mp3");
    isDownloadedLocal = await file.exists();
    if (await showConfirmationDialog(context, isDownloadedLocal)) {
      setState(() {
        isLoadingDownload = true;
      });
      if (isDownloadedLocal) {
        await file.delete();
        setState(() {
          isDownloaded = false;
        });
      } else {
        if (await saveSongLocally(currentSongId)) {
          setState(() {
            isDownloaded = true;
          });
        }
      }
    }
    setState(() {
      isLoadingDownload = false;
    });
  }

  Future<void> saveMp3ToTemporaryDirectory(
      Uint8List fileBytes, String fileName) async {
    String appPath = await getAppPath();

    File tempFile = File('$appPath/$fileName');

    await tempFile.writeAsBytes(fileBytes);
  }

  Future<bool> downloadFileTemporarily(String url, VideoItem videoItem) async {
    try {
      String appPath = await getAppPath();

      final taskId = await FlutterDownloader.enqueue(
        showNotification: false,
        url: url,
        savedDir: appPath,
        fileName: "${videoItem.videoId}.mp3",
      );

      bool downloadComplete = false;
      while (downloadComplete == false) {
        final tasks = await FlutterDownloader.loadTasks();
        for (var task in tasks!) {
          if (task.taskId == taskId) {
            if (task.status == DownloadTaskStatus.complete) {
              downloadComplete = true;
              break;
            } else {}
          }
        }
        await Future.delayed(const Duration(milliseconds: 200));
      }

      Uint8List imageData =
          await _fetchImageData(videoItem.thumbnailDefaultUrl);
      await MetadataGod.writeMetadata(
        file: "$appPath/${videoItem.videoId}.mp3",
        metadata: Metadata(
          title: videoItem.title,
          artist: videoItem.channelTitle,
          albumArtist: videoItem.channelTitle,
          picture: Picture(
            data: imageData,
            mimeType: 'image/jpg',
          ),
        ),
      );
    } catch (e) {
      print("Error downloading file temporarily: $e");
      return true;
    }

    return true;
  }

  Future<bool> showConfirmationDialog(
      BuildContext context, bool isDownloaded) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          title: Text('Confirm Action',
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge!.color)),
          content: isDownloaded
              ? Text(AppLocalizations.of(context)!.removeLocalSongConfirmation,
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge!.color))
              : Text(AppLocalizations.of(context)!.addLocalSongConfirmation,
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge!.color)),
          actions: <Widget>[
            TextButton(
              child: Text(AppLocalizations.of(context)!.no,
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge!.color)),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: Text(AppLocalizations.of(context)!.yes,
                  style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge!.color)),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<Map<String, Map<String, String>>> loadPlaylists() async {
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
    playlists.remove('Favorites');
    return playlists;
  }

  Future<void> addSongToPlaylist(String songId) async {
    var playlists = await loadPlaylists();
    var futurePlaylistsListTile =
        playlists.keys.map((String playlistName) async {
      return ListTile(
        title: Text(
          playlistName,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
        ),
        trailing: IconButton(
          icon: await isSongInPlaylist(songId, playlistName)
              ? Icon(Icons.remove_rounded,
                  color: Theme.of(context).textTheme.bodyLarge!.color)
              : Icon(Icons.add_rounded,
                  color: Theme.of(context).textTheme.bodyLarge!.color),
          iconSize: 20,
          onPressed: () async {
            final SharedPreferences prefs =
                await SharedPreferences.getInstance();
            var username = prefs.getString('username');
            var currentSongsInPlaylist = await FirebaseFirestore.instance
                .collection('users')
                .doc(username)
                .collection('playlists')
                .doc(playlistName)
                .get();
            if (currentSongsInPlaylist.data()!.keys.contains(songId)) {
              try {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(username)
                    .collection('playlists')
                    .doc(playlistName)
                    .update({
                  songId: FieldValue.delete(),
                });
              } catch (e) {
                print('Error removing song: $e');
              }
            } else {
              try {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(username)
                    .collection('playlists')
                    .doc(playlistName)
                    .update({
                  songId: songName,
                });
              } catch (e) {
                print('Error adding song: $e');
              }
            }
            Navigator.pop(context);
          },
        ),
        onTap: () async {
          final SharedPreferences prefs = await SharedPreferences.getInstance();
          var username = prefs.getString('username');
          var currentSongsInPlaylist = await FirebaseFirestore.instance
              .collection('users')
              .doc(username)
              .collection('playlists')
              .doc(playlistName)
              .get();
          if (currentSongsInPlaylist.data()!.keys.contains(songId)) {
            try {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(username)
                  .collection('playlists')
                  .doc(playlistName)
                  .update({
                songId: FieldValue.delete(),
              });
            } catch (e) {
              print('Error removing song: $e');
            }
          } else {
            try {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(username)
                  .collection('playlists')
                  .doc(playlistName)
                  .update({
                songId: songName,
              });
            } catch (e) {
              print('Error adding song: $e');
            }
          }
          Navigator.pop(context);
        },
      );
    }).toList();
    var playlistsListTile = await Future.wait(futurePlaylistsListTile);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          title: Text(AppLocalizations.of(context)!.selectPlaylist,
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge!.color)),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(shrinkWrap: true, children: playlistsListTile),
          ),
        );
      },
    );
  }

  Future<bool> isSongInPlaylist(String songId, String playlistName) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var username = prefs.getString('username');
    var currentSongsInPlaylist = await FirebaseFirestore.instance
        .collection('users')
        .doc(username)
        .collection('playlists')
        .doc(playlistName)
        .get();
    if (currentSongsInPlaylist.data()!.keys.contains(songId)) {
      return true;
    } else {
      return false;
    }
  }

  Future<void> loadPlaylistSongsInformation(String folderName) async {
    Map<String, String> folderSongsInformationMapLocal = {};
    if (folderName == 'Local files') {
      folderSongsInformationMapLocal = await getLocalSongs();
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
          folderSongsInformationMapLocal = Map<String, String>.from(
              documentSnapshot.data() as Map<dynamic, dynamic>);
        } else {
          print('Document does not exist on the database');
        }
      });
    }
    setState(() {
      folderSongsInformationMap = folderSongsInformationMapLocal;
      isPlayingFromPlaylist = true;
    });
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
            .replaceAll("File: '$appPath", '')
            .replaceAll(".mp3'", '')] = metadataTitle ?? "Unknown title";
      }
    }
    return songNames;
  }

  Future<void> nextSong() async {
    setState(() {
      isLoadingNext = true;
    });
    if (isPlayingFromPlaylist) {
      if (folderSongsInformationMap!.isNotEmpty) {
        var keys = folderSongsInformationMap!.keys.toList();
        int currentIndex = keys.indexOf(songId);
        if (currentIndex < keys.length - 1) {
          String nextSongId = keys[currentIndex + 1];
          await findAndPlaySong(nextSongId);
        }
      }
    } else {
      if (previousSongRecommendationIds.length > 1 &&
          songId != previousSongRecommendationIds.last) {
        var nextSongId = previousSongRecommendationIds[
            previousSongRecommendationIds.indexOf(songId) + 1];
        await findAndPlaySong(nextSongId);
      } else if (_offlineMode == false) {
        String currentSongSpotifyId = '';
        String nextSongName = '';
        final credentials = spotifyPackage.SpotifyApiCredentials(
            spotifyClientId, spotifyClientSecret);
        final spotify = spotifyPackage.SpotifyApi(credentials);
        var searchResult = await spotify.search.get(songName).first(1);
        for (var pages in searchResult) {
          if (pages.items == null) {
            print('Empty items');
          }
          for (var item in pages.items!) {
            if (item is spotifyPackage.Track) {
              currentSongSpotifyId = item.id!;
            }
          }
        }
        if (currentSongSpotifyId.isNotEmpty) {
          var recommendationResult = await spotify.recommendations.get(
              seedTracks: [currentSongSpotifyId],
              seedArtists: [],
              seedGenres: [],
              limit: 1);
          nextSongName =
              "${recommendationResult.tracks![0].artists![0].name!} ${recommendationResult.tracks![0].name!}";
          videoList = await fetchVideos(nextSongName);
          VideoItem video = videoList[0];
          previousSongRecommendationIds.add(video.videoId);
          String title = video.title;
          String titleNoColon = title;
          titleNoColon = titleNoColon.replaceAll(": ", " ");
          titleNoColon = titleNoColon.replaceAll(":", " ");
          await findAndPlaySong(video.videoId);
        }
      }
    }
    setState(() {
      isLoadingNext = false;
    });
  }

  Future<void> previousSong() async {
    setState(() {
      isLoadingPrevious = true;
    });
    if (isPlayingFromPlaylist) {
      if (folderSongsInformationMap!.isNotEmpty) {
        var keys = folderSongsInformationMap!.keys.toList();
        int currentIndex = keys.indexOf(songId);
        if (currentIndex > 0) {
          String previousSongId = keys[currentIndex - 1];
          await findAndPlaySong(previousSongId);
        }
      }
    } else if (_offlineMode == false) {
      if (previousSongRecommendationIds.isNotEmpty &&
          previousSongRecommendationIds.indexOf(songId) > 0) {
        String previousSongId = previousSongRecommendationIds[
            previousSongRecommendationIds.indexOf(songId) - 1];
        await findAndPlaySong(previousSongId);
      }
    }
    setState(() {
      isLoadingPrevious = false;
    });
  }

  Future<void> findAndPlaySong(String desiredSongId) async {
    setState(() {
      isLoadingSong = true;
    });
    String appPath = await getAppPath();
    File file = File("$appPath$desiredSongId.mp3");
    if (await file.exists()) {
      Metadata songMetadata =
          await MetadataGod.readMetadata(file: "$appPath$desiredSongId.mp3");
      String? metadataArtist = songMetadata.artist;
      String? metadataTitle = songMetadata.title;
      Uint8List? metadataImage = songMetadata.picture?.data;
      await setAudio("$appPath$desiredSongId.mp3", desiredSongId);
      setState(() {
        isSongPlaying = true;
        isLoadingNext = false;
        checkSongDownloaded(desiredSongId);
        checkSongFavorited(desiredSongId);
        songId = desiredSongId;
        postion = Duration.zero;
        songName =
            metadataTitle ?? AppLocalizations.of(context)!.unknownSongTitle;
        channelTitle =
            metadataArtist ?? AppLocalizations.of(context)!.unknownArtist;
        songImage = metadataImage ?? Uint8List(0);
      });
    } else if (_offlineMode == false &&
        await checkFirebaseStorageFileExists(desiredSongId) == true) {
      final storageRef = FirebaseStorage.instance.ref();
      final songRef = storageRef.child("$desiredSongId.mp3");
      try {
        final Uint8List? data = await songRef.getData(10000000000);
        await saveMp3ToTemporaryDirectory(data!, "$desiredSongId.mp3");
        Metadata songMetadata =
            await MetadataGod.readMetadata(file: "$appPath/$desiredSongId.mp3");
        String? metadataArtist = songMetadata.artist;
        String? metadataTitle = songMetadata.title;
        Uint8List? metadataImage = songMetadata.picture?.data;
        File file = File("$appPath$desiredSongId.mp3");
        await file.writeAsBytes(data);
        await setAudio(file.path, desiredSongId);
        setState(() {
          isSongPlaying = true;
          isLoadingNext = false;
          checkSongDownloaded(desiredSongId);
          checkSongFavorited(desiredSongId);
          songId = desiredSongId;
          postion = Duration.zero;
          songName =
              metadataTitle ?? AppLocalizations.of(context)!.unknownSongTitle;
          channelTitle =
              metadataArtist ?? AppLocalizations.of(context)!.unknownArtist;
          songImage = metadataImage ?? Uint8List(0);
        });
        await file.delete();
      } on FirebaseException catch (e) {
        print("error trying to get the song from storage$e");
      }
    } else if (_offlineMode == false) {
      String audioLink = await fetchAudioLinkFromId(desiredSongId);
      var video = await fetchVideoById(desiredSongId);
      if (await downloadFileTemporarily(audioLink, video)) {
        await setAudio("$appPath/$desiredSongId.mp3", desiredSongId);
        Metadata songMetadata =
            await MetadataGod.readMetadata(file: "$appPath/$desiredSongId.mp3");
        String? metadataArtist = songMetadata.artist;
        String? metadataTitle = songMetadata.title;
        Uint8List? metadataImage = songMetadata.picture?.data;
        setState(
          () {
            isSongPlaying = true;
            isLoadingNext = false;
            checkSongDownloaded(desiredSongId);
            checkSongFavorited(desiredSongId);
            songId = desiredSongId;
            FocusManager.instance.primaryFocus?.unfocus();
            postion = Duration.zero;
            songName =
                metadataTitle ?? AppLocalizations.of(context)!.unknownSongTitle;
            channelTitle =
                metadataArtist ?? AppLocalizations.of(context)!.unknownArtist;
            songImage = metadataImage ?? Uint8List(0);
          },
        );
        File file = File("$appPath/$desiredSongId.mp3");
        await file.delete();
      }
    }
    setState(() {
      isLoadingSong = false;
    });
  }
}

class MyJABytesSource extends StreamAudioSource {
  final Uint8List _buffer;
  final dynamic tag;

  MyJABytesSource(this._buffer, {required this.tag}) : super(tag: tag);

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    return StreamAudioResponse(
      sourceLength: _buffer.length,
      contentLength: (end ?? _buffer.length) - (start ?? 0),
      offset: start ?? 0,
      stream: Stream.fromIterable([_buffer.sublist(start ?? 0, end)]),
      contentType: 'audio/mp3',
    );
  }
}
