import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

/// 控制是否处于多选模式
final messageMultiSelectModeProvider = StateProvider<bool>((ref) => false);

/// 当前已选中的消息对象列表（如 msg.id）
final messageSelectedMsgProvider = StateProvider<Set<ZIMMessage>>((ref) => {});

/// 当前已在编辑模式下的消息对象列表
final messageEnableEditModeProvider = StateProvider<MessageKey?>((ref) => null);

/// 控制输入框焦点是否可见
final chatInputVisibleProvider = StateProvider<Tuple2<String, bool>>(
  (ref) => const Tuple2("", false),
);

/// 当前已被选择为 at 列表的 userIDs
/// 全局输入框和每个 MessageModel 的编辑框拥有独立的 @用户集合
final chatInputAtSomebodyProvider =
    StateProvider.family<Map<String, UserInfoModel>, MessageKey?>(
      (ref, key) => {},
    );

/// 刚在成员列表里选中、等待插入输入框的 @用户。
///
/// 为什么不直接拿 [chatInputAtSomebodyProvider] 的前后差异来驱动插入：
/// 那个 provider 表达的是「这条消息 @ 了哪些人」，按 userID 去重的集合，
/// 用于发送时填 mentionedUserIDs 和渲染 @ 标签栏。
/// 而「往输入框里插一段 @xxx」是可重复、带位置的动作 —— 第二次 @ 同一个人时
/// 集合根本没变化，差异为空，插入就被静默吞掉了。
/// 两者语义不同，所以拆成两个 provider：集合归集合，插入事件归插入事件。
class ChatAtInsertRequest {
  /// 本次选中的用户，按选中顺序插入
  final Map<String, UserInfoModel> users;

  /// 每次递增，保证「连续两次选同一个人」也能被 ref.listen 感知到
  final int nonce;

  const ChatAtInsertRequest({required this.users, required this.nonce});
}

final chatInputAtInsertRequestProvider =
    StateProvider.family<ChatAtInsertRequest?, MessageKey?>((ref, key) => null);

int _atInsertNonce = 0;

int nextAtInsertNonce() => ++_atInsertNonce;
