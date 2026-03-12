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
List<int> surahNumberInJuz=[];



@override
  void initState() {
    audioPlayer = AudioPlayer();
    setupJuzAudio();
    listenToPlayerStates();
    super.initState();
  }



void setupJuzAudio() async{
  Map<int, List<int>> juzVerses= quran.getSurahAndVersesFromJuz(widget.index);
  surahNumberInJuz= juzVerses.keys.toList();

 try{
await audioPlayer.setAudioSource(
  ConcatenatingAudioSource(
    children: surahNumberInJuz.map((surahNumber){
      return AudioSource.uri(Uri.parse(quran.getAudioURLBySurah(surahNumber))
      );
    }).toList()
    
    
    )
);
 }

catch (e) {
  debugPrint(e.toString());
   if(!mounted) return ;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Unable to load audio. Please check your connection.")),
  );
}
}

void listenToPlayerStates(){
  audioPlayer.currentIndexStream.listen((index){
if(index!= null && mounted){
  setState(() {
    currentSurahIndex=index;
  });
}
  });






  audioPlayer.playerStateStream.listen((state){
    if(mounted){
      setState(() {
        isPlaying= state.playing;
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
      backgroundColor: const Color(0xFFF0EDE8),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        toolbarHeight: 80,
        backgroundColor: const Color(0xFF550000),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              'الجزء ${widget.index}',
              style: GoogleFonts.amiriQuran(fontSize: 22, color: Colors.white),
            ),
            Text(
              'Para ${widget.index}',
              style: GoogleFonts.amiriQuran(fontSize: 13, color: Colors.white60),
            ),
          ],
        ),
      ),
         bottomNavigationBar: Container(
        height: 70,
        color: const Color(0xFF550000),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("NOW PLAYING", style: TextStyle(color: Colors.white54, fontSize: 10)),
                  Text(currentSurahName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.skip_previous, color: Colors.white),
              onPressed: () => audioPlayer.seekToPrevious(),
            ),
            IconButton(
              iconSize: 45,
              icon: Icon(isPlaying ? Icons.pause_circle : Icons.play_circle, color: Colors.white),
              onPressed: () => isPlaying ? audioPlayer.pause() : audioPlayer.play(),
            ),
            IconButton(
              icon: const Icon(Icons.skip_next, color: Colors.white),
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
                      style: GoogleFonts.amiriQuran(
                        fontSize: 14,
                        color: const Color(0xFF8B6914),
                      ),
                    ),
                    Text(
                      'جزء ${widget.index}',
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.amiriQuran(
                        fontSize: 14,
                        color: const Color(0xFF8B6914),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                _simpleDivider(),
                const SizedBox(height: 20),

            
                ...surahBlocks.map((block) {
                  final int surahNumber = block['surahNumber'];
                  final List<String> verses = block['verses'];
                  final bool showBasmala = block['showBasmala'];
                  final bool isSmall = block['isSmall'];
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
                              style: GoogleFonts.amiriQuran(
                                fontSize: 22,
                                color: const Color(0xFF550000),
                                height: 1.8,
                              ),
                            ),
                            Text(
                              quran.getSurahNameEnglish(surahNumber),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.amiriQuran(
                                fontSize: 12,
                                color: const Color(0xFF8B6914),
                              ),
                            ),
                          ],
                        ),
                      ),

                      _simpleDivider(),
                      const SizedBox(height: 12),

                      // Bismillah if needed
                      if (showBasmala) ...[
                        Text(
                          quran.basmala,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiriQuran(
                            fontSize: 24,
                            color: const Color(0xFF550000),
                            height: 2,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

               
                      if (isSmall)
                        ...verses.map((verse) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            verse,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: GoogleFonts.amiriQuran(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              height: 2.1,
                              color: const Color(0xFF1C1C1C),
                            ),
                          ),
                        ))
                      else
                        Text(
                          allText,
                          textAlign: TextAlign.justify,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiriQuran(
                            fontSize: 20,
                               fontWeight: FontWeight.bold,
                            height: 2.1,
                            color: const Color(0xFF1C1C1C),
                          ),
                        ),

                      const SizedBox(height: 16),
                      _simpleDivider(),
                      const SizedBox(height: 24),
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

  Widget _simpleDivider() {
    return Row(
      children: [
        Expanded(child: Container(height: 0.8,
            color: const Color(0xFF8B6914).withValues(alpha:0.35))),
        const SizedBox(width: 8),
        Container(
          width: 5, height: 5,
          decoration: BoxDecoration(
            color: const Color(0xFF8B6914).withValues(alpha:0.5),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 0.8,
            color: const Color(0xFF8B6914).withValues(alpha:0.35))),
      ],
    );
  }
}