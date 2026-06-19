import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'swa_router.dart' as swa;

final routerProvider = Provider<GoRouter>((ref) => ref.watch(swa.routerProvider));
