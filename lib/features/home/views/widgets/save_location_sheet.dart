import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../l10n/app_localizations.dart';

/// Asks the rider whether to save a just-picked location, and under which
/// label. Returns the chosen label ('home' | 'work' | a custom string) or null
/// if the rider skipped. Supports arbitrary custom labels ("Other").
Future<String?> showSaveLocationLabelSheet(
  BuildContext context, {
  required String address,
  String? initialLabel,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SaveLocationSheet(address: address, initialLabel: initialLabel),
  );
}

class _SaveLocationSheet extends StatefulWidget {
  final String address;
  final String? initialLabel;
  const _SaveLocationSheet({required this.address, this.initialLabel});

  @override
  State<_SaveLocationSheet> createState() => _SaveLocationSheetState();
}

class _SaveLocationSheetState extends State<_SaveLocationSheet> {
  static const _presets = ['home', 'work'];

  late String? _selected; // 'home' | 'work' | '__other__'
  final _customCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final initial = widget.initialLabel?.toLowerCase();
    if (initial != null && _presets.contains(initial)) {
      _selected = initial;
    } else if (initial != null && initial.isNotEmpty) {
      _selected = '__other__';
      _customCtrl.text = widget.initialLabel!;
    } else {
      _selected = null;
    }
  }

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  String? get _resolvedLabel {
    if (_selected == null) return null;
    if (_selected == '__other__') {
      final t = _customCtrl.text.trim();
      return t.isEmpty ? null : t;
    }
    return _selected;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(context.widthPct(24)),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(context.widthPct(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: context.widthPct(40),
                    height: context.heightPct(4),
                    decoration: BoxDecoration(
                      color: AppColors.grey300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: context.heightPct(16)),
                Text(l10n.saveLocationTitle, style: AppTextStyles.h3(context)),
                SizedBox(height: context.heightPct(6)),
                Text(
                  widget.address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall(context)
                      .copyWith(color: AppColors.textSecondary),
                ),
                SizedBox(height: context.heightPct(18)),
                Row(
                  children: [
                    _LabelChip(
                      icon: Icons.home_outlined,
                      label: l10n.homeSavedHome,
                      selected: _selected == 'home',
                      onTap: () => setState(() => _selected = 'home'),
                    ),
                    SizedBox(width: context.widthPct(10)),
                    _LabelChip(
                      icon: Icons.work_outline,
                      label: l10n.homeSavedWork,
                      selected: _selected == 'work',
                      onTap: () => setState(() => _selected = 'work'),
                    ),
                    SizedBox(width: context.widthPct(10)),
                    _LabelChip(
                      icon: Icons.push_pin_outlined,
                      label: l10n.saveLocationOther,
                      selected: _selected == '__other__',
                      onTap: () => setState(() => _selected = '__other__'),
                    ),
                  ],
                ),
                if (_selected == '__other__') ...[
                  SizedBox(height: context.heightPct(14)),
                  TextField(
                    controller: _customCtrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: l10n.saveLocationLabelHint,
                      filled: true,
                      fillColor: AppColors.grey100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(context.widthPct(12)),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
                SizedBox(height: context.heightPct(20)),
                PressableScale(
                  enabled: _resolvedLabel != null,
                  child: SizedBox(
                    height: context.heightPct(52),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.grey300,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(context.widthPct(50)),
                        ),
                      ),
                      onPressed: _resolvedLabel == null
                          ? null
                          : () => Navigator.pop(context, _resolvedLabel),
                      child: Text(l10n.actionSave, style: AppTextStyles.button(context)),
                    ),
                  ),
                ),
                SizedBox(height: context.heightPct(8)),
                TextButton(
                  onPressed: () => Navigator.pop(context, null),
                  child: Text(
                    l10n.saveLocationSkip,
                    style: AppTextStyles.bodyMedium(context)
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LabelChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _LabelChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: context.heightPct(12)),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.1)
                : AppColors.grey100,
            borderRadius: BorderRadius.circular(context.widthPct(12)),
            border: Border.all(
              color: selected ? AppColors.primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  size: context.widthPct(22)),
              SizedBox(height: context.heightPct(4)),
              Text(
                label,
                style: AppTextStyles.bodySmall(context).copyWith(
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
