import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/stop.dart';

class SupabaseService {
  final supabase = Supabase.instance.client;

  static const stopColumns =
      'stop_id, stop_name, stop_lat, stop_lon, '
      'wheelchair_boarding, municipality_name';

  Future<List<Map<String, dynamic>>> getRoutes() async {
    return await supabase
        .from('routes')
        .select('route_id, route_short_name, route_long_name')
        .order('route_short_name')
        .limit(20);
  }

  Future<Map<String, dynamic>> getAppConfig() async {
    return await supabase.from('app_config').select().eq('id', 1).single();
  }

  Future<List<Stop>> searchStops(String query) async {
    final text = query.trim();

    if (text.length < 2) return [];

    final data = await supabase
        .from('stops')
        .select(stopColumns)
        .ilike('stop_name', '%$text%')
        .order('stop_name')
        .limit(20);

    return data.map((item) => Stop.fromJson(item)).toList();
  }

  Future<List<Stop>> getMapStops({
    required double south,
    required double north,
    required double west,
    required double east,
  }) async {
    final data = await supabase
        .from('stops')
        .select(stopColumns)
        .gte('stop_lat', south)
        .lte('stop_lat', north)
        .gte('stop_lon', west)
        .lte('stop_lon', east)
        .order('stop_id')
        .limit(1000);

    return data.map((item) => Stop.fromJson(item)).toList();
  }

  Future<List<Map<String, dynamic>>> searchJourneys({
    required String originId,
    required String destinationId,
    required String accessibility,
    required bool bicycle,
    String mode = 'now',
    DateTime? dateTime,
  }) async {
    final data = await supabase.rpc(
      'plan_journey',
      params: {
        'p_origin': originId,
        'p_destination': destinationId,
        'p_accessible': accessibility == 'only',
        'p_bicycle': bicycle,
        'p_mode': mode,
        'p_datetime': dateTime?.toIso8601String(),
      },
    );

    return List<Map<String, dynamic>>.from(data as List);
  }
}
