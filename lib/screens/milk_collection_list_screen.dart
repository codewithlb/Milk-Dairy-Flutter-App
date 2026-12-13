import 'package:flutter/material.dart';

import '../models/milk_collection.dart';
import '../services/milk_collection_service.dart';
import 'add_milk_collection_screen.dart';
import 'edit_milk_collection_screen.dart';

class MilkCollectionListScreen extends StatefulWidget {
  const MilkCollectionListScreen({super.key});

  @override
  State<MilkCollectionListScreen> createState() =>
      _MilkCollectionListScreenState();
}

class _MilkCollectionListScreenState
    extends State<MilkCollectionListScreen> {
  List<MilkCollection> collections = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadCollections();
  }

  Future<void> loadCollections() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data =
          await MilkCollectionService.getMilkCollections();

      if (!mounted) return;

      setState(() {
        collections = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> openAddScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const AddMilkCollectionScreen(),
      ),
    );

    if (result == true) {
      loadCollections();
    }
  }

  Future<void> openEditScreen(
      MilkCollection milk) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            EditMilkCollectionScreen(
          milk: milk,
        ),
      ),
    );

    if (result == true) {
      loadCollections();
    }
  }

  Future<void> deleteCollection(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete"),
        content: const Text(
          "Delete this milk collection?",
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final success =
        await MilkCollectionService
            .deleteMilkCollection(id);

    if (!mounted) return;

    if (success) {
      loadCollections();

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
              "Deleted Successfully"),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Milk Collection"),
        centerTitle: true,
      ),
      floatingActionButton:
          FloatingActionButton(
        onPressed: openAddScreen,
        child: const Icon(Icons.add),
      ),
      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : collections.isEmpty
              ? const Center(
                  child: Text(
                    "No Milk Collection Found",
                  ),
                )
              : RefreshIndicator(
                  onRefresh:
                      loadCollections,
                  child: ListView.builder(
                    itemCount:
                        collections.length,
                    itemBuilder:
                        (context, index) {
                      final milk =
                          collections[index];

                      return Card(
                        margin:
                            const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        elevation: 3,
                        child: ListTile(
                          leading:
                              CircleAvatar(
                            child: Text(
                              milk.farmerName[0]
                                  .toUpperCase(),
                            ),
                          ),
                          title: Text(
                            milk.farmerName,
                            style:
                                const TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              const SizedBox(
                                  height: 5),
                              Text(
                                "Date : ${milk.collectionDate.toString().split(' ')[0]}",
                              ),
                              Text(
                                  "Shift : ${milk.shift}"),
                              Text(
                                  "Quantity : ${milk.quantity} L"),
                              Text(
                                  "Fat : ${milk.fat}"),
                              Text(
                                  "SNF : ${milk.snf}"),
                              Text(
                                  "Rate : ₹${milk.rate}"),
                              Text(
                                "Amount : ₹${milk.amount}",
                                style:
                                    const TextStyle(
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                  color:
                                      Colors.green,
                                ),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize:
                                MainAxisSize.min,
                            children: [
                              IconButton(
                                icon:
                                    const Icon(
                                  Icons.edit,
                                  color:
                                      Colors.blue,
                                ),
                                onPressed: () =>
                                    openEditScreen(
                                        milk),
                              ),
                              IconButton(
                                icon:
                                    const Icon(
                                  Icons.delete,
                                  color:
                                      Colors.red,
                                ),
                                onPressed: () =>
                                    deleteCollection(
                                        milk.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}