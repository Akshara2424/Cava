import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../shared/models/tracker_model.dart';

part 'tracking_provider.g.dart';

@riverpod
Future<List<TrackerModel>> userTrackers(UserTrackersRef ref) async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return [];
  final data = await Supabase.instance.client
      .from('trackers')
      .select()
      .eq('user_id', userId)
      .order('created_at');
  return (data as List).map((e) => TrackerModel.fromJson(e)).toList();
}

@riverpod
Future<List<TrackerEntry>> todayEntries(TodayEntriesRef ref) async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return [];
  final today = DateTime.now().toIso8601String().split('T')[0];
  final data = await Supabase.instance.client
      .from('tracker_entries')
      .select()
      .eq('user_id', userId)
      .eq('date', today)
      .order('created_at', ascending: false);
  return (data as List).map((e) => TrackerEntry.fromJson(e)).toList();
}

@riverpod
class TrackingNotifier extends _$TrackingNotifier {
  final _supabase = Supabase.instance.client;
  final _uuid = const Uuid();

  @override
  void build() {}

  Future<void> logEntry({
    required String trackerId,
    required Map<String, dynamic> value,
    String? notes,
    DateTime? date,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    await _supabase.from('tracker_entries').upsert({
      'id': _uuid.v4(),
      'tracker_id': trackerId,
      'user_id': userId,
      'value': value,
      'date': (date ?? DateTime.now()).toIso8601String().split('T')[0],
      'notes': notes,
    });

    ref.invalidate(todayEntriesProvider);
  }

  Future<TrackerModel> createTracker({
    required String name,
    required TrackerType type,
    Map<String, dynamic> config = const {},
  }) async {
    final userId = _supabase.auth.currentUser?.id!;
    final id = _uuid.v4();
    await _supabase.from('trackers').insert({
      'id': id,
      'user_id': userId,
      'name': name,
      'type': type.name,
      'config': config,
    });
    ref.invalidate(userTrackersProvider);
    return TrackerModel(
      id: id, userId: userId!, name: name, type: type, config: config, createdAt: DateTime.now(),
    );
  }
}
