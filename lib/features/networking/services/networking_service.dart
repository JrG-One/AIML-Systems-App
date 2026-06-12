import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nearby_connections/nearby_connections.dart';
import '../../../../models/user_model.dart';

class ConnectionRequest {
  final String id;
  final String requesterId;
  final String recipientId;
  final String status;
  final DateTime createdAt;

  ConnectionRequest({
    required this.id,
    required this.requesterId,
    required this.recipientId,
    required this.status,
    required this.createdAt,
  });

  factory ConnectionRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ConnectionRequest(
      id: doc.id,
      requesterId: data['requesterId'] ?? '',
      recipientId: data['recipientId'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class NetworkingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Strategy strategy = Strategy.P2P_STAR;

  // 1. Hardware Proximity: Start Advertising
  Future<bool> startAdvertising(String currentUserId) async {
    try {
      return await Nearby().startAdvertising(
        currentUserId, // We advertise our UID as the endpoint name
        strategy,
        onConnectionInitiated: (id, info) {},
        onConnectionResult: (id, status) {},
        onDisconnected: (id) {},
      );
    } catch (e) {
      print('Advertising failed: $e');
      return false;
    }
  }

  // 1b. Hardware Proximity: Start Discovery
  Future<bool> startDiscovery(
    String currentUserId, {
    required void Function(String endpointId, String endpointName, String serviceId) onEndpointFound,
    required void Function(String? endpointId) onEndpointLost,
  }) async {
    try {
      return await Nearby().startDiscovery(
        currentUserId,
        strategy,
        onEndpointFound: onEndpointFound,
        onEndpointLost: onEndpointLost,
      );
    } catch (e) {
      print('Discovery failed: $e');
      return false;
    }
  }

  // 1c. Stop Hardware Proximity
  void stopHardwareProximity() {
    Nearby().stopAdvertising();
    Nearby().stopDiscovery();
    Nearby().stopAllEndpoints();
  }

  // 2. Send Connection Request
  Future<void> sendRequest(String requesterId, String recipientId) async {
    // Prevent duplicate pending requests
    final existing = await _firestore.collection('connections')
      .where('requesterId', isEqualTo: requesterId)
      .where('recipientId', isEqualTo: recipientId)
      .where('status', isEqualTo: 'pending')
      .get();
      
    if (existing.docs.isNotEmpty) {
      throw Exception('Connection request already pending.');
    }

    await _firestore.collection('connections').add({
      'requesterId': requesterId,
      'recipientId': recipientId,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // 3. Get incoming connection requests
  Stream<List<ConnectionRequest>> watchIncomingRequests(String userId) {
    return _firestore.collection('connections')
      .where('recipientId', isEqualTo: userId)
      .where('status', isEqualTo: 'pending')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => ConnectionRequest.fromFirestore(doc)).toList());
  }

  // 4. Update request status
  Future<void> updateRequestStatus(String requestId, String status) async {
    await _firestore.collection('connections').doc(requestId).update({
      'status': status,
    });
  }

  // Helper to fetch user details for incoming requests
  Future<UserModel?> getUserById(String uid) async {
    try {
      final doc = await _firestore.collection('aimlsystems_users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
