
import 'package:flutter/material.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:flutter_gemini/flutter_gemini.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Gemini gemini = Gemini.instance;
  List<ChatMessage> messages = [];
  ChatUser currentUser = ChatUser(id: "0",firstName: "Emon");
  ChatUser geminiUser = ChatUser(id: "1",
  firstName: "Gemini",
  lastName: "Chatbot",
    profileImage: "https://registry.npmmirror.com/@lobehub/icons-static-png/latest/files/dark/gemini-color.png"

  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Gemini Chatbot"),
      ),
      body: _buildUI(),
    );
  }

  Widget _buildUI() {
    return DashChat(currentUser: currentUser, onSend: _onSend, messages: messages);
  }
  void _onSend( ChatMessage chatMessage) {
    setState(() {
      messages = [chatMessage, ...messages];
    });
    try{
      String  question = chatMessage.text;
      gemini.streamGenerateContent(question).listen((event){
        ChatMessage? lastMessage = messages.firstOrNull;
        if(lastMessage != null && lastMessage.user == geminiUser){
          lastMessage = messages.removeAt(0);
          String response = event.content?.parts?.fold("", (previous, current) => "$previous ${current.toString()}") ?? "";
          lastMessage.text = response;
          setState(() {
            messages = [lastMessage!, ...messages];
            print(messages.first);
          });
        }else{
          String response = event.content?.parts?.fold("", (previous, current) => "$previous ${current.toString()}") ?? "";
          ChatMessage message = ChatMessage(
           user: geminiUser,
            text: response,
            createdAt: DateTime.now(),
          );
          setState(() {
            messages = [message, ...messages];
            print(messages.first);
          });
        }
      });
    }
    catch(e){
      print(e);
    }
  }

}

