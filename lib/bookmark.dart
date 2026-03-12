import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran/quran.dart' as quran;
import 'package:quran_app/Database/bookmark_database.dart';
import 'package:quran_app/Surah.dart';


class BookmarkScreen extends StatefulWidget {
  const BookmarkScreen({super.key});

  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}
Bookmarkdatabase db = Bookmarkdatabase();

class _BookmarkScreenState extends State<BookmarkScreen> {
  void deleteBookmark(int surahNumber){
setState((){
  db.bookmarkSurahs.remove(surahNumber);
});
db.updateDatabase();
  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    db.loadData();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xFFF0EDE8),
    
      body: db.bookmarkSurahs.isEmpty ? Center(child: Text('Your Shelf is Empty!',style: GoogleFonts.figtree(color: Color(0xFF550000), fontWeight: FontWeight.bold),
),)
      
      
     : 
      Padding(
        padding: const EdgeInsets.symmetric(vertical:12),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          itemCount: db.bookmarkSurahs.length,
          itemBuilder: (context, index) {
            final int surahNumber = db.bookmarkSurahs[index];
            final bool isMakki = quran.getPlaceOfRevelation(surahNumber) == 'Makkah';
        
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Slidable(
                endActionPane: ActionPane(
                  motion: StretchMotion(), 
                  children: 
                 [
                   SlidableAction(
                    onPressed: (context) => deleteBookmark(surahNumber),
                       icon:Icons.delete,
                    backgroundColor: Color(0xFF800000)
                    
                    
                    ),
                 ],
                 
                  ),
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
                     
                
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}