import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/maid.dart';
import 'booking_screen.dart';

class MaidDetailsScreen extends StatelessWidget {
  final Maid maid;
  const MaidDetailsScreen({super.key, required this.maid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppTheme.surfaceLinen2,
                child: maid.photoUrl != null
                    ? Image.network(maid.photoUrl!, fit: BoxFit.cover)
                    : const Icon(Icons.person, size: 100, color: AppTheme.inkSoft),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(maid.name, style: Theme.of(context).textTheme.displaySmall),
                      const SizedBox(width: 8),
                      if (maid.verified) const Icon(Icons.verified, color: AppTheme.goldRating),
                    ],
                  ),
                  Text(maid.serviceArea, style: const TextStyle(color: AppTheme.inkSoft)),
                  const SizedBox(height: 24),
                  
                  // Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _StatItem(label: 'Rating', value: maid.rating.toString(), icon: Icons.star),
                      _StatItem(label: 'Exp', value: '${maid.experienceYears} Yrs', icon: Icons.work_history),
                      _StatItem(label: 'Age', value: '${maid.age} Yrs', icon: Icons.person_outline),
                      _StatItem(label: 'Price', value: '₹${maid.pricePerDay.toInt()}', icon: Icons.payments),
                    ],
                  ),
                  
                  const SizedBox(height: 32),
                  Text('Gender & Languages', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Gender: ${maid.gender}', style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 4),
                  Text('Languages: ${maid.languages.join(", ")}', style: const TextStyle(fontSize: 14)),

                  const SizedBox(height: 32),
                  Text('Working Hours', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryTint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      maid.workingHours,
                      style: const TextStyle(color: AppTheme.primaryClay, fontWeight: FontWeight.bold),
                    ),
                  ),

                  const SizedBox(height: 32),
                  Text('Services Offered', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: maid.skills.map((s) => Chip(label: Text(s))).toList(),
                  ),
                  
                  const SizedBox(height: 32),
                  Text('About', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Text(
                    'Experienced professional sakhi providing ${maid.skills.join(", ")} services. Punctual, hygienic, and child-friendly. Available for ${maid.serviceCategories.join(", ")} work.',
                    style: const TextStyle(height: 1.5),
                  ),
                  
                  const SizedBox(height: 32),
                  Text('Reviews', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  const _ReviewTile(),
                  const _ReviewTile(),
                  
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BookingScreen(
                  maidName: maid.name,
                  maidId: maid.uid,
                  serviceCategory: maid.skills.first,
                ),
              ),
            );
          },
          child: Text('Book ${maid.name}'),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryClay, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.inkSoft)),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 12, backgroundColor: AppTheme.primaryTint),
              const SizedBox(width: 8),
              const Text('Anjali M.', style: TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              Row(
                children: List.generate(5, (i) => Icon(Icons.star, size: 12, color: i < 5 ? AppTheme.goldRating : AppTheme.borderDivider)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text('Excellent service! Sakhi is very professional and her work is high quality.', style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
