import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddItemPage extends StatefulWidget {
  final Map<String, dynamic>? editData;
  final String? docId;

  const AddItemPage({super.key, this.editData, this.docId});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  bool isLost = true;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    // 🔥 If editing, preload data
    if (widget.editData != null) {
      titleController.text = widget.editData!["title"] ?? "";
      descriptionController.text = widget.editData!["description"] ?? "";
      locationController.text = widget.editData!["location"] ?? "";
      isLost = widget.editData!["isLost"] ?? true;
    }
  }

  Future<void> postItem() async {

    if (titleController.text.isEmpty ||
        descriptionController.text.isEmpty ||
        locationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    try {
      setState(() => isLoading = true);

      final user = FirebaseAuth.instance.currentUser;

      if (widget.docId != null) {
        // 🔥 EDIT MODE
        await FirebaseFirestore.instance
            .collection("items")
            .doc(widget.docId)
            .update({
          "title": titleController.text.trim(),
          "description": descriptionController.text.trim(),
          "location": locationController.text.trim(),
          "isLost": isLost,
        });
      } else {
        // 🔥 NEW ITEM
        await FirebaseFirestore.instance.collection("items").add({
          "title": titleController.text.trim(),
          "description": descriptionController.text.trim(),
          "location": locationController.text.trim(),
          "isLost": isLost,
          "userEmail": user?.email,
          "createdAt": Timestamp.now(),
          "isClaimed": false,
          "claimedBy": null,
        });
      }

      Navigator.pop(context);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.docId != null ? "Edit Item" : "Add Item"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text("Lost"),
                  selected: isLost,
                  onSelected: (_) => setState(() => isLost = true),
                ),
                const SizedBox(width: 12),
                ChoiceChip(
                  label: const Text("Found"),
                  selected: !isLost,
                  onSelected: (_) => setState(() => isLost = false),
                ),
              ],
            ),

            const SizedBox(height: 20),

            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Item Title",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: "Location",
                border: OutlineInputBorder(),
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : postItem,
                child: Text(
                  widget.docId != null ? "Update Item" : "Post Item",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
