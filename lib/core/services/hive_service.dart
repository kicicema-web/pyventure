import 'package:hive_flutter/hive_flutter.dart';
import 'package:pyventure/models/player.dart';

class HiveService {
  static const String playerBoxName = 'player';
  static const String settingsBoxName = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(PlayerAdapter());
    await Hive.openBox<Player>(playerBoxName);
    await Hive.openBox(settingsBoxName);
  }

  static Box<Player> get playerBox => Hive.box<Player>(playerBoxName);
  static Box get settingsBox => Hive.box(settingsBoxName);

  static Player getPlayer() {
    final box = playerBox;
    if (box.isEmpty) {
      final player = Player();
      box.put('current', player);
      return player;
    }
    return box.get('current')!;
  }

  static bool get hasCompletedOnboarding =>
      settingsBox.get('onboarding_complete', defaultValue: false) as bool;

  static Future<void> completeOnboarding() =>
      settingsBox.put('onboarding_complete', true);
}
