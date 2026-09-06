import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/maid_provider.dart';
import '../../providers/category_provider.dart';
import '../../models/maid.dart';
import '../../services/location_service.dart';
import '../../services/address_service.dart';
import 'maid_details_screen.dart';
import 'maid_listing_screen.dart';
import 'manage_addresses_screen.dart';
import 'profile_screen.dart';
import 'all_categories_screen.dart';
import 'booking_history_screen.dart';
import 'search_screen.dart';

final customerTabProvider = StateProvider<int>((ref) => 0);

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(customerTabProvider);

    final List<Widget> screens = [const _HomeContent(), const SearchScreen(), const BookingHistoryScreen(), const CustomerProfileScreen()];

    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => ref.read(customerTabProvider.notifier).state = index,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryClay,
        unselectedItemColor: AppTheme.inkSoft,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today_outlined), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
      body: screens[currentIndex],
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent();

  void _showLocationPicker(BuildContext context, WidgetRef ref) {
    // ... (logic remains same, but we can improve UI later if needed)
    final user = ref.read(authStateProvider).value;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppTheme.borderDivider, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Change Location', style: Theme.of(context).textTheme.titleLarge),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 16),
            _LocationTile(
              icon: Icons.my_location,
              title: 'Use Current Location',
              subtitle: 'Using GPS for precise location',
              onTap: () async {
                final pos = await ref.read(locationServiceProvider).getCurrentLocation();
                if (pos != null) {
                  ref.read(userLocationProvider.notifier).state =
                      'GPS: ${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)}';
                }
                Navigator.pop(context);
              },
            ),
            const Divider(height: 32),
            if (user != null) ...[
              const Text(
                'Saved Addresses',
                style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.inkSoft),
              ),
              const SizedBox(height: 12),
              ref
                  .watch(userAddressesProvider(user.uid))
                  .when(
                    data: (addresses) => Column(
                      children: addresses
                          .map(
                            (addr) => _LocationTile(
                              icon: Icons.home_outlined,
                              title: addr.label,
                              subtitle: addr.toString(),
                              onTap: () {
                                ref.read(userLocationProvider.notifier).state = addr.area;
                                Navigator.pop(context);
                              },
                            ),
                          )
                          .toList(),
                    ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Text('Error loading addresses: $e'),
                  ),
            ],
            // Add Address Option
            _LocationTile(
              icon: Icons.add_location_alt_outlined,
              title: 'Add Manual Address',
              subtitle: 'Properly save address, city, pin-code',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageAddressesScreen()));
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider).value;
    final topRatedMaids = ref.watch(topRatedMaidsProvider);
    final userLocation = ref.watch(userLocationProvider);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Modern Hero Section
            Stack(
              children: [
                Container(
                  height: 300,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryTeal,
                    borderRadius: BorderRadius.only(bottomLeft: Radius.circular(48), bottomRight: Radius.circular(48)),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Welcome,', style: TextStyle(color: Colors.white.withAlpha(180), fontSize: 16)),
                                Text(
                                  userProfile?.name ?? "Guest User",
                                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () => ref.read(customerTabProvider.notifier).state = 3,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white24, width: 2),
                                ),
                                child: CircleAvatar(
                                  radius: 24,
                                  backgroundColor: Colors.white24,
                                  backgroundImage: userProfile?.photoUrl != null ? NetworkImage(userProfile!.photoUrl!) : null,
                                  child: userProfile?.photoUrl == null ? const Icon(Icons.person, color: Colors.white) : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        GestureDetector(
                          onTap: () => _showLocationPicker(context, ref),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(color: Colors.white.withAlpha(30), borderRadius: BorderRadius.circular(30)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.location_on, size: 16, color: AppTheme.accentOrange),
                                const SizedBox(width: 8),
                                Text(
                                  userLocation,
                                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                                ),
                                const Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.white),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Find your perfect Sakhi\nfor a helping hand',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(color: Colors.white, fontSize: 28, height: 1.2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Overlapping Search Bar
            Transform.translate(
              offset: const Offset(0, -40),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: TextField(
                    onTap: () => ref.read(customerTabProvider.notifier).state = 1,
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText: 'Search for services or maids...',
                      hintStyle: const TextStyle(color: AppTheme.inkSoft, fontSize: 15),
                      prefixIcon: const Icon(Icons.search, color: AppTheme.primaryTeal),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                ),
              ),
            ),

            // Category Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Categories', style: Theme.of(context).textTheme.titleLarge),
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AllCategoriesScreen())),
                        child: const Text(
                          'See all',
                          style: TextStyle(color: AppTheme.primaryTeal, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ref
                      .watch(categoriesProvider)
                      .when(
                        data: (categories) => SizedBox(
                          height: 110,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length > 6 ? 6 : categories.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 20),
                            itemBuilder: (context, index) {
                              final cat = categories[index];
                              return _CategoryItem(
                                icon: cat.icon,
                                label: cat.label,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => MaidListingScreen(category: cat.label)),
                                ),
                              );
                            },
                          ),
                        ),
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (e, _) => Text('Error: $e'),
                      ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Top Rated Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Top rated near you', style: Theme.of(context).textTheme.titleLarge),
                  TextButton(onPressed: () {}, child: const Text('View all')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 240,
              child: topRatedMaids.when(
                data: (maids) => ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  scrollDirection: Axis.horizontal,
                  itemCount: maids.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 20),
                  itemBuilder: (context, index) => _MaidCard(maid: maids[index]),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CategoryItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Icon(icon, color: AppTheme.primaryTeal, size: 28),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.inkText),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _MaidCard extends StatelessWidget {
  final Maid maid;
  const _MaidCard({required this.maid});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => MaidDetailsScreen(maid: maid)));
      },
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceFresh,
                        image: maid.photoUrl != null ? DecorationImage(image: NetworkImage(maid.photoUrl!), fit: BoxFit.cover) : null,
                      ),
                      child: maid.photoUrl == null ? const Center(child: Icon(Icons.person, size: 50, color: AppTheme.inkSoft)) : null,
                    ),
                    if (maid.verified)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.verified, color: AppTheme.primaryTeal, size: 18),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      maid.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.inkText),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${maid.skills.take(1).join()} • ${maid.experienceYears} yrs',
                      style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: AppTheme.goldRating, size: 18),
                        Text(' ${maid.rating}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Text(
                          '₹${maid.pricePerDay.toInt()}',
                          style: const TextStyle(fontSize: 14, color: AppTheme.primaryTeal, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LocationTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppTheme.primaryTint, shape: BoxShape.circle),
        child: Icon(icon, color: AppTheme.primaryClay, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
      onTap: onTap,
    );
  }
}
