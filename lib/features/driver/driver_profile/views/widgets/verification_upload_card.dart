import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_text_styles.dart';
import '../../data/models/verification_model.dart';

class VerificationUploadCard extends StatelessWidget {
  final VerificationItemModel item;
  final VoidCallback? onTap;

  const VerificationUploadCard({
    super.key,
    required this.item,
    this.onTap,
  });

  IconData get _icon {
    switch (item.type) {
      case VerificationDocumentType.profilePhoto:
        return Icons.portrait;
      case VerificationDocumentType.driverLicense:
        return Icons.assignment_ind;
      case VerificationDocumentType.nationalId:
        return Icons.badge_outlined;
      case VerificationDocumentType.vehicleLicense:
        return Icons.directions_car;
      case VerificationDocumentType.criminalRecord:
        return Icons.gavel;
    }
  }

  // Amber/yellow for "uploaded, awaiting review" — distinct from the red
  // "not uploaded" state and the green "approved" state.
  static const Color _pendingColor = Color(0xFFB8860B);

  String get _subtitle {
    if (item.status == VerificationStatus.rejected &&
        item.rejectionReason != null) {
      return item.rejectionReason!;
    }
    return '';
  }

  /// Exactly 3 visual states the driver can be in, plus rejected:
  ///   not uploaded → red · under review (submitted/pending) → yellow ·
  ///   approved → green · rejected → red.
  Color get _statusColor {
    switch (item.status) {
      case VerificationStatus.notUploaded:
        return AppColors.error;
      case VerificationStatus.pending:
        return _pendingColor;
      case VerificationStatus.approved:
        return Colors.green;
      case VerificationStatus.rejected:
        return AppColors.error;
    }
  }

  String get _statusLabel {
    switch (item.status) {
      case VerificationStatus.notUploaded:
        return 'Not uploaded';
      case VerificationStatus.pending:
        return 'Under review';
      case VerificationStatus.approved:
        return 'Approved';
      case VerificationStatus.rejected:
        return 'Rejected';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 3)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.grey100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(_icon, color: AppColors.textSecondary, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.type.label,
                        style: AppTextStyles.bodyMedium(context)
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (_subtitle.isNotEmpty)
                        Text(
                          _subtitle,
                          style: TextStyle(fontSize: 10, color: _statusColor),
                        ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _statusLabel,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _statusColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (item.status == VerificationStatus.approved ||
                        item.status == VerificationStatus.pending)
                      Icon(Icons.check_circle, color: _statusColor, size: 16)
                    else if (item.status == VerificationStatus.rejected)
                      Icon(Icons.error_outline, color: _statusColor, size: 16)
                    else
                      Icon(Icons.upload_file, color: _statusColor, size: 16),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
