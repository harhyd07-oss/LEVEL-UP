import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/hive_service.dart';

final progressProvider = StateNotifierProvider<ProgressNotifier, int>(
  (ref) => ProgressNotifier(),
);

class ProgressNotifier extends StateNotifier<int> {
  ProgressNotifier() : super(HiveService.getXP());

  void addXP(int amount) {
    state += amount;
    HiveService.setXP(state);
  }
}
