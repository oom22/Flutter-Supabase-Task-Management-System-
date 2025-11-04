import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:task_manager_project/core/repo/supabase/supabase_int.dart';

Future<void> setup() async {
  dotenv.load(fileName: ".env");
  Supabase.initialize(
    url: dotenv.env['url'].toString(),
    anonKey: dotenv.env['key'].toString(),
  );

  GetIt.I.registerSingleton(
    SupabaseIntegration(supabase: Supabase.instance.client),
  );
}
