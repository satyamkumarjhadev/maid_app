import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import 'manage_addresses_screen.dart';
import 'booking_history_screen.dart';
import 'payment_history_screen.dart';
import 'edit_profile_screen.dart';
import 'home_screen.dart'; // Added to access customerTabProvider
import '../common/help_support_screen.dart';

class CustomerProfileScreen extends ConsumerWidget {
  const CustomerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider).value;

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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(width: 48), // Spacer to balance the edit button for centering
                        Text('Profile', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, color: Colors.white),
                          onPressed: () {
                            if (userProfile != null) {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => EditProfileScreen(user: userProfile)));
                            }
                          },
                        ),
                      ],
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
                const SizedBox(height: 4),
                Text(
                  userProfile?.phone ?? '',
                  style: const TextStyle(color: AppTheme.inkSoft, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: AppTheme.primaryTint, borderRadius: BorderRadius.circular(20)),
                  child: const Text(
                    'Verified Member',
                    style: TextStyle(color: AppTheme.primaryTeal, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),

          // Premium Menu Cards
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildMenuSection(context, [
                  _ProfileOption(
                    icon: Icons.location_on_outlined,
                    label: 'Saved Locations',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageAddressesScreen())),
                  ),
                  _ProfileOption(
                    icon: Icons.calendar_month_outlined,
                    label: 'Booking History',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BookingHistoryScreen())),
                  ),
                  _ProfileOption(
                    icon: Icons.payment_outlined,
                    label: 'Payment History',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PaymentHistoryScreen())),
                  ),
                ]),

                const SizedBox(height: 20),

                _buildMenuSection(context, [
                  _ProfileOption(
                    icon: Icons.lock_outline,
                    label: 'Change Password',
                    onTap: () {
                      if (userProfile?.email != null && userProfile!.email!.isNotEmpty) {
                        _showChangePasswordDialog(context, ref);
                      } else {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(const SnackBar(content: Text('Password change is only available for Email accounts.')));
                      }
                    },
                  ),
                  _ProfileOption(
                    icon: Icons.help_outline,
                    label: 'Help & Support',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HelpSupportScreen())),
                  ),
                  _ProfileOption(icon: Icons.policy_outlined, label: 'Privacy Policy', onTap: () {}),
                ]),

                const SizedBox(height: 32),

                // Logout Button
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
                          'Log out from account',
                          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 15),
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

  Widget _buildMenuSection(BuildContext context, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 15, offset: const Offset(0, 5))],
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
        content: const Text('Are you sure you want to sign out of SakhiCare?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Reset tab selection to Home (0) before logging out
              ref.read(customerTabProvider.notifier).state = 0;
              ref.read(authServiceProvider).signOut();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, minimumSize: const Size(100, 45)),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, WidgetRef ref) {
    final newPasswordController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'For security, you might be asked to re-login if your session is old.',
              style: TextStyle(fontSize: 12, color: Colors.orange),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: newPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (newPasswordController.text.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Min 6 characters required')));
                return;
              }
              try {
                await ref.read(authServiceProvider).changePassword(newPasswordController.text);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password updated successfully!')));
                }
              } catch (e) {
                if (context.mounted) {
                  String errorMsg = e.toString();
                  if (errorMsg.contains('requires-recent-login')) {
                    errorMsg = 'This action requires recent login. Please logout and login again.';
                  }
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg)));
                }
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ProfileOption({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppTheme.primaryTint.withAlpha(150), shape: BoxShape.circle),
        child: Icon(icon, color: AppTheme.primaryTeal, size: 20),
      ),
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppTheme.inkText),
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.inkSoft),
    );
  }
}
