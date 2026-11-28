
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:provider/provider.dart';

void main() {
  group('KosFinderApp', () {
    testWidgets(
      'merender MultiProvider dan MaterialApp tanpa koneksi Supabase',
      (WidgetTester tester) async {
        await tester.pumpWidget(const KosFinderApp());

        expect(find.byType(MultiProvider), findsOneWidget);
        expect(find.byType(MaterialApp), findsOneWidget);
        expect(find.text('KosFinder'), findsAtLeastNWidgets(1));
      },
    );

    testWidgets(
      'menyediakan AppBootstrapState secara default',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          KosFinderApp(
            home: Builder(
              builder: (context) {
                final state = context.read<AppBootstrapState>();

                return Text(
                  'Initialized: ${state.isSupabaseInitialized}',
                );
              },
            ),
          ),
        );

        expect(find.text('Initialized: false'), findsOneWidget);
      },
    );

    testWidgets(
      'meneruskan dependency tambahan ke widget turunan',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          KosFinderApp(
            providers: [
              Provider<String>.value(value: 'kosfinder-ready'),
            ],
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: Text(context.read<String>()),
                );
              },
            ),
          ),
        );

        expect(find.text('kosfinder-ready'), findsOneWidget);
      },
    );
  });
}
