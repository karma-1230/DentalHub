import 'package:clinic_app1/models/user.dart';
import 'package:clinic_app1/widgets/neo_components.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  UserModel? _user;
  String _gender = 'unknown';
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _fetchProfile() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      if (mounted) {
        setState(() {
          _loadError = 'Sign in to view your profile.';
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();
      final data = snapshot.data();
      if (!snapshot.exists || data == null) {
        throw StateError('Profile data is missing.');
      }
      final user = UserModel.fromJson(data);
      if (!mounted) return;
      setState(() {
        _user = user;
        _phoneController.text = user.phoneNumber;
        _addressController.text = user.address;
        _gender = user.gender;
        _loadError = null;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load your profile: $error';
        _isLoading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate() || _user == null) return;
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in again before saving changes.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final updates = <String, dynamic>{
      'phoneNumber': _phoneController.text.trim(),
      'address': _addressController.text.trim(),
      'gender': _gender,
      'updatedAt': DateTime.now().toIso8601String(),
    };

    try {
      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();
      batch.update(firestore.collection('users').doc(currentUser.uid), updates);
      if (_user!.isDoctor) {
        batch.update(
          firestore.collection('doctors').doc(currentUser.uid),
          updates,
        );
      }
      await batch.commit();
      await _fetchProfile();
      if (!mounted) return;
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update profile: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _cancelEdit() {
    final user = _user;
    if (user == null) return;
    setState(() {
      _phoneController.text = user.phoneNumber;
      _addressController.text = user.address;
      _gender = user.gender;
      _isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('MY PROFILE'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_loadError!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _isLoading = true;
                              _loadError = null;
                            });
                            _fetchProfile();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('RETRY'),
                        ),
                      ],
                    ),
                  ),
                )
              : user == null
                  ? const Center(child: Text('Profile not available.'))
                  : Form(
                      key: _formKey,
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          NeoPageHeader(
                            eyebrow: user.isAdmin
                                ? 'Clinic admin'
                                : user.isDoctor
                                    ? 'Clinic doctor'
                                    : 'Patient account',
                            title: user.fullName.trim().isEmpty
                                ? 'Your profile.'
                                : user.fullName,
                            subtitle:
                                'Personal details and account information.',
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'ACCOUNT EMAIL',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            initialValue: user.email,
                            enabled: false,
                            decoration: const InputDecoration(
                              labelText: 'Email (managed by sign-in)',
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'PHONE NUMBER',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _phoneController,
                            enabled: _isEditing,
                            keyboardType: TextInputType.phone,
                            decoration:
                                const InputDecoration(labelText: 'Phone'),
                            validator: (value) {
                              final phone = value?.trim() ?? '';
                              if (!RegExp(r'^\+?[\d\s()-]{7,20}$')
                                  .hasMatch(phone)) {
                                return 'Enter a valid phone number';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'ADDRESS',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _addressController,
                            enabled: _isEditing,
                            minLines: 1,
                            maxLines: 3,
                            decoration:
                                const InputDecoration(labelText: 'Address'),
                            validator: (value) =>
                                (value?.trim().isEmpty ?? true)
                                    ? 'Enter an address'
                                    : null,
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'GENDER',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            children: [
                              for (final option in ['Male', 'Female'])
                                ChoiceChip(
                                  label: Text(option.toUpperCase()),
                                  selected: _gender == option,
                                  onSelected: !_isEditing
                                      ? null
                                      : (selected) {
                                          if (selected) {
                                            setState(() => _gender = option);
                                          }
                                        },
                                ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if (_isEditing) ...[
                            ElevatedButton(
                              onPressed: _isSaving ? null : _saveProfile,
                              child: Text(
                                _isSaving ? 'SAVING…' : 'SAVE CHANGES',
                              ),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: _isSaving ? null : _cancelEdit,
                              child: const Text('CANCEL'),
                            ),
                          ] else
                            ElevatedButton.icon(
                              onPressed: () =>
                                  setState(() => _isEditing = true),
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('EDIT PROFILE'),
                            ),
                        ],
                      ),
                    ),
    );
  }
}
