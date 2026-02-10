import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import '../models/device.dart';

class PdfService {
  Future<File> generateReport(List<Device> devices, double totalKWh, double totalCost) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(level: 0, text: 'EnergEye Consumption Report'),
              pw.SizedBox(height: 20),
              pw.Text('HouseHold Summary', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Divider(),
              pw.Text('Total Daily Consumption: ${totalKWh.toStringAsFixed(2)} kWh'),
              pw.Text('Total Daily Cost: INR ${totalCost.toStringAsFixed(2)}'),
              pw.Text('Monthly Estimated Cost: INR ${(totalCost * 30).toStringAsFixed(2)}'),
              pw.SizedBox(height: 20),
              pw.Text('Device Breakdown', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headers: ['Device', 'Wattage', 'Qty', 'Hours', 'Daily kWh'],
                data: devices.map((d) => [
                  d.name,
                  '${d.wattage}W',
                  'x${d.count}',
                  '${d.hours}h',
                  d.dailyEnergyKWh.toStringAsFixed(2),
                ]).toList(),
              ),
              pw.SizedBox(height: 30),
              pw.Header(level: 1, text: 'Energy Saving Tips'),
              pw.Bullet(text: 'Switch off standby devices to save up to 10% on bills.'),
              pw.Bullet(text: 'Use LED bulbs instead of incandescent lighting.'),
              pw.Bullet(text: 'Set AC temperature to 24-26°C for optimal efficiency.'),
            ],
          );
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File("${output.path}/EnergEye_Report_${DateTime.now().millisecondsSinceEpoch}.pdf");
    await file.writeAsBytes(await pdf.save());
    return file;
  }
}
