import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../services/maid_service.dart';
import 'profile_setup_screen.dart';
import 'maid_main_screen.dart'; // Added to access maidTabProvider
import '../common/help_support_screen.dart';

class MaidProfileScreen extends ConsumerWidget {
  const MaidProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider).value;
    final maidDataAsync = ref.watch(currentMaidProvider(userProfile?.uid ?? ''));

    return Scaffold(
      backgroundColor: AppTheme.backgroundFresh,
      body: CustomScrollView(
        slivers: [
          // Modern Premium Header
          SliverToBoxAdapter(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryTeal,
                    borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
                  ),
                ),
                Positioned(
                  bottom: -50,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, 10))],
                      ),
                      child: CircleAvatar(
                        radius: 55,
                        backgroundColor: AppTheme.surfaceFresh,
                        backgroundImage: userProfile?.photoUrl != null ? NetworkImage(userProfile!.photoUrl!) : null,
                        child: userProfile?.photoUrl == null ? const Icon(Icons.person, size: 60, color: AppTheme.primaryTeal) : null,
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Text('Maid Profile', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white))],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 60)),

          // User Info Section
          SliverToBoxAdapter(
            child: Column(
              children: [
                Text(userProfile?.name ?? 'Loading...', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 26)),
                Text(
                  userProfile?.phone ?? '',
                  style: const TextStyle(color: AppTheme.inkSoft, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),

          // Professional Details Section
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: maidDataAsync.when(
                data: (maid) {
                  if (maid == null) return const SizedBox();
                  return Column(
                    children: [
                      _buildInfoCard(context, [
                        _InfoRow(label: 'Age / Gender', value: '${maid.age} Yrs / ${maid.gender}'),
                        _InfoRow(label: 'Experience', value: '${maid.experienceYears} Years'),
                        _InfoRow(label: 'Working Area', value: maid.serviceArea),
                        _InfoRow(label: 'Service Rate', value: '₹${maid.pricePerDay.toInt()}/day', isLast: true),
                      ]),
                      const SizedBox(height: 20),
                      _buildInfoCard(context, [
                        const _InfoRow(label: 'Skills', value: '', isHeader: true),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Wrap(
                            spacing: 8,
                            children: maid.skills
                                .map(
                                  (s) => Chip(
                                    label: Text(s, style: const TextStyle(fontSize: 11)),
                                    backgroundColor: AppTheme.primaryTint,
                                    side: BorderSide.none,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ]),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => const SizedBox(),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // Action Menu
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildMenuSection([
                  _MenuTile(
                    icon: Icons.edit_note,
                    label: 'Edit Professional Details',
                    onTap: () {
                      if (maidDataAsync.value != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MaidProfileSetupScreen(
                              uid: maidDataAsync.value!.uid,
                              name: maidDataAsync.value!.name,
                              phone: maidDataAsync.value!.phone,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  _MenuTile(
                    icon: Icons.help_outline,
                    label: 'Help & FAQ',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HelpSupportScreen())),
                  ),
                ]),
                const SizedBox(height: 32),

                // Logout Card
                InkWell(
                  onTap: () => _showLogoutDialog(context, ref),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: Colors.red.withAlpha(15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.red.withAlpha(30)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded, color: Colors.red, size: 22),
                        SizedBox(width: 12),
                        Text(
                          'Log out as Sakhi',
                          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, List<Widget> children) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _buildMenuSection(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(children: children),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Reset tab selection to Home (0) before logging out
              ref.read(maidTabProvider.notifier).state = 0;
              ref.read(authServiceProvider).signOut();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;
  final bool isHeader;
  const _InfoRow({required this.label, required this.value, this.isLast = false, this.isHeader = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(color: AppTheme.inkSoft, fontSize: 14, fontWeight: isHeader ? FontWeight.bold : FontWeight.normal),
              ),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
        ),
        if (!isLast && !isHeader) const Divider(height: 0, indent: 16, endIndent: 16),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryTeal, size: 22),
      title: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: onTap,
    );
  }
}
