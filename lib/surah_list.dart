import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran/quran.dart' as quran;
import 'package:quran_app/Database/bookmark_instance.dart';
import 'package:quran_app/Surah.dart';

class SurahListScreen extends StatefulWidget {
  const SurahListScreen({super.key});

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}



void addBookmark(int surahNumber) {
  if (bookmarkDb.bookmarkSurahs.contains(surahNumber)) {
    bookmarkDb.bookmarkSurahs.remove(surahNumber);
  } else {
    bookmarkDb.bookmarkSurahs.add(surahNumber);
  }
  bookmarkDb.updateDatabase();
}

class _SurahListScreenState extends State<SurahListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<int> _filteredSurahNumbers = [];

  @override
  void initState() {
    super.initState();

    _filteredSurahNumbers = List.generate(114, (index) => index + 1);
    bookmarkDb.loadData();
  }

  void _filterSurahs(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredSurahNumbers = List.generate(114, (index) => index + 1);
      } else {
        _filteredSurahNumbers = List.generate(114, (index) => index + 1)
            .where((number) {
              final String englishName = quran.getSurahNameEnglish(number).toLowerCase();
              final String arabicName = quran.getSurahNameArabic(number);
              final String searchInput = query.toLowerCase();

              return englishName.contains(searchInput) ||
                  arabicName.contains(searchInput) ||
                  number.toString().contains(searchInput);
            })
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryPurple = Color(0xFF672CBC);
    const Color textDark = Colors.black;
    const Color secondaryGrey = Color(0xFF8789A3);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: secondaryGrey),
        title: Container(
          height: 45,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: secondaryGrey.withValues(alpha: 0.2)),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: _filterSurahs,
            textAlignVertical: TextAlignVertical.center,
            style: const TextStyle(color: textDark),
            decoration: InputDecoration(
              contentPadding: EdgeInsets.zero,
              hintText: "Search Surah...",
              hintStyle: TextStyle(color: secondaryGrey.withValues(alpha: 0.4)),
              prefixIcon: const Icon(Icons.search, color: secondaryGrey),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, color: secondaryGrey, size: 20),
                      onPressed: () {
                        _searchController.clear();
                        _filterSurahs('');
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
        itemCount: _filteredSurahNumbers.length,
        itemBuilder: (context, index) {
          final int surahNumber = _filteredSurahNumbers[index];
          final bool isMakki = quran.getPlaceOfRevelation(surahNumber) == 'Makkah';

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SurahScreen(index: surahNumber - 1),
                  ),
                ).then((_) =>    setState(() {}));
             
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: secondaryGrey.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                  
                    CircleAvatar(
                      backgroundColor: primaryPurple.withValues(alpha: 0.1),
                      radius: 18,
                      child: Text(
                        surahNumber.toString(),
                        style: GoogleFonts.poppins(color: primaryPurple, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                 
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            quran.getSurahNameEnglish(surahNumber),
                            style: GoogleFonts.poppins(color: textDark, fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                          Text(
                            "${isMakki ? 'MAKKAH' : 'MADINAH'} • ${quran.getVerseCount(surahNumber)} VERSES",
                            style: GoogleFonts.poppins(color: secondaryGrey, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                 
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          quran.getSurahNameArabic(surahNumber),
                          style: GoogleFonts.amiriQuran(
                            color: Color(0xFF240F4F),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                
                    IconButton(
                      onPressed: () {
                        addBookmark(surahNumber);
                        setState(() {});
                      },
                      icon: Icon(
                        bookmarkDb.bookmarkSurahs.contains(surahNumber)
                            ? Icons.bookmark
                            : Icons.bookmark_border,
                        color: primaryPurple,
                        size: 20,
                      ),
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
