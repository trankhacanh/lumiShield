import 'package:flutter/material.dart';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('App', () {
    testWidgets('renders Scaffold', (tester) async {
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });
}
