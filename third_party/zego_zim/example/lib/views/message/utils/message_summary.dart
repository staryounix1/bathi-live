import 'package:zego_zim/zego_zim.dart';

/// 消息「详情 → 概要」的统一转换入口。
///
/// 回复功能里有三处需要把一条消息压缩成一行文字：
///   1. 输入栏上方的「正在回复 xxx」展示条；
///   2. 消息气泡上方的源消息引用条；
///   3. 回复列表详情页里的源消息 / 回复消息条目。
/// 因此把逻辑收敛到这里，避免三处各写一套。
///
/// ZIM 的源消息在不同场景下有两种载体：
///   - [ZIMMessage]：完整消息对象（本地有这条消息时）；
///   - [ZIMMessageLiteInfo]：轻量消息信息（ZIMMessageRepliedInfo 里携带的）。
/// 两者都需要能转概要，所以这里分别提供入口。
class MessageSummaryUtils {
  /// 概要文本的最大长度，超出部分以省略号结尾。
  static const int maxSummaryLength = 60;

  /// 由完整消息对象生成概要。
  static String summaryOfMessage(ZIMMessage? message) {
    if (message == null) return '[消息不存在]';

    switch (message.type) {
      case ZIMMessageType.text:
        return _clip((message as ZIMTextMessage).message);
      case ZIMMessageType.custom:
        final custom = message as ZIMCustomMessage;
        return _clip(
          custom.searchedContent.isNotEmpty
              ? custom.searchedContent
              : '[自定义消息] ${custom.message}',
        );
      case ZIMMessageType.image:
        return '[图片]';
      case ZIMMessageType.video:
        return '[视频]';
      case ZIMMessageType.audio:
        final audio = message as ZIMAudioMessage;
        return '[语音] ${audio.audioDuration}s';
      case ZIMMessageType.file:
        return '[文件] ${_clip((message as ZIMFileMessage).fileName)}';
      case ZIMMessageType.combine:
        final combine = message as ZIMCombineMessage;
        return '[聊天记录] ${_clip(combine.title)}';
      case ZIMMessageType.revoke:
        // 概要里点明是谁撤回的，比笼统的「[消息已撤回]」有用
        final revoke = message as ZIMRevokeMessage;
        return '${revoke.operatedUserID} 撤回了一条消息';
      case ZIMMessageType.barrage:
        return _clip((message as ZIMBarrageMessage).message);
      case ZIMMessageType.command:
        return '[信令消息]';
      case ZIMMessageType.tips:
        return summaryOfTipsMessage(message as ZIMTipsMessage);
      case ZIMMessageType.multiple:
        return _summaryOfMultiple(
          (message as ZIMMultipleMessage).messageInfoList,
        );
      default:
        // 含 unknown，以及未来 SDK 新增但 demo 还没跟上的类型
        return '[暂不支持的消息类型]';
    }
  }

  /// 由轻量消息信息生成概要。
  ///
  /// [ZIMMessageRepliedInfo.messageInfo] 只带回了渲染概要所需的字段，
  /// 因此这里的分支要和 [summaryOfMessage] 保持一致的文案口径。
  static String summaryOfLiteInfo(ZIMMessageLiteInfo? info) {
    if (info == null) return '[消息不存在]';

    switch (info.type) {
      case ZIMMessageType.text:
        return _clip((info as ZIMTextMessageLiteInfo).message);
      case ZIMMessageType.custom:
        final custom = info as ZIMCustomMessageLiteInfo;
        return _clip(
          custom.searchedContent.isNotEmpty
              ? custom.searchedContent
              : '[自定义消息] ${custom.message}',
        );
      case ZIMMessageType.image:
        return '[图片]';
      case ZIMMessageType.video:
        return '[视频]';
      case ZIMMessageType.audio:
        final audio = info as ZIMAudioMessageLiteInfo;
        return '[语音] ${audio.audioDuration}s';
      case ZIMMessageType.file:
        return '[文件] ${_clip((info as ZIMFileMessageLiteInfo).fileName)}';
      case ZIMMessageType.combine:
        final combine = info as ZIMCombineMessageLiteInfo;
        return '[聊天记录] ${_clip(combine.title)}';
      case ZIMMessageType.revoke:
        return '[消息已撤回]';
      case ZIMMessageType.multiple:
        return _summaryOfMultiple(
          (info as ZIMMultipleMessageLiteInfo).messageInfoList,
        );
      // tips 没有 lite info 形态（SDK 没有 ZIMTipsMessageLiteInfo），
      // 也不可能作为混排消息的 item 出现，故这里不处理
      case ZIMMessageType.unknown:
      default:
        return '[暂不支持的消息类型]';
    }
  }

  /// 被回复消息不可用时的占位文案；可用则返回 null。
  ///
  /// 三处共用这一份，免得同一句话散在视图里各写各的：
  /// 气泡上的引用条、详情页顶部的根消息卡片、以及详情页里的行。
  ///
  /// [isRoot] 决定措辞：详情页顶部那张卡片是整棵回复树的**根消息**
  /// （SDK 字段就叫 rootRepliedInfo），气泡上的引用条则是相对那条回复而言的
  /// **源消息**，两者叫法不同。
  ///
  /// [hasMessage] 区分一种容易被误报的情况：state 是 normal、但消息对象为空。
  /// 那是「本地还没同步到这条消息」，和服务端确认的 notFound 是两回事，
  /// 混成同一句话会把排查方向带偏。
  static String? unavailableTextOf(
    ZIMMessageRepliedInfoState state, {
    required bool hasMessage,
    required bool isRoot,
  }) {
    final subject = isRoot ? '根消息' : '源消息';
    switch (state) {
      case ZIMMessageRepliedInfoState.deleted:
        return '[$subject已被删除]';
      case ZIMMessageRepliedInfoState.notFound:
        return '[$subject不存在]';
      case ZIMMessageRepliedInfoState.normal:
        return hasMessage ? null : '[$subject暂未同步到本地]';
    }
  }

  /// 由消息回复信息（源消息）生成概要。
  ///
  /// 源消息可能已被撤回 / 删除 / 查不到，此时 SDK 通过 state 告知，
  /// messageInfo 的内容不可信，必须优先按 state 出文案。
  static String summaryOfRepliedInfo(ZIMMessageRepliedInfo info) {
    // 引用条里的 messageInfo 是非空字段，state 为 normal 时必定有内容
    final unavailable = unavailableTextOf(
      info.state,
      hasMessage: true,
      isRoot: false,
    );
    return unavailable ?? summaryOfLiteInfo(info.messageInfo);
  }

  /// 「发送者: 概要」形式的整行展示文案。
  ///
  /// [displayName] 为空时退化为 userID，便于未拉到用户信息时也能看清是谁。
  static String summaryLineOfRepliedInfo(
    ZIMMessageRepliedInfo info, {
    String? displayName,
  }) {
    final name =
        (displayName == null || displayName.isEmpty)
            ? info.senderUserID
            : displayName;
    return '$name: ${summaryOfRepliedInfo(info)}';
  }

  /// 「发送者: 概要」形式的整行展示文案（完整消息对象版本）。
  static String summaryLineOfMessage(
    ZIMMessage message, {
    String? displayName,
  }) {
    final name =
        (displayName == null || displayName.isEmpty)
            ? message.senderUserID
            : displayName;
    return '$name: ${summaryOfMessage(message)}';
  }

  /// 源消息是否还处于可跳转 / 可展示的正常态。
  static bool isRepliedSourceAvailable(ZIMMessageRepliedInfo info) {
    return info.state == ZIMMessageRepliedInfoState.normal;
  }

  /// 系统提示消息的文案。
  ///
  /// 气泡正文和各处概要（会话列表最后一条、置顶栏、引用条…）共用这一份，
  /// 两边显示的内容必然一致。
  ///
  /// ⚠️ 人名外面的「」不是装饰：消息气泡靠 `「(.*?)」` 把人名抠出来做成
  /// 可点击的蓝色富文本（见 TipsMsgItem._convertToClickableUserSpans），
  /// 去掉的话气泡里就点不动人名了。
  static String summaryOfTipsMessage(ZIMTipsMessage tips) {
    final op = tips.operatedUser;
    final targets = tips.targetUserList;
    final change = tips.changeInfo;

    final opName = op.userName.isNotEmpty ? op.userName : op.userID;
    final opRole = memberRoleText(op);
    final targetNames = targets.map(
      (e) =>
          '${memberRoleText(e)} 「${e.userName.isNotEmpty ? e.userName : e.userID}」',
    );

    switch (tips.event) {
      case ZIMTipsMessageEvent.communityCreated:
        return '$opRole 「$opName」 创建了社群';
      case ZIMTipsMessageEvent.communityJoined:
        return '$opRole 「$opName」 加入了社群';
      case ZIMTipsMessageEvent.communityInvited:
        return '$opRole 「$opName」 邀请了 ${targetNames.join("、")} 加入社群';
      case ZIMTipsMessageEvent.communityChannelCreated:
        return '$opRole 「$opName」 创建了频道';
      case ZIMTipsMessageEvent.groupCreated:
        return '$opRole 「$opName」 创建了群组';
      case ZIMTipsMessageEvent.groupJoined:
        return '$opRole 「$opName」 加入了群组';
      case ZIMTipsMessageEvent.groupInvited:
        return '$opRole 「$opName」 邀请了 ${targetNames.join("、")} 加入群组';
      case ZIMTipsMessageEvent.groupLeft:
        return '$opRole 「$opName」 退出了群组';
      case ZIMTipsMessageEvent.groupKickedOut:
        return '$opRole 「$opName」 将 ${targetNames.join("、")} 移出群组';
      case ZIMTipsMessageEvent.groupDismissed:
        return '$opRole 「$opName」 解散了群组';
      case ZIMTipsMessageEvent.groupInfoChanged:
        return _groupInfoChangedSummary(opName, opRole, change);
      case ZIMTipsMessageEvent.groupMemberInfoChanged:
        return _groupMemberInfoChangedSummary(opName, change);
      default:
        return '未知类型的系统提示消息';
    }
  }

  /// 群资料变更文案
  static String _groupInfoChangedSummary(
    String opName,
    String opRole,
    ZIMTipsMessageChangeInfo? change,
  ) {
    if (change is ZIMTipsMessageGroupChangeInfo) {
      if (change.groupName.isNotEmpty) {
        return '$opRole 「$opName」 修改了群名称为「${change.groupName}」';
      }
      if (change.groupNotice.isNotEmpty) {
        return '$opRole 「$opName」 修改了群公告';
      }
      if (change.groupAvatarUrl.isNotEmpty) {
        return '$opRole 「$opName」 更新了群头像';
      }
    }
    return '$opRole 「$opName」 更新了群资料';
  }

  /// 群成员变更文案
  static String _groupMemberInfoChangedSummary(
    String opName,
    ZIMTipsMessageChangeInfo? change,
  ) {
    if (change is ZIMTipsMessageGroupMemberChangeInfo) {
      // 换群主是比角色变更更具体的信息，先判它
      final newOwner = change.groupNewOwner;
      if (newOwner != null) {
        final name =
            newOwner.userName.isNotEmpty ? newOwner.userName : newOwner.userID;
        return '群主已变更，由「$name」 接任';
      }
      if (change.memberRole != 0) {
        return '「$opName」 的群角色已变更';
      }
    }
    return '「$opName」 更新了成员信息';
  }

  /// 成员角色文案，社群成员和群成员共用一套口径
  static String memberRoleText(ZIMUserInfo userInfo) {
    int? memberRole;
    if (userInfo is ZIMCommunityMemberSimpleInfo) {
      memberRole = userInfo.memberRole;
    } else if (userInfo is ZIMGroupMemberSimpleInfo) {
      memberRole = userInfo.memberRole;
    } else {
      return '未知类型成员';
    }

    switch (memberRole) {
      case 1:
        return '群主';
      case 2:
        return '管理员';
      case 3:
        return '成员';
      default:
        return '未知角色成员';
    }
  }

  /// 图文混排消息的概要：按顺序把每个 item 拼起来。
  ///
  /// 文字段直接出原文，媒体段出 `[图片]` / `[视频]` / `[语音]` 这类标记，
  /// 文件段带上文件名。比笼统的「[图文消息]」信息量大得多 ——
  /// 置顶栏、引用条、回复详情都靠这行字认出是哪条消息。
  static String _summaryOfMultiple(List<ZIMMessageLiteInfo> infoList) {
    if (infoList.isEmpty) return '[图文消息]';

    final parts = <String>[];
    for (final info in infoList) {
      // SDK 不允许混排里再嵌混排（发送前就会校验掉），
      // 真收到这种数据也不往下递归，避免无限展开
      if (info.type == ZIMMessageType.multiple) {
        parts.add('[图文消息]');
        continue;
      }
      final piece = summaryOfLiteInfo(info);
      if (piece.isNotEmpty) parts.add(piece);
    }

    return _clip(parts.join(' '));
  }

  static String _clip(String raw) {
    // 概要只占一行，换行符统一折叠成空格，避免把展示条撑高。
    final oneLine = raw.replaceAll(RegExp(r'\s*[\r\n]+\s*'), ' ').trim();
    if (oneLine.length <= maxSummaryLength) return oneLine;
    return '${oneLine.substring(0, maxSummaryLength)}…';
  }
}
