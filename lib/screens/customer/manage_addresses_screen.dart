import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/user_address.dart';
import '../../services/address_service.dart';
import '../../providers/auth_provider.dart';

class ManageAddressesScreen extends ConsumerWidget {
  const ManageAddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    if (user == null) return const Scaffold(body: Center(child: Text('Please login')));

    final addressesAsync = ref.watch(userAddressesProvider(user.uid));

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Addresses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAddressSheet(context, ref, user.uid),
        label: const Text('Add New Address'),
        icon: const Icon(Icons.add),
        backgroundColor: AppTheme.primaryClay,
      ),
      body: addressesAsync.when(
        data: (addresses) => addresses.isEmpty
            ? _buildEmptyState()
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: addresses.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) => _AddressCard(
                  address: addresses[index],
                  onDelete: () => ref.read(addressServiceProvider).deleteAddress(user.uid, addresses[index].id),
                ),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_off_outlined, size: 64, color: AppTheme.inkSoft.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text('No addresses saved yet', style: TextStyle(fontWeight: FontWeight.bold)),
          const Text('Add an address for faster booking'),
        ],
      ),
    );
  }

  void _showAddAddressSheet(BuildContext context, WidgetRef ref, String uid) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => _AddAddressForm(uid: uid),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final UserAddress address;
  final VoidCallback onDelete;

  const _AddressCard({required this.address, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderDivider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.home_outlined, color: AppTheme.primaryClay),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(address.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(address.toString(), style: const TextStyle(color: AppTheme.inkSoft, fontSize: 13)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _AddAddressForm extends StatefulWidget {
  final String uid;
  const _AddAddressForm({required this.uid});

  @override
  State<_AddAddressForm> createState() => _AddAddressFormState();
}

class _AddAddressFormState extends State<_AddAddressForm> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController(text: 'Home');
  final _addressController = TextEditingController();
  final _areaController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add New Address', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            
            // Label (Home/Office)
            DropdownButtonFormField<String>(
              value: _labelController.text,
              decoration: const InputDecoration(labelText: 'Save Address As', border: OutlineInputBorder()),
              items: ['Home', 'Office', 'Other'].map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
              onChanged: (val) => setState(() => _labelController.text = val!),
            ),
            const SizedBox(height: 16),

            // Full Address
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(labelText: 'House No. / Flat / Building', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Area
            TextFormField(
              controller: _areaController,
              decoration: const InputDecoration(labelText: 'Area / Locality', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // City & Pincode
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cityController,
                    decoration: const InputDecoration(labelText: 'City', border: OutlineInputBorder()),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _pincodeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Pincode', border: OutlineInputBorder()),
                    validator: (v) => v!.length != 6 ? 'Invalid' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            Consumer(builder: (context, ref, _) {
              return _isSaving
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          setState(() => _isSaving = true);
                          final addr = UserAddress(
                            id: '',
                            label: _labelController.text,
                            fullAddress: _addressController.text,
                            area: _areaController.text,
                            city: _cityController.text,
                            pincode: _pincodeController.text,
                          );
                          await ref.read(addressServiceProvider).addAddress(widget.uid, addr);
                          if (mounted) Navigator.pop(context);
                        }
                      },
                      child: const Text('Save Address'),
                    );
            }),
          ],
        ),
      ),
    );
  }
}
