import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carnet/features/orders/presentation/widgets/timeline.dart';
import 'package:carnet/core/widgets/hh_card.dart';

void main() {
  // Rows are sized with IntrinsicHeight; a connector that reported an
  // infinite intrinsic height used to blank the whole timeline.
  testWidgets('timeline lays out inside a scrolling card', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              HhCard(
                child: HhTimeline(
                  steps: const [
                    TimelineStep(label: 'Placed', date: '11 Dec', done: true),
                    TimelineStep(
                      label: 'Shipped',
                      date: '12 Dec',
                      active: true,
                    ),
                    TimelineStep(label: 'Delivered', date: '', upcoming: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    expect(t.takeException(), isNull);
    expect(find.text('Placed'), findsOneWidget);
    expect(find.text('Shipped'), findsOneWidget);
    expect(find.text('Delivered'), findsOneWidget);
  });
}
