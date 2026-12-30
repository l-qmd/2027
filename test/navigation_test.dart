import 'package:become_better/app/app.dart';
import 'package:become_better/app/providers.dart';
import 'package:become_better/domain/entities/entities.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  testWidgets('navigation entre les onglets', (tester) async {
    await initializeDateFormatting('fr');
    await tester.pumpWidget(ProviderScope(
      overrides: [
        goalsProvider.overrideWith((ref) => Stream.value(<Goal>[])),
        habitsProvider.overrideWith((ref) => Stream.value(<Habit>[])),
        logsProvider.overrideWith((ref) => Stream.value(<HabitLog>[])),
      ],
      child: const BecomeBetterApp(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Objectifs'));
    await tester.pumpAndSettle();
    expect(find.text('Quel premier progrès veux-tu accomplir ?'),
        findsOneWidget);
  });
}
