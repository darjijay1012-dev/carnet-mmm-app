import 'package:carnet/features/auth/presentation/widgets/otp_input_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Regression tests for "OTP copy/paste not working on login":
/// pasting the emailed code into a box used to keep only its last digit.
void main() {
  late String code;
  late int completed;

  Future<void> pump(WidgetTester tester) async {
    code = '';
    completed = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: OtpInputRow(
            onChanged: (v) => code = v,
            onCompleted: () => completed++,
          ),
        ),
      ),
    ));
  }

  Finder box(int i) => find.byKey(Key('auth_otpDigitField$i'));
  String textOf(WidgetTester t, int i) =>
      t.widget<TextField>(box(i)).controller!.text;
  List<String> all(WidgetTester t) => List.generate(6, (i) => textOf(t, i));

  testWidgets('TC-OTP-01 pasting a full code into the first box fills all six',
      (tester) async {
    await pump(tester);
    await tester.enterText(box(0), '482913');
    await tester.pump();
    expect(all(tester), ['4', '8', '2', '9', '1', '3']);
    expect(code, '482913');
    expect(completed, 1);
  });

  testWidgets('TC-OTP-02 full code pasted into a middle box still fills from box 1',
      (tester) async {
    await pump(tester);
    await tester.enterText(box(3), '482913');
    await tester.pump();
    expect(code, '482913');
    expect(completed, 1);
  });

  testWidgets('TC-OTP-03a a code copied with spaces is accepted',
      (tester) async {
    await pump(tester);
    await tester.enterText(box(0), '482 913');
    await tester.pump();
    expect(code, '482913');
  });

  testWidgets('TC-OTP-03b a code copied with dashes is accepted',
      (tester) async {
    await pump(tester);
    await tester.enterText(box(0), '48-29-13');
    await tester.pump();
    expect(code, '482913');
  });

  testWidgets('TC-OTP-04 typing digit by digit still works and auto-advances',
      (tester) async {
    await pump(tester);
    const digits = ['1', '2', '3', '4', '5', '6'];
    for (var i = 0; i < 6; i++) {
      await tester.enterText(box(i), digits[i]);
      await tester.pump();
      if (i < 5) {
        expect(tester.widget<TextField>(box(i + 1)).focusNode!.hasFocus, isTrue,
            reason: 'focus moves to box ${i + 1}');
      }
    }
    expect(code, '123456');
    expect(completed, 1);
  });

  testWidgets('TC-OTP-05 typing over a filled box replaces the digit',
      (tester) async {
    await pump(tester);
    await tester.enterText(box(0), '5');
    await tester.pump();
    await tester.enterText(box(0), '57'); // cursor at end, new digit typed
    await tester.pump();
    expect(textOf(tester, 0), '7');
    expect(code, '7');
  });

  testWidgets('TC-OTP-06 pasting a full code over a partly typed row replaces it',
      (tester) async {
    await pump(tester);
    await tester.enterText(box(0), '9');
    await tester.pump();
    await tester.enterText(box(0), '9482913'); // paste after existing "9"
    await tester.pump();
    expect(code, '482913');
  });

  testWidgets('TC-OTP-07 partial paste fills forward from the box it landed in',
      (tester) async {
    await pump(tester);
    await tester.enterText(box(0), '48');
    await tester.pump();
    expect(all(tester), ['4', '8', '', '', '', '']);
    expect(completed, 0);
  });

  testWidgets('TC-OTP-08 more than six digits pasted keeps the first six',
      (tester) async {
    await pump(tester);
    await tester.enterText(box(0), '48291377');
    await tester.pump();
    expect(code, '482913');
  });

  testWidgets('TC-OTP-09 letters are ignored', (tester) async {
    await pump(tester);
    await tester.enterText(box(0), 'Code: 482913');
    await tester.pump();
    expect(code, '482913');
  });

  testWidgets('TC-OTP-10 clearing a box moves focus back', (tester) async {
    await pump(tester);
    await tester.enterText(box(0), '482913');
    await tester.pump();
    await tester.enterText(box(5), '');
    await tester.pump();
    expect(code, '48291');
    expect(tester.widget<TextField>(box(4)).focusNode!.hasFocus, isTrue);
  });

  testWidgets('TC-OTP-11 backspace in an empty box clears the previous one',
      (tester) async {
    await pump(tester);
    await tester.enterText(box(0), '48');
    await tester.pump();
    // focus is now on box 2 (empty)
    expect(tester.widget<TextField>(box(2)).focusNode!.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(code, '4');
    expect(tester.widget<TextField>(box(1)).focusNode!.hasFocus, isTrue);
  });

  testWidgets('TC-OTP-12 first box advertises one-time-code autofill',
      (tester) async {
    await pump(tester);
    expect(tester.widget<TextField>(box(0)).autofillHints,
        contains(AutofillHints.oneTimeCode));
  });

  // ── "Paste code" button: Android often shows no Paste in the box toolbar ──
  Future<void> withClipboard(WidgetTester tester, String? text) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.getData') {
          return text == null ? null : <String, dynamic>{'text': text};
        }
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));
  }

  testWidgets('TC-OTP-13 "Paste code" button fills all six boxes from clipboard',
      (tester) async {
    await pump(tester);
    await withClipboard(tester, '482913');
    await tester.tap(find.byKey(const Key('auth_otpPasteBtn')));
    await tester.pumpAndSettle();
    expect(all(tester), ['4', '8', '2', '9', '1', '3']);
    expect(code, '482913');
    expect(completed, 1);
  });

  testWidgets('TC-OTP-14 paste button pulls the code out of copied email text',
      (tester) async {
    await pump(tester);
    await withClipboard(tester, 'Your Carnet sign-in code is 482913. It expires in 10 minutes.');
    await tester.tap(find.byKey(const Key('auth_otpPasteBtn')));
    await tester.pumpAndSettle();
    expect(code, '482913');
  });

  testWidgets('TC-OTP-15 paste button accepts a spaced code "482 913"',
      (tester) async {
    await pump(tester);
    await withClipboard(tester, '482 913');
    await tester.tap(find.byKey(const Key('auth_otpPasteBtn')));
    await tester.pumpAndSettle();
    expect(code, '482913');
  });

  testWidgets('TC-OTP-16 empty / non-code clipboard shows a hint, boxes untouched',
      (tester) async {
    await pump(tester);
    await withClipboard(tester, 'hello');
    await tester.tap(find.byKey(const Key('auth_otpPasteBtn')));
    await tester.pumpAndSettle();
    expect(code, '');
    expect(find.textContaining('No code found'), findsOneWidget);
    await withClipboard(tester, null);
    await tester.tap(find.byKey(const Key('auth_otpPasteBtn')));
    await tester.pumpAndSettle();
    expect(completed, 0);
  });

  testWidgets('TC-OTP-17 paste button replaces a partly typed code',
      (tester) async {
    await pump(tester);
    await tester.enterText(box(0), '9');
    await tester.pump();
    await withClipboard(tester, '482913');
    await tester.tap(find.byKey(const Key('auth_otpPasteBtn')));
    await tester.pumpAndSettle();
    expect(code, '482913');
  });
}
