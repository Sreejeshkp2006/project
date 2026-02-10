import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/energy_provider.dart';
import '../models/device.dart';

class DeviceListScreen extends StatelessWidget {
  const DeviceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final energyProvider = context.watch<EnergyProvider>();
    final devices = energyProvider.devices;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: const Text('My Devices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddDeviceDialog(context, energyProvider),
          )
        ],
      ),
      body: devices.isEmpty
          ? const Center(child: Text('No devices added yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: devices.length,
              itemBuilder: (context, index) {
                final device = devices[index];
                return _buildDeviceCard(context, device, energyProvider);
              },
            ),
    );
  }

  Widget _buildDeviceCard(BuildContext context, Device device, EnergyProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green, 
          child: Text('${device.count}x', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))
        ),
        title: Text(device.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${device.wattage}W | ${device.hours}h/day | ₹${device.rate}/unit'),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.redAccent),
          onPressed: () => provider.deleteDevice(device.id),
        ),
      ),
    );
  }

  void _showAddDeviceDialog(BuildContext context, EnergyProvider provider) {
    final nameController = TextEditingController();
    final wattController = TextEditingController();
    final hourController = TextEditingController();
    final rateController = TextEditingController(text: '8.0');
    final countController = TextEditingController(text: '1');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Device'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Device Name (e.g. AC)')),
            TextField(controller: wattController, decoration: const InputDecoration(labelText: 'Wattage (W)'), keyboardType: TextInputType.number),
            TextField(controller: hourController, decoration: const InputDecoration(labelText: 'Daily Hours (h)'), keyboardType: TextInputType.number),
            TextField(controller: rateController, decoration: const InputDecoration(labelText: 'Rate (₹/kWh)'), keyboardType: TextInputType.number),
            TextField(controller: countController, decoration: const InputDecoration(labelText: 'Quantity (Count)'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final device = Device(
                id: '',
                name: nameController.text,
                wattage: double.tryParse(wattController.text) ?? 0,
                hours: double.tryParse(hourController.text) ?? 0,
                rate: double.tryParse(rateController.text) ?? 0,
                count: int.tryParse(countController.text) ?? 1,
              );
              provider.addDevice(device);
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
