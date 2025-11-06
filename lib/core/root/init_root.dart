import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:task_manager_project/core/repo/supabase/supabase_int.dart';

Future<void> setup() async {
  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: dotenv.env['urlSupa'].toString(),
    anonKey: dotenv.env['keySupa'].toString(),
  );
  print(await dotenv.env['urlSupa']);
  GetIt.I.registerSingleton(
    SupabaseIntegration(supabase: Supabase.instance.client),
  );
}
