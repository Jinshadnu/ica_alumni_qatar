import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatTabPage extends StatefulWidget {
  const ChatTabPage({super.key});

  @override
  State<ChatTabPage> createState() => _ChatTabPageState();
}

class _ChatTabPageState extends State<ChatTabPage> {
  final TextEditingController _messageController = TextEditingController();
  bool _sending = false;

  Stream<QuerySnapshot<Map<String, dynamic>>> _messagesStream({
    required String mainBatchKey,
  }) {
    return FirebaseFirestore.instance
        .collection('batch_chats')
        .doc(mainBatchKey)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots();
  }

  Future<void> _sendMessage({
    required String uid,
    required String mainBatchKey,
    required String senderName,
  }) async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() => _sending = true);
    try {
      await FirebaseFirestore.instance
          .collection('batch_chats')
          .doc(mainBatchKey)
          .collection('messages')
          .add({
        'text': text,
        'createdBy': uid,
        'createdByName': senderName,
        'createdAt': Timestamp.now(),
      });
      _messageController.clear();
    } on FirebaseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? e.code)),
        );
      }
      return;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    final userDocStream = uid == null
        ? null
        : FirebaseFirestore.instance.collection('users').doc(uid).snapshots();

    return Scaffold(
      backgroundColor: darkGreen,
      body: uid == null
          ? const Center(
              child: Text(
                'Please login to use Batch Chat',
                style: TextStyle(color: Colors.white),
              ),
            )
          : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: userDocStream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return const Center(
                    child: Text(
                      'Failed to load your profile',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                final userData = snap.data?.data() ?? const <String, dynamic>{};
                final batchName =
                    (userData['batchName'] as String?)?.trim().isNotEmpty ==
                            true
                        ? (userData['batchName'] as String).trim()
                        : 'My Batch';
                final mainBatchKeyRaw =
                    (userData['mainBatchKey'] as String?) ?? '';
                final mainBatchKeyTrimmed = mainBatchKeyRaw.trim();
                final senderName =
                    (userData['name'] as String?)?.trim().isNotEmpty == true
                        ? (userData['name'] as String).trim()
                        : 'Member';

                debugPrint(
                  'BatchChat runtime: uid=$uid mainBatchKeyRaw="$mainBatchKeyRaw" batchName="$batchName" senderName="$senderName"',
                );

                return Column(
                  children: [
                    SafeArea(
                      bottom: false,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () =>
                                      Navigator.of(context).maybePop(),
                                  icon: const Icon(Icons.arrow_back,
                                      color: Colors.white),
                                ),
                                const Expanded(
                                  child: Center(
                                    child: Text(
                                      'Batch Chat',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.22),
                                    ),
                                  ),
                                  constraints:
                                      const BoxConstraints(maxWidth: 120),
                                  child: Text(
                                    batchName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Dani M, Maria, Nik, Ksenia, Eugene, Mat...',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(24),
                            topRight: Radius.circular(24),
                          ),
                        ),
                        child: mainBatchKeyTrimmed.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    'Your batch is not set yet. Please update your profile and try again.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.black.withOpacity(0.6),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              )
                            : Column(
                                children: [
                                  Expanded(
                                    child: StreamBuilder<
                                        QuerySnapshot<Map<String, dynamic>>>(
                                      stream: _messagesStream(
                                          mainBatchKey: mainBatchKeyRaw),
                                      builder: (context, msgSnap) {
                                        if (msgSnap.hasError) {
                                          return Center(
                                            child: Text(
                                              'Failed to load messages',
                                              style: TextStyle(
                                                color: Colors.black
                                                    .withOpacity(0.6),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          );
                                        }

                                        if (msgSnap.connectionState ==
                                            ConnectionState.waiting) {
                                          return const Center(
                                            child: CircularProgressIndicator(),
                                          );
                                        }

                                        final docs =
                                            msgSnap.data?.docs ?? const [];

                                        if (docs.isEmpty) {
                                          return Center(
                                            child: Text(
                                              'No messages yet',
                                              style: TextStyle(
                                                color: Colors.black
                                                    .withOpacity(0.6),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          );
                                        }

                                        return ListView.builder(
                                          reverse: true,
                                          padding: const EdgeInsets.fromLTRB(
                                              16, 16, 16, 8),
                                          itemCount: docs.length,
                                          itemBuilder: (context, index) {
                                            final data = docs[index].data();
                                            final message =
                                                (data['text'] as String?)
                                                        ?.trim() ??
                                                    '';
                                            final createdBy =
                                                (data['createdBy'] as String?)
                                                        ?.trim() ??
                                                    '';
                                            final ts = data['createdAt'];
                                            DateTime? dt;
                                            if (ts is Timestamp) {
                                              dt = ts.toDate();
                                            }

                                            final time = dt == null
                                                ? ''
                                                : TimeOfDay.fromDateTime(dt)
                                                    .format(context);

                                            return _buildMessageBubble(
                                              message,
                                              time,
                                              createdBy == uid,
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                  _buildInputArea(
                                    darkGreen,
                                    canSend: !_sending,
                                    onSend: () => _sendMessage(
                                      uid: uid,
                                      mainBatchKey: mainBatchKeyRaw,
                                      senderName: senderName,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildMessageBubble(String message, String time, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(12),
              topRight: const Radius.circular(12),
              bottomLeft: isMe ? const Radius.circular(12) : Radius.zero,
              bottomRight: isMe ? Radius.zero : const Radius.circular(12),
            ),
          ),
          color: isMe
              ? const Color(0xFFDCF8C6)
              : Colors.white, // WhatsApp Sent/Received logic
          margin: const EdgeInsets.symmetric(vertical: 5),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                    left: 12, right: 30, top: 10, bottom: 25),
                child: Text(
                  message,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              Positioned(
                bottom: 4,
                right: 10,
                child: Row(
                  children: [
                    Text(
                      time,
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                    if (isMe) const SizedBox(width: 5),
                    if (isMe)
                      const Icon(Icons.done_all, size: 16, color: Colors.blue),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea(
    Color themeColor, {
    required VoidCallback onSend,
    required bool canSend,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      color: Colors.transparent,
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      spreadRadius: 2,
                      blurRadius: 5,
                    )
                  ]),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.emoji_emotions_outlined,
                        color: Colors.grey),
                    onPressed: () {},
                  ),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: "Message",
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.attach_file, color: Colors.grey),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: themeColor,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: themeColor.withOpacity(0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: IconButton(
              icon: Icon(
                canSend ? Icons.send : Icons.hourglass_top,
                color: Colors.white,
                size: 20,
              ),
              onPressed: canSend ? onSend : null,
            ),
          )
        ],
      ),
    );
  }
}
