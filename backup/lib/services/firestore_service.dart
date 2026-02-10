import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/device.dart';
import '../models/usage_history.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- DEVICE CRUD ---

  Stream<List<Device>> getDevices(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('devices')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Device.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> addDevice(String userId, Device device) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('devices')
        .add(device.toMap());
  }

  Future<void> updateDevice(String userId, Device device) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('devices')
        .doc(device.id)
        .update(device.toMap());
  }

  Future<void> deleteDevice(String userId, String deviceId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('devices')
        .doc(deviceId)
        .delete();
  }

  // --- USAGE HISTORY ---

  Stream<List<UsageHistory>> getUsageHistory(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('usage_history')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UsageHistory.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> saveUsageRecord(String userId, UsageHistory record) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('usage_history')
        .add(record.toMap());
  }
}
