import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_buttons.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_page.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/refuge/domain/refuge_count.dart';
import 'package:flutter_pecha/features/refuge/presentation/widgets/refuge_numbers.dart';

/// Before the first round: how many are done already, and how many there will
/// be.
class RefugeSetup extends StatefulWidget {
  const RefugeSetup({super.key, required this.onStart, required this.onClose});

  final void Function(int soFar, int goal) onStart;
  final VoidCallback onClose;

  @override
  State<RefugeSetup> createState() => _RefugeSetupState();
}

class _RefugeSetupState extends State<RefugeSetup> {
  final _soFar = TextEditingController();
  final _goal = TextEditingController(text: refugeTyped(refugeDefaultGoal));

  @override
  void dispose() {
    _soFar.dispose();
    _goal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _FormPage(
      title: l10n.refuge_title,
      onClose: widget.onClose,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          _Softer(l10n.refuge_kept_on_phone),
          _MaroonButton(
            label: l10n.refuge_start,
            onPressed:
                () => widget.onStart(
                  refugeParse(_soFar.text),
                  refugeParse(_goal.text),
                ),
          ),
        ],
      ),
      children: [
        _NumberField(
          label: l10n.refuge_so_far,
          hint: l10n.refuge_so_far_hint,
          controller: _soFar,
        ),
        const SizedBox(height: 24),
        _NumberField(
          label: l10n.refuge_goal,
          hint: l10n.refuge_goal_hint,
          placeholder: refugeTyped(refugeDefaultGoal),
          controller: _goal,
        ),
      ],
    );
  }
}

/// Rounds counted on a mala, or away from the phone.
class RefugeAddByHand extends StatefulWidget {
  const RefugeAddByHand({
    super.key,
    required this.count,
    required this.onAdd,
    required this.onClose,
  });

  final RefugeCount count;
  final ValueChanged<int> onAdd;
  final VoidCallback onClose;

  @override
  State<RefugeAddByHand> createState() => _RefugeAddByHandState();
}

class _RefugeAddByHandState extends State<RefugeAddByHand> {
  static const _quick = [21, RefugeCount.mala, 1000];

  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _addToField(int rounds) {
    final amount = refugeParse(_amount.text) + rounds;
    if ('$amount'.length > refugeMaxDigits) return;
    _amount.text = refugeTyped(amount);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: _amount,
      builder: (context, _) {
        final amount = refugeParse(_amount.text);
        return _FormPage(
          title: l10n.refuge_add_by_hand,
          subtitle: l10n.refuge_add_subtitle,
          onClose: widget.onClose,
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Semantics(
                liveRegion: true,
                child: _Softer(
                  l10n.refuge_new_total(
                    refugeNumber(context, widget.count.total + amount),
                    refugeNumber(context, widget.count.goal),
                  ),
                ),
              ),
              _MaroonButton(
                label:
                    amount > 0
                        ? l10n.refuge_add_amount(refugeNumber(context, amount))
                        : l10n.refuge_enter_number,
                onPressed: amount > 0 ? () => widget.onAdd(amount) : null,
              ),
            ],
          ),
          children: [
            _NumberField(
              label: l10n.refuge_add_question,
              controller: _amount,
              large: true,
            ),
            const SizedBox(height: 16),
            Row(
              spacing: 8,
              children: [
                for (final rounds in _quick)
                  Expanded(
                    child: TextButton(
                      onPressed: () => _addToField(rounds),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        backgroundColor: colors.onSurface.withValues(
                          alpha: 0.07,
                        ),
                        foregroundColor: colors.onSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            Brand.radiusButton * 1.0,
                          ),
                        ),
                      ),
                      child: Text(
                        '+${refugeNumber(context, rounds)}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _FormPage extends StatelessWidget {
  const _FormPage({
    required this.title,
    required this.onClose,
    required this.footer,
    required this.children,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onClose;
  final Widget footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    return FourThoughtsPage(
      color: theme.scaffoldBackgroundColor,
      alignment: Alignment.topCenter,
      leading: FourThoughtsRoundButton(
        icon: AppAssets.arrowLeft,
        label: context.l10n.back,
        onPressed: onClose,
      ),
      trailing: const SizedBox.shrink(),
      footer: footer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: fourThoughtsTitleStyle(context, size: 28, color: ink),
            ),
          ),
          if (subtitle case final subtitle?) ...[
            const SizedBox(height: 6),
            _Softer(subtitle, textAlign: TextAlign.start),
          ],
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.controller,
    this.hint,
    this.placeholder = '0',
    this.large = false,
  });

  final String label;
  final String? hint;
  final String placeholder;
  final TextEditingController controller;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    final style = fourThoughtsTitleStyle(
      context,
      size: large ? 44 : 28,
      color: ink,
    );
    OutlineInputBorder border(double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(Brand.radiusInput * 1.0),
      borderSide: BorderSide(color: fourThoughtsLine, width: width),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
        ),
        if (hint case final hint?) ...[
          const SizedBox(height: 4),
          _Softer(hint, textAlign: TextAlign.start),
        ],
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: const [RefugeNumberFormatter()],
            textAlign: large ? TextAlign.center : TextAlign.start,
            style: style,
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: style.copyWith(color: ink.withValues(alpha: 0.45)),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              enabledBorder: border(1),
              focusedBorder: border(2),
            ),
          ),
        ),
      ],
    );
  }
}

class _MaroonButton extends StatelessWidget {
  const _MaroonButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    final isOn = onPressed != null;
    return FourThoughtsButton(
      label: label,
      color: isOn ? fourThoughtsDeepMaroon : ink.withValues(alpha: 0.1),
      textColor: isOn ? AppColors.surfaceWhite : ink.withValues(alpha: 0.7),
      onPressed: onPressed,
    );
  }
}

class _Softer extends StatelessWidget {
  const _Softer(this.text, {this.textAlign = TextAlign.center});

  final String text;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: textAlign,
    style: TextStyle(
      fontSize: 14,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
    ),
  );
}
