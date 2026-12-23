import 'package:flutter/material.dart';
import 'package:color/ui/chat/view_models/photo_attachments_viewmodel.dart';
import 'package:color/ui/core/widgets/reliable_asset_picker.dart';
import 'package:color/ui/core/widgets/local_image.dart';
import 'package:color/utils/user_storage.dart';
import 'package:color/ui/core/themes/app_tokens.dart';

const _photoFallbackBg = Color(0xFF2A2A2A); // health-guard: allow 照片缩略图失败占位固定深色
const _photoControlBg = Colors.black54; // health-guard: allow 照片附件覆盖控件固定半透明黑
const _photoControlInk = Colors.white; // health-guard: allow 照片附件覆盖控件图标固定白

/// Keeps the picker thumbnail visible while the original is being exported.
class SelectedPhotoAttachmentThumb extends StatelessWidget {
  const SelectedPhotoAttachmentThumb({
    super.key,
    required this.item,
    required this.onRemove,
    required this.onRetry,
  });

  final SelectedPhotoAttachment item;
  final VoidCallback onRemove;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: 72,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.s14),
                child: item.nativeSelection == null
                    ? ReliableAssetThumbnail(asset: item.asset!)
                    : item.preview != null
                        ? Image.memory(item.preview!,
                            key: const Key('native-photo-preview'),
                            fit: BoxFit.cover,
                            gaplessPlayback: true)
                        : item.prepared != null
                            ? LocalImage(
                                url: item.prepared!.path, fit: BoxFit.cover)
                            : const ColoredBox(color: _photoFallbackBg),
              ),
            ),
            if (item.loading)
              const Positioned(
                left: 4,
                bottom: 4,
                child: SizedBox.square(
                  key: Key('selected-photo-preparing'),
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            if (item.failed)
              Positioned.fill(
                child: ColoredBox(
                  color: _photoControlBg,
                  child: IconButton(
                    key: ValueKey('retry-photo-${item.id}'),
                    tooltip: UserStorage.l10n.retry,
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh, color: _photoControlInk),
                  ),
                ),
              ),
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                key: ValueKey('remove-photo-${item.id}'),
                onTap: onRemove,
                child: const CircleAvatar(
                  radius: 12,
                  backgroundColor: _photoControlBg,
                  child: Icon(Icons.close, size: AppControlSizes.iconSm, color: _photoControlInk),
                ),
              ),
            ),
          ],
        ),
      );
}
