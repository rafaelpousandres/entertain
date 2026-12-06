import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';
import '../../../ui/app_form_field.dart';
import '../../../ui/segmented_choice.dart';
import '../../../ui/stepper_field.dart';
import '../data/event.dart';

/// Spec 036 §A2 — the event's headcount, editable where it always was (event
/// form and Event tab), now with its source: a manual number (today's
/// behaviour) or the confirmed guests plus their companions.
///
/// In [HeadcountMode.fromGuests] the number is read-only: [derivedValue] is the
/// live preview computed from the guest list (null while it loads). The value
/// actually stored is recomputed by the database, which is the source of truth.
class HeadcountField extends StatelessWidget {
  const HeadcountField({
    super.key,
    required this.mode,
    required this.manualValue,
    required this.derivedValue,
    required this.onModeChanged,
    required this.onManualChanged,
  });

  final HeadcountMode mode;
  final int manualValue;
  final int? derivedValue;
  final ValueChanged<HeadcountMode> onModeChanged;
  final ValueChanged<int> onManualChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(
          label: l10n.fieldGuestCountLabel,
          child: mode == HeadcountMode.manual
              ? StepperField(
                  key: const ValueKey('headcount-manual-stepper'),
                  value: manualValue,
                  onChanged: onManualChanged,
                )
              : Container(
                  key: const ValueKey('headcount-derived-value'),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Center(
                    child: Text(
                      derivedValue == null ? '–' : '$derivedValue',
                      style: AppTypography.body,
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 8),
        SegmentedChoice<HeadcountMode>(
          key: const ValueKey('headcount-mode-choice'),
          value: mode,
          onChanged: onModeChanged,
          options: [
            SegmentedChoiceOption(
              HeadcountMode.manual,
              l10n.headcountModeManual,
            ),
            SegmentedChoiceOption(
              HeadcountMode.fromGuests,
              l10n.headcountModeFromGuests,
            ),
          ],
        ),
        if (mode == HeadcountMode.fromGuests) ...[
          const SizedBox(height: 6),
          Text(
            l10n.headcountDerivedHint,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
