import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/support_service.dart';
import 'faq_screen.dart';
import 'create_ticket_screen.dart';

class HelpSupportScreen extends ConsumerWidget {
  const HelpSupportScreen({super.key});

  Future<void> _makeCall() async {
    final Uri url = Uri.parse('tel:+919876543210');
    if (!await launchUrl(url)) {
      throw 'Could not launch $url';
    }
  }

  Future<void> _sendEmail() async {
    final Uri url = Uri.parse('mailto:support@sakhicare.com?subject=Support Request');
    if (!await launchUrl(url)) {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final ticketsAsync = ref.watch(userTicketsProvider(user?.uid ?? ''));

    return Scaffold(
      backgroundColor: AppTheme.backgroundFresh,
      appBar: AppBar(title: const Text('Help & Support'), centerTitle: true),
      body: CustomScrollView(
        slivers: [
          // Contact Support Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Direct Contact', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildContactCard(
                        context,
                        icon: Icons.call_outlined,
                        label: 'Call Support',
                        color: Colors.blue,
                        onTap: _makeCall,
                      ),
                      const SizedBox(width: 16),
                      _buildContactCard(
                        context,
                        icon: Icons.email_outlined,
                        label: 'Email Us',
                        color: Colors.orange,
                        onTap: _sendEmail,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // FAQ & Ticket Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  _buildMenuTile(
                    context,
                    icon: Icons.help_outline_rounded,
                    title: 'FAQs',
                    subtitle: 'Quick answers to common questions',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FAQScreen())),
                  ),
                  const SizedBox(height: 12),
                  _buildMenuTile(
                    context,
                    icon: Icons.bug_report_outlined,
                    title: 'Report a Problem',
                    subtitle: 'Submit a ticket for technical issues',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateTicketScreen())),
                  ),
                ],
              ),
            ),
          ),

          // My Tickets Section
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('My Support Tickets', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 16),
                  ticketsAsync.when(
                    data: (tickets) {
                      if (tickets.isEmpty) {
                        return _buildEmptyTickets();
                      }
                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: tickets.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final ticket = tickets[index];
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.borderDivider),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(ticket.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text('${ticket.category} • ${ticket.createdAt.day}/${ticket.createdAt.month}', 
                                        style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
                                    ],
                                  ),
                                ),
                                _buildStatusChip(ticket.status),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Text('Error: $e'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(BuildContext context, {required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: color.withAlpha(20),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withAlpha(50)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuTile(BuildContext context, {required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderDivider),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppTheme.primaryTint, shape: BoxShape.circle),
              child: Icon(icon, color: AppTheme.primaryTeal, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.inkSoft, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(dynamic status) {
    Color color = Colors.orange;
    if (status.name == 'resolved') color = Colors.green;
    if (status.name == 'closed') color = AppTheme.inkSoft;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(8)),
      child: Text(status.name.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildEmptyTickets() {
    return Container(
      padding: const EdgeInsets.all(32),
      width: double.infinity,
      decoration: BoxDecoration(color: AppTheme.surfaceFresh, borderRadius: BorderRadius.circular(20)),
      child: const Column(
        children: [
          Icon(Icons.assignment_outlined, color: AppTheme.inkSoft, size: 40),
          SizedBox(height: 12),
          Text('No previous tickets', style: TextStyle(color: AppTheme.inkSoft, fontSize: 13)),
        ],
      ),
    );
  }
}
