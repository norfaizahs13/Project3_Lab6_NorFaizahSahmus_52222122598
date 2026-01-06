import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AddEditHallPage extends StatefulWidget {
  final Map<String, dynamic>? hallToEdit; // If null, we are adding a new hall

  const AddEditHallPage({super.key, this.hallToEdit});

  @override
  State<AddEditHallPage> createState() => _AddEditHallPageState();
}

class _AddEditHallPageState extends State<AddEditHallPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers to handle text input
  late TextEditingController _nameController;
  late TextEditingController _locationController;
  late TextEditingController _capacityController;
  late TextEditingController _sizeController;
  late TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    // Pre-fill controllers if editing, otherwise leave empty
    _nameController = TextEditingController(text: widget.hallToEdit?['name'] ?? '');
    _locationController = TextEditingController(text: widget.hallToEdit?['location'] ?? '');
    _capacityController = TextEditingController(text: widget.hallToEdit?['capacity']?.toString() ?? '');
    _sizeController = TextEditingController(text: widget.hallToEdit?['size']?.toString() ?? '');
    _priceController = TextEditingController(text: widget.hallToEdit?['price']?.toString() ?? '');
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.hallToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Hall" : "Add New Hall"),
        backgroundColor: AppColors.primaryDark,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildTextField(_nameController, "Hall Name", Icons.business),
              _buildTextField(_locationController, "Location", Icons.location_on),
              _buildTextField(_capacityController, "Capacity (People)", Icons.people, isNumber: true),
              _buildTextField(_sizeController, "Size (sq ft)", Icons.square_foot, isNumber: true),
              _buildTextField(_priceController, "Base Price (RM)", Icons.attach_money, isNumber: true),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // Logic to save the data goes here
                    final newHallData = {
                      "name": _nameController.text,
                      "location": _locationController.text,
                      "capacity": int.parse(_capacityController.text),
                      "size": int.parse(_sizeController.text),
                      "price": double.parse(_priceController.text),
                    };
                    Navigator.pop(context, newHallData);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text(isEditing ? "Update Hall" : "Save Hall"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.primary),
          border: const OutlineInputBorder(),
        ),
        validator: (value) => value == null || value.isEmpty ? "Required field" : null,
      ),
    );
  }
}