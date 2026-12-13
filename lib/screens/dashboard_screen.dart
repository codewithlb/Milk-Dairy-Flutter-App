import 'package:flutter/material.dart';

import '../models/dashboard.dart';
import '../services/dashboard_service.dart';
import '../widgets/dashboard_card.dart';

import 'farmer_list_screen.dart';
import 'milk_collection_list_screen.dart';
import 'package:milk_dairy_app/screens/payments/payment_list_screen.dart';
import 'reports/reports_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Dashboard? dashboard;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    try {
      final data = await DashboardService.getDashboard();

      setState(() {
        dashboard = data;
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        title: const Text("Milk Dairy Management"),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              accountName: Text("Administrator"),
              accountEmail: Text("admin@dairy.com"),
              currentAccountPicture: CircleAvatar(
                child: Icon(Icons.person, size: 40),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text("Dashboard"),
              onTap: () => Navigator.pop(context),
            ),

            ListTile(
              leading: const Icon(Icons.people),
              title: const Text("Farmers"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FarmerListScreen(),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.local_drink),
              title: const Text("Milk Collection"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const MilkCollectionListScreen(),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.payments),
              title: const Text("Payments"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PaymentListScreen(),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.bar_chart),
              title: const Text("Reports"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReportsScreen(),
                  ),
                );
              },
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout"),
              onTap: () {
                Navigator.popUntil(
                  context,
                  (route) => route.isFirst,
                );
              },
            ),
          ],
        ),
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: loadDashboard,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Dashboard",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    DashboardCard(
                      title: "Total Farmers",
                      value:
                          "${dashboard?.totalFarmers ?? 0}",
                      icon: Icons.people,
                      color: Colors.green,
                    ),

                    const SizedBox(height: 12),

                    DashboardCard(
                      title: "Today's Collection",
                      value:
                          "${dashboard?.todayMilkCollection.toStringAsFixed(2) ?? "0"} L",
                      icon: Icons.local_drink,
                      color: Colors.blue,
                    ),

                    const SizedBox(height: 12),

                    DashboardCard(
                      title: "Total Milk",
                      value:
                          "${dashboard?.totalMilkCollected.toStringAsFixed(2) ?? "0"} L",
                      icon: Icons.water_drop,
                      color: Colors.teal,
                    ),

                    const SizedBox(height: 12),

                    DashboardCard(
                      title: "Total Payments",
                      value:
                          "₹ ${dashboard?.totalPayments.toStringAsFixed(2) ?? "0"}",
                      icon: Icons.currency_rupee,
                      color: Colors.purple,
                    ),

                    const SizedBox(height: 12),

                    DashboardCard(
                      title: "Pending Payments",
                      value:
                          "${dashboard?.pendingPayments ?? 0}",
                      icon: Icons.pending_actions,
                      color: Colors.orange,
                    ),

                    const SizedBox(height: 12),

                    DashboardCard(
                      title: "Approved Payments",
                      value:
                          "${dashboard?.approvedPayments ?? 0}",
                      icon: Icons.verified,
                      color: Colors.indigo,
                    ),

                    const SizedBox(height: 12),

                    DashboardCard(
                      title: "Paid Payments",
                      value:
                          "${dashboard?.paidPayments ?? 0}",
                      icon: Icons.check_circle,
                      color: Colors.green,
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      "Quick Actions",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const FarmerListScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.people),
                          label: const Text("Farmers"),
                        ),

                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const MilkCollectionListScreen(),
                              ),
                            );
                          },
                          icon:
                              const Icon(Icons.local_drink),
                          label:
                              const Text("Milk Entry"),
                        ),

                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const PaymentListScreen(),
                              ),
                            );
                          },
                          icon:
                              const Icon(Icons.payments),
                          label:
                              const Text("Payments"),
                        ),

                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const ReportsScreen(),
                              ),
                            );
                          },
                          icon:
                              const Icon(Icons.bar_chart),
                          label:
                              const Text("Reports"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}