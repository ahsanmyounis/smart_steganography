import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:smart_steganography/screens/chat_detail_screen.dart';

import '../widgets/appbar_widget.dart';
import '../controller/chat_controller.dart';

import '../models/user_model.dart';

class ChatScreen extends StatelessWidget {
  final ChatController chatController = Get.put(ChatController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(),
      body: Obx(
        () => chatController.users.isNotEmpty
            ? Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xff98dce1), Color(0xff3f5efb)],
                    stops: [0.25, 0.75],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: ListView.builder(
                  itemCount: chatController.users.length,
                  itemBuilder: ((context, index) {
                    UserModel user = chatController.users[index];
                    return ListTile(
                      leading: CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.grey.shade300,
                        child: Icon(
                          Icons.person,
                          color: Colors.grey.shade800,
                          size: 26,
                        ),
                      ),
                      title: Text(
                        user.name,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        user.email,
                        style: const TextStyle(color: Colors.black),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatDetailScreen(
                              name: user.name,

                              receiverUid: user.uid,
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
              )
            : Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
