import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../shared/models/profile_model.dart';

part 'home_provider.g.dart';

@riverpod
Future<ProfileModel?> profile(ProfileRef ref) async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return null;
  final data = await Supabase.instance.client
      .from('profiles')
      .select()
      .eq('user_id', userId)
      .maybeSingle();
  return data != null ? ProfileModel.fromJson(data) : null;
}

@riverpod
Future<String> dailyInsight(DailyInsightRef ref) async {
  // In a real app this would call an Edge Function or query AI
  const insights = [
    'Your cycle is entering the **follicular phase**. Energy levels tend to rise — a great time to start new projects! 🌸',
    'Your sleep average this week is 7h. Aim for 8h tonight — set a reminder 30 minutes before your ideal bedtime. 😴',
    'You\'ve been consistent with water tracking this week! Keep it up — hydration supports glowing skin. 💧',
    'Stress can affect your cycle timing. Try 5 minutes of box breathing today — inhale 4s, hold 4s, exhale 4s. 🧘‍♀️',
    'Iron-rich foods today: rajma, spinach with lemon, jaggery. Your cycle phase makes iron especially important. 🥗',
  ];
  final index = DateTime.now().day % insights.length;
  return insights[index];
}
