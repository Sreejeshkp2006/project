import 'package:flutter/material.dart';
import '../models/device.dart';
import '../models/usage_history.dart';
import '../services/database_service.dart';

class EnergyProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  List<Device> _devices = [];
  List<UsageHistory> _usageHistory = [];
  String? _userId;
  String? _userName;

  List<Device> get devices => _devices;
  List<UsageHistory> get usageHistory => _usageHistory;
  String? get userId => _userId;
  String? get userName => _userName;

  // --- Calculations (Rule-Based) ---

  double get totalDailyEnergyKWh {
    return _devices.fold(0, (sum, device) => sum + device.dailyEnergyKWh);
  }

  double get totalDailyCost {
    return _devices.fold(0, (sum, device) => sum + device.dailyCost);
  }

  double get totalMonthlyEstimatedCost {
    return totalDailyCost * 30;
  }

  double get averageWattage {
    if (_devices.isEmpty) return 0;
    int totalCount = _devices.fold(0, (sum, device) => sum + device.count);
    if (totalCount == 0) return 0;
    double weightedWattage = _devices.fold(0.0, (sum, device) => sum + (device.wattage * device.count));
    return weightedWattage / totalCount;
  }

  // Configurable Alert Threshold (kWh per month)
  double alertThresholdUnits = 150.0;

  bool get isHighUsage {
    // Check if monthly estimated units exceed threshold
    return (totalDailyEnergyKWh * 30) > alertThresholdUnits;
  }

  // --- Realtime Database Integration ---

  void updateUserId(String? id) {
    _userId = id;
    if (id != null) {
      _listenToDevices();
      _listenToProfile();
      // Temporarily disabled usage history listener until RTDB path is confirmed
      // _listenToUsageHistory();
    } else {
      _devices = [];
      _usageHistory = [];
      _userName = null;
    }
    notifyListeners();
  }

  void _listenToDevices() {
    if (_userId == null) return;
    _dbService.getDevices(_userId!).listen((deviceList) {
      _devices = deviceList;
      notifyListeners();
    });
  }

  void _listenToProfile() {
    if (_userId == null) return;
    _dbService.getUserProfile(_userId!).listen((profile) {
      if (profile != null) {
        _userName = profile['name'];
        notifyListeners();
      }
    });
  }

  Future<void> addDevice(Device device) async {
    if (_userId != null) {
      await _dbService.addDevice(_userId!, device);
    }
  }

  Future<void> deleteDevice(String deviceId) async {
    if (_userId != null) {
      await _dbService.deleteDevice(_userId!, deviceId);
    }
  }
}
