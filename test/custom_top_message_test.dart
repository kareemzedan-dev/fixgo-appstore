import 'package:fixgo/core/components/custom_top_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('does not block interaction with the screen', (tester) async {
    var tapCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ElevatedButton(
              key: const Key('underlying-button'),
              onPressed: () {
                tapCount++;
                if (tapCount == 1) {
                  CustomTopMessage.show(
                    tester.element(find.byKey(const Key('underlying-button'))),
                    message: 'Message',
                  );
                }
              },
              child: const Text('Tap'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('underlying-button')));
    await tester.pump();

    expect(find.text('Message'), findsOneWidget);

    await tester.tap(find.byKey(const Key('underlying-button')));
    await tester.pump();

    expect(tapCount, 2);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
