import 'package:flutter/material.dart';

import '../models/farmer.dart';
import '../services/farmer_service.dart';
import 'add_farmer_screen.dart';
import 'edit_farmer_screen.dart';

class FarmerListScreen extends StatefulWidget {
  const FarmerListScreen({super.key});

  @override
  State<FarmerListScreen> createState() => _FarmerListScreenState();
}

class _FarmerListScreenState extends State<FarmerListScreen> {
  List<Farmer> farmers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadFarmers();
  }

  Future<void> loadFarmers() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await FarmerService.getFarmers();

      if (!mounted) return;

      setState(() {
        farmers = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Future<void> openAddScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddFarmerScreen(),
      ),
    );

    if (result == true) {
      loadFarmers();
    }
  }

  Future<void> openEditScreen(Farmer farmer) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditFarmerScreen(farmer: farmer),
      ),
    );

    if (result == true) {
      loadFarmers();
    }
  }

  Future<void> deleteFarmer(Farmer farmer) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Farmer"),
        content: Text(
          "Are you sure you want to delete '${farmer.name}'?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final success = await FarmerService.deleteFarmer(farmer.id);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Farmer deleted successfully"),
          backgroundColor: Colors.green,
        ),
      );

      loadFarmers();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to delete farmer"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Farmers"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : farmers.isEmpty
              ? const Center(
                  child: Text(
                    "No Farmers Found",
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadFarmers,
                  child: ListView.builder(
                    itemCount: farmers.length,
                    itemBuilder: (context, index) {
                      final farmer = farmers[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          onTap: () => openEditScreen(farmer),
                          leading: CircleAvatar(
                            child: Text(
                              farmer.name[0].toUpperCase(),
                            ),
                          ),
                          title: Text(
                            farmer.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text("📞 ${farmer.mobile}"),
                              Text("📍 ${farmer.address}"),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                onPressed: () =>
                                    openEditScreen(farmer),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () =>
                                    deleteFarmer(farmer),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddScreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}