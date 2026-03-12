import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_app/Juzz.dart';

class JuzzListScreen extends StatefulWidget {
  const JuzzListScreen({super.key});

  @override
  State<JuzzListScreen> createState() => _JuzzListScreenState();
}

class _JuzzListScreenState extends State<JuzzListScreen> {
  final TextEditingController _searchController = TextEditingController();
  
  final List<String> arabicJuzz = [
    "آلم", "سَيَقُولُ", "تِلْكَ ٱلْرُّسُلُ", "لَنْ تَنَالُوْ",
    "وَٱلْمُحْصَنَاتُ", "لَا يُحِبُّ ٱللهُ", "وَإِذَا سَمِعُوا",
    "وَلَوْ أَنَّنَا", "قَالَ ٱلْمَلَأُ", "وَٱعْلَمُواْ",
    "يَعْتَذِرُونَ", "وَمَا مِنْ دَآبَّةٍ", "وَمَا أُبَرِّئُ",
    "رُبَمَا", "سُبْحَانَ ٱلَّذِى", "قَالَ أَلَمْ", "ٱقْتَرَبَ",
    "قَدْ أَفْلَحَ", "وَقَالَ ٱلَّذِينَ", "أَمَّنْ خَلَقَ",
    "أُتْلُ مَاأُوْحِیَ", "وَمَنْ يَّقْنُتْ", "وَمَآ لي",
    "فَمَنْ أَظْلَمُ", "إِلَيْهِ يُرَدُّ", "حم",
    "قَالَ فَمَا خَطْبُكُمْ", "قَدْ سَمِعَ ٱللَّهُ",
    "تَبَارَكَ ٱلَّذِي", "عمّ"
  ];

  final List<String> englishJuzz = [
    "The Opening", "He Says", "These Messengers", "Will not attain",
    "The Married Women", "Allah loves not", "And listen",
    "And of his", "The leaders", "And say",
    "He excuses", "And of no moving creature", "And I clear",
    "Perhaps", "Glory be to Him", "Says", "Has drawn near",
    "Indeed has succeeded", "And say those", "Who creates",
    "Proclaim", "And who is obedient", "And for me",
    "And who is more unjust", "To Him is referred", "Ha Meem",
    "He said", "Indeed has heard", "By the scattering winds", "About what"
  ];

  List<int> _filteredJuzIndices = [];

  @override
  void initState() {
    super.initState();
    _filteredJuzIndices = List.generate(30, (index) => index);
  }

  void _filterJuz(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredJuzIndices = List.generate(30, (index) => index);
      } else {
        _filteredJuzIndices = List.generate(30, (index) => index)
            .where((index) {
              final String english = englishJuzz[index].toLowerCase();
              final String arabic = arabicJuzz[index];
              final String juzNum = (index + 1).toString();
              final String input = query.toLowerCase();

              return english.contains(input) || 
                     arabic.contains(input) || 
                     juzNum.contains(input);
            })
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0EDE8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF0EDE8),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF550000)),
        title: Container(
          height: 45,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF8B6914).withValues(alpha:0.2)),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: _filterJuz,
            textAlignVertical: TextAlignVertical.center,
            style: const TextStyle(color: Color(0xFF550000)),
            decoration: InputDecoration(
              contentPadding: EdgeInsets.zero,
              hintText: "Search Para...",
              hintStyle: TextStyle(color: const Color(0xFF550000).withValues(alpha:0.4)),
              prefixIcon: const Icon(Icons.search, color: Color(0xFF550000)),
              suffixIcon: _searchController.text.isNotEmpty 
                ? IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF550000), size: 20),
                    onPressed: () {
                      _searchController.clear();
                      _filterJuz('');
                    },
                  ) 
                : null,
              border: InputBorder.none,
            ),
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        itemCount: _filteredJuzIndices.length,
        itemBuilder: (context, index) {
          final int actualIndex = _filteredJuzIndices[index];
          final int juzNumber = actualIndex + 1;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => JuzzScreen(index: juzNumber),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF7F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF8B6914).withValues(alpha:0.25),
                    width: 1,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF550000),
                      ),
                      child: Center(
                        child: Text(
                          '$juzNumber',
                          style: GoogleFonts.figtree(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            arabicJuzz[actualIndex],
                            textDirection: TextDirection.rtl,
                            style: GoogleFonts.amiriQuran(
                              fontSize: 18,
                              color: const Color(0xFF550000),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            englishJuzz[actualIndex],
                            style: GoogleFonts.amiriQuran(
                              fontSize: 12,
                              color: const Color(0xFF5A4A3A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 36,
                      color: const Color(0xFF8B6914).withValues(alpha:0.25),
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'الجزء',
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiriQuran(
                            fontSize: 12,
                            color: const Color(0xFF8B6914),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$juzNumber',
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiriQuran(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF8B6914),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
