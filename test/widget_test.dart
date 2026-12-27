import 'package:flutter_test/flutter_test.dart';
import 'package:parallel/app/app.dart';
import 'package:parallel/data/repositories/decision_repository.dart';

void main() {
  testWidgets('ParallelApp renders Home screen with mock repository', (
    WidgetTester tester,
  ) async {
    final controller = ParallelAppController(
      repository: LocalMockDecisionRepository(),
    );
    await tester.pumpWidget(ParallelApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Your future, in parallel.'), findsOneWidget);
    expect(find.text("Let's Make a Decision"), findsOneWidget);
    controller.dispose();
  });
}
