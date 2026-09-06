import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../services/maid_service.dart';
import '../models/app_user.dart';
import '../screens/auth/login_screen.dart';
import '../screens/customer/home_screen.dart';
import '../screens/maid/maid_main_screen.dart';
import '../screens/maid/profile_setup_screen.dart';
import '../screens/maid/verification_pending_screen.dart';
import '../models/maid.dart';

class RoleRouter extends ConsumerWidget {
  const RoleRouter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final userProfile = ref.watch(userProfileProvider);

    return authState.when(
      data: (user) {
        if (user == null) return const LoginScreen();
        
        return userProfile.when(
          data: (profile) {
            if (profile == null) return const LoginScreen();
            
            if (profile.role == UserRole.maid) {
              final maidProfile = ref.watch(currentMaidProvider(user.uid));
              return maidProfile.when(
                data: (maid) {
                  if (maid == null || !maid.isProfileComplete) {
                    return MaidProfileSetupScreen(
                      uid: user.uid,
                      name: profile.name,
                      phone: profile.phone,
                    );
                  }
                  
                  if (maid.verificationStatus == MaidVerificationStatus.pending) {
                    return const VerificationPendingScreen();
                  }

                  if (maid.verificationStatus == MaidVerificationStatus.rejected) {
                    return const Scaffold(body: Center(child: Text('Your profile was rejected. Please contact support.')));
                  }

                  return const MaidMainScreen();
                },
                loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
                error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
              );
            }

            if (profile.role == UserRole.customer) {
              return const CustomerHomeScreen();
            }

            return const Scaffold(body: Center(child: Text('Role Not Supported')));
          },
          loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}
