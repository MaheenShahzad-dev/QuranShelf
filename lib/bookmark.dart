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
  void deleteBookmark(int surahNumber) {
    setState(() {
      db.bookmarkSurahs.remove(surahNumber);
    });
    db.updateDatabase();
  }

  @override
  void initState() {
    super.initState();
    db.loadData();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryPurple = Color(0xFF672CBC);
    const Color textDark = Colors.black;
    const Color secondaryGrey = Color(0xFF8789A3);

    return Scaffold(
      backgroundColor: Colors.white,
      body: db.bookmarkSurahs.isEmpty
          ? Center(
              child: Text(
                'Your Shelf is Empty!',
                style: GoogleFonts.poppins(
                    color: secondaryGrey, fontWeight: FontWeight.bold),
              ),
            )
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                itemCount: db.bookmarkSurahs.length,
                itemBuilder: (context, index) {
                  final int surahNumber = db.bookmarkSurahs[index];
                  final bool isMakki =
                      quran.getPlaceOfRevelation(surahNumber) == 'Makkah';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Slidable(
                      endActionPane: ActionPane(
                        motion: const StretchMotion(),
                        children: [
                          SlidableAction(
                            onPressed: (context) =>
                                deleteBookmark(surahNumber),
                            icon: Icons.delete,
                            backgroundColor: Colors.redAccent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ],
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  SurahScreen(index: surahNumber - 1),
                            ),
                          );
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
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                    primaryPurple.withValues(alpha: 0.1),
                                radius: 21,
                                child: Text(
                                  '$surahNumber',
                                  style: GoogleFonts.poppins(
                                    color: primaryPurple,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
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
                                      style: GoogleFonts.amiriQuran(
                                          fontSize: 18,
                                          color: textDark,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      quran.getSurahNameEnglish(surahNumber),
                                      style: GoogleFonts.poppins(
                                          fontSize: 12, color: secondaryGrey),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${quran.getVerseCount(surahNumber)} آیات',
                                    style: GoogleFonts.amiriQuran(
                                        fontSize: 12, color: secondaryGrey),
                                  ),
                                  Text(
                                    isMakki ? 'مکیّہ' : 'مدنیّہ',
                                    style: GoogleFonts.amiriQuran(
                                        fontSize: 11, color: secondaryGrey),
                                  ),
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
