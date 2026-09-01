import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../data/models/notification_model.dart';

const _typeMeta = {
  'trip': (Icons.directions_car, Color(0xFFFFEBEE), Color(0xFFE23030)),
  'promotion': (Icons.local_offer_outlined, Color(0xFFFFF8E1), Color(0xFFFF8F00)),
  'safety': (Icons.shield_outlined, Color(0xFFE3F2FD), Color(0xFF1976D2)),
  'system': (Icons.info_outline, Color(0xFFE8F5E9), Color(0xFF388E3C)),
};

(IconData, Color, Color) _iconFor(String type) =>
    _typeMeta[type.toLowerCase()] ??
    (Icons.notifications_outlined, const Color(0xFFF3E5F5), const Color(0xFF8E24AA));

String _timeAgo(DateTime? dt) {
  if (dt == null) return '';
  final diff = DateTime.now().difference(dt);
  if (diff.inMinutes < 1) return 'NOW';
  if (diff.inMinutes < 60) return '${diff.inMinutes}M AGO';
  if (diff.inHours < 24) return '${diff.inHours}H AGO';
  if (diff.inDays == 1) return 'YESTERDAY';
  return '${diff.inDays} DAYS AGO';
}

/// A single inbox notification card (type icon, title, time and body).
class NotifCard extends StatelessWidget {
  final NotificationModel notif;
  const NotifCard({super.key, required this.notif});

  @override
  Widget build(BuildContext context) {
    final (icon, iconBg, iconColor) = _iconFor(notif.type);
    return Container(
      margin: EdgeInsets.only(bottom: context.heightPct(12)),
      padding: EdgeInsets.all(context.widthPct(16)),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(context.widthPct(12)),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(context.widthPct(10)),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(context.widthPct(10)),
            ),
            child: Icon(icon, color: iconColor, size: context.widthPct(22)),
          ),
          SizedBox(width: context.widthPct(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        notif.title,
                        style: AppTextStyles.bodyLarge(context)
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      _timeAgo(notif.createdAt),
                      style: AppTextStyles.bodySmall(context).copyWith(
                        color: AppColors.textSecondary,
                        fontSize: context.fontPct(10),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: context.heightPct(4)),
                Text(
                  notif.body,
                  style: AppTextStyles.bodySmall(context)
                      .copyWith(color: AppColors.textSecondary, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
