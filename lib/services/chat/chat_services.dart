import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chartroom/models/message.dart';

class ChatServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // 🔹 Get chat room id
  String _getChatRoomID(String uid1, String uid2) {
    final ids = [uid1, uid2]..sort();
    return ids.join('_');
  }

  // ✅ GET ALL USERS (except current user)
  Stream<List<Map<String, dynamic>>> getUserStream() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => doc.data())
          .where((user) => user['uid'] != _auth.currentUser?.uid)
          .toList();
    });
  }

  // ✅ SEND MESSAGE
  Future<void> sendMessage(String receiverUid, String message) async {
    if (message.trim().isEmpty) return;

    final currentUser = _auth.currentUser!;
    final chatRoomId = _getChatRoomID(currentUser.uid, receiverUid);

    final newMessage = Message(
      senderID: currentUser.uid,
      senderEmail: currentUser.email ?? '',
      receiverID: receiverUid,
      message: message,
      timestamp: Timestamp.now(),
    );

    await _firestore
        .collection('ChatRooms')
        .doc(chatRoomId)
        .collection('Messages')
        .add(newMessage.toMap());
  }

  // ✅ GET MESSAGES
  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(
      String userId,
      String otherUserId,
      ) {
    final chatRoomId = _getChatRoomID(userId, otherUserId);

    return _firestore
        .collection('ChatRooms')
        .doc(chatRoomId)
        .collection('Messages')
        .orderBy('timestamp')
        .snapshots();
  }
}




