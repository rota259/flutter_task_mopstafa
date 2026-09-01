part of '../safety_view.dart';

class _ContactsHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          AppLocalizations.of(context).safetyEmergencyContacts,
          style: AppTextStyles.h3(context).copyWith(fontWeight: FontWeight.bold),
        ),
        GestureDetector(
          onTap: () => showAddContactOptions(context),
          child: Row(
            children: [
              Icon(Icons.add_circle_outline, color: AppColors.primary, size: context.fontPct(16)),
              SizedBox(width: context.widthPct(4)),
              Text(
                AppLocalizations.of(context).safetyAddNew,
                style: AppTextStyles.bodySmall(context)
                    .copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyContactsHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.widthPct(20)),
      decoration: BoxDecoration(
        color: AppColors.grey50,
        borderRadius: BorderRadius.circular(context.widthPct(12)),
        border: Border.all(color: AppColors.grey200, style: BorderStyle.solid),
      ),
      child: Column(
        children: [
          Icon(Icons.people_outline, color: AppColors.grey400, size: context.widthPct(28)),
          SizedBox(height: context.heightPct(8)),
          Text(
            AppLocalizations.of(context).safetyNoContacts,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall(context).copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final EmergencyContactModel contact;
  final bool busy;
  const _ContactTile({required this.contact, required this.busy});

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).safetyRemoveContactTitle),
        content: Text(AppLocalizations.of(context).safetyRemoveContactMsg(contact.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppLocalizations.of(context).actionCancel)),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(context).safetyRemove),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<SafetyCubit>().deleteContact(contact);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: context.heightPct(10)),
      padding: EdgeInsets.all(context.widthPct(16)),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(context.widthPct(12)),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(context.widthPct(10)),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.person_outline, color: AppColors.primary, size: context.widthPct(20)),
          ),
          SizedBox(width: context.widthPct(14)),
          Expanded(
            child: GestureDetector(
              onTap: () => showEmergencyContactDialog(context, existing: contact),
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(contact.name, style: AppTextStyles.bodyLarge(context).copyWith(fontWeight: FontWeight.bold)),
                  Text(
                    '${contact.relation} • ${contact.phone}',
                    style: AppTextStyles.bodySmall(context).copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context).safetySendWhatsapp,
            icon: const FaIcon(FontAwesomeIcons.whatsapp, color: _whatsappGreen, size: 20),
            onPressed: busy
                ? null
                : () => context.read<SafetyCubit>().shareLocationWith(contact),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context).safetyCall,
            icon: Icon(Icons.phone_outlined, color: AppColors.primary),
            onPressed: () => context.read<SafetyCubit>().callContact(contact),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context).safetyRemove,
            icon: Icon(Icons.delete_outline, color: AppColors.grey400),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
    );
  }
}

// ── Bottom info cards (unchanged placeholders) ─────────────────────────────
