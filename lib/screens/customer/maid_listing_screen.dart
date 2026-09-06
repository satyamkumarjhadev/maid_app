import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers/maid_provider.dart';
import '../../models/maid.dart';
import 'maid_details_screen.dart';

class MaidListingScreen extends ConsumerStatefulWidget {
  final String category;
  const MaidListingScreen({super.key, required this.category});

  @override
  ConsumerState<MaidListingScreen> createState() => _MaidListingScreenState();
}

class _MaidListingScreenState extends ConsumerState<MaidListingScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Full-Time', 'Part-Time', 'Hourly', 'Live-In'];

  @override
  Widget build(BuildContext context) {
    final maidsAsync = ref.watch(maidsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.category, style: const TextStyle(fontSize: 18)),
            const Row(
              children: [
                Icon(Icons.location_on, size: 12, color: AppTheme.primaryClay),
                Text(' Indirapuram, Ghaziabad', style: TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _filters.map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (val) => setState(() => _selectedFilter = filter),
                    selectedColor: AppTheme.primaryTint,
                    labelStyle: TextStyle(
                      color: isSelected ? AppTheme.primaryClay : AppTheme.inkSoft,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: maidsAsync.when(
              data: (maids) {
                final filteredMaids = maids.where((m) {
                  final categoryMatch = m.skills.contains(widget.category) || widget.category == 'All';
                  final typeMatch = _selectedFilter == 'All' || m.serviceCategories.contains(_selectedFilter);
                  final isApproved = m.verified || m.verificationStatus == MaidVerificationStatus.approved;
                  return categoryMatch && typeMatch && isApproved;
                }).toList();

                if (filteredMaids.isEmpty) {
                  return const Center(child: Text('No sakhis found in this category.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredMaids.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) => _MaidListTile(
                    maid: filteredMaids[index],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MaidDetailsScreen(maid: filteredMaids[index]),
                      ),
                    ),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

class _MaidListTile extends StatelessWidget {
  final Maid maid;
  final VoidCallback onTap;
  const _MaidListTile({required this.maid, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderDivider),
        ),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.surfaceLinen2,
                borderRadius: BorderRadius.circular(10),
                image: maid.photoUrl != null
                    ? DecorationImage(image: NetworkImage(maid.photoUrl!), fit: BoxFit.cover)
                    : null,
              ),
              child: maid.photoUrl == null
                  ? const Icon(Icons.person, size: 40, color: AppTheme.inkSoft)
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(maid.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      if (maid.verified) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.verified, color: AppTheme.goldRating, size: 16),
                      ],
                    ],
                  ),
                  Text(
                    '${maid.skills.join(", ")} • ${maid.experienceYears} yrs exp',
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: AppTheme.goldRating, size: 14),
                      Text(' ${maid.rating} (${maid.ratingCount} reviews)',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text('₹${maid.pricePerDay.toInt()}/day',
                          style: const TextStyle(color: AppTheme.primaryClay, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
