import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class EditUserScreen extends StatefulWidget {
  final User user;

  const EditUserScreen({super.key, required this.user});

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController companyController;
  late TextEditingController streetController;
  late TextEditingController cityController;
  late TextEditingController zipcodeController;
  late TextEditingController latController;
  late TextEditingController lngController;

  final ApiService apiService = ApiService();
  final MapController mapController = MapController();

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.user.name);
    emailController = TextEditingController(text: widget.user.email);
    phoneController = TextEditingController(text: widget.user.phone);
    companyController = TextEditingController(text: widget.user.company.name);
    streetController = TextEditingController(text: widget.user.address.street);
    cityController = TextEditingController(text: widget.user.address.city);
    zipcodeController = TextEditingController(text: widget.user.address.zipcode);
    latController = TextEditingController(text: widget.user.address.geo.lat);
    lngController = TextEditingController(text: widget.user.address.geo.lng);
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    companyController.dispose();
    streetController.dispose();
    cityController.dispose();
    zipcodeController.dispose();
    latController.dispose();
    lngController.dispose();
    super.dispose();
  }

  void updateUser() async {
    if (_formKey.currentState!.validate()) {
      if (latController.text.isEmpty || lngController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select a location on the map")),
        );
        return;
      }

      final updatedUser = User(
        id: widget.user.id,
        name: nameController.text,
        email: emailController.text,
        phone: phoneController.text,
        address: Address(
          street: streetController.text,
          city: cityController.text,
          zipcode: zipcodeController.text,
          geo: Geo(
            lat: latController.text,
            lng: lngController.text,
          ),
        ),
        company: Company(name: companyController.text),
      );

      await apiService.updateUser(updatedUser);
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit User")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Name"),
                  validator: (value) =>
                  value!.isEmpty ? "Enter name" : null,
                ),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: "Email"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Enter email";
                    }
                    if (!value.contains("@")) {
                      return "Invalid email";
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: "Phone"),
                  validator: (value) =>
                  value!.isEmpty ? "Enter phone" : null,
                ),
                TextFormField(
                  controller: companyController,
                  decoration: const InputDecoration(labelText: "Company"),
                  validator: (value) =>
                  value!.isEmpty ? "Enter company" : null,
                ),
                TextFormField(
                  controller: streetController,
                  decoration: const InputDecoration(labelText: "Street"),
                ),
                TextFormField(
                  controller: cityController,
                  decoration: const InputDecoration(labelText: "City"),
                ),
                TextFormField(
                  controller: zipcodeController,
                  decoration: const InputDecoration(labelText: "Zipcode"),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 250,
                  child: FlutterMap(
                    mapController: mapController,
                    options: MapOptions(
                      initialCenter: LatLng(
                        double.tryParse(latController.text) ?? 50.4501,
                        double.tryParse(lngController.text) ?? 30.5234,
                      ),
                      initialZoom: 10,
                      onTap: (tapPosition, point) {
                        setState(() {
                          latController.text = point.latitude.toString();
                          lngController.text = point.longitude.toString();
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.pr11_1',
                      ),
                      if (latController.text.isNotEmpty &&
                          lngController.text.isNotEmpty)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(
                                double.parse(latController.text),
                                double.parse(lngController.text),
                              ),
                              width: 40,
                              height: 40,
                              child: const Icon(Icons.location_pin,
                                  color: Colors.red, size: 40),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.zoom_in),
                      onPressed: () {
                        mapController.move(
                          mapController.camera.center,
                          mapController.camera.zoom + 1,
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.zoom_out),
                      onPressed: () {
                        mapController.move(
                          mapController.camera.center,
                          mapController.camera.zoom - 1,
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: updateUser,
                  child: const Text("Save"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}