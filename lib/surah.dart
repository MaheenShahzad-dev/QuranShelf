import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran/quran.dart' as quran;
import 'package:quran_app/Classes/islamic_border.dart';
import 'package:quran_app/Database/bookmark_instance.dart';


class SurahScreen extends StatefulWidget {
  final int index;
  const SurahScreen({super.key, required this.index});

  @override
  State<SurahScreen> createState() => _SurahScreenState();
}

void addBookmark(int surahNumber) {
  if (bookmarkDb.bookmarkSurahs.contains(surahNumber)) {
    bookmarkDb.bookmarkSurahs.remove(surahNumber);
  } else {
    bookmarkDb.bookmarkSurahs.add(surahNumber);
  }
  bookmarkDb.updateDatabase();
}


class _SurahScreenState extends State<SurahScreen> {
  late String url;
  late AudioPlayer audioplayer;
  IconData playpausebutton = Icons.play_circle;

  bool isplaying = false;

  Future<void> loadAudio() async {
    try {
      await audioplayer.setUrl(url);
    } catch (e) {
      debugPrint(e.toString());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to load audio. Please check your connection.")),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    url = quran.getAudioURLBySurah(widget.index + 1);
    audioplayer = AudioPlayer();
    loadAudio();
    bookmarkDb.loadData();
  }

  Future<void> toggleAudioPlayer() async {
    try {
      if (isplaying) {
        setState(() {
          isplaying = false;
          playpausebutton = Icons.play_circle_fill;
        });
        await audioplayer.pause();
      } else {
        setState(() {
          isplaying = true;
          playpausebutton = Icons.pause_circle;
        });
        await audioplayer.play();
      }
    } catch (e) {
      debugPrint(e.toString());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to play audio. Please check your connection.")),
      );
    }
  }

  @override
  void dispose() {
    audioplayer.stop();
    audioplayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryPurple = Color(0xFF672CBC);
    const Color textDark = Colors.black;
    const Color secondaryGrey = Color(0xFF8789A3);

    int surahNumber = widget.index + 1;
    bool showTopBasmala = surahNumber != 9 && surahNumber != 1;
    int verseCount = quran.getVerseCount(surahNumber);

    bool isSmallSurah = verseCount <= 20;

    List<String> versesList = [];
    for (int i = 1; i <= verseCount; i++) {
      String verse = quran.getVerse(surahNumber, i, verseEndSymbol: true);
      if (i == 1 && showTopBasmala) {
        verse = verse.substring(quran.basmala.length).trimLeft();
      }
      versesList.add(verse);
    }

    String allVersesText = versesList.join(' ');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: secondaryGrey),
        toolbarHeight: 80,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed:(){
              addBookmark(surahNumber);
              setState((){});
            },
            icon:Icon(
                        bookmarkDb.bookmarkSurahs.contains(surahNumber)
                            ? Icons.bookmark
                            : Icons.bookmark_border,
                        color: primaryPurple,
                        size: 20,
            ),
                      ),
        ],
        title: Column(
          children: [
            Text(
              quran.getSurahNameArabic(surahNumber),
              style: GoogleFonts.amiriQuran(fontSize: 24, color: primaryPurple, fontWeight: FontWeight.bold),
            ),
            Text(
              quran.getSurahNameEnglish(surahNumber),
              style: GoogleFonts.poppins(fontSize: 13, color: secondaryGrey, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        width: double.infinity,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 10, offset: const Offset(0, -2))
          ],
        ),
        child: IconButton(
          onPressed: toggleAudioPlayer,
          icon: Icon(playpausebutton, color: primaryPurple, size: 45),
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
                      '$verseCount آیات',
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.amiriQuran(
                        fontSize: 14,
                        color: secondaryGrey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      quran.getPlaceOfRevelation(surahNumber) == 'Makkah' ? 'مکیّہ' : 'مدنیّہ',
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.amiriQuran(
                        fontSize: 14,
                        color: secondaryGrey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _simpleDivider(secondaryGrey),
                const SizedBox(height: 20),
                if (showTopBasmala) ...[
                  Center(
                    child: Text(
                      quran.basmala,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.amiriQuran(
                        fontSize: 26,
                        color: textDark,
                        height: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                ],
                if (isSmallSurah)
                  ...versesList.map((verse) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Text(
                          verse,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiriQuran(
                            fontSize: 22,
                            height: 2.1,
                            fontWeight: FontWeight.bold,
                            color: textDark,
                          ),
                        ),
                      ))
                else
                  Text(
                    allVersesText,
                    textAlign: TextAlign.justify,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.amiriQuran(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      height: 2.1,
                      color: textDark,
                    ),
                  ),
                const SizedBox(height: 20),
                _simpleDivider(secondaryGrey),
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
          decoration: BoxDecoration(
            color: color.withAlpha(100),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 0.8, color: color.withAlpha(50))),
      ],
    );
  }
}