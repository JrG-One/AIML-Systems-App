import 'package:cloud_firestore/cloud_firestore.dart';

class Comment {
  final String userId;
  final String userName;
  final String text;
  final DateTime timestamp;

  Comment({
    required this.userId,
    required this.userName,
    required this.text,
    required this.timestamp,
  });

  factory Comment.fromMap(Map<String, dynamic> map) {
    return Comment(
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? 'Anonymous',
      text: map['text'] ?? '',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}

class Question {
  final String id;
  final String type; // 'general' or 'session'
  final String? sessionId;
  final String targetName; // e.g., "General Chat", "Dr. Rajeev Rastogi"
  final String userId;
  final String userName;
  final String text;
  final DateTime timestamp;
  final List<String> upvotes;
  final int upvoteCount;
  final List<Comment> comments;
  final bool isAnswered;
  final bool isApproved;

  Question({
    required this.id,
    required this.type,
    this.sessionId,
    required this.targetName,
    required this.userId,
    required this.userName,
    required this.text,
    required this.timestamp,
    required this.upvotes,
    required this.upvoteCount,
    this.comments = const [],
    this.isAnswered = false,
    this.isApproved = false,
  });

  factory Question.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Question(
      id: doc.id,
      type: data['type'] ?? 'general',
      sessionId: data['sessionId'],
      targetName: data['targetName'] ?? 'General Chat',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Anonymous',
      text: data['text'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      upvotes: List<String>.from(data['upvotes'] ?? []),
      upvoteCount: data['upvoteCount'] ?? 0,
      comments: (data['comments'] as List? ?? [])
          .map((c) => Comment.fromMap(c as Map<String, dynamic>))
          .toList(),
      isAnswered: data['isAnswered'] ?? false,
      isApproved: data['isApproved'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'type': type,
      'sessionId': sessionId,
      'targetName': targetName,
      'userId': userId,
      'userName': userName,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'upvotes': upvotes,
      'upvoteCount': upvoteCount,
      'comments': comments.map((c) => c.toMap()).toList(),
      'isAnswered': isAnswered,
      'isApproved': isApproved,
    };
  }

  Question copyWith({
    String? id,
    String? type,
    String? sessionId,
    String? targetName,
    String? userId,
    String? userName,
    String? text,
    DateTime? timestamp,
    List<String>? upvotes,
    int? upvoteCount,
    List<Comment>? comments,
    bool? isAnswered,
    bool? isApproved,
  }) {
    return Question(
      id: id ?? this.id,
      type: type ?? this.type,
      sessionId: sessionId ?? this.sessionId,
      targetName: targetName ?? this.targetName,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      upvotes: upvotes ?? this.upvotes,
      upvoteCount: upvoteCount ?? this.upvoteCount,
      comments: comments ?? this.comments,
      isAnswered: isAnswered ?? this.isAnswered,
      isApproved: isApproved ?? this.isApproved,
    );
  }
}
