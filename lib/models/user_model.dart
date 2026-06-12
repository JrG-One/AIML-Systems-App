import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a registered user / conference delegate.
/// Maps to the `users` root collection in Firestore.
class UserModel {
  final String uid;
  final String email;
  final String name;
  final String? title;
  final String? affiliation;
  final List<String> researchKeywords;
  final String? photoUrl;
  final String? linkedinUrl;
  final String? scholarUrl;
  final List<String> favoriteSessions;
  final String? summary;
  final String? workingOn;
  final List<Map<String, dynamic>> educations;
  final List<Map<String, dynamic>> papers;
  final List<Map<String, dynamic>> patents;
  final String role; // attendee, organizer, speaker, admin
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.uid,
    required this.email,
    required this.name,
    this.title,
    this.affiliation,
    this.researchKeywords = const [],
    this.photoUrl,
    this.linkedinUrl,
    this.scholarUrl,
    this.favoriteSessions = const [],
    this.summary,
    this.workingOn,
    this.educations = const [],
    this.papers = const [],
    this.patents = const [],
    this.role = 'attendee',
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a [UserModel] from a Firestore document snapshot.
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      title: data['title'],
      affiliation: data['affiliation'],
      researchKeywords: List<String>.from(data['research_keywords'] ?? []),
      photoUrl: data['photo_url'],
      linkedinUrl: data['linkedin_url'],
      scholarUrl: data['scholar_url'],
      favoriteSessions: List<String>.from(data['favorite_sessions'] ?? []),
      summary: data['summary'],
      workingOn: data['working_on'],
      educations: List<Map<String, dynamic>>.from(data['educations'] ?? []),
      papers: List<Map<String, dynamic>>.from(data['papers'] ?? []),
      patents: List<Map<String, dynamic>>.from(data['patents'] ?? []),
      role: data['role'] ?? 'attendee',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Serialises the model for Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'title': title,
      'affiliation': affiliation,
      'research_keywords': researchKeywords,
      'photo_url': photoUrl,
      'linkedin_url': linkedinUrl,
      'scholar_url': scholarUrl,
      'favorite_sessions': favoriteSessions,
      'summary': summary,
      'working_on': workingOn,
      'educations': educations,
      'papers': papers,
      'patents': patents,
      'role': role,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  /// Returns a copy with overridden fields.
  UserModel copyWith({
    String? name,
    String? title,
    String? affiliation,
    List<String>? researchKeywords,
    String? photoUrl,
    String? linkedinUrl,
    String? scholarUrl,
    List<String>? favoriteSessions,
    String? summary,
    String? workingOn,
    List<Map<String, dynamic>>? educations,
    List<Map<String, dynamic>>? papers,
    List<Map<String, dynamic>>? patents,
    String? role,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      name: name ?? this.name,
      title: title ?? this.title,
      affiliation: affiliation ?? this.affiliation,
      researchKeywords: researchKeywords ?? this.researchKeywords,
      photoUrl: photoUrl ?? this.photoUrl,
      linkedinUrl: linkedinUrl ?? this.linkedinUrl,
      scholarUrl: scholarUrl ?? this.scholarUrl,
      favoriteSessions: favoriteSessions ?? this.favoriteSessions,
      summary: summary ?? this.summary,
      workingOn: workingOn ?? this.workingOn,
      educations: educations ?? this.educations,
      papers: papers ?? this.papers,
      patents: patents ?? this.patents,
      role: role ?? this.role,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
