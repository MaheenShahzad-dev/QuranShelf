import 'package:flutter/material.dart';
import 'package:asmaulhusna/asmaulhusna.dart' as asma_ul_husna;
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran_app/Audio/global_audio_controller.dart';
import 'package:quran_app/Classes/name_card.dart';

class Asmaulhusna extends StatefulWidget {
  const Asmaulhusna({super.key});

  @override
  State<Asmaulhusna> createState() => _AsmaulhusnaState();
}

class _AsmaulhusnaState extends State<Asmaulhusna> with WidgetsBindingObserver {
  late AudioPlayer audioplayer;
  IconData playpausebutton = Icons.play_circle;
  bool isplaying = false;

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  Widget _buildProgressBar() {
    return StreamBuilder<Duration?>(
      stream: audioplayer.durationStream,
      builder: (context, snapshot) {
        final duration = snapshot.data ?? Duration.zero;
        return StreamBuilder<Duration>(
          stream: audioplayer.positionStream,
          builder: (context, snapshot) {
            var position = snapshot.data ?? Duration.zero;
            if (position > duration) position = duration;

            return Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        audioplayer.stop();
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
                          audioplayer.seek(Duration(milliseconds: value.toInt()));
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

  Future<void> loadAudio() async {
    try {
      await audioplayer.setAsset('assets/Allah-names.mp3', tag: 'أسماء الله الحسنى');
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    if (GlobalAudioController.currentId == 999 && GlobalAudioController.activePlayer != null) {
      audioplayer = GlobalAudioController.activePlayer!;
      isplaying = audioplayer.playing;
      playpausebutton = isplaying ? Icons.pause_circle : Icons.play_circle_fill;
    } else {
      audioplayer = AudioPlayer();
      loadAudio();
    }

    audioplayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          if (state.processingState == ProcessingState.completed) {
            isplaying = false;
            playpausebutton = Icons.play_circle_fill;
            GlobalAudioController.isPlayingNotifier.value = false;
          } else {
            isplaying = state.playing;
            playpausebutton = isplaying ? Icons.pause_circle : Icons.play_circle_fill;
          }
        });
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached || state == AppLifecycleState.hidden) {
      audioplayer.stop();
      GlobalAudioController.isPlayingNotifier.value = false;
      if (mounted) setState(() => isplaying = false);
    }
  }

  Future<void> toggleAudioPlayer() async {
    try {
      if (GlobalAudioController.currentId != 999) {
        GlobalAudioController.isPlayingNotifier.value = false;
        await GlobalAudioController.activePlayer?.stop();
        GlobalAudioController.activePlayer = audioplayer;
        GlobalAudioController.currentId = 999;
      }

      if (isplaying) {
        await audioplayer.pause();
      } else {
        if (audioplayer.processingState == ProcessingState.completed) {
          await audioplayer.seek(Duration.zero);
        }
        GlobalAudioController.isPlayingNotifier.value = true;
        await audioplayer.play();
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  int getCrossAxisCount(double width) {
    if (width < 300) return 2;
    if (width < 600) return 3;
    if (width < 1200) return 6;
    return 11;
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryPurple = Color(0xFF672CBC);
    const Color secondaryGrey = Color(0xFF8789A3);
    double screenWidth = MediaQuery.of(context).size.width;
    final int total = asma_ul_husna.getEveryArabicName().length;

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: ValueListenableBuilder<bool>(
        valueListenable: GlobalAudioController.isPlayingNotifier,
        builder: (context, isVisible, _) {
          bool isActive = isVisible && GlobalAudioController.currentId == 999;
          return Container(
            height: isActive ? 140 : 75,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, -2))],
            ),
            child: Column(
              children: [
                if (isActive) _buildProgressBar(),
                const SizedBox(height: 5),
                IconButton(
                  onPressed: toggleAudioPlayer,
                  icon: Icon(playpausebutton, color: primaryPurple, size: 45),
                ),
              ],
            ),
          );
        },
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Text(
                  'أسماء الله الحسنى',
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.amiriQuran(fontSize: 24, color: const Color(0xFF240F4F), height: 1.6, fontWeight: FontWeight.bold),
                ),
                Text('99 Names of Allah', style: GoogleFonts.poppins(fontSize: 13, color: secondaryGrey, fontWeight: FontWeight.w500)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Container(height: 0.8, color: secondaryGrey.withValues(alpha:0.2))),
                  const SizedBox(width: 8),
                  Container(width: 5, height: 5, decoration: BoxDecoration(shape: BoxShape.circle, color: secondaryGrey.withValues(alpha:0.4))),
                  const SizedBox(width: 8),
                  Expanded(child: Container(height: 0.8, color: secondaryGrey.withValues(alpha:0.2))),
                ]),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: GridView.builder(
                  itemCount: total,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: getCrossAxisCount(screenWidth),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemBuilder: (context, index) {
                    return NameCard(
                      index: index,
                      arabic: asma_ul_husna.getArabicName(index + 1),
                      english: asma_ul_husna.getEnglishName(index + 1),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
