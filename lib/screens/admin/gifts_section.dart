import 'package:material_ui/material_ui.dart';

import '../../data/admin_store.dart';
import '../../data/app_state.dart';
import '../../models/admin_models.dart';
import '../../theme/app_theme.dart';
import 'admin_widgets.dart';

class GiftsSection extends StatelessWidget {
  const GiftsSection({super.key});

  Future<void> _addGift(BuildContext context) async {
    final nameController = TextEditingController();
    final emojiController = TextEditingController(text: '🎁');
    final priceController = TextEditingController();
    final result = await showDialog<({String name, String emoji, int price})>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة هدية جديدة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emojiController,
              maxLength: 2,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28),
              decoration: const InputDecoration(
                hintText: 'الرمز',
                counterText: '',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nameController,
              autofocus: true,
              maxLength: 20,
              decoration: const InputDecoration(
                hintText: 'اسم الهدية',
                counterText: '',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'السعر بالعملات',
                prefixIcon: Icon(
                  Icons.monetization_on_rounded,
                  color: AppColors.gold,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        actions: [
          SizedBox(
            width: double.infinity,
            child: AdminPrimaryButton(
              label: 'حفظ الهدية',
              height: 46,
              onPressed: () {
                final name = nameController.text.trim();
                final price = int.tryParse(priceController.text.trim());
                final emoji = emojiController.text.trim();
                if (name.isEmpty || price == null || price <= 0) return;
                Navigator.of(dialogContext).pop((
                  name: name,
                  emoji: emoji.isEmpty ? '🎁' : emoji,
                  price: price,
                ));
              },
            ),
          ),
        ],
      ),
    );
    if (result == null || !context.mounted) return;
    AdminStore.addGift(
      name: result.name,
      emoji: result.emoji,
      price: result.price,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('أُضيفت هدية «${result.name}» إلى الكتالوج.')),
      );
  }

  Future<void> _sendGift(BuildContext context, AppUser recipient) async {
    final gift = await showModalBottomSheet<GiftItem>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: AdminCard(
          padding: const EdgeInsets.all(18),
          color: AppColors.surface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'إرسال هدية إلى ${recipient.name}',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'اختر الهدية التي تريد إرسالها من الكتالوج.',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ValueListenableBuilder<List<GiftItem>>(
                  valueListenable: AdminStore.gifts,
                  builder: (context, gifts, _) => ListView.separated(
                    shrinkWrap: true,
                    itemCount: gifts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final gift = gifts[index];
                      return AdminSecondaryButton(
                        label:
                            '${gift.emoji}  ${gift.name} · ${formatNumber(gift.price)} عملة',
                        onPressed: () => Navigator.of(sheetContext).pop(gift),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (gift == null || !context.mounted) return;
    final sender = AppState.displayName.value;
    final ok = AdminStore.sendGift(
      gift: gift,
      recipient: recipient,
      senderName: sender,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'أُرسلت هدية ${gift.emoji} ${gift.name} إلى ${recipient.name}.'
                : 'تعذّر إرسال الهدية.',
          ),
        ),
      );
  }

  Future<void> _pickRecipient(BuildContext context) async {
    final recipient = await showModalBottomSheet<AppUser>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: AdminCard(
          padding: const EdgeInsets.all(18),
          color: AppColors.surface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'اختر مستلم الهدية',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 340),
                child: ValueListenableBuilder<List<AppUser>>(
                  valueListenable: AdminStore.users,
                  builder: (context, users, _) => ListView.separated(
                    shrinkWrap: true,
                    itemCount: users.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final user = users[index];
                      return AdminSecondaryButton(
                        label:
                            '${user.name} · ${formatNumber(user.coins)} عملة',
                        onPressed: () => Navigator.of(sheetContext).pop(user),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (recipient == null || !context.mounted) return;
    await _sendGift(context, recipient);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<GiftItem>>(
      valueListenable: AdminStore.gifts,
      builder: (context, gifts, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
            AdminSectionTitle(
              title: 'الهدايا',
              subtitle:
                  'كتالوج الهدايا وإرسالها للمستخدمين ومتابعة آخر الهدايا.',
              trailing: GestureDetector(
                onTap: () => _addGift(context),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: AppColors.secondary,
                      ),
                      SizedBox(width: 3),
                      Text(
                        'هدية جديدة',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: AdminPrimaryButton(
                label: 'إرسال هدية',
                icon: Icons.card_giftcard_rounded,
                onPressed: () => _pickRecipient(context),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'كتالوج الهدايا',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            if (gifts.isEmpty)
              const AdminEmptyState(
                icon: Icons.card_giftcard_rounded,
                title: 'الكتالوج فارغ',
                hint: 'أضف هدية جديدة لتظهر للمستخدمين في البث.',
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 520 ? 4 : 2;
                  final width =
                      (constraints.maxWidth - (columns - 1) * 10) / columns;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: gifts
                        .map(
                          (gift) => SizedBox(
                            width: width,
                            child: _GiftTile(
                              key: ValueKey(gift.id),
                              gift: gift,
                              onDelete: () => _confirmDelete(context, gift),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            const SizedBox(height: 22),
            const Text(
              'آخر الهدايا المرسلة',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder<List<GiftRecord>>(
              valueListenable: AdminStore.giftHistory,
              builder: (context, history, _) {
                if (history.isEmpty) {
                  return const AdminEmptyState(
                    icon: Icons.history_rounded,
                    title: 'لم تُرسل هدايا بعد',
                    hint: 'أرسل هدية لأحد المستخدمين لتظهر في السجل.',
                  );
                }
                return Column(
                  children: history
                      .map(
                        (record) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AdminCard(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Text(
                                  record.emoji,
                                  style: const TextStyle(fontSize: 24),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${record.giftName} — ${record.senderName} إلى ${record.recipientName}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        formatDateTime(record.timestamp),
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
                                  '${formatNumber(record.price)} عملة',
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.gold,
                                  ),
                                ),
                              ],
                            ),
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
  }

  Future<void> _confirmDelete(BuildContext context, GiftItem gift) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الهدية؟'),
        content: Text(
          'سيتم إزالة «${gift.name}» من الكتالوج ولن تظهر في البث.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'إلغاء',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: AppColors.textMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'حذف',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: Color(0xFFFF5A5F),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) AdminStore.removeGift(gift.id);
  }
}

class _GiftTile extends StatelessWidget {
  const _GiftTile({super.key, required this.gift, required this.onDelete});

  final GiftItem gift;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: GestureDetector(
              onTap: onDelete,
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
          Text(gift.emoji, style: const TextStyle(fontSize: 34)),
          const SizedBox(height: 6),
          Text(
            gift.name,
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
            '${formatNumber(gift.price)} عملة',
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }
}
