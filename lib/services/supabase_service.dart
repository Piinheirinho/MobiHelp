import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getRoutes() async {
    return await supabase
        .from('routes')
        .select('route_id, route_short_name, route_long_name')
        .order('route_short_name')
        .limit(20);
  }
}