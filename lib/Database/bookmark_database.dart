import 'package:hive_flutter/hive_flutter.dart';

class Bookmarkdatabase {
  final _box= Hive.box('bookmarks');
  List bookmarkSurahs=[];
  void loadData(){
var data= _box.get('BookMarksList');
if(data==null){
  bookmarkSurahs=[];
}
else{
  bookmarkSurahs=List<int>.from(data);
}
  }

  void updateDatabase(){
    _box.put('BookMarksList', bookmarkSurahs);
  }
}
