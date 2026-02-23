import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AddUserScreen extends StatefulWidget {
  const AddUserScreen({super.key});

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _companyController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _zipcodeController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();

  final ApiService apiService = ApiService();
  final MapController mapController = MapController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add User")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [

                /// NAME
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: "Name"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Name is required";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                /// EMAIL
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: "Email"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Email is required";
                    }
                    final emailRegex =
                    RegExp(r'^[^@]+@[^@]+\.[^@]+');
                    if (!emailRegex.hasMatch(value)) {
                      return "Enter valid email";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                /// PHONE
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: "Phone"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Phone is required";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                TextFormField(
                  controller: _companyController,
                  decoration: const InputDecoration(labelText: "Company"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Company is required";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                /// STREET
                TextFormField(
                  controller: _streetController,
                  decoration: const InputDecoration(labelText: "Street"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Street is required";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                /// CITY
                TextFormField(
                  controller: _cityController,
                  decoration: const InputDecoration(labelText: "City"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "City is required";
                    }
                    return null;
                  },
                ),


                const SizedBox(height: 16),

                /// ZIPCODE
                TextFormField(
                  controller: _zipcodeController,
                  decoration: const InputDecoration(labelText: "Zipcode"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Zipcode is required";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                /// COORDS
                SizedBox(
                  height: 250,
                  child: FlutterMap(
                    mapController: mapController,
                    options: MapOptions(
                      initialCenter: LatLng(50.4501, 30.5234),
                      initialZoom: 10,
                      onTap: (tapPosition, point) {
                        setState(() {
                          _latController.text = point.latitude.toString();
                          _lngController.text = point.longitude.toString();
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.pr11_1',
                      ),
                      if (_latController.text.isNotEmpty &&
                          _lngController.text.isNotEmpty)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(
                                double.parse(_latController.text),
                                double.parse(_lngController.text),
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
                if (_latController.text.isEmpty || _lngController.text.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: Text(
                      "Please select a location on the map",
                      style: TextStyle(color: Colors.red),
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

                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      setState(() => _isLoading = true);

                      final newUser = User(
                        id: 0,
                        name: _nameController.text,
                        email: _emailController.text,
                        phone: _phoneController.text,
                        address: Address(
                          street: _streetController.text,
                          city: _cityController.text,
                          zipcode: _zipcodeController.text,
                          geo: Geo(
                            lat: _latController.text,
                            lng: _lngController.text,
                          ),
                        ),
                        company: Company(name: _companyController.text),
                      );
                      try {
                        final createdUser =
                        await apiService.createUser(newUser);

                        Navigator.pop(context, createdUser);
                      } catch (e) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          SnackBar(
                              content: Text(e.toString())),
                        );
                      }

                      setState(() => _isLoading = false);
                    }
                  },
                  child: const Text("Create"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _zipcodeController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }
}