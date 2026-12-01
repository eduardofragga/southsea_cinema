import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

void main() {
  Widget createApp() {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Cinema')),
        drawer: const NavDrawer(),
      ),
      routes: {
        '/basket': (context) => const Scaffold(
              body: Text('Basket Page'),
            ),
        '/settings': (context) => const Scaffold(
              body: Text('Settings Page'),
            ),
      },
    );
  }

  testWidgets('Drawer displays all navigation options', (tester) async {
    await tester.pumpWidget(createApp());

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('My Basket'), findsOneWidget);
    expect(find.text('My Settings'), findsOneWidget);
  });

  testWidgets('Close button closes the drawer', (tester) async {
    await tester.pumpWidget(createApp());

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('My Basket'), findsNothing);
  });

  testWidgets('Drawer navigates to basket', (tester) async {
    await tester.pumpWidget(createApp());

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Basket'));
    await tester.pumpAndSettle();

    expect(find.text('Basket Page'), findsOneWidget);
  });

  testWidgets('Drawer navigates to settings', (tester) async {
    await tester.pumpWidget(createApp());

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings Page'), findsOneWidget);
  });
}
