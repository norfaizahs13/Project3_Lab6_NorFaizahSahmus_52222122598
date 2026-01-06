import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../models/hall.dart';
import '../providers/hall_provider.dart';
import 'add_edit_hall_page.dart';

class ManageHallsPage extends StatelessWidget {
  const ManageHallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Access the provider
    final hallProvider = Provider.of<HallProvider>(context);
    final halls = hallProvider.halls;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hall Overview"),
        backgroundColor: AppColors.primaryDark,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Manage Halls", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ElevatedButton(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddEditHallPage()),
                    );
                    if (result != null) {
                      // Create new Hall object from form data
                      final newHall = Hall(
                        id: DateTime.now().toString(),
                        name: result['name'],
                        location: result['location'],
                        capacity: result['capacity'],
                        sqft: result['size'],
                        price: result['price'],
                        description: "New hall added by admin.",
                        imageUrl: 'assets/hall1.png', // Default image
                      );
                      hallProvider.addHall(newHall);
                    }
                  },
                  child: const Text("+ Add New Hall"),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: halls.length,
                itemBuilder: (context, index) {
                  final hall = halls[index];
                  return Card(
                    child: ListTile(
                      title: Text(hall.name),
                      subtitle: Text("Capacity: ${hall.capacity} | RM${hall.price}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddEditHallPage(hallToEdit: {
                                    'name': hall.name,
                                    'location': hall.location,
                                    'capacity': hall.capacity,
                                    'size': hall.sqft,
                                    'price': hall.price,
                                  }),
                                ),
                              );
                              if (result != null) {
                                final updated = Hall(
                                  id: hall.id,
                                  name: result['name'],
                                  location: result['location'],
                                  capacity: result['capacity'],
                                  sqft: result['size'],
                                  price: result['price'],
                                  description: hall.description,
                                  imageUrl: hall.imageUrl,
                                );
                                hallProvider.updateHall(hall.id, updated);
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmDelete(context, hallProvider, hall),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, HallProvider provider, Hall hall) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: Text("Delete ${hall.name}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              provider.deleteHall(hall.id);
              Navigator.pop(ctx);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}