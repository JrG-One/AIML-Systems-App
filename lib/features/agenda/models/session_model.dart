import 'package:cloud_firestore/cloud_firestore.dart';

class SessionModel {
  final String id;
  final String title;
  final String description;
  final String speakerName;
  final String speakerId;
  final DateTime startTime;
  final DateTime endTime;
  final String location;
  final String track;

  SessionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.speakerName,
    required this.speakerId,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.track,
  });

  factory SessionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SessionModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      speakerName: data['speaker_name'] ?? '',
      speakerId: data['speaker_id'] ?? '',
      startTime: (data['start_time'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endTime: (data['end_time'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(hours: 1)),
      location: data['location'] ?? '',
      track: data['track'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'speaker_name': speakerName,
      'speaker_id': speakerId,
      'start_time': Timestamp.fromDate(startTime),
      'end_time': Timestamp.fromDate(endTime),
      'location': location,
      'track': track,
    };
  }
}
