import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:smart_steganography/screens/full_screen_image.dart';

import '../controller/chat_controller.dart';

class MessageWidget extends StatelessWidget {
  const MessageWidget({
    super.key,
    required this.chatController,
    required this.context,
    required this.snapshot,
  });
  final DocumentSnapshot snapshot;
  final ChatController chatController;
  final BuildContext context;

  @override
  Widget build(BuildContext context) {
    DateTime messageTime = (snapshot['timestamp'] as Timestamp).toDate();
    String formattedTime = DateFormat('h:mm a').format(messageTime);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment:
            snapshot['senderUid'] == chatController.senderUid.value
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Receiver icon (LEFT)
          if (snapshot['senderUid'] != chatController.senderUid.value)
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.grey.shade300,
              child: Icon(Icons.person, size: 20, color: Colors.grey.shade800),
            ),

          const SizedBox(width: 8),

          Obx(
            () => Container(
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 244, 244, 245),
                borderRadius: BorderRadius.circular(15),
              ),
              width: MediaQuery.of(context).size.width * 0.6,
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    snapshot['senderUid'] == chatController.senderUid.value
                        ? chatController.senderName.value
                        : chatController.receiverName.value,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  snapshot['type'] == 'text'
                      ? Text(
                          snapshot['message'] ?? '',
                          style: const TextStyle(fontSize: 14),
                        )
                      : InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => FullScreenChatImage(
                                  photoUrl: snapshot['photoUrl'],
                                ),
                              ),
                            );
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              snapshot['photoUrl'],
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      formattedTime,
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 8),

          if (snapshot['senderUid'] == chatController.senderUid.value)
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.blue.shade200,
              child: const Icon(Icons.person, size: 20, color: Colors.black),
            ),
        ],
      ),
    );
  }
}
