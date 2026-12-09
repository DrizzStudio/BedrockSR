import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:bedrock_sr/main.dart';

void main() {
  setUpAll(() {
    // sqflite needs an in-memory factory under flutter test (no Android/iOS).
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('BedrockSR dashboard renders', (tester) async {
    await tester.pumpWidget(const BedrockSrApp());
    // Allow post-frame callbacks (seed load) to run without failing the test.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('BedrockSR'), findsOneWidget);
    expect(find.text('READY TO SPEEDRUN?'), findsOneWidget);
  });
}
