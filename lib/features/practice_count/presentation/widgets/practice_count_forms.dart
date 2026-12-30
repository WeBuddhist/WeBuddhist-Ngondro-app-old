import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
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
    this.quickMalas,
    required this.onAdd,
    required this.onClose,
  });

  final PracticeCount count;
  final String subtitle;

  /// Malas to add with one tap, in place of single rounds.
  final List<int>? quickMalas;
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

  List<(int, String)> _quickOnes(BuildContext context) => switch (widget
      .quickMalas) {
    null => [
      for (final rounds in _quick)
        (rounds, '+${practiceNumber(context, rounds)}'),
    ],
    final quick => [
      for (final malas in quick)
        (malas * PracticeCount.mala, context.l10n.guru_yoga_malas(malas)),
    ],
  };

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
                    for (final (rounds, label) in _quickOnes(context))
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
                            label,
                            textAlign: TextAlign.center,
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

/// For numbers entered by mistake: today's, the total and the goal.
class PracticeEdit extends StatefulWidget {
  const PracticeEdit({
    super.key,
    required this.count,
    required this.onSave,
    required this.onClose,
  });

  final PracticeCount count;
  final void Function({
    required int today,
    required int total,
    required int goal,
  })
  onSave;
  final VoidCallback onClose;

  @override
  State<PracticeEdit> createState() => _PracticeEditState();
}

class _PracticeEditState extends State<PracticeEdit> {
  late int _todayBefore = widget.count.today;
  late final _today = TextEditingController(text: practiceTyped(_todayBefore));
  late final _total = TextEditingController(
    text: practiceTyped(widget.count.total),
  );
  late final _goal = TextEditingController(
    text: practiceTyped(widget.count.goal),
  );

  @override
  void dispose() {
    _today.dispose();
    _total.dispose();
    _goal.dispose();
    super.dispose();
  }

  /// Today's are in the total too.
  void _onTodayChanged(String text) {
    final today = practiceParse(text);
    final total = practiceParse(_total.text) + today - _todayBefore;
    _todayBefore = today;
    _total.text = practiceTyped(max(0, total));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PracticePage(
      title: l10n.refuge_edit_title,
      onOut: widget.onClose,
      footer: FourThoughtsButton.card(
        label: l10n.save,
        onPressed:
            () => widget.onSave(
              today: practiceParse(_today.text),
              total: practiceParse(_total.text),
              goal: practiceParse(_goal.text),
            ),
      ),
      child: PracticeCard(
        padding: _cardPadding,
        child: Column(
          spacing: 20,
          children: [
            _NumberField(
              label: l10n.refuge_edit_today,
              hint: l10n.refuge_edit_today_hint,
              controller: _today,
              onChanged: _onTodayChanged,
            ),
            _NumberField(label: l10n.refuge_edit_total, controller: _total),
            _NumberField(
              label: l10n.refuge_goal,
              placeholder: practiceTyped(widget.count.goal),
              controller: _goal,
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.controller,
    this.hint,
    this.onChanged,
    this.placeholder = '0',
    this.large = false,
  });

  final String label;
  final String? hint;
  final String placeholder;
  final ValueChanged<String>? onChanged;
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
        if (hint case final hint?) ...[
          const SizedBox(height: 4),
          _Softer(hint, textAlign: TextAlign.start),
        ],
        const SizedBox(height: 10),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            onChanged: onChanged,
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
