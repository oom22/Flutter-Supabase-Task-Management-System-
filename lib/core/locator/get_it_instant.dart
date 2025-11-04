import 'package:get_it/get_it.dart';

import '../repo/supabase/supabase_int.dart';

abstract class InstantGetIt {
  static final supabase = GetIt.I.get<SupabaseIntegration>();
}
