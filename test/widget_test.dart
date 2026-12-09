import 'package:flutter_test/flutter_test.dart';
import 'package:mobihelp/config/supabase_config.dart';

void main() {
  test('Configuração do Supabase', () {
    expect(SupabaseConfig.url, startsWith('https://'));
    expect(SupabaseConfig.anonKey, isNotEmpty);
  });
}
