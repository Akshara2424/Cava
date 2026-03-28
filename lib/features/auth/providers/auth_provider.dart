import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_provider.g.dart';

final authStateProvider = StreamProvider<AuthState>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
});

final currentUserProvider = Provider<User?>((ref) {
  return Supabase.instance.client.auth.currentUser;
});

@riverpod
class AuthNotifier extends _$AuthNotifier {
  final _supabase = Supabase.instance.client;

  @override
  void build() {}

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    int? age,
    String? city,
    List<String> healthConditions = const [],
    List<String> goals = const [],
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'name': name},
    );

    if (response.user != null) {
      await _supabase.from('profiles').upsert({
        'user_id': response.user!.id,
        'name': name,
        'age': age,
        'city': city,
        'health_conditions': healthConditions,
        'goals': goals,
      });
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    await _supabase.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}
