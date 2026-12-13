import 'dart:html' as html;

import 'package:flutter/material.dart';

import '../../models/payment.dart';
import '../../models/farmer.dart';
import '../../services/payment_service.dart';
import '../../services/farmer_service.dart';

class PaymentListScreen extends StatefulWidget {
  const PaymentListScreen({super.key});

  @override
  State<PaymentListScreen> createState() => _PaymentListScreenState();
}

class _PaymentListScreenState extends State<PaymentListScreen> {
  final PaymentService _service = PaymentService();

  List<Payment> payments = [];

  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadPayments();
  }

  // ============================================================
  // LOAD PAYMENTS
  // ============================================================

  Future<void> loadPayments() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final result = await _service.getAllPayments();

      if (!mounted) return;

      setState(() {
        payments = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = e.toString();
      });
    }
  }

  // ============================================================
  // GENERATE PAYMENT
  // ============================================================

  Future<void> generatePayment() async {
    List<Farmer> farmerList;

    try {
      farmerList = await FarmerService.getFarmers();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Unable to load farmers: $e"),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    if (!mounted) return;

    if (farmerList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No farmers found"),
          backgroundColor: Colors.orange,
        ),
      );

      return;
    }

    Farmer? selectedFarmer;

    final fromDateController = TextEditingController();
    final toDateController = TextEditingController();

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        bool generating = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> selectDate(
              TextEditingController controller,
            ) async {
              final pickedDate = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );

              if (pickedDate != null) {
                controller.text =
                    "${pickedDate.year.toString().padLeft(4, '0')}-"
                    "${pickedDate.month.toString().padLeft(2, '0')}-"
                    "${pickedDate.day.toString().padLeft(2, '0')}";
              }
            }

            Future<void> submit() async {
              if (!formKey.currentState!.validate()) {
                return;
              }

              if (selectedFarmer == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Please select a farmer"),
                    backgroundColor: Colors.red,
                  ),
                );

                return;
              }

              final fromDate = fromDateController.text.trim();
              final toDate = toDateController.text.trim();

              if (fromDate.compareTo(toDate) > 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "From Date cannot be after To Date",
                    ),
                    backgroundColor: Colors.red,
                  ),
                );

                return;
              }

              setDialogState(() {
                generating = true;
              });

              try {
                await _service.calculatePayment(
                  farmerId: selectedFarmer!.id,
                  fromDate: fromDate,
                  toDate: toDate,
                );

                if (!context.mounted) return;

                Navigator.pop(dialogContext, true);
              } catch (e) {
                setDialogState(() {
                  generating = false;
                });

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "Payment generation failed: $e",
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }

            return AlertDialog(
              title: const Text("Generate Payment"),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ==================================================
                      // FARMER
                      // ==================================================

                      DropdownButtonFormField<Farmer>(
                        value: selectedFarmer,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: "Select Farmer",
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                        items: farmerList.map((farmer) {
                          return DropdownMenuItem<Farmer>(
                            value: farmer,
                            child: Text(
                              farmer.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: generating
                            ? null
                            : (value) {
                                setDialogState(() {
                                  selectedFarmer = value;
                                });
                              },
                        validator: (value) {
                          if (value == null) {
                            return "Please select a farmer";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // ==================================================
                      // FROM DATE
                      // ==================================================

                      TextFormField(
                        controller: fromDateController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: "From Date",
                          prefixIcon: Icon(
                            Icons.calendar_today,
                          ),
                          border: OutlineInputBorder(),
                        ),
                        onTap: generating
                            ? null
                            : () {
                                selectDate(fromDateController);
                              },
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return "Select from date";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // ==================================================
                      // TO DATE
                      // ==================================================

                      TextFormField(
                        controller: toDateController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: "To Date",
                          prefixIcon: Icon(
                            Icons.calendar_today,
                          ),
                          border: OutlineInputBorder(),
                        ),
                        onTap: generating
                            ? null
                            : () {
                                selectDate(toDateController);
                              },
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return "Select to date";
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: generating
                      ? null
                      : () {
                          Navigator.pop(
                            dialogContext,
                            false,
                          );
                        },
                  child: const Text("Cancel"),
                ),
                ElevatedButton.icon(
                  onPressed: generating ? null : submit,
                  icon: generating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.calculate),
                  label: Text(
                    generating
                        ? "Generating..."
                        : "Generate",
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    fromDateController.dispose();
    toDateController.dispose();

    if (result == true) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Payment generated successfully",
          ),
          backgroundColor: Colors.green,
        ),
      );

      await loadPayments();
    }
  }

  // ============================================================
  // APPROVE PAYMENT
  // ============================================================

  Future<void> approvePayment(Payment payment) async {
    try {
      await _service.approvePayment(payment.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Payment approved successfully",
          ),
          backgroundColor: Colors.green,
        ),
      );

      await loadPayments();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Approval failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // MARK PAYMENT AS PAID
  // ============================================================

  Future<void> markPaymentPaid(Payment payment) async {
    final method = await showDialog<String>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text(
            "Select Payment Method",
          ),
          children: [
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context, "Cash");
              },
              child: const Text("Cash"),
            ),
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context, "UPI");
              },
              child: const Text("UPI"),
            ),
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(
                  context,
                  "Bank Transfer",
                );
              },
              child: const Text("Bank Transfer"),
            ),
          ],
        );
      },
    );

    if (method == null) return;

    try {
      await _service.markAsPaid(
        paymentId: payment.id,
        paymentMethod: method,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Payment marked as paid",
          ),
          backgroundColor: Colors.green,
        ),
      );

      await loadPayments();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Payment failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // VIEW RECEIPT
  // ============================================================

  void viewReceipt(Payment payment) {
    final url = _service.receiptUrl(payment.id);

    html.window.open(
      url,
      "_blank",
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
  // PAYMENT CARD
  // ============================================================

  Widget paymentCard(Payment payment) {
    final statusColor =
        getStatusColor(payment.status);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            // ==================================================
            // HEADER
            // ==================================================

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Payment #${payment.id}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: Text(
                    payment.status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ==================================================
            // FARMER
            // ==================================================

            Text(
              "Farmer: ${payment.farmerName}",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 6),

            // ==================================================
            // PERIOD
            // ==================================================

            Text(
              "Period: "
              "${payment.fromDate} → "
              "${payment.toDate}",
            ),

            const SizedBox(height: 6),

            // ==================================================
            // MILK
            // ==================================================

            Text(
              "Milk: "
              "${payment.totalLiters.toStringAsFixed(2)} L",
            ),

            const SizedBox(height: 6),

            // ==================================================
            // AMOUNT
            // ==================================================

            Text(
              "Amount: "
              "₹${payment.totalAmount.toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            // ==================================================
            // APPROVE
            // ==================================================

            if (payment.status.toLowerCase() ==
                "pending")
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    approvePayment(payment);
                  },
                  icon: const Icon(Icons.check),
                  label: const Text(
                    "Approve Payment",
                  ),
                ),
              ),

            // ==================================================
            // MARK AS PAID
            // ==================================================

            if (payment.status.toLowerCase() ==
                "approved")
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    markPaymentPaid(payment);
                  },
                  icon: const Icon(
                    Icons.payments,
                  ),
                  label: const Text(
                    "Mark as Paid",
                  ),
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.green,
                    foregroundColor:
                        Colors.white,
                  ),
                ),
              ),

            // ==================================================
            // VIEW RECEIPT
            // ==================================================

            if (payment.status.toLowerCase() ==
                "paid")
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    viewReceipt(payment);
                  },
                  icon: const Icon(
                    Icons.receipt_long,
                  ),
                  label: const Text(
                    "View Receipt",
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Payments"),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            onPressed: loadPayments,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : errorMessage != null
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
                          "Unable to load payments",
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
                          onPressed: loadPayments,
                          icon:
                              const Icon(Icons.refresh),
                          label:
                              const Text("Retry"),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadPayments,
                  child: payments.isEmpty
                      ? ListView(
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 150),

                            Icon(
                              Icons.payments_outlined,
                              size: 80,
                              color: Colors.grey,
                            ),

                            SizedBox(height: 15),

                            Center(
                              child: Text(
                                "No Payments Found",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ),

                            SizedBox(height: 8),

                            Center(
                              child: Text(
                                "Generate a payment "
                                "to see it here.",
                                style: TextStyle(
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          padding:
                              const EdgeInsets.only(
                            top: 8,
                            bottom: 90,
                          ),
                          itemCount:
                              payments.length,
                          itemBuilder:
                              (context, index) {
                            return paymentCard(
                              payments[index],
                            );
                          },
                        ),
                ),

      // ========================================================
      // GENERATE BUTTON
      // ========================================================

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: generatePayment,
        icon: const Icon(Icons.add),
        label: const Text("Generate"),
      ),
    );
  }
}