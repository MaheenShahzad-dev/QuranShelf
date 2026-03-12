import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran/quran.dart' as quran;
import 'package:quran_app/Database/bookmark_database.dart';
import 'package:quran_app/Surah.dart';

class SurahListScreen extends StatefulWidget {
  const SurahListScreen({super.key});

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}
Bookmarkdatabase bookmarkDb = Bookmarkdatabase();

void addBookmark(int surahNumber){
  if(bookmarkDb.bookmarkSurahs.contains(surahNumber)){
  bookmarkDb.bookmarkSurahs.remove(surahNumber);
  }
else{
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
            onChanged: _filterSurahs,
            textAlignVertical: TextAlignVertical.center,
            style: const TextStyle(color: Color(0xFF550000)),
            decoration: InputDecoration(
              contentPadding: EdgeInsets.zero,
              hintText: "Search Surah...",
              hintStyle: TextStyle(color: const Color(0xFF550000).withValues(alpha:0.4)),
              prefixIcon: const Icon(Icons.search, color: Color(0xFF550000)),
              suffixIcon: _searchController.text.isNotEmpty 
                ? IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF550000), size: 20),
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
                          '$surahNumber',
                          style: GoogleFonts.figtree(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            quran.getSurahNameArabic(surahNumber),
                            style: GoogleFonts.amiriQuran(fontSize: 18, color: const Color(0xFF550000)),
                          ),
                          Text(
                            quran.getSurahNameEnglish(surahNumber),
                            style: GoogleFonts.amiriQuran(fontSize: 12, color: const Color(0xFF5A4A3A)),
                          ),
                        ],
                      ),
                    ),
     
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${quran.getVerseCount(surahNumber)} آیات', style: GoogleFonts.amiriQuran(fontSize: 12, color: const Color(0xFF8B6914))),
                        Text(isMakki ? 'مکیّہ' : 'مدنیّہ', style: GoogleFonts.amiriQuran(fontSize: 11, color: const Color(0xFF8B6914))),
                      ],
                    ),
                    const SizedBox(width: 12),
GestureDetector(
  onTap: () {}, 
  child: IconButton(
    onPressed: () {
      addBookmark(surahNumber); 
      setState(() {}); 
    },
    icon: Icon(
      bookmarkDb.bookmarkSurahs.contains(surahNumber) 
          ? Icons.bookmark 
          : Icons.bookmark_border,
      color: const Color(0xFF550000),
      size: 20,
    ),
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
