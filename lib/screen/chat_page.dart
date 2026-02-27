import 'package:flutter/material.dart';
import 'package:land/widget/bottom_nav.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();

  // static messages for now

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chat"),
        backgroundColor: Colors.teal,
      ),
      body: Center(child: Text('chatpage')),
      bottomNavigationBar: BuildBottomNavBar(currentIndex: 3),
    );
  }
}
