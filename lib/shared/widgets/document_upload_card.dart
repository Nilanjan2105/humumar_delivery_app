import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../features/delivery/domain/delivery_models.dart';
import 'status_badge.dart';

/// Reusable document upload card supporting:
/// - Document icon & name
/// - Upload button (Camera or Gallery chooser)
/// - Animated upload progress bar
/// - Preview option
/// - Color-coded StatusBadge (Green: Verified, Amber: Under Review, Red: Rejected)
class DocumentUploadCard extends StatelessWidget {
  const DocumentUploadCard({
    super.key,
    required this.document,
    required this.onUploadSourceSelected,
    required this.onPreviewTap,
  });

  final DeliveryDocument document;
  final ValueChanged<String> onUploadSourceSelected;
  final VoidCallback onPreviewTap;

  IconData _iconForKind(DocumentKind kind) {
    switch (kind) {
      case DocumentKind.profilePhoto:
        return Icons.badge_outlined;
      case DocumentKind.drivingLicence:
        return Icons.credit_card_outlined;
      case DocumentKind.aadhaarCard:
        return Icons.perm_identity_outlined;
      case DocumentKind.vehicleRc:
        return Icons.description_outlined;
      case DocumentKind.vehicleInsurance:
        return Icons.shield_outlined;
    }
  }

  void _showPickerSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upload ${document.kind.title}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose a clear, well-lit image or PDF copy.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryFixed,
                  child: Icon(Icons.camera_alt_outlined, color: AppColors.primary),
                ),
                title: const Text('Take Photo with Camera'),
                subtitle: const Text('Capture directly using rider camera'),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  onUploadSourceSelected('Camera');
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.emeraldTint,
                  child: Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.emeraldGreen,
                  ),
                ),
                title: const Text('Choose from Gallery / Files'),
                subtitle: const Text('JPG, PNG or PDF up to 5 MB'),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  onUploadSourceSelected('Gallery');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUploaded = document.fileName != null &&
        document.status != DocumentStatus.notUploaded;
    final isUploading = document.status == DocumentStatus.uploading;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(
          color: document.status == DocumentStatus.rejected
              ? AppColors.error.withValues(alpha: 0.45)
              : AppColors.borderLight,
        ),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: AppDimensions.roundedMd,
                ),
                child: Icon(
                  _iconForKind(document.kind),
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.kind.title,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      document.fileName != null
                          ? '${document.fileName} (${document.sourceLabel ?? "Device"})'
                          : document.kind.subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge.fromDocumentStatus(document.status),
            ],
          ),

          if (isUploading) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: AppDimensions.roundedFull,
              child: LinearProgressIndicator(
                value: document.progress,
                minHeight: 6,
                backgroundColor: AppColors.surfaceContainerLow,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Uploading... ${(document.progress * 100).round()}%',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],

          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed:
                        isUploading ? null : () => _showPickerSheet(context),
                    icon: Icon(
                      isUploaded
                          ? Icons.sync_rounded
                          : Icons.cloud_upload_outlined,
                      size: 17,
                    ),
                    label: Text(isUploaded ? 'Re-upload' : 'Upload'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      side: const BorderSide(
                        color: AppColors.primary,
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
              if (isUploaded && !isUploading) ...[
                const SizedBox(width: 10),
                SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: onPreviewTap,
                    icon: const Icon(Icons.visibility_outlined, size: 17),
                    label: const Text('Preview'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      side: const BorderSide(
                        color: AppColors.borderLight,
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
