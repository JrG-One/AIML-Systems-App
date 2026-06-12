import 'package:flutter/foundation.dart';
import '../../../../models/user_model.dart';
import '../services/networking_service.dart';

class NetworkingProvider extends ChangeNotifier {
  final NetworkingService _service;
  
  NetworkingProvider(this._service);

  bool _isScanning = false;
  bool get isScanning => _isScanning;

  List<UserModel> _discoveredUsers = [];
  List<UserModel> get discoveredUsers => _discoveredUsers;
  
  String? _error;
  String? get error => _error;

  // Map to track endpointId to User UID
  final Map<String, String> _endpointIdToUid = {};

  Future<void> scanForUsers(String currentUserId) async {
    if (_isScanning) return;
    
    _isScanning = true;
    _error = null;
    _discoveredUsers = [];
    _endpointIdToUid.clear();
    notifyListeners();

    try {
      if (!kIsWeb) {
        // Start Advertising our UID
        await _service.startAdvertising(currentUserId);
        
        // Start Discovery
        await _service.startDiscovery(
          currentUserId,
          onEndpointFound: (endpointId, endpointName, serviceId) async {
            if (endpointName == currentUserId) return; // Skip self

            // Fetch the user's profile from Firestore using the discovered UID
            final user = await _service.getUserById(endpointName);
            if (user != null) {
              if (!_discoveredUsers.any((u) => u.uid == user.uid)) {
                _discoveredUsers.add(user);
                _endpointIdToUid[endpointId] = user.uid;
                notifyListeners();
              }
            }
          },
          onEndpointLost: (endpointId) {
            // Remove user if they go out of range
            final uid = _endpointIdToUid[endpointId];
            if (uid != null) {
              _discoveredUsers.removeWhere((u) => u.uid == uid);
              _endpointIdToUid.remove(endpointId);
              notifyListeners();
            }
          },
        );
      } else {
        _error = 'Hardware Proximity is not supported on Web.';
        _isScanning = false;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      _isScanning = false;
      notifyListeners();
    }
  }

  void stopScanning() {
    _service.stopHardwareProximity();
    _isScanning = false;
    notifyListeners();
  }

  Future<void> sendConnectionRequest(String requesterId, String recipientId) async {
    await _service.sendRequest(requesterId, recipientId);
  }

  Stream<List<ConnectionRequest>> watchIncomingRequests(String currentUserId) {
    return _service.watchIncomingRequests(currentUserId);
  }
  
  Future<void> acceptRequest(String requestId) async {
    await _service.updateRequestStatus(requestId, 'accepted');
  }

  Future<void> declineRequest(String requestId) async {
    await _service.updateRequestStatus(requestId, 'rejected');
  }

  Future<UserModel?> getUserDetails(String uid) async {
    return await _service.getUserById(uid);
  }
}
