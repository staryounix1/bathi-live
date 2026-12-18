import 'package:material_ui/material_ui.dart';

import '../../data/admin_store.dart';
import '../../models/admin_models.dart';
import '../../theme/app_theme.dart';
import '../../utils/live_actions.dart';
import '../../widgets/common_widgets.dart';
import 'admin_widgets.dart';

class MatchingSection extends StatefulWidget {
  const MatchingSection({super.key});

  @override
  State<MatchingSection> createState() => _MatchingSectionState();
}

class _MatchingSectionState extends State<MatchingSection> {
  final TextEditingController _topicController = TextEditingController();
  String? _hostName;
  bool _searching = false;

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _findMatch() async {
    final host = _hostName;
    if (host == null || _searching) return;
    final settings = AdminStore.settings.value;
    if (!settings.allowMatching) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('المطابقة متوقفة حالياً من إعدادات الإدارة.'),
          ),
        );
      return;
    }
    final candidates = AdminStore.users.value
        .where((u) => u.name != host && !u.isSuspended)
        .toList();
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('لا يوجد منافس متاح للمطابقة الآن.')),
        );
      return;
    }
    setState(() => _searching = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final opponent =
        candidates[DateTime.now().microsecondsSinceEpoch % candidates.length];
    final record = AdminStore.createMatch(
      hostName: host,
      opponentName: opponent.name,
      topic: _topicController.text.trim(),
    );
    setState(() => _searching = false);
    _topicController.clear();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'تمت مطابقة $host مع ${opponent.name} — غرفة ${record.liveId}.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PlatformSettings>(
      valueListenable: AdminStore.settings,
      builder: (context, settings, _) {
        return ValueListenableBuilder<List<AppUser>>(
          valueListenable: AdminStore.users,
          builder: (context, users, _) {
            final hosts = users.where((u) => !u.isSuspended).toList();
            if (_hostName == null || !hosts.any((u) => u.name == _hostName)) {
              _hostName = hosts.isEmpty ? null : hosts.first.name;
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                AdminSectionTitle(
                  title: 'المطابقة',
                  subtitle:
                      'اربط صانع محتوى بمنافس عشوائي وابدأ جلسة مباشرة 1 ضد 1.',
                ),
                const SizedBox(height: 14),
                AdminCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'المضيف',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: hosts
                            .map(
                              (user) => _ChoiceChip(
                                label: user.name,
                                selected: _hostName == user.name,
                                onTap: () => setState(() {
                                  _hostName = user.name;
                                }),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _topicController,
                        maxLength: 40,
                        decoration: const InputDecoration(
                          hintText: 'موضوع الجلسة (اختياري)',
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: AdminPrimaryButton(
                          label: _searching
                              ? 'جارٍ البحث عن منافس…'
                              : 'ابحث عن منافس',
                          icon: Icons.shuffle_rounded,
                          onPressed: _searching || _hostName == null
                              ? null
                              : _findMatch,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'جلسات المطابقة',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                ValueListenableBuilder<List<MatchRecord>>(
                  valueListenable: AdminStore.matches,
                  builder: (context, matches, _) {
                    if (matches.isEmpty) {
                      return const AdminEmptyState(
                        icon: Icons.compare_arrows_rounded,
                        title: 'لا توجد جلسات مطابقة',
                        hint: 'اختر مضيفاً واضغط «ابحث عن منافس» لإنشاء أول جلسة.',
                      );
                    }
                    return Column(
                      children: matches
                          .map(
                            (match) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _MatchCard(
                                key: ValueKey(match.id),
                                match: match,
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.secondary.withValues(alpha: 0.2)
              : AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.secondary : AppColors.border,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.textPrimary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({super.key, required this.match});

  final MatchRecord match;

  Color get _statusColor => switch (match.status) {
    MatchStatus.active => AppColors.online,
    MatchStatus.waiting => AppColors.gold,
    MatchStatus.ended => AppColors.textMuted,
  };

  String get _statusLabel => switch (match.status) {
    MatchStatus.active => 'جارية',
    MatchStatus.waiting => 'بانتظار المنافس',
    MatchStatus.ended => 'انتهت',
  };

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GradientAvatar(name: match.hostName, size: 36, fontSize: 15),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'VS',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              GradientAvatar(name: match.opponentName, size: 36, fontSize: 15),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${match.hostName} × ${match.opponentName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'غرفة ${match.liveId} • ${formatDateTime(match.timestamp)}',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              AdminPill(label: _statusLabel, color: _statusColor),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            match.topic,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
          if (match.status != MatchStatus.ended) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AdminPrimaryButton(
                    label: 'ابدأ البث',
                    height: 44,
                    onPressed: () => openLiveRoom(
                      context,
                      liveId: match.liveId,
                      isHost: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AdminSecondaryButton(
                    label: 'إنهاء الجلسة',
                    icon: Icons.stop_circle_outlined,
                    onPressed: () => AdminStore.updateMatchStatus(
                      match.id,
                      MatchStatus.ended,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
