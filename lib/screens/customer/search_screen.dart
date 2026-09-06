import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers/maid_provider.dart';
import '../../services/location_service.dart';
import '../../models/maid.dart';
import 'maid_details_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final maidsAsync = ref.watch(maidsStreamProvider);
    final userLocation = ref.watch(userLocationProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Search Sakhis'), centerTitle: true),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search by name or skill...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.primaryClay),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.borderDivider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.borderDivider),
                ),
              ),
            ),
          ),

          // Location Indicator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: AppTheme.primaryClay),
                const SizedBox(width: 4),
                Text('Showing results for: $userLocation', style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Search Results
          Expanded(
            child: maidsAsync.when(
              data: (maids) {
                final filteredMaids = maids.where((m) {
                  final nameMatch = m.name.toLowerCase().contains(_searchQuery.toLowerCase());
                  final skillMatch = m.skills.any((s) => s.toLowerCase().contains(_searchQuery.toLowerCase()));
                  final isApproved = m.verified || m.verificationStatus == MaidVerificationStatus.approved;
                  return (nameMatch || skillMatch) && isApproved;
                }).toList();

                if (filteredMaids.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: filteredMaids.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) => _MaidListTile(
                    maid: filteredMaids[index],
                    onTap: () =>
                        Navigator.push(context, MaterialPageRoute(builder: (context) => MaidDetailsScreen(maid: filteredMaids[index]))),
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_outlined, size: 64, color: AppTheme.inkSoft.withAlpha(128)),
          const SizedBox(height: 16),
          const Text('No sakhis found', style: TextStyle(fontWeight: FontWeight.bold)),
          const Text('Try searching with different keywords'),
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
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: AppTheme.surfaceLinen2,
                borderRadius: BorderRadius.circular(10),
                image: maid.photoUrl != null ? DecorationImage(image: NetworkImage(maid.photoUrl!), fit: BoxFit.cover) : null,
              ),
              child: maid.photoUrl == null ? const Icon(Icons.person, size: 35, color: AppTheme.inkSoft) : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(maid.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      if (maid.verified) ...[const SizedBox(width: 4), const Icon(Icons.verified, color: AppTheme.goldRating, size: 14)],
                    ],
                  ),
                  Text(
                    maid.skills.join(", "),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: AppTheme.goldRating, size: 14),
                      Text(' ${maid.rating}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text(
                        '₹${maid.pricePerDay.toInt()}/day',
                        style: const TextStyle(color: AppTheme.primaryClay, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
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
