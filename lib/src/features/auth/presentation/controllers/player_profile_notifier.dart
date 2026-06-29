import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/player_profile.dart';
import 'auth_state_notifier.dart';

// Family provider to fetch and cache profile configurations
final playerProfileProvider = FutureProvider.family<PlayerProfile, int>((ref, playerId) async {
  // Cache the provider state for 5 minutes (300 seconds)
  final keepAliveLink = ref.keepAlive();
  
  final timer = Timer(const Duration(minutes: 5), () {
    keepAliveLink.close();
  });
  
  ref.onDispose(() {
    timer.cancel();
  });

  final repository = ref.watch(authRepositoryProvider);
  return await repository.getPlayerProfile(playerId);
});
