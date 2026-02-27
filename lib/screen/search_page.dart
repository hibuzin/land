import 'package:flutter/material.dart';
import 'package:land/widget/bottom_nav.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(child: Text('search page')),
      bottomNavigationBar: BuildBottomNavBar(currentIndex: 2),
    );
  }
}
