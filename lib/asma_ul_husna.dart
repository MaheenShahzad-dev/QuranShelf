import 'package:flutter/material.dart';
import 'package:asmaulhusna/asmaulhusna.dart' as asma_ul_husna;
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran_app/Classes/name_card.dart';

class Asmaulhusna extends StatefulWidget {
  const Asmaulhusna({super.key});

  @override
  State<Asmaulhusna> createState() => _AsmaulhusnaState();
}

class _AsmaulhusnaState extends State<Asmaulhusna> {
  int getCrossAxisCount(double width) {
    if (width < 300) return 2;
    if (width < 600) return 3;
    if (width < 1200) return 6;
    return 11;
  }

  late AudioPlayer audioplayer;
  IconData playpausebutton = Icons.play_circle;
  bool isplaying = false;

  Future<void> loadAudio() async {
    try {
      await audioplayer.setAsset('assets/Allah-names.mp3', preload: false);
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
    audioplayer = AudioPlayer();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadAudio();
    });
  }

  Future<void> toggleAudioPlayer() async {
    try {
      if (isplaying) {
        setState(() {
          isplaying = false;
          playpausebutton = Icons.play_circle;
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
    const Color secondaryGrey = Color(0xFF8789A3);

    double screenWidth = MediaQuery.of(context).size.width;
    final int total = asma_ul_husna.getEveryArabicName().length;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Text(
                  'أسماء الله الحسنى',
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.amiriQuran(
                    fontSize: 24,
                    color: Color(0xFF240F4F),
                    height: 1.6,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '99 Names of Allah',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: secondaryGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                        child: Container(
                            height: 0.8, color: secondaryGrey.withValues(alpha: 0.2))),
                    const SizedBox(width: 8),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: secondaryGrey.withValues(alpha: 0.4),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Container(
                            height: 0.8, color: secondaryGrey.withValues(alpha: 0.2))),
                  ],
                ),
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
                    String english = asma_ul_husna.getEnglishName(index + 1);
                    String arabic = asma_ul_husna.getArabicName(index + 1);
                    return NameCard(index: index, arabic: arabic, english: english);
                  },
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                )
              ],
            ),
            child: IconButton(
                onPressed: toggleAudioPlayer,
                icon: Icon(
                  playpausebutton,
                  color: primaryPurple,
                  size: 45,
                )),
          )
        ],
      ),
    );
  }
}
