import 'package:flutter/material.dart';

import '../models/farmer.dart';
import '../services/farmer_service.dart';
import '../services/milk_collection_service.dart';

class AddMilkCollectionScreen extends StatefulWidget {
  const AddMilkCollectionScreen({super.key});

  @override
  State<AddMilkCollectionScreen> createState() =>
      _AddMilkCollectionScreenState();
}

class _AddMilkCollectionScreenState
    extends State<AddMilkCollectionScreen> {
  final _formKey = GlobalKey<FormState>();

  List<Farmer> farmers = [];
  Farmer? selectedFarmer;

  DateTime selectedDate = DateTime.now();

  String shift = "Morning";

  final quantityController = TextEditingController();
  final fatController = TextEditingController();
  final snfController = TextEditingController();
  final rateController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadFarmers();
  }

  Future<void> loadFarmers() async {
    try {
      final data = await FarmerService.getFarmers();

      setState(() {
        farmers = data;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> saveMilkCollection() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedFarmer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select Farmer")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final success =
        await MilkCollectionService.createMilkCollection(
      farmerId: selectedFarmer!.id,
      collectionDate: selectedDate,
      shift: shift,
      quantity: double.parse(quantityController.text),
      fat: double.parse(fatController.text),
      snf: double.parse(snfController.text),
      rate: double.parse(rateController.text),
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Milk Collection Added"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed"),
          backgroundColor: Colors.red,
        ),
      );
    }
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final amount = (double.tryParse(quantityController.text) ?? 0) *
        (double.tryParse(rateController.text) ?? 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Milk Collection"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              DropdownButtonFormField<Farmer>(
                value: selectedFarmer,
                decoration:
                    const InputDecoration(labelText: "Farmer"),
                items: farmers.map((farmer) {
                  return DropdownMenuItem(
                    value: farmer,
                    child: Text(farmer.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedFarmer = value;
                  });
                },
              ),

              const SizedBox(height: 15),

              ListTile(
                title: Text(
                  selectedDate.toString().split(" ")[0],
                ),
                leading: const Icon(Icons.calendar_today),
                trailing: ElevatedButton(
                  onPressed: pickDate,
                  child: const Text("Pick Date"),
                ),
              ),

              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: shift,
                decoration:
                    const InputDecoration(labelText: "Shift"),
                items: const [
                  DropdownMenuItem(
                    value: "Morning",
                    child: Text("Morning"),
                  ),
                  DropdownMenuItem(
                    value: "Evening",
                    child: Text("Evening"),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    shift = value!;
                  });
                },
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: "Quantity"),
                validator: (v) =>
                    v!.isEmpty ? "Required" : null,
                onChanged: (_) => setState(() {}),
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: fatController,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: "Fat"),
                validator: (v) =>
                    v!.isEmpty ? "Required" : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: snfController,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: "SNF"),
                validator: (v) =>
                    v!.isEmpty ? "Required" : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: rateController,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: "Rate"),
                validator: (v) =>
                    v!.isEmpty ? "Required" : null,
                onChanged: (_) => setState(() {}),
              ),

              const SizedBox(height: 20),

              Card(
                child: ListTile(
                  title: const Text("Total Amount"),
                  subtitle: Text(
                    "₹${amount.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed:
                      isLoading ? null : saveMilkCollection,
                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text("Save"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}