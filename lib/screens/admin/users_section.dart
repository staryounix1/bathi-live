import 'package:material_ui/material_ui.dart';

import '../../data/admin_store.dart';
import '../../models/admin_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'admin_widgets.dart';

class UsersSection extends StatefulWidget {
  const UsersSection({super.key});

  @override
  State<UsersSection> createState() => _UsersSectionState();
}

class _UsersSectionState extends State<UsersSection> {
  String _query = '';
  String _filter = 'الكل';

  List<AppUser> _apply(List<AppUser> all) {
    final q = _query.trim();
    return all.where((u) {
      final matchesFilter = switch (_filter) {
        'موثّق' => u.isVerified,
        'معلّق' => u.isSuspended,
        'نشط' => !u.isSuspended,
        _ => true,
      };
      final matchesQuery =
          q.isEmpty ||
          u.name.contains(q) ||
          u.id.toLowerCase().contains(q.toLowerCase());
      return matchesFilter && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<AppUser>>(
      valueListenable: AdminStore.users,
      builder: (context, all, _) {
        final users = _apply(all);
        final active = all.where((u) => !u.isSuspended).length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
            AdminSectionTitle(
              title: 'المستخدمون',
              subtitle: '${formatNumber(all.length)} حساب • $active نشط الآن',
            ),
            const SizedBox(height: 14),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'ابحث بالاسم أو رقم الحساب',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.textMuted,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(height: 12),
            CategoryChips(
              categories: const ['الكل', 'نشط', 'موثّق', 'معلّق'],
              selected: _filter,
              onSelected: (value) => setState(() => _filter = value),
            ),
            const SizedBox(height: 16),
            if (users.isEmpty)
              const AdminEmptyState(
                icon: Icons.person_search_rounded,
                title: 'لا يوجد مستخدمون بهذه التصفية',
                hint: 'جرّب تعديل البحث أو اختيار تصنيف آخر.',
              )
            else
              ...users.map(
                (user) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _UserCard(key: ValueKey(user.id), user: user),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      borderColor: user.isSuspended
          ? const Color(0xFFFF5A5F).withValues(alpha: 0.35)
          : AppColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GradientAvatar(name: user.name, size: 48, fontSize: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (user.isVerified) ...[
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: AppColors.accent,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.id,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              AdminPill(label: statusLabel(user), color: statusColor(user)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _Metric(
                icon: Icons.monetization_on_rounded,
                label: '${formatNumber(user.coins)} عملة',
                color: AppColors.gold,
              ),
              const SizedBox(width: 14),
              _Metric(
                icon: Icons.group_rounded,
                label: '${formatNumber(user.followers)} متابع',
                color: AppColors.secondary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AdminSecondaryButton(
                  label: user.isVerified ? 'إلغاء التوثيق' : 'توثيق الحساب',
                  icon: user.isVerified
                      ? Icons.remove_moderator_rounded
                      : Icons.verified_rounded,
                  color: user.isVerified
                      ? AppColors.textMuted
                      : AppColors.accent,
                  onPressed: () => AdminStore.toggleVerified(user.id),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AdminSecondaryButton(
                  label: user.isSuspended ? 'إعادة التفعيل' : 'تعليق الحساب',
                  icon: user.isSuspended
                      ? Icons.restart_alt_rounded
                      : Icons.block_rounded,
                  color: user.isSuspended
                      ? AppColors.online
                      : const Color(0xFFFF5A5F),
                  onPressed: () => AdminStore.toggleSuspend(user.id),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 11.5,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
