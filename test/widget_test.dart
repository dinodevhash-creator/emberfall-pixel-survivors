import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emberfall_survivors/game/systems/save_manager.dart';
import 'package:emberfall_survivors/main.dart';

void main() {
  testWidgets('MainMenu renders Emberfall title and navigates to Armory & Select screens', (tester) async {
    SharedPreferences.setMockInitialValues({'gold': 400});
    final save = SaveManager();
    await save.init();

    await tester.pumpWidget(EmberfallApp(saveManager: save));
    await tester.pumpAndSettle();

    expect(find.text('EMBERFALL'), findsOneWidget);
    expect(find.text('PIXEL SURVIVORS'), findsOneWidget);
    expect(find.text('400 GOLD'), findsOneWidget);

    // Open Armory and buy a permanent upgrade
    await tester.tap(find.text('ARMORY'));
    await tester.pumpAndSettle();
    expect(find.text('SANCTUARY ARMORY'), findsOneWidget);
    expect(find.text('IRON VITALITY'), findsOneWidget);

    await tester.tap(find.text('60G'));
    await tester.pumpAndSettle();
    expect(save.gold, 340);
    expect(save.rankOf(MetaUpgradeId.maxHp), 1);
  });
}
