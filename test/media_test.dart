import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:newroz_seatview/providers/admin_provider.dart';
import 'package:newroz_seatview/models/product.dart';
void main(){
 test('Product and news photos persist after provider reload',() async{
 SharedPreferences.setMockInitialValues({});
 final first=AdminProvider();
 await Future<void>.delayed(const Duration(milliseconds:80));
 final photo=Uint8List.fromList([1,2,3]);
 first.addProduct(name:'Test image',category:ProductCategory.apparel,price:100,description:'Test',photo:base64Encode(photo));
 first.addNews(tag:'Test',title:'Photo news',summary:'Test',body:'Test',imageBytes:photo);
 await Future<void>.delayed(const Duration(milliseconds:80));
 final second=AdminProvider();
 await Future<void>.delayed(const Duration(milliseconds:80));
 expect(second.products.first.photo,base64Encode(photo));
 expect(second.imageForNews(second.news.first.id),photo);
 first.dispose();second.dispose();
 });
}
