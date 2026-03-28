import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../shared/models/profile_model.dart';

part 'profile_provider.g.dart';

@riverpod
class ProfileNotifier extends _$ProfileNotifier {
  final _supabase = Supabase.instance.client;

  @override
  Future<ProfileModel?> build() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;
    final data = await _supabase.from('profiles').select().eq('user_id', userId).maybeSingle();
    return data != null ? ProfileModel.fromJson(data) : null;
  }

  Future<void> update(ProfileModel updated) async {
    await _supabase.from('profiles').upsert(updated.toJson());
    state = AsyncData(updated);
  }
}
