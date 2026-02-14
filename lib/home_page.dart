import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'add_item_page.dart';
import 'profile_page.dart';
import 'chat_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  bool showLost = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),
      body: SafeArea(
        child: _currentIndex == 0
            ? _homeUI()
            : _currentIndex == 1
                ? const AddItemPage()
                : const ProfilePage(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.blue,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: "Add"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  Widget _homeUI() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text(
            "Lost & Found",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              ChoiceChip(
                label: const Text("Lost"),
                selected: showLost,
                selectedColor: Colors.red.shade100,
                onSelected: (_) => setState(() => showLost = true),
              ),
              const SizedBox(width: 10),
              ChoiceChip(
                label: const Text("Found"),
                selected: !showLost,
                selectedColor: Colors.green.shade100,
                onSelected: (_) => setState(() => showLost = false),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("items")
                  .where("isLost", isEqualTo: showLost)
                  .snapshots(),
              builder: (context, snapshot) {

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No items available",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                final items = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final doc = items[index];
                    final data = doc.data() as Map<String, dynamic>;

                    return _ItemCard(
                      id: doc.id,
                      data: data,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final String id;
  final Map<String, dynamic> data;

  const _ItemCard({
    required this.id,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {

    final currentUser = FirebaseAuth.instance.currentUser;
    final uploader = data["userEmail"] ?? "Unknown";
    final isLost = data["isLost"] ?? true;

    // 🔥 Safe Date Conversion
    String formattedDate = "";
    if (data["createdAt"] != null) {
      try {
        final Timestamp ts = data["createdAt"];
        final date = ts.toDate();
        formattedDate =
            DateFormat('dd MMM yyyy, hh:mm a').format(date);
      } catch (e) {
        formattedDate = "";
      }
    }

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isLost
                        ? Colors.red.shade100
                        : Colors.green.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isLost ? "LOST" : "FOUND",
                    style: TextStyle(
                      color: isLost ? Colors.red : Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),

                if (currentUser?.email == uploader)
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddItemPage(
                                editData: data,
                                docId: id,
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection("items")
                              .doc(id)
                              .delete();
                        },
                      ),
                    ],
                  ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              data["title"] ?? "",
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(
              data["description"] ?? "",
              style: const TextStyle(fontSize: 14),
            ),

            const SizedBox(height: 6),

            Text(
              "Location: ${data["location"] ?? ""}",
              style: const TextStyle(
                  fontSize: 13, color: Colors.grey),
            ),

            if (formattedDate.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  formattedDate,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [

                Text(
                  "Uploaded by: $uploader",
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500),
                ),

                if (currentUser?.email != uploader)
                  IconButton(
                    icon: const Icon(Icons.message,
                        color: Colors.blue),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ChatPage(receiverEmail: uploader),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
