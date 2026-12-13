import 'package:flutter/material.dart';

import '../../models/report.dart';
import '../../services/report_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final ReportService _service = ReportService();

  DateTime selectedDate = DateTime.now();

  DailyReport? report;

  bool loading = false;

  Future<void> loadReport() async {
    setState(() {
      loading = true;
    });

    try {
      final data = await _service.getDailyReport(selectedDate);

      setState(() {
        report = data;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    setState(() {
      loading = false;
    });
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });

      loadReport();
    }
  }

  @override
  void initState() {
    super.initState();
    loadReport();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Report"),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : report == null
              ? const Center(child: Text("No Data"))
              : RefreshIndicator(
                  onRefresh: loadReport,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [

                      ElevatedButton.icon(
                        onPressed: pickDate,
                        icon: const Icon(Icons.calendar_today),
                        label: Text(
                          "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                        ),
                      ),

                      const SizedBox(height: 20),

                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.water_drop),
                          title: const Text("Total Liters"),
                          trailing: Text(
                            report!.totalLiters.toStringAsFixed(2),
                          ),
                        ),
                      ),

                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.currency_rupee),
                          title: const Text("Total Amount"),
                          trailing: Text(
                            "₹ ${report!.totalAmount.toStringAsFixed(2)}",
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "Collections",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      ...report!.collections.map(
                        (item) => Card(
                          child: ListTile(
                            title: Text(
                              "Farmer ID : ${item.farmerId}",
                            ),
                            subtitle: Text(
                              "Quantity : ${item.quantity} L",
                            ),
                            trailing: Text(
                              "₹ ${item.amount}",
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}