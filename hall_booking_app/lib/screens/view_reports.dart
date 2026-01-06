import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ViewReportsPage extends StatefulWidget {
  const ViewReportsPage({super.key});

  @override
  State<ViewReportsPage> createState() => _ViewReportsPageState();
}

class _ViewReportsPageState extends State<ViewReportsPage> {
  // Example data
  final List<Map<String, String>> users = [
    {"name": "Jungkook", "email": "jk@email.com"},
    {"name": "Wooyoung", "email": "woo@email.com"},
    {"name": "Taehyung", "email": "thv@email.com"},
  ];

  List<Map<String, String>> bookings = [
    {"user": "Jungkook", "hall": "Hall A", "date": "2025-12-22"},
    {"user": "Wooyoung", "hall": "Hall B", "date": "2025-12-23"},
    {"user": "Taehyung", "hall": "Hall C", "date": "2025-12-24"},
  ];

  String userSearch = "";

  @override
  Widget build(BuildContext context) {
    final filteredUsers = users
        .where((u) =>
    u["name"]!.toLowerCase().contains(userSearch.toLowerCase()) ||
        u["email"]!.toLowerCase().contains(userSearch.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Reports"),
        backgroundColor: AppColors.primaryDark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔍 Search Users
            TextField(
              decoration: const InputDecoration(
                labelText: "Search Users",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  userSearch = value;
                });
              },
            ),
            const SizedBox(height: 20),

            /// 🧑 Registered Users
            Text(
              "Registered Users",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: filteredUsers.length,
              itemBuilder: (context, index) {
                final user = filteredUsers[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  child: ListTile(
                    leading: const Icon(Icons.person, color: AppColors.primary),
                    title: Text(user["name"]!),
                    subtitle: Text(user["email"]!),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.grey),
                      onPressed: () {
                        // Logic to remove user account
                        setState(() {
                          users.removeWhere((u) => u["email"] == user["email"]);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("User account removed")),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),

            /// 📖 All Bookings
            Text(
              "All Bookings",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final booking = bookings[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  child: ListTile(
                    leading: const Icon(Icons.book_online, color: AppColors.accentGold),
                    title: Text("${booking["user"]} - ${booking["hall"]}"),
                    subtitle: Text("Date: ${booking["date"]}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // --- FULL EDIT BUTTON WITH TIME RANGE ---
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () {
                            // 1. Setup controllers and temporary variables
                            TextEditingController hallController = TextEditingController(text: booking["hall"]);

                            // Your specific time list
                            List<String> timeSlots = ["8:00", "10:00", "12:00", "14:00", "16:00", "18:00"];

                            // Default values (you could parse the existing string if you wanted to be fancy)
                            String selectedStart = timeSlots[0];
                            String selectedEnd = timeSlots[1];

                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                              ),
                              builder: (ctx) => StatefulBuilder( // Use StatefulBuilder to update dropdowns inside the modal
                                builder: (context, setModalState) => Padding(
                                  padding: EdgeInsets.only(
                                    bottom: MediaQuery.of(ctx).viewInsets.bottom,
                                    left: 24, right: 24, top: 24,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text("Manage Booking", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 20),

                                      /// 1. Edit Hall
                                      const Text("Venue", style: TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 8),
                                      TextField(
                                        controller: hallController,
                                        decoration: InputDecoration(
                                          filled: true,
                                          fillColor: Colors.grey[100],
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                        ),
                                      ),
                                      const SizedBox(height: 20),

                                      /// 2. Date Picker Button
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton.icon(
                                          icon: const Icon(Icons.calendar_month),
                                          label: Text("Date: ${booking["date"]}"),
                                          onPressed: () async {
                                            DateTime? d = await showDatePicker(
                                              context: context,
                                              initialDate: DateTime.now(),
                                              firstDate: DateTime(2024),
                                              lastDate: DateTime(2026),
                                            );
                                            if (d != null) {
                                              setState(() => booking["date"] = d.toString().split(' ')[0]);
                                              setModalState(() {}); // Refresh modal text
                                            }
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 20),

                                      /// 3. Time Range Selectors
                                      const Text("Time Slot (Start - End)", style: TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          // Start Time Dropdown
                                          Expanded(
                                            child: DropdownButtonFormField<String>(
                                              value: selectedStart,
                                              decoration: const InputDecoration(border: OutlineInputBorder()),
                                              items: timeSlots.map((time) => DropdownMenuItem(value: time, child: Text(time))).toList(),
                                              onChanged: (val) => setModalState(() => selectedStart = val!),
                                            ),
                                          ),
                                          const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text("to")),
                                          // End Time Dropdown
                                          Expanded(
                                            child: DropdownButtonFormField<String>(
                                              value: selectedEnd,
                                              decoration: const InputDecoration(border: OutlineInputBorder()),
                                              items: timeSlots.map((time) => DropdownMenuItem(value: time, child: Text(time))).toList(),
                                              onChanged: (val) => setModalState(() => selectedEnd = val!),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 30),

                                      /// 4. Save Button
                                      SizedBox(
                                        width: double.infinity,
                                        height: 50,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.black,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              bookings[index]["hall"] = hallController.text;
                                              // Store the final formatted string
                                              bookings[index]["date"] = "${bookings[index]["date"]?.split(' (')[0]} ($selectedStart - $selectedEnd)";
                                            });
                                            Navigator.pop(ctx);
                                          },
                                          child: const Text("Update Booking", style: TextStyle(color: Colors.white)),
                                        ),
                                      ),
                                      const SizedBox(height: 30),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        // --- DELETE BOOKING BUTTON ---
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text("Confirm Cancellation"),
                                content: const Text("Delete this booking record?"),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text("No"),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        bookings.removeAt(index);
                                      });
                                      Navigator.pop(ctx);
                                    },
                                    child: const Text("Yes, Delete", style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}