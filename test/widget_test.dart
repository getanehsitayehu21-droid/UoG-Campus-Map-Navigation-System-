import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uog_map/main.dart';
import 'package:provider/provider.dart';
import 'package:uog_map/providers/settings_provider.dart';

void main() {
  testWidgets('App loads and shows campus dropdown', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => SettingsProvider(),
        child: const UoGMapApp(),
      ),
    );

    // Verify that the initial campus (Atze Tewodros) is shown in the header.
    expect(find.text('Atze Tewodros'), findsWidgets);

    // Verify the "List of Places" button exists.
    expect(find.text('List of Places'), findsOneWidget);
    
    // Verify the Chatbot button exists.
    expect(find.text('Chatbot'), findsOneWidget);
  });
}
