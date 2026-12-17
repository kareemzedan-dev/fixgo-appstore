/// data/data_sources_impl/chat_remote_data_source_impl.dart

library;

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

import '../data_sources/chat_remote_data_source.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

@LazySingleton(as: ChatRemoteDataSource)
class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;
  final FirebaseStorage storage;

  ChatRemoteDataSourceImpl(this.firestore, this.auth, this.storage);

  String? get currentUserId => auth.currentUser?.uid;

  @override
  Stream<List<ChatModel>> getChats() {
    if (currentUserId == null) {
      return Stream.value([]);
    }

    final myId = currentUserId!;

    // Profiles of the other users, fetched once per subscription instead of
    // re-reading every profile each time any chat changes.
    final profiles = <String, Future<Map<String, dynamic>>>{};

    Future<Map<String, dynamic>> profileOf(String userId) {
      if (userId.isEmpty) return Future.value(const {});
      return profiles.putIfAbsent(userId, () async {
        try {
          final userDoc = await firestore.collection("users").doc(userId).get();
          return userDoc.data() ?? const {};
        } catch (_) {
          // Don't cache failures; try again on the next snapshot.
          profiles.remove(userId);
          return const {};
        }
      });
    }

    return firestore
        .collection("chats")
        .where("users", arrayContains: myId)
        .orderBy("timestamp", descending: true)
        .snapshots()
        .asyncMap((snapshot) {
          return Future.wait(
            snapshot.docs.map((doc) async {
              final data = doc.data();

              final users = List<String>.from(data["users"] ?? []);

              final otherUserId = users.firstWhere(
                (id) => id != myId,
                orElse: () => "",
              );

              final userData = await profileOf(otherUserId);

              final unreadMap = Map<String, dynamic>.from(
                data["unreadCounts"] ?? {},
              );

              return ChatModel(
                chatId: doc.id,
                otherUserId: otherUserId,
                userName: userData["name"] ?? "",
                userImage: userData["imageUrl"] ?? "",
                lastMessage: data["lastMessage"] ?? "",
                lastDate: data["timestamp"]?.toDate().toString() ?? "",
                unreadCount: unreadMap[myId] ?? 0,
              );
            }),
          );
        });
  }

  /// Newest messages first, at most [limit] of them.
  @override
  Stream<List<MessageModel>> getMessages({
    required String chatId,
    int limit = 50,
  }) {
    return firestore
        .collection("chats")
        .doc(chatId)
        .collection("messages")
        .orderBy("index", descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((e) => MessageModel.fromMap(e.data(), e.id))
              .toList();
        });
  }

  @override
  Future<void> sendMessage({
    required String otherUserId,
    required String text,
    required String type,
  }) async {
    if (currentUserId == null) {
      return;
    }

    final senderId = currentUserId!;

    final ids = [senderId, otherUserId]..sort();

    final chatId = "${ids[0]}_${ids[1]}";

    final chatRef = firestore.collection("chats").doc(chatId);

    await firestore.runTransaction((transaction) async {
      final chatSnapshot = await transaction.get(chatRef);

      int lastIndex = 0;

      if (chatSnapshot.exists) {
        final data = chatSnapshot.data()!;

        lastIndex = data["lastMessageIndex"] ?? 0;
      }

      final newIndex = lastIndex + 1;

      final messageRef = chatRef.collection("messages").doc();

      transaction.set(messageRef, {
        "text": text,
        "senderId": senderId, // ✅ صح
        "receiverId": otherUserId, // ✅ مهم جدًا
        "timestamp": FieldValue.serverTimestamp(),
        "index": newIndex,
        "isRead": false,
        "type": type,
      });

      /// الحل الصحيح الكامل
      final oldData = chatSnapshot.data() ?? {};

      final oldUnreadMap = Map<String, dynamic>.from(
        oldData["unreadCounts"] ?? {},
      );

      final receiverUnread = oldUnreadMap[otherUserId] ?? 0;

      transaction.set(chatRef, {
        "chatId": chatId,

        "users": ids,

        "lastMessage": type == "image"
            ? "📷 صورة"
            : type == "document"
            ? "📄 مستند مرفق"
            : text,

        "timestamp": FieldValue.serverTimestamp(),

        "lastMessageIndex": newIndex,

        /// الصحيح فقط
        /// map نظيف
        "unreadCounts": {senderId: 0, otherUserId: receiverUnread + 1},
      }, SetOptions(merge: true));
    });
  }

  @override
  Future<void> sendImage({required String otherUserId}) async {
    final picker = ImagePicker();

    // Sent at original size and quality (no resizing/compression).
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked == null) {
      return;
    }

    final ref = storage.ref(
      "chat_images/${DateTime.now().millisecondsSinceEpoch}",
    );

    String url;

    if (kIsWeb) {
      final bytes = await picked.readAsBytes();

      final task = await ref.putData(bytes);

      url = await task.ref.getDownloadURL();
    } else {
      final file = File(picked.path);

      final task = await ref.putFile(file);

      url = await task.ref.getDownloadURL();
    }

    await sendMessage(otherUserId: otherUserId, text: url, type: "image");
  }

  @override
  Future<void> sendDocument({required String otherUserId}) async {
    final result = await FilePicker.pickFiles(
      type: FileType.any,
      withData: true,
    );

    if (result == null || result.files.isEmpty) {
      return;
    }

    final pickedFile = result.files.first;

    final ref = storage.ref(
      "chat_docs/${DateTime.now().millisecondsSinceEpoch}_${pickedFile.name}",
    );

    String url;

    if (kIsWeb) {
      final bytes = pickedFile.bytes!;

      final task = await ref.putData(bytes);

      url = await task.ref.getDownloadURL();
    } else {
      final file = File(pickedFile.path!);

      final task = await ref.putFile(file);

      url = await task.ref.getDownloadURL();
    }

    await sendMessage(otherUserId: otherUserId, text: url, type: "document");
  }

  @override
  Future<void> markAsRead({required String chatId}) async {
    if (currentUserId == null) {
      return;
    }

    final myId = currentUserId!;

    // Single write on the nested field — no need to read the chat first.
    try {
      await firestore.collection("chats").doc(chatId).update({
        FieldPath(["unreadCounts", myId]): 0,
      });
    } on FirebaseException catch (e) {
      // The chat document doesn't exist yet (no message sent so far).
      if (e.code != "not-found") rethrow;
    }
  }

  @override
  Future<void> deleteChat({required String chatId}) async {
    final chatRef = firestore.collection("chats").doc(chatId);

    /// حذف الرسائل — in batches (max 500 writes per batch) instead of one
    /// network round trip per message.
    final messagesSnapshot = await chatRef.collection("messages").get();
    final docs = messagesSnapshot.docs;

    for (var i = 0; i < docs.length; i += 450) {
      final batch = firestore.batch();
      for (final doc in docs.skip(i).take(450)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }

    /// حذف الشات نفسه
    await chatRef.delete();
  }
}
