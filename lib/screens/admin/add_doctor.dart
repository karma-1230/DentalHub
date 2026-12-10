// ignore_for_file: use_build_context_synchronously
import 'package:clinic_app1/models/doctor.dart';
import 'package:clinic_app1/models/user.dart';
import 'package:clinic_app1/util/password_generator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:clinic_app1/widgets/neo_components.dart';

class AddDoctorScreen extends StatefulWidget {
  const AddDoctorScreen({super.key});

  @override
  _AddDoctorScreenState createState() => _AddDoctorScreenState();
}

class _AddDoctorScreenState extends State<AddDoctorScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form field variables
  String _firstName = '';
  String _lastName = '';
  String _email = '';
  String _address = '';
  String _phoneNumber = '';
  String _selectedGender = '';

  bool _isLoading = false;

  // Service selection
  final List<String> _selectedServices = [];
  List<Map<String, dynamic>> _services = [];
  bool _isFetchingServices = true;
  String? _serviceLoadError;

  @override
  void initState() {
    super.initState();
    _fetchServices();
  }

  // Fetch services from Firestore
  Future<void> _fetchServices() async {
    if (mounted) {
      setState(() {
        _isFetchingServices = true;
        _serviceLoadError = null;
      });
    }
    try {
      final querySnapshot =
          await FirebaseFirestore.instance.collection('services').get();
      if (!mounted) return;
      setState(() {
        _services = querySnapshot.docs.map((doc) {
          return {
            'id': doc.id,
            'name': doc['name'] ?? 'Unnamed Service',
          };
        }).toList();
        _isFetchingServices = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
      setState(() {
        _serviceLoadError = 'Could not load services: $e';
        _isFetchingServices = false;
      });
    }
  }

  Future<void> _createDoctor() async {
    if (_formKey.currentState == null || !_formKey.currentState!.validate()) {
      return;
    }
    _formKey.currentState!.save();

    if (_selectedServices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one service.')),
      );
      return;
    }
    if (_selectedGender.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a gender.')),
      );
      return;
    }

    final String randomPassword = generateRandomPassword();

    // Show generated password dialog for confirmation
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (context) => AlertDialog(
        title: const Text('Generated Password'),
        content: Text('The generated password is: $randomPassword'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    if (!mounted) return;
    setState(() => _isLoading = true);

    FirebaseApp? secondaryApp;
    User? createdAuthUser;
    try {
      secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp',
        options: Firebase.app().options,
      );

      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      final userCredential = await secondaryAuth.createUserWithEmailAndPassword(
        email: _email,
        password: randomPassword,
      );
      createdAuthUser = userCredential.user;
      if (createdAuthUser == null) {
        throw StateError('Authentication did not return a doctor account.');
      }

      final newDoctor = UserModel(
        id: createdAuthUser.uid,
        fName: _firstName,
        lName: _lastName,
        email: _email,
        gender: _selectedGender,
        isDoctor: true,
        isAdmin: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        address: _address,
        phoneNumber: _phoneNumber,
      );

      final newDoc = DoctorModel(
        id: newDoctor.id,
        fName: newDoctor.fName,
        lName: newDoctor.lName,
        email: newDoctor.email,
        gender: _selectedGender,
        isDoctor: newDoctor.isDoctor,
        isAdmin: newDoctor.isAdmin,
        createdAt: newDoctor.createdAt,
        updatedAt: newDoctor.updatedAt,
        address: newDoctor.address,
        phoneNumber: newDoctor.phoneNumber,
        services: List<String>.from(_selectedServices),
      );

      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();
      batch.set(
        firestore.collection('users').doc(newDoctor.id),
        newDoctor.toJson(),
      );
      batch.set(
        firestore.collection('doctors').doc(newDoc.id),
        newDoc.toJson(),
      );
      await batch.commit();

      _formKey.currentState?.reset();
      _selectedServices.clear();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Doctor account created successfully')),
      );

      Navigator.of(context).pop(); // Navigate back
    } on FirebaseAuthException catch (e) {
      if (createdAuthUser != null) {
        try {
          await createdAuthUser.delete();
        } on FirebaseAuthException catch (cleanupError) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Doctor setup failed and account cleanup failed: ${cleanupError.message}',
              ),
            ),
          );
          return;
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Authentication failed: ${e.message}')),
      );
    } catch (e) {
      if (createdAuthUser != null) {
        try {
          await createdAuthUser.delete();
        } on FirebaseAuthException catch (cleanupError) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Doctor setup failed and account cleanup failed: ${cleanupError.message}',
              ),
            ),
          );
          return;
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
      if (secondaryApp != null) await secondaryApp.delete();
    }
  }

  Widget _buildTextField({
    required String label,
    required void Function(String?) onSaved,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    Widget? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        decoration: InputDecoration(
          prefixIcon: icon,
          hintText: label,
          border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
        ),
        keyboardType: keyboardType,
        validator: validator ??
            (value) =>
                (value?.trim().isEmpty ?? true) ? '$label is required' : null,
        onSaved: onSaved,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ADD DOCTOR')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const NeoPageHeader(
            eyebrow: 'Team / onboarding',
            title: 'Add a doctor.',
            subtitle:
                'Create a clinic account and assign the services they provide.',
          ),
          const SizedBox(height: 20),
          // First & Last Name fields in a row
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'First Name',
                  onSaved: (value) => _firstName = value!.trim(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildTextField(
                  label: 'Last Name',
                  onSaved: (value) => _lastName = value!.trim(),
                ),
              ),
            ],
          ),
          _buildTextField(
            label: 'Email',
            icon: const Icon(Icons.email),
            keyboardType: TextInputType.emailAddress,
            onSaved: (value) => _email = value!.trim(),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Email is required';
              }
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
                return 'Enter a valid email address';
              }
              return null;
            },
          ),
          _buildTextField(
            label: 'Address',
            icon: const Icon(Icons.home),
            onSaved: (value) => _address = value!.trim(),
          ),
          _buildTextField(
            label: 'Phone Number',
            icon: const Icon(Icons.phone),
            keyboardType: TextInputType.phone,
            onSaved: (value) => _phoneNumber = value!.trim(),
            validator: (value) {
              final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
              return digits.length >= 7 && digits.length <= 15
                  ? null
                  : 'Enter a valid phone number';
            },
          ),
          const SizedBox(height: 20),
          // Gender selection
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            children: [
              const Text(
                'GENDER',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              for (final gender in ['Male', 'Female'])
                ChoiceChip(
                  label: Text(gender.toUpperCase()),
                  selected: _selectedGender == gender,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedGender = gender);
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
          // Services selection
          const Text(
            'Select Services',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          if (_isFetchingServices)
            const Center(child: CircularProgressIndicator())
          else if (_serviceLoadError != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_serviceLoadError!),
                TextButton.icon(
                  onPressed: _fetchServices,
                  icon: const Icon(Icons.refresh),
                  label: const Text('RETRY'),
                ),
              ],
            )
          else if (_services.isEmpty)
            const Text(
              'Create a service before adding a doctor.',
              style: TextStyle(fontWeight: FontWeight.w700),
            )
          else
            Column(
              children: _services.map((service) {
                return CheckboxListTile(
                  title: Text(service['name']),
                  value: _selectedServices.contains(service['id']),
                  onChanged: (bool? selected) {
                    setState(() {
                      if (selected == true) {
                        _selectedServices.add(service['id']);
                      } else {
                        _selectedServices.remove(service['id']);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          const SizedBox(height: 20),
          // Submit button
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _createDoctor,
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('CREATE DOCTOR ACCOUNT'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
