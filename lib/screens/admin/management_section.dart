import 'package:material_ui/material_ui.dart';

import '../../data/admin_store.dart';
import '../../models/admin_models.dart';
import '../../theme/app_theme.dart';
import 'admin_widgets.dart';

class ManagementSection extends StatelessWidget {
  const ManagementSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PlatformSettings>(
      valueListenable: AdminStore.settings,
      builder: (context, settings, _) {
        return ValueListenableBuilder<List<AppUser>>(
          valueListenable: AdminStore.users,
          builder: (context, users, _) {
            final activeUsers = users.where((u) => !u.isSuspended).length;
            final verified = users.where((u) => u.isVerified).length;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                const AdminSectionTitle(
                  title: 'الإدارة',
                  subtitle: 'إعدادات منصة بثّي العامة والتحكم في الخدمات.',
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.group_rounded,
                        value: '$activeUsers/${users.length}',
                        label: 'حسابات نشطة',
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.verified_rounded,
                        value: '$verified',
                        label: 'حسابات موثقة',
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.videocam_rounded,
                        value:
                            '${AdminStore.matches.value.where((m) => m.status == MatchStatus.active).length}',
                        label: 'مطابقات جارية',
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'إعدادات المنصة',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                AdminCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _ToggleTile(
                        icon: Icons.videocam_rounded,
                        title: 'السماح بالبث الجديد',
                        subtitle: 'تمكين المستخدمين من فتح غرف بث جديدة.',
                        value: settings.allowNewStreams,
                        onChanged: (v) => AdminStore.updateSettings(
                          settings.copyWith(allowNewStreams: v),
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _ToggleTile(
                        icon: Icons.card_giftcard_rounded,
                        title: 'السماح بإرسال الهدايا',
                        subtitle: 'إرسال الهدايا داخل غرف البث المباشر.',
                        value: settings.allowGifting,
                        onChanged: (v) => AdminStore.updateSettings(
                          settings.copyWith(allowGifting: v),
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _ToggleTile(
                        icon: Icons.compare_arrows_rounded,
                        title: 'تفعيل المطابقة',
                        subtitle: 'مطابقة صنّاع المحتوى مع منافسين عشوائياً.',
                        value: settings.allowMatching,
                        onChanged: (v) => AdminStore.updateSettings(
                          settings.copyWith(allowMatching: v),
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _ToggleTile(
                        icon: Icons.verified_user_rounded,
                        title: 'اعتماد المضيفين تلقائياً',
                        subtitle: 'نشر غرف البث دون مراجعة يدوية.',
                        value: settings.autoApproveHosts,
                        onChanged: (v) => AdminStore.updateSettings(
                          settings.copyWith(autoApproveHosts: v),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'حد البث المتزامن لكل مضيف',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                AdminCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${settings.maxStreamsPerHost} ${settings.maxStreamsPerHost == 1 ? 'غرفة' : 'غرف'}',
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.secondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'الحد الأقصى للغرف المفتوحة في الوقت نفسه.',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _StepButton(
                        icon: Icons.remove_rounded,
                        tooltip: 'تقليل الحد',
                        onTap: settings.maxStreamsPerHost <= 1
                            ? null
                            : () => AdminStore.updateSettings(
                                settings.copyWith(
                                  maxStreamsPerHost:
                                      settings.maxStreamsPerHost - 1,
                                ),
                              ),
                      ),
                      const SizedBox(width: 8),
                      _StepButton(
                        icon: Icons.add_rounded,
                        tooltip: 'زيادة الحد',
                        onTap: settings.maxStreamsPerHost >= 5
                            ? null
                            : () => AdminStore.updateSettings(
                                settings.copyWith(
                                  maxStreamsPerHost:
                                      settings.maxStreamsPerHost + 1,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                AdminCard(
                  color: AppColors.gold.withValues(alpha: 0.08),
                  borderColor: AppColors.gold.withValues(alpha: 0.3),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.gold,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'كل التغييرات تُطبَّق فوراً داخل التطبيق وتُحفظ أثناء الجلسة الحالية.',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 10,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 19, color: AppColors.secondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10.5,
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Opacity(
        opacity: onTap == null ? 0.4 : 1,
        child: Material(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, size: 20, color: AppColors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
