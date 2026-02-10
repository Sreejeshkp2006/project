class Device {
  final String id;
  final String name;
  final double wattage;
  final double hours;
  final double rate;
  final int count;

  Device({
    required this.id,
    required this.name,
    required this.wattage,
    required this.hours,
    required this.rate,
    this.count = 1,
  });

  // Daily Energy (kWh) = (Wattage × Hours × Count) / 1000
  double get dailyEnergyKWh => (wattage * hours * count) / 1000;

  // Daily Cost = Daily Energy × Rate per Unit
  double get dailyCost => dailyEnergyKWh * rate;

  // Monthly Estimate = Daily Cost × 30
  double get monthlyEstimate => dailyCost * 30;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'wattage': wattage,
      'hours': hours,
      'rate': rate,
      'count': count,
    };
  }

  factory Device.fromMap(Map<String, dynamic> map, String id) {
    return Device(
      id: id,
      name: map['name'] ?? '',
      wattage: (map['wattage'] ?? 0).toDouble(),
      hours: (map['hours'] ?? 0).toDouble(),
      rate: (map['rate'] ?? 0).toDouble(),
      count: map['count'] ?? 1,
    );
  }
}
