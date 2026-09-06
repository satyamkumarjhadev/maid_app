import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../services/auth_service.dart';

class VerificationPendingScreen extends ConsumerWidget {
  const VerificationPendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundFresh,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.orange.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.verified_user_outlined, size: 80, color: Colors.orange),
              ),
              const SizedBox(height: 40),
              Text(
                'Profile Under Review',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Thank you for submitting your documents! Our admin team is currently verifying your details. This usually takes 24-48 hours.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.inkSoft, fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: 48),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.borderDivider),
                ),
                child: const Column(
                  children: [
                    _StepItem(icon: Icons.check_circle, title: 'Profile Submitted', isDone: true),
                    _StepDivider(),
                    _StepItem(icon: Icons.hourglass_empty, title: 'Document Verification', isDone: false),
                    _StepDivider(),
                    _StepItem(icon: Icons.notifications_none, title: 'Approval Notification', isDone: false),
                  ],
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => ref.read(authServiceProvider).signOut(),
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Log out & check later'),
                style: TextButton.styleFrom(foregroundColor: AppTheme.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isDone;
  const _StepItem({required this.icon, required this.title, required this.isDone});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: isDone ? Colors.green : AppTheme.inkSoft, size: 24),
        const SizedBox(width: 16),
        Text(title, style: TextStyle(
          fontWeight: isDone ? FontWeight.bold : FontWeight.normal,
          color: isDone ? AppTheme.inkText : AppTheme.inkSoft,
        )),
      ],
    );
  }
}

class _StepDivider extends StatelessWidget {
  const _StepDivider();
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 11, top: 4, bottom: 4),
      height: 20,
      width: 2,
      color: AppTheme.borderDivider,
    );
  }
}
