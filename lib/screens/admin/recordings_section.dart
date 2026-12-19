import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/recording_store.dart';
import '../../models/recording_models.dart';
import '../../theme/app_theme.dart';
import 'admin_widgets.dart';

class RecordingsSection extends StatefulWidget {
  const RecordingsSection({super.key});

  @override
  State<RecordingsSection> createState() => _RecordingsSectionState();
}

class _RecordingsSectionState extends State<RecordingsSection> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    unawaited(RecordingStore.init());
  }

  String _formatDuration(int ms) {
    final totalSeconds = ms ~/ 1000;
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  String _formatSize(int bytes) {
    if (bytes <= 0) return '—';
    if (bytes >= 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }

  String _formatDate(DateTime date) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${date.year}/${two(date.month)}/${two(date.day)}  ${two(date.hour)}:${two(date.minute)}';
  }

  Future<void> _share(LiveRecording item) async {
    final file = File(item.filePath);
    if (!await file.exists()) {
      if (!mounted) return;
      _showMessage('ملف التسجيل غير موجود على الجهاز.');
      return;
    }
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(item.filePath)],
          text: 'تسجيل بثّي — غرفة ${item.liveId}',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      final dir = file.parent.path;
      _showMessage('تعذرت المشاركة. الملف محفوظ في: $dir');
    }
  }

  Future<void> _delete(LiveRecording item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف التسجيل؟'),
        content: Text(
          'سيُحذف ملف تسجيل الغرفة ${item.liveId} نهائياً من الجهاز ولا يمكن استعادته.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await RecordingStore.deleteRecording(item.id);
    if (!mounted) return;
    _showMessage('تم حذف التسجيل.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<LiveRecording>>(
      valueListenable: RecordingStore.recordings,
      builder: (context, all, _) {
        final items = _query.trim().isEmpty
            ? all
            : all.where((r) {
                final q = _query.trim();
                return r.liveId.contains(q) ||
                    r.hostName.contains(q) ||
                    r.id.contains(q);
              }).toList();
        final totalBytes = all.fold<int>(0, (sum, r) => sum + r.sizeBytes);
        final activeCount = all
            .where((r) => r.status == RecordingStatus.recording)
            .length;

        return RefreshIndicator(
          onRefresh: RecordingStore.refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              AdminSectionTitle(
                title: 'أرشيف التسجيلات',
                subtitle:
                    'كل بث مباشر يُسجَّل تلقائياً على جهاز المضيف داخل مجلد خاص بالتطبيق ليبقى دليلاً عند الحاجة.',
                trailing: IconButton(
                  tooltip: 'تحديث القائمة',
                  onPressed: () => unawaited(RecordingStore.refresh()),
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.textMuted,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'التسجيلات',
                      value: '${all.length}',
                      icon: Icons.video_library_rounded,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: 'الحجم الكلي',
                      value: _formatSize(totalBytes),
                      icon: Icons.sd_storage_rounded,
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: 'قيد التسجيل',
                      value: '$activeCount',
                      icon: Icons.fiber_manual_record,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'ابحث برقم الغرفة أو اسم المضيف',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textMuted,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (all.isEmpty)
                const AdminEmptyState(
                  icon: Icons.video_camera_back_rounded,
                  title: 'لا توجد تسجيلات بعد',
                  hint:
                      'عند بدء بث جديد كمضيف سيبدأ التسجيل تلقائياً وتظهر نسخته هنا داخل مجلد bathi_live_recordings.',
                )
              else if (items.isEmpty)
                const AdminEmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'لا نتائج مطابقة',
                  hint: 'جرّب رقماً آخر للغرفة أو اسماً مختلفاً للمضيف.',
                )
              else
                for (final item in items) ...[
                  _RecordingCard(
                    recording: item,
                    dateText: _formatDate(item.startedAt),
                    durationText: _formatDuration(item.durationMs),
                    sizeText: _formatSize(item.sizeBytes),
                    onShare: () => _share(item),
                    onDelete: () => _delete(item),
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 6),
              const AdminCard(
                color: AppColors.surfaceAlt,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.textMuted,
                      size: 18,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'التسجيل يتم محلياً من جهاز المضيف أثناء البث ويُحفظ داخل مجلد التطبيق الخاص. للتسجيل السحابي لكل الغرف تلقائياً يلزم خادم وخزنة Server Secret من ZEGOCLOUD.',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11.5,
                          height: 1.6,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 10.5,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordingCard extends StatelessWidget {
  const _RecordingCard({
    required this.recording,
    required this.dateText,
    required this.durationText,
    required this.sizeText,
    required this.onShare,
    required this.onDelete,
  });

  final LiveRecording recording;
  final String dateText;
  final String durationText;
  final String sizeText;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isRecording = recording.status == RecordingStatus.recording;
    final isFailed = recording.status == RecordingStatus.failed;
    final statusColor = isRecording
        ? AppColors.primary
        : isFailed
        ? AppColors.gold
        : AppColors.online;
    final statusLabel = isRecording
        ? 'قيد التسجيل'
        : isFailed
        ? 'فشل'
        : 'مكتمل';

    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isRecording
                      ? Icons.fiber_manual_record
                      : Icons.video_file_rounded,
                  color: statusColor,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recording.hostName.isEmpty
                          ? 'مضيف الغرفة ${recording.liveId}'
                          : recording.hostName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'غرفة ${recording.liveId} • $dateText',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              AdminPill(label: statusLabel, color: statusColor),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MetaChip(
                  icon: Icons.timer_outlined,
                  text: durationText,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetaChip(
                  icon: Icons.storage_rounded,
                  text: sizeText,
                ),
              ),
            ],
          ),
          if (recording.error != null && isFailed) ...[
            const SizedBox(height: 8),
            Text(
              recording.error!,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                color: AppColors.gold,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isRecording || isFailed ? null : onShare,
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('مشاركة'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    textStyle: const TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('حذف'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  minimumSize: const Size(0, 44),
                  side: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.45),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
