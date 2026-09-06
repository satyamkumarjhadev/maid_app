import 'package:flutter/material.dart';
import '../../core/theme.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Frequently Asked Questions')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('General Questions', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          _buildFAQItem(
            'What is SakhiCare?',
            'SakhiCare is a premium platform connecting customers with verified and professional sakhis for various household services like cleaning, cooking, and child care.',
          ),
          _buildFAQItem(
            'How are sakhis verified?',
            'Every sakhi undergoes a multi-step verification process including identity proof check, address verification, and experience certification.',
          ),
          const SizedBox(height: 24),
          Text('For Customers', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          _buildFAQItem(
            'How do I book a service?',
            'Simply select a category, find a sakhi that fits your needs, and click "Book Now". You can choose between Online or Cash payment.',
          ),
          _buildFAQItem(
            'Can I cancel a booking?',
            'Yes, you can cancel a booking from the "My Bookings" section. Please note that cancellation charges may apply based on the timing.',
          ),
          const SizedBox(height: 24),
          Text('For Sakhis', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          _buildFAQItem(
            'How do I get paid?',
            'Payments for online bookings are settled directly to your linked account. For cash bookings, you collect the payment directly from the customer.',
          ),
          _buildFAQItem(
            'How do I update my profile?',
            'You can update your professional details and skills from the Profile tab under "Edit Professional Details".',
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderDivider),
      ),
      child: ExpansionTile(
        title: Text(question, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedAlignment: Alignment.topLeft,
        children: [
          Text(answer, style: const TextStyle(color: AppTheme.inkSoft, fontSize: 13, height: 1.5)),
        ],
      ),
    );
  }
}
