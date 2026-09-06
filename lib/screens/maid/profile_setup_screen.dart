import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme.dart';
import '../../models/maid.dart';
import '../../providers/category_provider.dart';
import '../../services/category_service.dart';
import '../../services/maid_service.dart';

class MaidProfileSetupScreen extends ConsumerStatefulWidget {
  final String uid;
  final String name;
  final String phone;

  const MaidProfileSetupScreen({super.key, required this.uid, required this.name, required this.phone});

  @override
  ConsumerState<MaidProfileSetupScreen> createState() => _MaidProfileSetupScreenState();
}

class _MaidProfileSetupScreenState extends ConsumerState<MaidProfileSetupScreen> {
  final List<String> _selectedSkills = [];
  final List<String> _selectedCategories = [];
  final List<String> _selectedLanguages = [];
  final _ageController = TextEditingController();
  String _selectedGender = 'Female';
  final _experienceController = TextEditingController();
  final _priceDayController = TextEditingController();
  final _priceHourController = TextEditingController();
  final _areaController = TextEditingController();
  final _workingHoursController = TextEditingController(text: '9:00 AM - 6:00 PM');

  File? _idProof;
  File? _addressProof;
  File? _policeVerification;
  File? _experienceCert;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExistingData();
    });
  }

  void _loadExistingData() {
    final maidData = ref.read(currentMaidProvider(widget.uid)).value;
    if (maidData != null) {
      setState(() {
        _selectedSkills.addAll(maidData.skills);
        _selectedCategories.addAll(maidData.serviceCategories);
        _selectedLanguages.addAll(maidData.languages);
        _ageController.text = maidData.age.toString();
        _selectedGender = maidData.gender;
        _experienceController.text = maidData.experienceYears.toString();
        _priceDayController.text = maidData.pricePerDay.toString();
        _priceHourController.text = maidData.pricePerHour.toString();
        _areaController.text = maidData.serviceArea;
        _workingHoursController.text = maidData.workingHours;
      });
    }
  }

  Future<void> _pickImage(String type) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        if (type == 'id_proof') _idProof = File(picked.path);
        if (type == 'address_proof') _addressProof = File(picked.path);
        if (type == 'police_verification') _policeVerification = File(picked.path);
        if (type == 'experience_cert') _experienceCert = File(picked.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_selectedSkills.isEmpty || _areaController.text.isEmpty || _priceDayController.text.isEmpty || _ageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields')));
      return;
    }

    if (_idProof == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ID Proof is mandatory for verification')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final Map<String, String> documentUrls = {};
      final service = ref.read(maidServiceProvider);

      if (_idProof != null) documentUrls['id_proof'] = await service.uploadDocument(widget.uid, _idProof!, 'id_proof');
      if (_addressProof != null) documentUrls['address_proof'] = await service.uploadDocument(widget.uid, _addressProof!, 'address_proof');
      if (_policeVerification != null)
        documentUrls['police_verification'] = await service.uploadDocument(widget.uid, _policeVerification!, 'police');
      if (_experienceCert != null)
        documentUrls['experience_cert'] = await service.uploadDocument(widget.uid, _experienceCert!, 'experience');

      final maid = Maid(
        uid: widget.uid,
        name: widget.name,
        phone: widget.phone,
        skills: _selectedSkills,
        serviceCategories: _selectedCategories,
        serviceArea: _areaController.text,
        age: int.tryParse(_ageController.text) ?? 0,
        gender: _selectedGender,
        languages: _selectedLanguages,
        workingHours: _workingHoursController.text,
        availability: true,
        experienceYears: int.tryParse(_experienceController.text) ?? 0,
        pricePerDay: double.tryParse(_priceDayController.text) ?? 0.0,
        pricePerHour: double.tryParse(_priceHourController.text) ?? 0.0,
        rating: 0.0,
        ratingCount: 0,
        verified: false,
        verificationStatus: MaidVerificationStatus.pending,
        documents: documentUrls,
      );

      await ref.read(maidServiceProvider).updateMaidProfile(maid);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated successfully!')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complete Your Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Professional Details', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Age', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedGender,
                    decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder()),
                    items: ['Female', 'Male', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                    onChanged: (val) => setState(() => _selectedGender = val!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Text('Languages Known', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Hindi', 'English', 'Punjabi', 'Bengali', 'Marathi'].map((lang) {
                final isSelected = _selectedLanguages.contains(lang);
                return FilterChip(
                  label: Text(lang),
                  selected: isSelected,
                  onSelected: (val) {
                    setState(() {
                      val ? _selectedLanguages.add(lang) : _selectedLanguages.remove(lang);
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            Text('Skills', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ref
                .watch(categoriesProvider)
                .when(
                  data: (categories) => Wrap(
                    spacing: 8,
                    children: categories.map((cat) {
                      final isSelected = _selectedSkills.contains(cat.label);
                      return FilterChip(
                        label: Text(cat.label),
                        selected: isSelected,
                        onSelected: (val) {
                          setState(() {
                            val ? _selectedSkills.add(cat.label) : _selectedSkills.remove(cat.label);
                          });
                        },
                      );
                    }).toList(),
                  ),
                  loading: () => const CircularProgressIndicator(),
                  error: (e, _) => Text('Error: $e'),
                ),
            const SizedBox(height: 24),

            TextField(
              controller: _areaController,
              decoration: const InputDecoration(labelText: 'Service Area (e.g. Indirapuram)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _workingHoursController,
              decoration: const InputDecoration(labelText: 'Working Hours', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _experienceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Years of Experience', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _priceDayController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price / Day', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _priceHourController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price / Hour', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            Text('Verification Documents', style: Theme.of(context).textTheme.titleMedium),
            const Text('Upload clear photos for admin verification', style: TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
            const SizedBox(height: 16),

            _buildDocUpload('Identity Proof (Aadhar/PAN)', _idProof, () => _pickImage('id_proof')),
            const SizedBox(height: 12),
            _buildDocUpload('Address Proof', _addressProof, () => _pickImage('address_proof')),
            const SizedBox(height: 12),
            _buildDocUpload('Police Verification (Optional)', _policeVerification, () => _pickImage('police_verification')),
            const SizedBox(height: 12),
            _buildDocUpload('Experience Certificate (Optional)', _experienceCert, () => _pickImage('experience_cert')),

            const SizedBox(height: 48),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(onPressed: _saveProfile, child: const Text('Submit Profile for Approval')),
          ],
        ),
      ),
    );
  }

  Widget _buildDocUpload(String label, File? file, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.borderDivider),
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppTheme.primaryTint, shape: BoxShape.circle),
              child: Icon(file != null ? Icons.check : Icons.add_a_photo_outlined, color: AppTheme.primaryTeal, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(file != null ? 'File selected' : 'No file selected', style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
                ],
              ),
            ),
            if (file != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(file, width: 40, height: 40, fit: BoxFit.cover),
              ),
          ],
        ),
      ),
    );
  }
}
