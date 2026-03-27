import 'package:just_audio/just_audio.dart';
import 'package:flutter/material.dart';

class GlobalAudioController {
  static AudioPlayer? activePlayer;
  static String currentTitle = "";
  static int? currentId;
  static ValueNotifier<bool> isPlayingNotifier = ValueNotifier(false);
   static void seek(Duration position) {
    activePlayer?.seek(position);
  }
}

