import 'package:carnet/core/constants/app_assets.dart';
import 'package:carnet/core/widgets/carnet_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('the logo asset is bundled (listed in pubspec, file present)', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final data = await rootBundle.load(AppAssets.logo);
    expect(data.lengthInBytes, greaterThan(10000));
  });

  testWidgets('CarnetLogo renders the asset at the requested size', (t) async {
    await t.pumpWidget(const MaterialApp(home: Center(child: CarnetLogo(size: 64))));
    final img = t.widget<Image>(find.byType(Image));
    expect((img.image as AssetImage).assetName, AppAssets.logo);
    expect(t.getSize(find.byType(CarnetLogo)), const Size(64, 64));
    expect(find.bySemanticsLabel('Carnet MMM'), findsOneWidget);
  });

  testWidgets('CarnetLockup fits a narrow app bar without overflow', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 140, // much narrower than any phone's header space
            child: Row(
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: CarnetLockup(logoSize: 34, wordmarkSize: 24),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pump();
    expect(t.takeException(), isNull);
  });
}
