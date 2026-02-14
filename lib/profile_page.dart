import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'messages_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? "Unknown";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.message),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MessagesPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: user == null
          ? const Center(child: Text("No user logged in"))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  const SizedBox(height: 20),

                  const CircleAvatar(
                    radius: 50,
                    child: Icon(Icons.person, size: 50),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    email,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // 🔥 REAL-TIME COUNTS
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection("items")
                        .where("userEmail", isEqualTo: email)
                        .snapshots(),
                    builder: (context, snapshot) {

                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const CircularProgressIndicator();
                      }

                      if (!snapshot.hasData) {
                        return const Text("No data");
                      }

                      int lostCount = 0;
                      int foundCount = 0;

                      for (var doc in snapshot.data!.docs) {
                        final data =
                            doc.data() as Map<String, dynamic>;
                        if (data["isLost"] == true) {
                          lostCount++;
                        } else {
                          foundCount++;
                        }
                      }

                      return Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceEvenly,
                        children: [
                          _StatBox(
                              title: "Lost Items",
                              count: lostCount.toString()),
                          _StatBox(
                              title: "Found Items",
                              count: foundCount.toString()),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  // 🔥 MY POSTS
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "My Posts",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection("items")
                        .where("userEmail", isEqualTo: email)
                        .snapshots(),
                    builder: (context, snapshot) {

                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const CircularProgressIndicator();
                      }

                      if (!snapshot.hasData ||
                          snapshot.data!.docs.isEmpty) {
                        return const Text(
                            "No items posted yet.");
                      }

                      return Column(
                        children:
                            snapshot.data!.docs.map((doc) {
                          final data =
                              doc.data() as Map<String, dynamic>;

                          return Card(
                            child: ListTile(
                              title: Text(
                                  data["title"] ?? ""),
                              subtitle: Text(
                                  data["location"] ?? ""),
                              trailing: Icon(
                                data["isLost"]
                                    ? Icons.report
                                    : Icons.check_circle,
                                color: data["isLost"]
                                    ? Colors.red
                                    : Colors.green,
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // 🔥 LOGOUT
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text("Logout"),
                    onTap: () async {
                      await FirebaseAuth.instance.signOut();
                    },
                  ),
                ],
              ),
            ),
    );
  }
}

// ---------------- SMALL STAT BOX ----------------

class _StatBox extends StatelessWidget {
  final String title;
  final String count;

  const _StatBox({
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 7, 84, 139),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style:
                const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
