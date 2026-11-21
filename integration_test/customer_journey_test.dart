// On-device customer journey. Run against a LOCAL backend, never production:
//
//   flutter test integration_test/customer_journey_test.dart \
//     --dart-define=BASE_URL=http://10.0.2.2:4099
//
// Uses the reviewer login (testing@carnet.com / 123456), which the backend
// accepts without sending an email.
import 'package:carnet/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _email = 'testing@carnet.com';
const _code = '123456';

Future<void> pumpUntil(
  WidgetTester t,
  Finder f, {
  Duration timeout = const Duration(seconds: 45),
  String? why,
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 250));
    if (f.evaluate().isNotEmpty) return;
  }
  final texts = find.byType(Text).evaluate()
      .map((e) => (e.widget as Text).data).whereType<String>().toList();
  throw TestFailure('Timed out waiting for ${why ?? f}. On screen: $texts');
}

Future<void> tapKey(WidgetTester t, String key) async {
  // hitTestable: the copy on the top-most route, the one a finger can reach.
  final f = find.byKey(Key(key)).hitTestable();
  await pumpUntil(t, find.byKey(Key(key)), why: key);
  if (f.evaluate().isEmpty) await t.ensureVisible(find.byKey(Key(key)).last);
  await pumpUntil(t, f, why: '$key (tappable)');
  await t.pump(const Duration(milliseconds: 200));
  await t.tap(f.first);
  await t.pump(const Duration(milliseconds: 400));
}

/// Matches whichever of [keys] is on screen first.
Finder anyKey(List<String> keys) => find.byWidgetPredicate(
      (w) => w.key is ValueKey<String> && keys.contains((w.key as ValueKey<String>).value),
    );

bool visible(String key) => find.byKey(Key(key)).evaluate().isNotEmpty;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Customer journey: paste OTP sign-in → COD order → bulk inquiry',
      (t) async {
    await app.main();

    // ── Onboarding → sign in with email code ───────────────────────────
    await pumpUntil(
      t,
      anyKey(['onboarding_next_btn', 'onboarding_login_btn', 'login_withCodeBtn', 'home_cart_icon_btn']),
      timeout: const Duration(seconds: 90),
      why: 'first screen after splash',
    );
    // Page through onboarding to the last page, where "Log in" lives.
    for (var i = 0; i < 5 && visible('onboarding_next_btn') && !visible('onboarding_login_btn'); i++) {
      await tapKey(t, 'onboarding_next_btn');
      await t.pump(const Duration(milliseconds: 800));
    }
    if (visible('onboarding_login_btn')) await tapKey(t, 'onboarding_login_btn');
    if (!visible('home_cart_icon_btn')) {
      await tapKey(t, 'login_withCodeBtn');
      await pumpUntil(t, find.byKey(const Key('auth_emailField')));
      await t.enterText(find.byKey(const Key('auth_emailField')), _email);
      await tapKey(t, 'auth_sendCodeBtn');

      // ── TC-OTP-E2E: paste the copied code from the clipboard ─────────
      await pumpUntil(t, find.byKey(const Key('auth_otpDigitField0')),
          why: 'OTP screen');
      await Clipboard.setData(const ClipboardData(text: _code));
      // ignore: avoid_print
      print('OTP-DIAG clipboard right after copy (before long-press): '
          'has=${await Clipboard.hasStrings()} '
          'text=${(await Clipboard.getData(Clipboard.kTextPlain))?.text}');
      await t.longPress(find.byKey(const Key('auth_otpDigitField0')));
      // Long-press toolbar on Android: record whether it offers Paste.
      await t.pump(const Duration(seconds: 2));
      // ignore: avoid_print
      print('OTP-DIAG long-press toolbar shows Paste: '
          '${find.text('Paste').evaluate().isNotEmpty}');
      await t.tapAt(const Offset(10, 10)); // dismiss the toolbar
      await t.pump(const Duration(milliseconds: 300));
      // The fix: "Paste code" reads the real device clipboard.
      await pumpUntil(t, find.byKey(const Key('auth_otpPasteBtn')));
      await t.ensureVisible(find.byKey(const Key('auth_otpPasteBtn')));
      await t.pump(const Duration(milliseconds: 200));
      // Copy immediately before pasting: the emulator mirrors the host PC's
      // clipboard and can overwrite an older copy.
      await Clipboard.setData(const ClipboardData(text: _code));
      // ignore: avoid_print
      print('OTP-DIAG clipboard before paste: '
          '${(await Clipboard.getData(Clipboard.kTextPlain))?.text}');
      await t.tap(find.byKey(const Key('auth_otpPasteBtn')));
      String boxes() => List.generate(6, (i) {
            final f = find.byKey(Key('auth_otpDigitField$i'));
            return f.evaluate().isEmpty
                ? '?'
                : t.widget<TextField>(f).controller!.text;
          }).join();
      var seen = boxes();
      for (var k = 0; k < 40 && seen != _code && !seen.contains('?'); k++) {
        await t.pump(const Duration(milliseconds: 50));
        seen = boxes();
      }
      // ignore: avoid_print
      print('OTP-DIAG boxes after Paste code: $seen '
          'snack=${find.byType(SnackBar).evaluate().map((e) => ((e.widget as SnackBar).content as Text).data).toList()}');
      expect(seen == _code || seen.contains('?'), isTrue,
          reason: 'Paste code must fill all six boxes (got "$seen")');
      // Complete code auto-verifies; Verify button is the fallback.
      await t.pump(const Duration(seconds: 1));
      if (visible('auth_verifyCodeBtn') && visible('auth_otpDigitField0')) {
        await t.tap(find.byKey(const Key('auth_verifyCodeBtn')));
      }
      await pumpUntil(
        t,
        anyKey(['home_cart_icon_btn', 'profile_setup_skip_btn']),
        why: 'signed in',
      );
      if (visible('profile_setup_skip_btn')) {
        await tapKey(t, 'profile_setup_skip_btn');
      }
    }
    await pumpUntil(t, find.byKey(const Key('home_cart_icon_btn')),
        why: 'home');

    // ── Browse: open the first product ────────────────────────────────
    final productName = find.text('Classmate Spiral Notebook A5');
    await pumpUntil(t, productName, why: 'seeded product on home');
    await t.ensureVisible(productName.first);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(productName.hitTestable().first);
    await pumpUntil(t, find.byKey(const Key('product_detail_buy_now_btn')),
        why: 'product detail');

    // ── Buy now → cart → checkout ─────────────────────────────────────
    await tapKey(t, 'product_detail_buy_now_btn');
    await tapKey(t, 'cart_proceed_checkout_btn');
    await tapKey(t, 'address_select_deliver_btn');
    await tapKey(t, 'payment_cod_option');
    await tapKey(t, 'payment_place_order_btn');
    await pumpUntil(
      t,
      anyKey(['confirmation_order_id_copy', 'cod_confirm_track_btn', 'confirmation_track_order_btn']),
      timeout: const Duration(seconds: 60),
      why: 'order confirmation',
    );

    // ── Back to shopping → Profile → Bulk Order Inquiry ──────────────
    if (visible('confirmation_continue_shopping_btn')) {
      await tapKey(t, 'confirmation_continue_shopping_btn');
    } else {
      await tapKey(t, 'cod_confirm_continue_btn');
    }
    await tapKey(t, 'home_profile_icon_btn');
    final bulk = find.text('Bulk Order Inquiry');
    await pumpUntil(t, bulk, why: 'profile → bulk order inquiry');
    await t.scrollUntilVisible(bulk.first, 200,
        scrollable: find.byType(Scrollable).first);
    await t.tap(bulk.first);
    await pumpUntil(t, find.byKey(const Key('bulk_order_name_field')));
    await t.enterText(find.byKey(const Key('bulk_order_name_field')), 'Device QA');
    await t.enterText(
        find.byKey(const Key('bulk_order_company_field')), 'Device QA Academy');
    await t.enterText(find.byKey(const Key('bulk_order_products_field')),
        '300 x long notebooks');
    await t.enterText(find.byKey(const Key('bulk_order_quantity_field')), '300');
    await t.enterText(
        find.byKey(const Key('bulk_order_contact_field')), '9876512345');
    await tapKey(t, 'bulk_order_submit_btn');
    await pumpUntil(
      t,
      find.textContaining('Inquiry submitted'),
      why: 'bulk inquiry confirmation',
    );
  });
}
