import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/env.dart';

final supabaseProvider = Provider<SupabaseClient?>(
  (ref) => Env.isConfigured ? Supabase.instance.client : null,
);
