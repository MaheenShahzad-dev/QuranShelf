import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_app/asma_ul_husna.dart';
import 'package:quran_app/asma_un_nabi.dart';
import 'package:quran_app/Bookmark.dart';
import 'package:quran_app/juzz_list.dart';
import 'package:quran_app/surah_list.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      
       child: Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: Color(0xFF550000),
        title: Text("QURAN SHELF", style: GoogleFonts.figtree(fontSize: 20, color: Colors.white, ),),
        centerTitle: true,
     bottom:  TabBar(
      labelStyle: GoogleFonts.figtree(),
    labelColor: Colors.white,
unselectedLabelColor: Colors.white,
indicatorSize: TabBarIndicatorSize.label,
indicatorColor: Colors.white,
 indicatorAnimation: TabIndicatorAnimation.linear,
indicatorWeight: 3,
indicatorPadding: EdgeInsetsGeometry.only(bottom: 4),
      tabs: [
        Tab(text: "SURAH",),
             Tab(text: "JUZ",),
              
             Tab(text: "ASMA UL HUSNA",),
             Tab(text: "ASMA UN NABI",),
                     Tab(text: "BOOKMARKS",),
      ]),
      ),
    

      body: const TabBarView(children: 
      [
        SurahListScreen(),
       JuzzListScreen(),

       Asmaulhusna(),
       AsmaunNabi(),
              BookmarkScreen(),
      
      ])
    ),
      );
  }
}