import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../config/app_keys.dart';
import '../data/app_state.dart';
import '../screens/live_page.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

String generateLiveId() => (100000 + Random().nextInt(900000)).toString();

Future<void> showKeysNeededDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.key_rounded, color: AppColors.gold, size: 30),
      ),
      title: const Text('أضف مفاتيح ZEGOCLOUD أولاً', textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'لتشغيل البث المباشر، أدخل AppID وAppSign الخاصين بشركتك في الملف:',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                'lib/config/app_keys.dart',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                  color: AppColors.accent,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('ثم أعد تشغيل التطبيق.', textAlign: TextAlign.center),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        SizedBox(
          width: double.infinity,
          child: GradientButton(
            label: 'حسناً',
            height: 46,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ),
      ],
    ),
  );
}

Future<void> openLiveRoom(
  BuildContext context, {
  required String liveId,
  required bool isHost,
}) async {
  if (!AppKeys.isZegoConfigured) {
    await showKeysNeededDialog(context);
    return;
  }
  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => LivePage(
        liveId: liveId,
        userId: AppState.userId,
        userName: AppState.displayName.value,
        isHost: isHost,
      ),
    ),
  );
}

Future<void> showStartLiveSheet(BuildContext context) {
  final rootContext = context;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => _StartLiveSheet(
      onStart: (liveId) {
        Navigator.of(sheetContext).pop();
        openLiveRoom(rootContext, liveId: liveId, isHost: true);
      },
    ),
  );
}

Future<void> showJoinLiveDialog(BuildContext context) async {
  final controller = TextEditingController();
  final liveId = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          final valid = controller.text.trim().isNotEmpty;
          return AlertDialog(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.sensors_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(child: Text('الانضمام إلى بث')),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('أدخل رقم الغرفة الذي شاركه صاحب البث معك.'),
                const SizedBox(height: 14),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) {
                    final id = controller.text.trim();
                    if (id.isNotEmpty) Navigator.of(context).pop(id);
                  },
                  decoration: const InputDecoration(
                    hintText: 'مثال: 58214',
                    prefixIcon: Icon(
                      Icons.tag_rounded,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text(
                        'إلغاء',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GradientButton(
                      label: 'دخول',
                      height: 46,
                      onPressed: valid
                          ? () => Navigator.of(dialogContext)
                              .pop(controller.text.trim())
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
    },
  );
  controller.dispose();
  if (liveId == null || !context.mounted) return;
  await openLiveRoom(context, liveId: liveId, isHost: false);
}

class _StartLiveSheet extends StatefulWidget {
  const _StartLiveSheet({required this.onStart});

  final ValueChanged<String> onStart;

  @override
  State<_StartLiveSheet> createState() => _StartLiveSheetState();
}

class _StartLiveSheetState extends State<_StartLiveSheet> {
  String _liveId = generateLiveId();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.videocam_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ابدأ بثاً مباشراً',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'شارك رقم الغرفة مع متابعيك ليدخلوا إلى بثك.',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'رقم الغرفة',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            _liveId,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 3,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'رقم جديد',
                  onPressed: () => setState(() => _liveId = generateLiveId()),
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.secondary,
                  size: 18,
                ),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'سيُطلب إذن الكاميرا والميكروفون عند الدخول إلى البث.',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GradientButton(
            label: 'بدء البث الآن',
            icon: Icons.sensors_rounded,
            onPressed: () => widget.onStart(_liveId),
          ),
        ],
      ),
    );
  }
}
