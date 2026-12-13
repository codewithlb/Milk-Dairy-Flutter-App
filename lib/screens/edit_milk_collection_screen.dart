import 'package:flutter/material.dart';

import '../models/milk_collection.dart';
import '../services/milk_collection_service.dart';

class EditMilkCollectionScreen extends StatefulWidget {
  final MilkCollection milk;

  const EditMilkCollectionScreen({
    super.key,
    required this.milk,
  });

  @override
  State<EditMilkCollectionScreen> createState() =>
      _EditMilkCollectionScreenState();
}

class _EditMilkCollectionScreenState
    extends State<EditMilkCollectionScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController quantityController;
  late TextEditingController fatController;
  late TextEditingController snfController;
  late TextEditingController rateController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    quantityController = TextEditingController(
      text: widget.milk.quantity.toString(),
    );

    fatController = TextEditingController(
      text: widget.milk.fat.toString(),
    );

    snfController = TextEditingController(
      text: widget.milk.snf.toString(),
    );

    rateController = TextEditingController(
      text: widget.milk.rate.toString(),
    );
  }

  @override
  void dispose() {
    quantityController.dispose();
    fatController.dispose();
    snfController.dispose();
    rateController.dispose();
    super.dispose();
  }

  Future<void> updateMilkCollection() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    final success =
        await MilkCollectionService.updateMilkCollection(
      id: widget.milk.id,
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
          content: Text("Updated Successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Update Failed"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final amount =
        (double.tryParse(quantityController.text) ?? 0) *
        (double.tryParse(rateController.text) ?? 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Milk Collection"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: widget.milk.farmerName,
                enabled: false,
                decoration: const InputDecoration(
                  labelText: "Farmer",
                ),
              ),

              const SizedBox(height: 15),

              TextFormField(
                initialValue: widget.milk.collectionDate
                    .toString()
                    .split(" ")[0],
                enabled: false,
                decoration: const InputDecoration(
                  labelText: "Collection Date",
                ),
              ),

              const SizedBox(height: 15),

              TextFormField(
                initialValue: widget.milk.shift,
                enabled: false,
                decoration: const InputDecoration(
                  labelText: "Shift",
                ),
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Quantity",
                ),
                validator: (v) =>
                    v!.isEmpty ? "Required" : null,
                onChanged: (_) => setState(() {}),
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: fatController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Fat",
                ),
                validator: (v) =>
                    v!.isEmpty ? "Required" : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: snfController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "SNF",
                ),
                validator: (v) =>
                    v!.isEmpty ? "Required" : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: rateController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Rate",
                ),
                validator: (v) =>
                    v!.isEmpty ? "Required" : null,
                onChanged: (_) => setState(() {}),
              ),

              const SizedBox(height: 20),

              Card(
                child: ListTile(
                  title: const Text("Amount"),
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
                      isLoading ? null : updateMilkCollection,
                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text("Update"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}