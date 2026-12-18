import 'package:flutter/material.dart';

/// 长按消息气泡后弹出的一个操作项。
class MessageAction {
  /// 选中后回传的标识
  final String value;
  final IconData icon;
  final String label;

  /// 危险操作（删除之类），用红色标出来
  final bool isDestructive;

  const MessageAction({
    required this.value,
    required this.icon,
    required this.label,
    this.isDestructive = false,
  });
}

/// 长按消息后弹出的操作面板。
///
/// 替换掉原先那个纯文字的 showMenu：
///   - 图标 + 文字的宫格排布，和成熟 IM 的长按菜单一致，扫一眼就能找到功能；
///   - 锚定在手指按下的位置，而不是写死的屏幕坐标；
///   - 贴边时自动翻转，不会跑出屏幕。
///
/// 返回被点中的 [MessageAction.value]，点空白处关闭则返回 null。
Future<String?> showMessageActionMenu({
  required BuildContext context,
  required Offset anchorPosition,
  required List<MessageAction> actions,
}) {
  return showDialog<String>(
    context: context,
    // 自己画锚定卡片，不需要 Dialog 默认的居中和遮罩色
    barrierColor: Colors.transparent,
    builder:
        (context) => _MessageActionMenu(
          anchorPosition: anchorPosition,
          actions: actions,
        ),
  );
}

class _MessageActionMenu extends StatelessWidget {
  final Offset anchorPosition;
  final List<MessageAction> actions;

  /// 每行最多放几个，超出换行
  static const int _columnCount = 4;
  static const double _itemWidth = 68;
  static const double _itemHeight = 64;
  static const double _cardPadding = 8;
  static const double _screenMargin = 12;
  static const double _anchorGap = 8;

  const _MessageActionMenu({
    required this.anchorPosition,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final maxCardWidth = screenSize.width - _screenMargin * 2;
    final maxCardHeight = screenSize.height - _screenMargin * 2;

    final columnCount =
        actions.length < _columnCount ? actions.length : _columnCount;
    final rowCount = (actions.length / _columnCount).ceil();
    // 小屏上宫格可能放不下，先把卡片夹到安全尺寸再算位置，
    // 否则下面算 top / left 的 clamp 会出现下界大于上界
    final cardWidth = (columnCount * _itemWidth + _cardPadding * 2).clamp(
      0.0,
      maxCardWidth,
    );
    final cardHeight = (rowCount * _itemHeight + _cardPadding * 2).clamp(
      0.0,
      maxCardHeight,
    );

    // 默认开在手指下方；下方放不下就翻到上方
    final fitsBelow =
        anchorPosition.dy + _anchorGap + cardHeight <=
        screenSize.height - _screenMargin;
    final top =
        fitsBelow
            ? anchorPosition.dy + _anchorGap
            : (anchorPosition.dy - _anchorGap - cardHeight).clamp(
              _screenMargin,
              screenSize.height - _screenMargin - cardHeight,
            );
    final left = (anchorPosition.dx - cardWidth / 2).clamp(
      _screenMargin,
      screenSize.width - _screenMargin - cardWidth,
    );

    return Stack(
      children: [
        // 点空白处关闭
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
        Positioned(
          left: left,
          top: top,
          width: cardWidth,
          height: cardHeight,
          child: Material(
            color: Colors.white,
            elevation: 8,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(10),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(_cardPadding),
              child: Wrap(
                children:
                    actions
                        .map((action) => _buildActionItem(context, action))
                        .toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionItem(BuildContext context, MessageAction action) {
    final color =
        action.isDestructive
            ? const Color(0xFFDC2626)
            : const Color(0xFF374151);

    return SizedBox(
      width: _itemWidth,
      height: _itemHeight,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => Navigator.of(context).pop(action.value),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(action.icon, size: 20, color: color),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
