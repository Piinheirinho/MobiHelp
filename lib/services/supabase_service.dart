import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/stop.dart';

class SupabaseService {
  final supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getRoutes() async {
    return await supabase
        .from('routes')
        .select('route_id, route_short_name, route_long_name')
        .order('route_short_name')
        .limit(20);
  }

  Future<List<Stop>> searchStops(String query) async {
    final text = query.trim();

    if (text.length < 2) {
      return [];
    }

    final data = await supabase
        .from('stops')
        .select(
          'stop_id, stop_name, stop_lat, stop_lon, '
          'wheelchair_boarding, municipality_name',
        )
        .ilike('stop_name', '%$text%')
        .order('stop_name')
        .limit(20);

    return data.map((item) => Stop.fromJson(item)).toList();
  }

  Future<List<Map<String, dynamic>>> searchJourneys({
    required String originId,
    required String destinationId,
    required bool accessible,
  }) async {
    final data = await supabase.rpc(
      'search_journeys',
      params: {
        'p_origin': originId,
        'p_destination': destinationId,
        'p_accessible': accessible,
      },
    );

    return List<Map<String, dynamic>>.from(data as List);
  }
}
