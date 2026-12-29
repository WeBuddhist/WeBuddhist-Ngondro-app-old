import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_style.dart';
import 'package:flutter_pecha/features/practice_count/domain/practice_count.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_card.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_count_numbers.dart';
import 'package:flutter_pecha/features/practice_count/presentation/widgets/practice_page.dart';

const _cardPadding = EdgeInsets.all(18);

/// Before the first one: how many are done already, and how many there will
/// be.
class PracticeSetup extends StatefulWidget {
  const PracticeSetup({
    super.key,
    required this.title,
    required this.soFarLabel,
    required this.startLabel,
    required this.onStart,
    required this.onClose,
  });

  final String title;
  final String soFarLabel;
  final String startLabel;
  final void Function(int soFar, int goal) onStart;
  final VoidCallback onClose;

  @override
  State<PracticeSetup> createState() => _PracticeSetupState();
}

class _PracticeSetupState extends State<PracticeSetup> {
  final _soFar = TextEditingController();
  final _goal = TextEditingController(text: practiceTyped(practiceDefaultGoal));

  @override
  void dispose() {
    _soFar.dispose();
    _goal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PracticePage(
      title: widget.title,
      onOut: widget.onClose,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          _Softer(l10n.refuge_kept_on_phone),
          FourThoughtsButton.card(
            label: widget.startLabel,
            onPressed:
                () => widget.onStart(
                  practiceParse(_soFar.text),
                  practiceParse(_goal.text),
                ),
          ),
        ],
      ),
      child: Column(
        spacing: 12,
        children: [
          PracticeCard(
            padding: _cardPadding,
            child: _NumberField(
              label: widget.soFarLabel,
              hint: l10n.refuge_so_far_hint,
              controller: _soFar,
            ),
          ),
          PracticeCard(
            padding: _cardPadding,
            child: _NumberField(
              label: l10n.refuge_goal,
              hint: l10n.refuge_goal_hint,
              placeholder: practiceTyped(practiceDefaultGoal),
              controller: _goal,
            ),
          ),
        ],
      ),
    );
  }
}

/// What was counted on a mala, or away from the phone.
class PracticeAddByHand extends StatefulWidget {
  const PracticeAddByHand({
    super.key,
    required this.count,
    required this.subtitle,
    required this.onAdd,
    required this.onClose,
  });

  final PracticeCount count;
  final String subtitle;
  final ValueChanged<int> onAdd;
  final VoidCallback onClose;

  @override
  State<PracticeAddByHand> createState() => _PracticeAddByHandState();
}

class _PracticeAddByHandState extends State<PracticeAddByHand> {
  static const _quick = [21, PracticeCount.mala, 1000];

  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _addToField(int rounds) {
    final amount = practiceParse(_amount.text) + rounds;
    if ('$amount'.length > practiceMaxDigits) return;
    _amount.text = practiceTyped(amount);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: _amount,
      builder: (context, _) {
        final amount = practiceParse(_amount.text);
        return PracticePage(
          title: l10n.refuge_add_by_hand,
          onOut: widget.onClose,
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Semantics(
                liveRegion: true,
                child: _Softer(
                  l10n.refuge_new_total(
                    practiceNumber(context, widget.count.total + amount),
                    practiceNumber(context, widget.count.goal),
                  ),
                ),
              ),
              FourThoughtsButton.card(
                label:
                    amount > 0
                        ? l10n.refuge_add_amount(
                          practiceNumber(context, amount),
                        )
                        : l10n.refuge_enter_number,
                onPressed: amount > 0 ? () => widget.onAdd(amount) : null,
              ),
            ],
          ),
          child: PracticeCard(
            padding: _cardPadding,
            child: Column(
              children: [
                _NumberField(
                  label: l10n.refuge_add_question,
                  hint: widget.subtitle,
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
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            '+${practiceNumber(context, rounds)}',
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
            ),
          ),
        );
      },
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.hint,
    required this.controller,
    this.placeholder = '0',
    this.large = false,
  });

  final String label;
  final String hint;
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
      borderRadius: BorderRadius.circular(16),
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
        const SizedBox(height: 4),
        _Softer(hint, textAlign: TextAlign.start),
        const SizedBox(height: 12),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: const [PracticeNumberFormatter()],
            textAlign: large ? TextAlign.center : TextAlign.start,
            style: style,
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: style.copyWith(color: ink.withValues(alpha: 0.45)),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              filled: true,
              fillColor: ink.withValues(alpha: 0.03),
              enabledBorder: border(1),
              focusedBorder: border(2),
            ),
          ),
        ),
      ],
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
