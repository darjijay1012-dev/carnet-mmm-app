import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'auth_form_widgets.dart';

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

  /// Draws the boxes in the error colour, with a short shake as it turns on.
  /// Set it while a verification error for the entered code is showing.
  final bool hasError;

  /// Sits at the start of the line under the boxes, opposite "Paste code" —
  /// typically the resend control ([OtpResendLink]).
  final Widget? footer;

  const OtpInputRow({
    super.key,
    this.length = 6,
    required this.onChanged,
    this.onCompleted,
    this.showPasteButton = true,
    this.hasError = false,
    this.footer,
  });

  @override
  State<OtpInputRow> createState() => _OtpInputRowState();
}

class _OtpInputRowState extends State<OtpInputRow>
    with SingleTickerProviderStateMixin {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  /// What each box held before the latest edit, so a paste into a box that
  /// already had a digit can tell the old digit from the new ones.
  late final List<String> _previous;

  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (i) {
      return FocusNode(onKeyEvent: (_, event) => _onKey(i, event))
        ..addListener(_onFocusChange);
    });
    _previous = List.filled(widget.length, '');
  }

  @override
  void didUpdateWidget(OtpInputRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hasError && !oldWidget.hasError) _shake.forward(from: 0);
  }

  @override
  void dispose() {
    _shake.dispose();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  /// Repaints the focus ring.
  void _onFocusChange() {
    if (mounted) setState(() {});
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
    // Repaints the filled/empty box borders.
    if (mounted) setState(() {});
    final code = _controllers.map((c) => c.text).join();
    widget.onChanged(code);
    if (code.length == widget.length) {
      widget.onCompleted?.call();
    }
  }

  Widget _box(int i, double width, double height) {
    final focused = _focusNodes[i].hasFocus;
    final filled = _controllers[i].text.isNotEmpty;
    final error = widget.hasError;
    final radius = BorderRadius.circular(AppRadius.md);

    final Color rest = error
        ? AppColors.error.withValues(alpha: 0.7)
        : filled
            ? AppColors.primary.withValues(alpha: 0.3)
            : AppColors.stroke;
    final Color ring = error ? AppColors.error : AppColors.primary;

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color, width: width),
        );

    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.emphasized,
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          if (focused)
            BoxShadow(
              color: ring.withValues(alpha: 0.16),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: TextField(
        key: Key('auth_otpDigitField$i'),
        controller: _controllers[i],
        focusNode: _focusNodes[i],
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        keyboardType: TextInputType.number,
        // Lets the keyboard offer the code from the clipboard / email.
        autofillHints: i == 0 ? const [AutofillHints.oneTimeCode] : null,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: AppTextStyles.titleLg.copyWith(
          fontSize: 22,
          height: 1.2,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          filled: true,
          fillColor: AppColors.surface,
          enabledBorder: border(rest, error ? 1.5 : 1),
          focusedBorder: border(ring, 1.5),
        ),
        onChanged: (v) => _onChanged(i, v),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Boxes are up to 52 wide with 8–12 between them; on a narrow phone
        // they shrink so the row always spans the column exactly.
        const minGap = AppSpacing.sm;
        const maxGap = AppSpacing.md;
        final n = widget.length;
        final available =
            constraints.hasBoundedWidth ? constraints.maxWidth : 52.0 * n + maxGap * (n - 1);
        final w = ((available - minGap * (n - 1)) / n).clamp(32.0, 52.0);
        final gap = ((available - w * n) / (n - 1)).clamp(minGap, maxGap);
        final h = (w + 8).clamp(44.0, 60.0);
        final groupWidth = w * n + gap * (n - 1);

        final boxes = AutofillGroup(
          child: Row(
            children: [
              for (var i = 0; i < n; i++) ...[
                if (i > 0) SizedBox(width: gap),
                _box(i, w, h),
              ],
            ],
          ),
        );

        final shaking = AnimatedBuilder(
          animation: _shake,
          child: boxes,
          builder: (context, child) {
            final t = _shake.value;
            final dx = reduceMotion || t == 0 || t == 1
                ? 0.0
                : math.sin(t * math.pi * 6) * 6 * (1 - t);
            return Transform.translate(offset: Offset(dx, 0), child: child);
          },
        );

        final hasFooter = widget.showPasteButton || widget.footer != null;
        return Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: groupWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                shaking,
                if (hasFooter) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: widget.footer ?? const SizedBox.shrink(),
                        ),
                      ),
                      if (widget.showPasteButton)
                        TextButton.icon(
                          key: const Key('auth_otpPasteBtn'),
                          onPressed: _pasteFromClipboard,
                          icon: const Icon(Icons.content_paste_rounded, size: 16),
                          label: const Text('Paste code'),
                          style: authLinkStyle(color: AppColors.primary).copyWith(
                            padding: const WidgetStatePropertyAll(
                              EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The "Resend code" control under the code boxes: a quiet countdown while
/// the cooldown runs, then a gold-dark link.
class OtpResendLink extends StatelessWidget {
  /// Seconds left on the cooldown; the link shows once this reaches 0.
  final int secondsLeft;

  /// A resend request is in flight.
  final bool busy;
  final VoidCallback? onResend;

  /// Key for the link button (tests and QA scripts tap it by key).
  final Key? buttonKey;

  const OtpResendLink({
    super.key,
    required this.secondsLeft,
    required this.onResend,
    this.busy = false,
    this.buttonKey,
  });

  static String _clock(int s) =>
      '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final child = secondsLeft > 0
        ? Padding(
            key: const ValueKey('countdown'),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'Resend code in ${_clock(secondsLeft)}',
              style: AppTextStyles.labelLg.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textTertiary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          )
        : TextButton(
            key: buttonKey,
            onPressed: busy ? null : onResend,
            // Flush with the boxes above: no leading inset on the link.
            style: authLinkStyle().copyWith(
              padding: const WidgetStatePropertyAll(EdgeInsets.zero),
            ),
            child: Text(busy ? 'Sending…' : 'Resend code'),
          );
    return AnimatedSwitcher(
      duration: AppMotion.base,
      switchInCurve: AppMotion.emphasized,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.centerLeft,
        children: [...previous, ?current],
      ),
      child: child,
    );
  }
}
