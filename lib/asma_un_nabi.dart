import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran_app/Classes/name_card.dart';

class AsmaunNabi extends StatefulWidget {
  const AsmaunNabi({super.key});

  @override
  State<AsmaunNabi> createState() => _AsmaunNabiState();
}

List<String> asmaunNabiArabic = [
  "مُحَمَّدٌ", "أَحْمَدٌ", "حَامِدٌ", "مَحْمُودٌ", "قَاسِمٌ",
  "عَاقِبٌ", "فَاتِحٌ", "شَاهِدٌ", "حَاشِرٌ", "رَشِيدٌ",
  "مَشْهُودٌ", "بَشِيرٌ", "نَذِيرٌ", "دَاعٍ", "شَافٍ",
  "هَادٍ", "مَهْدٍ", "مَاحٍ", "مُنْجٍ", "نَاهٍ",
  "رَسُولٌ", "نَبِيٌّ", "أُمِّيٌّ", "تِهَامِيٌّ", "هَاشِمِيٌّ",
  "أَبْطَحِيٌّ", "عَزِيزٌ", "حَرِيصٌ عَلَيْكُمْ", "رَؤُوفٌ", "رَحِيمٌ",
  "طَهَ", "مُجْتَبَى", "طسم", "مُرْتَضَى", "حم",
  "مُصْطَفَى", "يٰس", "أَوْلَى", "مُزَّمِّلٌ", "وَلِيٌّ",
  "مُدَّثِّرٌ", "مَتِينٌ", "مُصَدِّقٌ", "طَيِّبٌ", "نَاصِرٌ",
  "مَنْصُورٌ", "مِصْبَاحٌ", "آمِرٌ", "حِجَازِيٌّ", "نَزَارِيٌّ",
  "قُرَيْشِيٌّ", "مُضَرِيٌّ", "نَبِيُّ التَّوْبَةِ", "حَافِظٌ", "كَامِلٌ",
  "صَادِقٌ", "أَمِينٌ", "عَبْدُ اللهِ", "كَلِيمُ اللهِ", "حَبِيبُ اللهِ",
  "نَجِيُّ اللهِ", "صَفِيُّ اللهِ", "خَاتَمُ الْأَنْبِيَاءِ", "حَسِيبٌ", "مُجِيبٌ",
  "شَكُورٌ", "مُقْتَصِدٌ", "رَسُولُ الرَّحْمَةِ", "قَوِيٌّ", "حَفِيٌّ",
  "مَأْمُونٌ", "مَعْلُومٌ", "حَقٌّ", "مُبِينٌ", "مُطِيعٌ",
  "أَوَّلٌ", "آخِرٌ", "ظَاهِرٌ", "بَاطِنٌ", "يَتِيمٌ",
  "كَرِيمٌ", "حَكِيمٌ", "سَيِّدٌ", "سِرَاجٌ", "مُنِيرٌ",
  "مُحَرَّمٌ", "مُكَرَّمٌ", "مُبَشِّرٌ", "مُذَكِّرٌ", "مُطَهَّرٌ",
  "قَرِيبٌ", "خَلِيلٌ", "مَدْعُوٌّ", "جَوَّادٌ", "خَاتِمٌ",
  "عَادِلٌ", "شَهِيرٌ", "شَاهِدٌ", "رَسُولُ الْمَلَاحِمِ"
];

List<String> asmaunNabiEnglish = [
  'Highly Praised', 'Most Commendable', 'The Praiser', 'The Praised', 'The Distributor',
  'The Successor', 'The Opener', 'The Witness', 'The Gatherer', 'The Rightly Guided',
  'The Witnessed', 'Bringer of Glad Tidings', 'The Warner', 'The Caller', 'The Healer',
  'The Guide', 'The Guided One', 'The Eraser (of Disbelief)', 'The Savior', 'The Forbidder',
  'The Messenger', 'The Prophet', 'The Unlettered', 'From Tihama', 'Of the Hashim Family',
  'Of Batha', 'The Mighty', 'Full of Concern for You', 'The Kind', 'The Merciful',
  'Taha', 'The Chosen', 'Tasin', 'The Agreeable', 'Hamim',
  'The Selected One', 'Yasin', 'The Most Worthy', 'The Enwrapped', 'The Friend',
  'The Shrouded', 'The Firm', 'Who Declares the Truth', 'The Good/Pure', 'The Helper',
  'The Victorious', 'The Lamp', 'The Giver of Commands', 'The Hijazi', 'From the family of Nazzar',
  'Of the Quraysh', 'From the Tribe of Mudar', 'The Prophet of Repentance', 'The Guardian', 'The Perfect',
  'The Sincere', 'The Trustworthy', 'Servant of Allah', 'Who Spoke with Allah', 'Beloved of Allah',
  'Intimate Friend of Allah', 'Sincere Friend of Allah', 'Seal of the Prophets', 'The Respected', 'The Responder',
  'The Grateful', 'The Moderate', 'Messenger of Mercy', 'The Strong', 'The Well-Informed',
  'The Trusted', 'The Known', 'The Truth', 'The Evident', 'The Obedient',
  'The First', 'The Last', 'The Manifest', 'The Hidden', 'The Orphan',
  'The Generous', 'The Wise', 'The Master', 'The Lamp', 'The Radiant',
  'The Immune/Forbidden', 'The Honored', 'The Bringer of Good News', 'The Reminder', 'The Purified',
  'The Near', 'The Intimate Friend', 'The Called Upon', 'The Magnanimous', 'The Seal',
  'The Just', 'The Famous', 'The Witnessing', 'The Messenger of Battles'
];

final total = asmaunNabiArabic.length;

class _AsmaunNabiState extends State<AsmaunNabi> {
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
      await audioplayer.setAsset('assets/Rasool-names.mp3', preload: false);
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
    const Color textDark = Color(0xFF240F4F);
    const Color secondaryGrey = Color(0xFF8789A3);

    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Text(
                  'أَسْمَاءُ النَّبِيِّ ﷺ',
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.amiriQuran(
                    fontSize: 24,
                    color: textDark,
                    height: 1.6,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '99 Names of Rasool ﷺ',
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
                            height: 0.8,
                            color: secondaryGrey.withValues(alpha: 0.2))),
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
                            height: 0.8,
                            color: secondaryGrey.withValues(alpha: 0.2))),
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
                    String english = asmaunNabiEnglish[index];
                    String arabic = asmaunNabiArabic[index];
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
          ),
        ],
      ),
    );
  }
}