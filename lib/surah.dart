import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran/quran.dart' as quran;
import 'package:quran_app/Classes/islamic_border.dart';



class SurahScreen extends StatefulWidget {
  final int index;
  const SurahScreen({super.key, required this.index});

  @override
  State<SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends State<SurahScreen> {
 late String url;
   late AudioPlayer audioplayer;
  IconData playpausebutton= Icons.play_circle;

bool isplaying =false;

Future<void> loadAudio() async{
try{
     await  audioplayer.setUrl(url);

}
catch (e) {
  debugPrint(e.toString());
  if(!mounted) return ;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Unable to load audio. Please check your connection.")),
  );
}
}

 
  @override
  void initState() {
    super.initState();
     url = quran.getAudioURLBySurah(widget.index+1);
    audioplayer = AudioPlayer();
    
    loadAudio();
  }
 Future<void> toggleAudioPlayer() async{

  try{
if(isplaying){

setState((){
isplaying=false;
   playpausebutton= Icons.play_circle_fill;

});
await audioplayer.pause();
}
else{

setState((){
  isplaying=true;
     playpausebutton= Icons.pause_circle;

});
await audioplayer.play();
}
  }
catch (e) {
  debugPrint(e.toString());
   if(!mounted) return ;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Unable to play audio. Please check your connection.")),
  );
}
  }

@override
void dispose(){
   audioplayer.stop();
   audioplayer.dispose();
  super.dispose();
}

  @override
  Widget build(BuildContext context) {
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
      backgroundColor: const Color(0xFFF0EDE8), 
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        toolbarHeight: 80,
        backgroundColor: const Color(0xFF550000),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              quran.getSurahNameArabic(surahNumber),
              style: GoogleFonts.amiriQuran(fontSize: 24, color: Colors.white),
            ),
            Text(
              quran.getSurahNameEnglish(surahNumber),
              style: GoogleFonts.amiriQuran(fontSize: 13, color: Colors.white60),
            ),
          ],
        ),
      ),
       bottomNavigationBar: Container(
    width: double.infinity,
    height: 60, 
            color:Color(0xFF550000),
            child: IconButton(onPressed: toggleAudioPlayer, icon: Icon(playpausebutton, color: Colors.white,  size: 25 )),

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
                        color: const Color(0xFF8B6914),
                      ),
                    ),
                    Text(
                      quran.getPlaceOfRevelation(surahNumber) == 'Makkah'
                          ? 'مکیّہ' : 'مدنیّہ',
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

                if (showTopBasmala) ...[
                  Center(
                    child: Text(
                      quran.basmala,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.amiriQuran(
                        fontSize: 26,
                        color: const Color(0xFF550000),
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
                        color: const Color(0xFF1C1C1C),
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
                      color: const Color(0xFF1C1C1C),
                    ),
                  ),

                const SizedBox(height: 20),
                _simpleDivider(),

                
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
        Expanded(child: Container(height: 0.8, color: const Color(0xFF8B6914).withValues(alpha:0.35))),
        const SizedBox(width: 8),
        Container(
          width: 5, height: 5,
          decoration: BoxDecoration(
            color: const Color(0xFF8B6914).withValues(alpha:0.5),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 0.8, color: const Color(0xFF8B6914).withValues(alpha:0.35))),
      ],
    );
  }
}