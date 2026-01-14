import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:smart_steganography/widgets/message_widget.dart';

import '../controller/chat_controller.dart';
import '../controller/user_controller.dart';

class ChatDetailScreen extends StatefulWidget {
  final String name;

  final String receiverUid;
  ChatDetailScreen({required this.name, required this.receiverUid});

  _ChatDetailScreenState createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final ChatController chatController = Get.find<ChatController>();
  final UserController userController = Get.find<UserController>();
  final ScrollController _scrollController = ScrollController();

  var listItem;

  late File imageFile;

  @override
  void initState() {
    super.initState();
    chatController.receiverUid.value = widget.receiverUid;
    initialize();
  }

  void initialize() async {
    await chatController.fetchUserNames();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff98dce1), Color(0xff3f5efb)],
              stops: [0.25, 0.75],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Obx(
          () => Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.3),
                child: const Icon(Icons.person, color: Colors.black),
              ),
              const SizedBox(width: 10),
              Text(
                chatController.receiverName.value,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),

      body: chatController.senderUid.value.isEmpty
          ? Container(child: CircularProgressIndicator())
          : Column(children: [ChatMessagesListWidget()]),
      bottomNavigationBar: Container(height: 100, child: ChatInputWidget()),
    );
  }

  Widget ChatInputWidget() {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff98dce1), Color(0xff3f5efb)],
            stops: [0.25, 0.75],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: EdgeInsets.only(bottom: 10),
        height: kToolbarHeight,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4.0),
                child: IconButton(
                  splashColor: Colors.white,
                  icon: Icon(Icons.camera_alt, color: Colors.black),
                  onPressed: chatController.onPickImage,
                ),
              ),
            ),
            Expanded(
              flex: 8,
              child: TextFormField(
                controller: chatController.messageController,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 2,
                    horizontal: 8,
                  ),
                  hintText: "Enter message...",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
                onFieldSubmitted: (value) {
                  chatController.messageController.text = value;
                },
              ),
            ),
            Expanded(
              flex: 2,
              child: Obx(
                () => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: chatController.isSending.value
                      ? Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Container(
                            width: 20,
                            height: 25,
                            child: CircularProgressIndicator(
                              color: Colors.black,
                              strokeWidth: 3,
                            ),
                          ),
                        )
                      : IconButton(
                          splashColor: Colors.white,
                          icon: Icon(Icons.send, color: Colors.black),
                          onPressed: chatController.onMessageSend,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget ChatMessagesListWidget() {
    return Flexible(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff98dce1), Color(0xff3f5efb)],
            stops: [0.25, 0.75],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: StreamBuilder(
          stream: FirebaseFirestore.instance
              .collection('messages')
              .doc(chatController.senderUid.value)
              .collection(widget.receiverUid)
              .orderBy('timestamp', descending: false)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            } else {
              listItem = snapshot.data!.docs;
              return ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.all(0.0),
                itemBuilder: (context, index) {
                  return MessageWidget(
                    chatController: chatController,
                    context: context,
                    snapshot: snapshot.data!.docs[index],
                  );
                },
                itemCount: snapshot.data!.docs.length,
              );
            }
          },
        ),
      ),
    );
  }
}
