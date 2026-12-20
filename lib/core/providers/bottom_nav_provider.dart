import 'package:flutter_riverpod/flutter_riverpod.dart';

final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

class TabReselectSignal {
  final int index;
  final int tick;

  const TabReselectSignal(this.index, this.tick);
}

final tabReselectProvider = StateProvider<TabReselectSignal>(
  (ref) => const TabReselectSignal(-1, 0),
);
