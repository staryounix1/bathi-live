import 'package:material_ui/material_ui.dart';

import '../../data/admin_store.dart';
import '../../models/admin_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'admin_widgets.dart';

class BalanceSection extends StatelessWidget {
  const BalanceSection({super.key});

  Future<void> _adjust(
    BuildContext context,
    AppUser user, {
    required bool isAdd,
  }) async {
    final controller = TextEditingController();
    final reasonController = TextEditingController();
    final result = await showModalBottomSheet<({int amount, String reason})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: AdminCard(
            padding: const EdgeInsets.all(20),
            color: AppColors.surface,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAdd
                      ? 'إضافة رصيد لـ ${user.name}'
                      : 'خصم رصيد من ${user.name}',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'الرصيد الحالي: ${formatNumber(user.coins)} عملة',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'عدد العملات',
                    prefixIcon: Icon(
                      Icons.monetization_on_rounded,
                      color: AppColors.gold,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: reasonController,
                  decoration: const InputDecoration(
                    hintText: 'سبب العملية (اختياري)',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: AdminPrimaryButton(
                    label: isAdd ? 'تأكيد الإضافة' : 'تأكيد الخصم',
                    onPressed: () {
                      final amount = int.tryParse(
                        controller.text.trim().replaceAll(',', ''),
                      );
                      if (amount == null || amount <= 0) return;
                      Navigator.of(sheetContext).pop((
                        amount: isAdd ? amount : -amount,
                        reason: reasonController.text.trim().isEmpty
                            ? (isAdd ? 'شحن إداري' : 'خصم إداري')
                            : reasonController.text.trim(),
                      ));
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result == null || !context.mounted) return;
    AdminStore.adjustBalance(user, result.amount, result.reason);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${result.amount > 0 ? 'أُضيف' : 'خُصم'} ${formatNumber(result.amount.abs())} عملة ${result.amount > 0 ? 'إلى' : 'من'} ${user.name}',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<AppUser>>(
      valueListenable: AdminStore.users,
      builder: (context, users, _) {
        final total = users.fold<int>(0, (sum, u) => sum + u.coins);
        return ValueListenableBuilder<List<BalanceEntry>>(
          valueListenable: AdminStore.balanceHistory,
          builder: (context, history, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                AdminSectionTitle(
                  title: 'الرصيد',
                  subtitle: 'إدارة أرصدة العملات ومتابعة جميع الحركات المالية.',
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'إجمالي أرصدة المستخدمين',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF4A2C00),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${formatNumber(total)} عملة',
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF2B1A00),
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: Color(0xFF2B1A00),
                          size: 26,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'أرصدة المستخدمين',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                ...users.map(
                  (user) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AdminCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          GradientAvatar(
                            name: user.name,
                            size: 42,
                            fontSize: 17,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${formatNumber(user.coins)} عملة',
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.gold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'إضافة رصيد',
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                _adjust(context, user, isAdd: true),
                            icon: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: AppColors.online.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                color: AppColors.online,
                                size: 20,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'خصم رصيد',
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                _adjust(context, user, isAdd: false),
                            icon: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF5A5F)
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(
                                Icons.remove_rounded,
                                color: Color(0xFFFF5A5F),
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'سجل الحركات',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                if (history.isEmpty)
                  const AdminEmptyState(
                    icon: Icons.receipt_long_rounded,
                    title: 'لا توجد حركات بعد',
                    hint: 'أضف أو اخصم رصيداً من أي مستخدم ليظهر السجل هنا.',
                  )
                else
                  ...history.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AdminCard(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Icon(
                              entry.amount > 0
                                  ? Icons.south_west_rounded
                                  : Icons.north_east_rounded,
                              size: 18,
                              color: entry.amount > 0
                                  ? AppColors.online
                                  : const Color(0xFFFF5A5F),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.userName,
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${entry.reason} • ${formatDateTime(entry.timestamp)}',
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 10.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${entry.amount > 0 ? '+' : ''}${formatNumber(entry.amount)}',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: entry.amount > 0
                                    ? AppColors.online
                                    : const Color(0xFFFF5A5F),
                              ),
                            ),
                          ],
                        ),
                      ),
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
