import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class _Notice {
  const _Notice({
    required this.icon,
    required this.title,
    required this.body,
    required this.time,
    required this.colors,
    this.unread = true,
  });

  final IconData icon;
  final String title;
  final String body;
  final String time;
  final List<Color> colors;
  final bool unread;
}

const List<_Notice> _notices = [
  _Notice(
    icon: Icons.celebration_rounded,
    title: 'مرحباً بك في بثّي',
    body:
        'اكتشف البثوث المباشرة أو ابدأ بثك الأول وشارك رقم الغرفة مع أصدقائك.',
    time: 'الآن',
    colors: [Color(0xFF7B5CFF), Color(0xFFFF3D71)],
  ),
  _Notice(
    icon: Icons.person_add_alt_1_rounded,
    title: 'متابع جديد',
    body: 'بدأ «أبو حمزة» بمتابعة حسابك. تفقّد بثه المباشر في قسم الاستكشاف.',
    time: 'قبل 5 دقائق',
    colors: [Color(0xFF00C6A7), Color(0xFF1E88E5)],
  ),
  _Notice(
    icon: Icons.notifications_active_rounded,
    title: 'تذكير ببث مباشر',
    body: '«نور الشام» بدأت جلسة عود وأغاني هادئة. انضم الآن قبل انتهاء البث.',
    time: 'قبل 20 دقيقة',
    colors: [Color(0xFFFF9F43), Color(0xFFFF3D71)],
    unread: false,
  ),
  _Notice(
    icon: Icons.card_giftcard_rounded,
    title: 'هدية ترحيبية',
    body: 'حصلت على 100 عملة إضافية لاستخدامها في دعم صنّاع المحتوى المفضلين.',
    time: 'أمس',
    colors: [Color(0xFFFFD36E), Color(0xFFFF9F43)],
    unread: false,
  ),
];

class MessagesTab extends StatefulWidget {
  const MessagesTab({super.key});

  @override
  State<MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends State<MessagesTab> {
  final Set<int> _read = {};

  int get _unreadCount => _notices
      .where((n) => n.unread && !_read.contains(_notices.indexOf(n)))
      .length;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'الإشعارات',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (_unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$_unreadCount جديد',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => setState(
                  () => _read.addAll(
                    List.generate(_notices.length, (index) => index),
                  ),
                ),
                behavior: HitTestBehavior.opaque,
                child: const Text(
                  'قراءة الكل',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'آخر التحديثات والرسائل الخاصة بك',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(_notices.length, (index) {
            final notice = _notices[index];
            final unread = notice.unread && !_read.contains(index);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: () => setState(() => _read.add(index)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: unread ? AppColors.surfaceAlt : AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: unread
                          ? AppColors.primary.withValues(alpha: 0.35)
                          : AppColors.border,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: notice.colors),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(notice.icon, color: Colors.white, size: 23),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    notice.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (unread)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    margin: const EdgeInsetsDirectional.only(
                                      start: 6,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notice.body,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11.5,
                                color: AppColors.textMuted,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              notice.time,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
