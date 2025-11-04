import 'package:get_it/get_it.dart';

abstract class InstantGetIt {
  static final supabase = GetIt.I.get<SupabaseIntegration>();
}
