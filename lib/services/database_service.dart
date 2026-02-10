import 'package:firebase_database/firebase_database.dart';
import '../models/device.dart';

class DatabaseService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // --- DEVICE CRUD using Realtime Database ---

  Stream<List<Device>> getDevices(String userId) {
    return _db.ref('users/$userId/devices').onValue.map((event) {
      final Map<dynamic, dynamic>? data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      
      return data.entries.map((entry) {
        final Map<String, dynamic> deviceMap = Map<String, dynamic>.from(entry.value);
        return Device.fromMap(deviceMap, entry.key);
      }).toList();
    });
  }

  Stream<Map<String, dynamic>?> getUserProfile(String userId) {
    return _db.ref('users/$userId').onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return null;
      return Map<String, dynamic>.from(data as Map);
    });
  }

  Future<void> addDevice(String userId, Device device) {
    // Generate a new unique key for the device under the user's node
    final newDeviceRef = _db.ref('users/$userId/devices').push();
    return newDeviceRef.set(device.toMap());
  }

  Future<void> updateDevice(String userId, Device device) {
    return _db.ref('users/$userId/devices/${device.id}').update(device.toMap());
  }

  Future<void> deleteDevice(String userId, String deviceId) {
    return _db.ref('users/$userId/devices/$deviceId').remove();
  }
}
