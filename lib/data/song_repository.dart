import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/song.dart';

const songsAssetPath = 'assets/songs/songs.json';

List<Song> parseSongs(String source) => [
  for (final song in jsonDecode(source) as List<dynamic>)
    Song.fromJson(song as Map<String, dynamic>),
];

Future<List<Song>> loadSongs() async =>
    parseSongs(await rootBundle.loadString(songsAssetPath));
