import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran/quran.dart' as quran;
import 'package:quran_app/Classes/islamic_border.dart';

class JuzzScreen extends StatefulWidget {
  final int index;
  const JuzzScreen({super.key, required this.index});

  @override
  State<JuzzScreen> createState() => _JuzzScreenState();
}

class _JuzzScreenState extends State<JuzzScreen> {
  late AudioPlayer audioPlayer;
  int currentSurahIndex = 0;
  bool isPlaying = false;
  List<int> surahNumberInJuz = [];

  @override
  void initState() {
    audioPlayer = AudioPlayer();
    setupJuzAudio();
    listenToPlayerStates();
    super.initState();
  }

  void setupJuzAudio() async {
    Map<int, List<int>> juzVerses = quran.getSurahAndVersesFromJuz(widget.index);
    surahNumberInJuz = juzVerses.keys.toList();

    try {
      await audioPlayer.setAudioSource(ConcatenatingAudioSource(
          children: surahNumberInJuz.map((surahNumber) {
        return AudioSource.uri(Uri.parse(quran.getAudioURLBySurah(surahNumber)));
      }).toList()));
    } catch (e) {
      debugPrint(e.toString());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to load audio. Please check your connection.")),
      );
    }
  }

  void listenToPlayerStates() {
    audioPlayer.currentIndexStream.listen((index) {
      if (index != null && mounted) {
        setState(() {
          currentSurahIndex = index;
        });
      }
    });

    audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          isPlaying = state.playing;
        });
      }
    });
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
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
        if (v == 1 && showBasmala) {
          verse = verse.substring(quran.basmala.length).trimLeft();
        }
        verses.add(verse);
      }

      int verseCount = verseRange[1] - verseRange[0] + 1;
      surahBlocks.add({
        'surahNumber': surahNumber,
        'verses': verses,
        'showBasmala': showBasmala,
        'isSmall': verseCount <= 20,
      });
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
            Text(
              'الجزء ${widget.index}',
              style: GoogleFonts.amiriQuran(fontSize: 22, color: primaryPurple, fontWeight: FontWeight.bold),
            ),
            Text(
              'Para ${widget.index}',
              style: GoogleFonts.poppins(fontSize: 13, color: secondaryGrey, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 10, offset: const Offset(0, -2))
          ],
        ),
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
            IconButton(
              icon: const Icon(Icons.skip_previous, color: primaryPurple),
              onPressed: () => audioPlayer.seekToPrevious(),
            ),
            IconButton(
              iconSize: 45,
              icon: Icon(isPlaying ? Icons.pause_circle : Icons.play_circle, color: primaryPurple),
              onPressed: () => isPlaying ? audioPlayer.pause() : audioPlayer.play(),
            ),
            IconButton(
              icon: const Icon(Icons.skip_next, color: primaryPurple),
              onPressed: () => audioPlayer.seekToNext(),
            ),
          ],
        ),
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
                    Text(
                      '${surahBlocks.length} سورتیں',
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.amiriQuran(fontSize: 14, color: secondaryGrey, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'جزء ${widget.index}',
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.amiriQuran(fontSize: 14, color: secondaryGrey, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _simpleDivider(secondaryGrey),
                const SizedBox(height: 20),
                ...surahBlocks.map((block) {
                  final int surahNumber = block['surahNumber'];
                  final List<String> verses = block['verses'];
                  final bool showBasmala = block['showBasmala'];
                  final String allText = verses.join(' ');

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          children: [
                            Text(
                              quran.getSurahNameArabic(surahNumber),
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: GoogleFonts.amiriQuran(fontSize: 22, color: Color(0xFF240F4F), height: 1.8, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              quran.getSurahNameEnglish(surahNumber),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(fontSize: 12, color: secondaryGrey),
                            ),
                          ],
                        ),
                      ),
                      _simpleDivider(secondaryGrey),
                      const SizedBox(height: 12),
                      if (showBasmala) ...[
                        Text(
                          quran.basmala,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiriQuran(fontSize: 26, color: textDark, height: 2),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (block['isSmall'])
                        ...verses.map((verse) => Text(
                          verse,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiriQuran(fontSize: 22, fontWeight: FontWeight.bold, height: 2.1, color: textDark),
                        ))
                      else
                        Text(
                          allText,
                          textAlign: TextAlign.justify,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiriQuran(fontSize: 22, fontWeight: FontWeight.bold, height: 2.1, color: textDark),
                        ),
                      const SizedBox(height: 30),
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

  Widget _simpleDivider(Color color) {
    return Row(
      children: [
        Expanded(child: Container(height: 0.8, color: color.withAlpha(50))),
        const SizedBox(width: 8),
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(color: color.withAlpha(100), shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 0.8, color: color.withAlpha(50))),
      ],
    );
  }
}