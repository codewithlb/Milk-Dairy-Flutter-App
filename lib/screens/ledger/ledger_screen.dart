import 'package:flutter/material.dart';

import '../../models/farmer.dart';
import '../../models/ledger.dart';
import '../../services/farmer_service.dart';
import '../../services/ledger_service.dart';

class LedgerScreen extends StatefulWidget {
  const LedgerScreen({super.key});

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  final LedgerService _ledgerService = LedgerService();

  List<Farmer> farmers = [];

  Farmer? selectedFarmer;

  final TextEditingController fromDateController =
      TextEditingController();

  final TextEditingController toDateController =
      TextEditingController();

  FarmerLedger? ledger;

  bool loadingFarmers = true;
  bool loadingLedger = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadFarmers();
  }

  @override
  void dispose() {
    fromDateController.dispose();
    toDateController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOAD FARMERS
  // ============================================================

  Future<void> loadFarmers() async {
    try {
      final result = await FarmerService.getFarmers();

      if (!mounted) return;

      setState(() {
        farmers = result;
        loadingFarmers = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingFarmers = false;
        errorMessage = e.toString();
      });
    }
  }

  // ============================================================
  // SELECT DATE
  // ============================================================
Future<void> selectDate(
  TextEditingController controller,
) async {
  final pickedDate = await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime(2020),
    lastDate: DateTime.now(),
  );

  if (pickedDate == null) {
    return;
  }

  final year =
      pickedDate.year.toString().padLeft(4, '0');

  final month =
      pickedDate.month.toString().padLeft(2, '0');

  final day =
      pickedDate.day.toString().padLeft(2, '0');

  controller.text = "$year-$month-$day";
}

  // ============================================================
  // LOAD LEDGER
  // ============================================================

  Future<void> loadLedger() async {
    if (selectedFarmer == null) {
      showMessage(
        "Please select a farmer",
        Colors.red,
      );
      return;
    }

    if (fromDateController.text.trim().isEmpty) {
      showMessage(
        "Please select from date",
        Colors.red,
      );
      return;
    }

    if (toDateController.text.trim().isEmpty) {
      showMessage(
        "Please select to date",
        Colors.red,
      );
      return;
    }

    final fromDate =
        fromDateController.text.trim();

    final toDate =
        toDateController.text.trim();

    print("FROM DATE: [$fromDate]");
    print("TO DATE: [$toDate]");

    if (fromDate.compareTo(toDate) > 0) {
      showMessage(
        "From Date cannot be after To Date",
        Colors.red,
      );
      return;
    }

    setState(() {
      loadingLedger = true;
      ledger = null;
      errorMessage = null;
    });

    try {
      final result =
          await _ledgerService.getLedger(
        farmerId: selectedFarmer!.id,
        fromDate: fromDate,
        toDate: toDate,
      );

      if (!mounted) return;

      setState(() {
        ledger = result;
        loadingLedger = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingLedger = false;
        errorMessage = e.toString();
      });
    }
  }

  // ============================================================
  // SHOW MESSAGE
  // ============================================================

  void showMessage(
    String message,
    Color color,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  // ============================================================
  // STATUS COLOR
  // ============================================================

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "paid":
        return Colors.green;

      case "approved":
        return Colors.blue;

      case "pending":
        return Colors.orange;

      default:
        return Colors.grey;
    }
  }

  // ============================================================
  // SUMMARY CARD
  // ============================================================

  Widget summaryCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Colors.blue,
                size: 27,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PAYMENT HISTORY
  // ============================================================

  Widget paymentHistory() {
    if (ledger == null ||
        ledger!.payments.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Column(
              children: const [
                Icon(
                  Icons.payments_outlined,
                  size: 50,
                  color: Colors.grey,
                ),
                SizedBox(height: 10),
                Text(
                  "No payments found",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: ledger!.payments.map(
        (payment) {
          final color =
              getStatusColor(payment.status);

          return Card(
            margin:
                const EdgeInsets.only(bottom: 8),
            elevation: 2,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: color,
                child: const Icon(
                  Icons.payments,
                  color: Colors.white,
                ),
              ),
              title: Text(
                "Payment #${payment.id}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Padding(
                padding:
                    const EdgeInsets.only(top: 5),
                child: Text(
                  "Amount: ₹${payment.totalAmount.toStringAsFixed(2)}",
                ),
              ),
              trailing: Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius:
                      BorderRadius.circular(20),
                ),
                child: Text(
                  payment.status,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        },
      ).toList(),
    );
  }

  // ============================================================
  // LEDGER CONTENT
  // ============================================================

  Widget ledgerContent() {
    if (ledger == null) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 25),

        // ========================================================
        // FARMER INFORMATION
        // ========================================================

        Card(
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.blue,
                  child: Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedFarmer?.name ??
                            "Unknown Farmer",
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Farmer ID: ${ledger!.farmerId}",
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Period: ${ledger!.fromDate} → ${ledger!.toDate}",
                        style: const TextStyle(
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 15),

        // ========================================================
        // SUMMARY
        // ========================================================

        const Text(
          "Ledger Summary",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        summaryCard(
          icon: Icons.local_drink,
          title: "Total Milk",
          value:
              "${ledger!.totalLiters.toStringAsFixed(2)} L",
        ),

        summaryCard(
          icon: Icons.list_alt,
          title: "Total Collections",
          value:
              "${ledger!.totalCollections}",
        ),

        summaryCard(
          icon: Icons.currency_rupee,
          title: "Total Milk Amount",
          value:
              "₹${ledger!.totalAmount.toStringAsFixed(2)}",
        ),

        const SizedBox(height: 15),

        // ========================================================
        // PAYMENT HISTORY
        // ========================================================

        const Text(
          "Payment History",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        paymentHistory(),
      ],
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Farmer Ledger"),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            onPressed: () {
              loadFarmers();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: loadingFarmers
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : errorMessage != null &&
                  ledger == null
              ? Center(
                  child: Padding(
                    padding:
                        const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 70,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          "Unable to load ledger",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          errorMessage!,
                          textAlign:
                              TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed:
                              loadFarmers,
                          icon: const Icon(
                            Icons.refresh,
                          ),
                          label:
                              const Text("Retry"),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding:
                      const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      // ==================================================
                      // SELECT FARMER
                      // ==================================================

                      DropdownButtonFormField<Farmer>(
                        value: selectedFarmer,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(
                          labelText:
                              "Select Farmer",
                          prefixIcon:
                              Icon(Icons.person),
                          border:
                              OutlineInputBorder(),
                        ),
                        items:
                            farmers.map(
                          (farmer) {
                            return DropdownMenuItem<
                                Farmer>(
                              value: farmer,
                              child: Text(
                                "${farmer.name} "
                                "(ID: ${farmer.id})",
                                overflow:
                                    TextOverflow
                                        .ellipsis,
                              ),
                            );
                          },
                        ).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedFarmer =
                                value;
                            ledger = null;
                            errorMessage = null;
                          });
                        },
                      ),

                      const SizedBox(height: 15),

                      // ==================================================
                      // FROM DATE
                      // ==================================================

                      TextFormField(
                        controller:
                            fromDateController,
                        readOnly: true,
                        decoration:
                            const InputDecoration(
                          labelText: "From Date",
                          prefixIcon: Icon(
                            Icons.calendar_today,
                          ),
                          border:
                              OutlineInputBorder(),
                        ),
                        onTap: () {
                          selectDate(
                            fromDateController,
                          );
                        },
                      ),

                      const SizedBox(height: 15),

                      // ==================================================
                      // TO DATE
                      // ==================================================

                      TextFormField(
                        controller:
                            toDateController,
                        readOnly: true,
                        decoration:
                            const InputDecoration(
                          labelText: "To Date",
                          prefixIcon: Icon(
                            Icons.calendar_today,
                          ),
                          border:
                              OutlineInputBorder(),
                        ),
                        onTap: () {
                          selectDate(
                            toDateController,
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // ==================================================
                      // VIEW LEDGER
                      // ==================================================

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child:
                            ElevatedButton.icon(
                          onPressed:
                              loadingLedger
                                  ? null
                                  : loadLedger,
                          icon: loadingLedger
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color:
                                        Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons
                                      .account_balance_wallet,
                                ),
                          label: Text(
                            loadingLedger
                                ? "Loading..."
                                : "View Ledger",
                            style:
                                const TextStyle(
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),

                      // ==================================================
                      // LEDGER
                      // ==================================================

                      ledgerContent(),
                    ],
                  ),
                ),
    );
  }
}