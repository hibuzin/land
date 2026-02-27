import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:land/widget/bottom_nav.dart';
import 'package:land/widget/property_details_page.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Wishlist"),
        backgroundColor: Colors.teal,
      ),
      body: Center(child: Text('favorite page')),
        bottomNavigationBar:BuildBottomNavBar(currentIndex: 1) ,
    );
  }
}