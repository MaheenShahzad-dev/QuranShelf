import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran/quran.dart' as quran;
import 'package:quran_app/Audio/global_audio_controller.dart';
import 'package:quran_app/Classes/islamic_border.dart';

class JuzzScreen extends StatefulWidget {
  final int index;
  const JuzzScreen({super.key, required this.index});

  @override
  State<JuzzScreen> createState() => _JuzzScreenState();
}

class _JuzzScreenState extends State<JuzzScreen> with WidgetsBindingObserver {
  late AudioPlayer audioPlayer;
  int currentSurahIndex = 0;
  bool isPlaying = false;
  List<int> surahNumberInJuz = [];

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  Widget _buildProgressBar() {
    return StreamBuilder<Duration?>(
      stream: audioPlayer.durationStream,
      builder: (context, snapshot) {
        final duration = snapshot.data ?? Duration.zero;
        return StreamBuilder<Duration>(
          stream: audioPlayer.positionStream,
          builder: (context, snapshot) {
            var position = snapshot.data ?? Duration.zero;
            if (position > duration) position = duration;

            return Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        audioPlayer.stop();
                        GlobalAudioController.isPlayingNotifier.value = false;
                        GlobalAudioController.currentId = null;
                      },
                      icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                    ),
                    Expanded(
                      child: Slider(
                        activeColor: const Color(0xFF672CBC),
                        inactiveColor: const Color(0xFF672CBC).withValues(alpha:0.3),
                        min: 0.0,
                        max: duration.inMilliseconds > 0 ? duration.inMilliseconds.toDouble() : 1.0,
                        value: position.inMilliseconds.toDouble().clamp(0.0, duration.inMilliseconds > 0 ? duration.inMilliseconds.toDouble() : 1.0),
                        onChanged: (value) {
                          audioPlayer.seek(Duration(milliseconds: value.toInt()));
                        },
                      ),
                    ),
                    const SizedBox(width: 20),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatDuration(position), style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
                      Text(_formatDuration(duration), style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    Map<int, List<int>> juzVerses = quran.getSurahAndVersesFromJuz(widget.index);
    surahNumberInJuz = juzVerses.keys.toList();

    if (GlobalAudioController.currentId == widget.index + 1000 && GlobalAudioController.activePlayer != null) {
      audioPlayer = GlobalAudioController.activePlayer!;
      isPlaying = audioPlayer.playing;
      currentSurahIndex = audioPlayer.currentIndex ?? 0;
    } else {
      audioPlayer = AudioPlayer();
      setupJuzAudio();
    }
    listenToPlayerStates();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached || state == AppLifecycleState.hidden) {
      audioPlayer.stop();
      GlobalAudioController.isPlayingNotifier.value = false;
      if (mounted) setState(() => isPlaying = false);
    }
  }

  Future<void> setupJuzAudio() async {
    try {
      await audioPlayer.setAudioSource(ConcatenatingAudioSource(
          children: surahNumberInJuz.map((surahNumber) {
        return AudioSource.uri(
          Uri.parse(quran.getAudioURLBySurah(surahNumber)), tag: quran.getSurahNameArabic(surahNumber),);
      }).toList()));
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void listenToPlayerStates() {
    audioPlayer.currentIndexStream.listen((index) {
      if (index != null && mounted) {
        setState(() => currentSurahIndex = index);
        if (GlobalAudioController.currentId == widget.index + 1000) {
          GlobalAudioController.currentTitle = quran.getSurahNameArabic(surahNumberInJuz[index]);
          GlobalAudioController.isPlayingNotifier.value = !GlobalAudioController.isPlayingNotifier.value;
          GlobalAudioController.isPlayingNotifier.value = !GlobalAudioController.isPlayingNotifier.value;
        }
      }
    });
    audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          if (state.processingState == ProcessingState.completed) {
            isPlaying = false;
            GlobalAudioController.isPlayingNotifier.value = false;
          } else {
            isPlaying = state.playing;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Widget _simpleDivider(Color color) {
    return Row(
      children: [
        Expanded(child: Container(height: 0.8, color: color.withValues(alpha:0.2))),
        const SizedBox(width: 10),
        Icon(Icons.star, size: 10, color: color.withValues(alpha:0.5)),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 0.8, color: color.withValues(alpha:0.2))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryPurple = Color(0xFF672CBC);
    const Color textDark = Colors.black;
    const Color secondaryGrey = Color(0xFF8789A3);
    String currentSurahName = surahNumberInJuz.isNotEmpty
        ? quran.getSurahNameArabic(surahNumberInJuz[currentSurahIndex])
        : "Loading...";

    Map<int, List<int>> juzVerses = quran.getSurahAndVersesFromJuz(widget.index);
    List<Map<String, dynamic>> surahBlocks = [];
    juzVerses.forEach((surahNumber, verseRange) {
      List<String> verses = [];
      bool showBasmala = verseRange[0] == 1 && surahNumber != 1 && surahNumber != 9;
      for (int v = verseRange[0]; v <= verseRange[1]; v++) {
        String verse = quran.getVerse(surahNumber, v, verseEndSymbol: true);
        if (v == 1 && showBasmala) verse = verse.substring(quran.basmala.length).trimLeft();
        verses.add(verse);
      }
      surahBlocks.add({'surahNumber': surahNumber, 'verses': verses, 'showBasmala': showBasmala});
    });

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: secondaryGrey),
        toolbarHeight: 80,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            Text('الجزء ${widget.index}', style: GoogleFonts.amiriQuran(fontSize: 22, color: primaryPurple, fontWeight: FontWeight.bold)),
            Text('Para ${widget.index}', style: GoogleFonts.poppins(fontSize: 13, color: secondaryGrey, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
      bottomNavigationBar: ValueListenableBuilder<bool>(
        valueListenable: GlobalAudioController.isPlayingNotifier,
        builder: (context, isVisible, _) {
          bool isThisJuzzActive = isVisible && GlobalAudioController.currentId == widget.index + 1000;
          return Container(
            height: isThisJuzzActive ? 155 : 85,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 10, offset: const Offset(0, -2))],
            ),
            child: Column(
              children: [
                if (isThisJuzzActive) _buildProgressBar(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("NOW PLAYING", style: GoogleFonts.poppins(color: secondaryGrey, fontSize: 10, fontWeight: FontWeight.bold)),
                            Text(currentSurahName, style: GoogleFonts.amiriQuran(color: textDark, fontWeight: FontWeight.bold, fontSize: 18)),
                          ],
                        ),
                      ),
                      IconButton(icon: const Icon(Icons.skip_previous, color: primaryPurple), onPressed: () => audioPlayer.seekToPrevious()),
                      IconButton(
                        iconSize: 45,
                        icon: Icon(isPlaying ? Icons.pause_circle : Icons.play_circle, color: primaryPurple),
                        onPressed: () async {
                          if (GlobalAudioController.currentId != widget.index + 1000) {
                            await GlobalAudioController.activePlayer?.stop();
                            GlobalAudioController.activePlayer = audioPlayer;
                            GlobalAudioController.currentId = widget.index + 1000;
                          }
                          if (isPlaying) {
                            await audioPlayer.pause();
                          } else {
                            if (audioPlayer.processingState == ProcessingState.idle || audioPlayer.processingState == ProcessingState.completed) {
                              await setupJuzAudio();
                              if (audioPlayer.processingState == ProcessingState.completed) await audioPlayer.seek(Duration.zero, index: 0);
                            }
                            GlobalAudioController.currentTitle = quran.getSurahNameArabic(surahNumberInJuz[currentSurahIndex]);
                            GlobalAudioController.isPlayingNotifier.value = true;
                            await audioPlayer.play();
                          }
                        },
                      ),
                      IconButton(icon: const Icon(Icons.skip_next, color: primaryPurple), onPressed: () => audioPlayer.seekToNext()),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: CustomPaint(
          painter: IslamicBorderPainter(),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(30, 32, 30, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${surahBlocks.length} سورتیں', textDirection: TextDirection.rtl, style: GoogleFonts.amiriQuran(fontSize: 14, color: secondaryGrey, fontWeight: FontWeight.bold)),
                    Text('جزء ${widget.index}', textDirection: TextDirection.rtl, style: GoogleFonts.amiriQuran(fontSize: 14, color: secondaryGrey, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                _simpleDivider(secondaryGrey),
                const SizedBox(height: 20),
                ...surahBlocks.map((block) {
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(children: [
                          Text(quran.getSurahNameArabic(block['surahNumber']), style: GoogleFonts.amiriQuran(fontSize: 22, color: const Color(0xFF240F4F), fontWeight: FontWeight.bold)),
                          Text(quran.getSurahNameEnglish(block['surahNumber']), style: GoogleFonts.poppins(fontSize: 12, color: secondaryGrey)),
                        ]),
                      ),
                      Text(block['verses'].join(' '), textAlign: TextAlign.justify, textDirection: TextDirection.rtl, style: GoogleFonts.amiriQuran(fontSize: 22, fontWeight: FontWeight.bold, height: 2.1, color: textDark)),
                      const SizedBox(height: 20),
                      _simpleDivider(secondaryGrey),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
