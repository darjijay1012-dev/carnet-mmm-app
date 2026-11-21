import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Six one-digit boxes for an emailed code.
///
/// Customers usually copy the code out of the email rather than type it, so
/// a paste (long-press → Paste, or the keyboard's clipboard / "paste code"
/// suggestion) must fill every box — not just the one that had focus. A paste
/// lands in a single box as a multi-character string; [_onChanged] spreads its
/// digits across the row.
///
/// On many Android phones a long-press on a box this small shows a toolbar
/// with no "Paste" in it, so there is also an explicit "Paste code" button
/// that reads the clipboard directly.
class OtpInputRow extends StatefulWidget {
  final int length;
  final ValueChanged<String> onChanged;
  final VoidCallback? onCompleted;

  /// Shows the "Paste code" button under the boxes.
  final bool showPasteButton;

  const OtpInputRow({
    super.key,
    this.length = 6,
    required this.onChanged,
    this.onCompleted,
    this.showPasteButton = true,
  });

  @override
  State<OtpInputRow> createState() => _OtpInputRowState();
}

class _OtpInputRowState extends State<OtpInputRow> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  /// What each box held before the latest edit, so a paste into a box that
  /// already had a digit can tell the old digit from the new ones.
  late final List<String> _previous;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (i) {
      return FocusNode(onKeyEvent: (_, event) => _onKey(i, event));
    });
    _previous = List.filled(widget.length, '');
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _setBox(int i, String digit) {
    _controllers[i].value = TextEditingValue(
      text: digit,
      selection: TextSelection.collapsed(offset: digit.length),
    );
    _previous[i] = digit;
  }

  /// Backspace in an empty box clears the box before it and moves there —
  /// otherwise the cursor is stuck and the customer can't correct a digit.
  KeyEventResult _onKey(int i, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[i].text.isEmpty &&
        i > 0) {
      _setBox(i - 1, '');
      _focusNodes[i - 1].requestFocus();
      _emit();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onChanged(int i, String value) {
    // The digitsOnly formatter has already dropped spaces/dashes, so a code
    // copied as "123 456" arrives here as "123456".
    var incoming = value;
    final old = _previous[i];

    if (incoming.length > 1 && old.isNotEmpty) {
      // Typed or pasted next to an existing digit: keep only what's new.
      if (incoming.startsWith(old)) {
        incoming = incoming.substring(old.length);
      } else if (incoming.endsWith(old)) {
        incoming = incoming.substring(0, incoming.length - old.length);
      }
    }

    if (incoming.length <= 1) {
      _setBox(i, incoming);
      if (incoming.isNotEmpty && i < widget.length - 1) {
        _focusNodes[i + 1].requestFocus();
      } else if (incoming.isEmpty && i > 0) {
        _focusNodes[i - 1].requestFocus();
      }
      _emit();
      return;
    }

    _fill(i, incoming);
  }

  /// Spreads pasted digits over the boxes. A whole code fills the row from the
  /// first box whichever box had focus; a partial one fills forward from [i].
  void _fill(int i, String incoming) {
    final digits = incoming.characters.toList();
    final start = digits.length >= widget.length ? 0 : i;
    var last = start;
    for (var k = 0; k < digits.length && start + k < widget.length; k++) {
      last = start + k;
      _setBox(last, digits[k]);
    }
    // Digits beyond the last box are dropped — never a box left holding two.
    final next = last + 1;
    if (next < widget.length) {
      _focusNodes[next].requestFocus();
    } else {
      _focusNodes[last].unfocus();
    }
    _emit();
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final digits = (data?.text ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.length < widget.length) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text('No code found. Copy the 6-digit code from the email first.'),
        ));
      return;
    }
    // A 6-digit code copied with the email text around it ("Your code is
    // 482913. It expires…") still works: take the first full-length run.
    final match = RegExp('\\d{${widget.length}}').firstMatch(data?.text ?? '');
    _fill(0, match?.group(0) ?? digits.substring(0, widget.length));
  }

  void _emit() {
    final code = _controllers.map((c) => c.text).join();
    widget.onChanged(code);
    if (code.length == widget.length) {
      widget.onCompleted?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final row = AutofillGroup(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(widget.length, (i) {
          return SizedBox(
            width: 48,
            height: 56,
            child: TextField(
              key: Key('auth_otpDigitField$i'),
              controller: _controllers[i],
              focusNode: _focusNodes[i],
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              // Lets the keyboard offer the code from the clipboard / email.
              autofillHints: i == 0 ? const [AutofillHints.oneTimeCode] : null,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: AppTextStyles.displayMd.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                counterText: '',
                contentPadding: EdgeInsets.zero,
                filled: true,
                fillColor: AppColors.surface,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(
                    color: AppColors.divider,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
              ),
              onChanged: (v) => _onChanged(i, v),
            ),
          );
        }),
      ),
    );
    if (!widget.showPasteButton) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            key: const Key('auth_otpPasteBtn'),
            onPressed: _pasteFromClipboard,
            icon: const Icon(Icons.content_paste_rounded, size: 18),
            label: const Text('Paste code'),
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
          ),
        ),
      ],
    );
  }
}
