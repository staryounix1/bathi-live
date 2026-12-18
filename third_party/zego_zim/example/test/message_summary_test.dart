import 'package:flutter_test/flutter_test.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/views/message/utils/message_summary.dart';

ZIMImageMessageLiteInfo _image() => ZIMImageMessageLiteInfo();

ZIMVideoMessageLiteInfo _video() => ZIMVideoMessageLiteInfo();

ZIMAudioMessageLiteInfo _audio() => ZIMAudioMessageLiteInfo(audioDuration: 8);

ZIMFileMessageLiteInfo _file(String name) =>
    ZIMFileMessageLiteInfo()..fileName = name;

ZIMMultipleMessage _multiple(List<ZIMMessageLiteInfo> infoList) =>
    ZIMMultipleMessage(messageInfoList: infoList);

void main() {
  test('图文混排概要按 item 顺序拼接', () {
    final summary = MessageSummaryUtils.summaryOfMessage(
      _multiple([
        ZIMTextMessageLiteInfo(message: '看下这张图'),
        _image(),
        ZIMTextMessageLiteInfo(message: '还有这个'),
        _file('spec.pdf'),
      ]),
    );

    expect(summary, '看下这张图 [图片] 还有这个 [文件] spec.pdf');
  });

  test('各类媒体各自出自己的标记', () {
    final summary = MessageSummaryUtils.summaryOfMessage(
      _multiple([_image(), _video(), _audio()]),
    );

    expect(summary, '[图片] [视频] [语音] 8s');
  });

  test('纯文字的混排消息直接出文字，不再是笼统的「图文消息」', () {
    final summary = MessageSummaryUtils.summaryOfMessage(
      _multiple([ZIMTextMessageLiteInfo(message: '只有文字')]),
    );

    expect(summary, '只有文字');
  });

  test('空 item 列表退回兜底文案', () {
    expect(MessageSummaryUtils.summaryOfMessage(_multiple([])), '[图文消息]');
  });

  test('嵌套的混排不往下递归展开', () {
    final summary = MessageSummaryUtils.summaryOfMessage(
      _multiple([
        ZIMTextMessageLiteInfo(message: '外层'),
        ZIMMultipleMessageLiteInfo(messageInfoList: [_image()]),
      ]),
    );

    expect(summary, '外层 [图文消息]');
  });

  test('超长内容会被截断到概要长度上限', () {
    final summary = MessageSummaryUtils.summaryOfMessage(
      _multiple([ZIMTextMessageLiteInfo(message: 'A' * 200), _image()]),
    );

    expect(summary.length, MessageSummaryUtils.maxSummaryLength + 1);
    expect(summary, endsWith('…'));
  });

  group('收敛后的会话列表口径', () {
    test('撤回消息点明撤回人，而不是笼统的「已撤回」', () {
      final revoke = ZIMRevokeMessage()..operatedUserID = 'lzp1';
      expect(MessageSummaryUtils.summaryOfMessage(revoke), 'lzp1 撤回了一条消息');
    });

    test('系统提示出具体事件文案，气泡正文和概要是同一份', () {
      final tips = ZIMTipsMessage(
        event: ZIMTipsMessageEvent.groupCreated,
        operatedUser: ZIMUserInfo(userID: 'lzp1', userName: '虾滑'),
        targetUserList: [],
      );

      // summaryOfMessage 走的就是 summaryOfTipsMessage，
      // 而 TipsMsgItem 的气泡正文也调它，两边必然一致
      final summary = MessageSummaryUtils.summaryOfMessage(tips);
      expect(summary, MessageSummaryUtils.summaryOfTipsMessage(tips));
      expect(summary, contains('创建了群组'));
    });

    test('人名带「」包裹，气泡才能把它做成可点击富文本', () {
      final tips = ZIMTipsMessage(
        event: ZIMTipsMessageEvent.groupJoined,
        operatedUser: ZIMUserInfo(userID: 'lzp1', userName: '虾滑'),
        targetUserList: [],
      );

      final summary = MessageSummaryUtils.summaryOfTipsMessage(tips);
      // TipsMsgItem._convertToClickableUserSpans 用的就是这个正则，
      // 「」一旦被去掉，气泡里的人名就点不动了
      final matches = RegExp(r'「(.*?)」').allMatches(summary);
      expect(matches, isNotEmpty);
      expect(matches.first.group(1), '虾滑');
    });

    test('换群主比角色变更更具体，优先出换群主文案', () {
      final tips = ZIMTipsMessage(
        event: ZIMTipsMessageEvent.groupMemberInfoChanged,
        operatedUser: ZIMUserInfo(userID: 'lzp1', userName: '虾滑'),
        targetUserList: [],
        changeInfo: ZIMTipsMessageGroupMemberChangeInfo(
          type: ZIMTipsMessageChangeInfoType.unknown,
          memberRole: 2,
          groupNewOwner: ZIMGroupMemberSimpleInfo(
            userID: 'lzp2',
            userName: '虾滑二号',
          ),
        ),
      );

      expect(
        MessageSummaryUtils.summaryOfTipsMessage(tips),
        '群主已变更，由「虾滑二号」 接任',
      );
    });

    test('成员角色文案对社群成员和群成员是同一套', () {
      final communityMember = ZIMCommunityMemberSimpleInfo(
        userID: 'a',
        memberRole: 2,
      );
      final groupMember = ZIMGroupMemberSimpleInfo(userID: 'b', memberRole: 2);

      expect(MessageSummaryUtils.memberRoleText(communityMember), '管理员');
      expect(MessageSummaryUtils.memberRoleText(groupMember), '管理员');
      expect(
        MessageSummaryUtils.memberRoleText(ZIMUserInfo(userID: 'c')),
        '未知类型成员',
      );
    });

    test('媒体类概要带上文件名 / 时长这些细节', () {
      final file = ZIMFileMessage('/tmp/spec.pdf')..fileName = 'spec.pdf';
      expect(MessageSummaryUtils.summaryOfMessage(file), '[文件] spec.pdf');

      final audio = ZIMAudioMessage('/tmp/a.mp3', audioDuration: 8);
      expect(MessageSummaryUtils.summaryOfMessage(audio), '[语音] 8s');
    });
  });

  group('被回复消息的三种状态文案', () {
    ZIMMessageRepliedInfo repliedInfo(ZIMMessageRepliedInfoState state) {
      return ZIMMessageRepliedInfo(
        state: state,
        messageInfo: ZIMTextMessageLiteInfo(message: '原始内容'),
        senderUserID: 'lzp1',
        sentTime: 0,
        messageID: 1,
        messageSeq: 1,
      );
    }

    test('气泡引用条：deleted / notFound 文案不同，normal 出真实内容', () {
      expect(
        MessageSummaryUtils.summaryOfRepliedInfo(
          repliedInfo(ZIMMessageRepliedInfoState.deleted),
        ),
        '[源消息已被删除]',
      );
      expect(
        MessageSummaryUtils.summaryOfRepliedInfo(
          repliedInfo(ZIMMessageRepliedInfoState.notFound),
        ),
        '[源消息不存在]',
      );
      expect(
        MessageSummaryUtils.summaryOfRepliedInfo(
          repliedInfo(ZIMMessageRepliedInfoState.normal),
        ),
        '原始内容',
      );
    });

    test('详情页根消息用「根消息」措辞，和气泡的「源消息」分开', () {
      expect(
        MessageSummaryUtils.unavailableTextOf(
          ZIMMessageRepliedInfoState.deleted,
          hasMessage: false,
          isRoot: true,
        ),
        '[根消息已被删除]',
      );
      expect(
        MessageSummaryUtils.unavailableTextOf(
          ZIMMessageRepliedInfoState.notFound,
          hasMessage: false,
          isRoot: true,
        ),
        '[根消息不存在]',
      );
      expect(
        MessageSummaryUtils.unavailableTextOf(
          ZIMMessageRepliedInfoState.deleted,
          hasMessage: false,
          isRoot: false,
        ),
        '[源消息已被删除]',
      );
    });

    test('normal 但消息对象为空 → 「暂未同步到本地」，不能混成「不存在」', () {
      expect(
        MessageSummaryUtils.unavailableTextOf(
          ZIMMessageRepliedInfoState.normal,
          hasMessage: false,
          isRoot: true,
        ),
        '[根消息暂未同步到本地]',
      );
      // 有消息对象时不出占位文案，交给调用方渲染真实内容
      expect(
        MessageSummaryUtils.unavailableTextOf(
          ZIMMessageRepliedInfoState.normal,
          hasMessage: true,
          isRoot: true,
        ),
        isNull,
      );
    });
  });
}
