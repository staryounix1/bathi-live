import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/providers/message/message_select_provider.dart';
import 'package:zego_zim_example/view_models/message/message_list_view_model.dart';
import 'package:zego_zim_example/views/message/utils/chat_composer_controller.dart';
import 'package:zego_zim_example/views/message/utils/mention_text_controller.dart';
import 'package:zego_zim_example/views/message/view/chat_input_bar.dart';

class _FakeVM extends MessageListViewModel {
  @override
  Future<List<ZIMMessage>> build(ConversationKey conversationKey) async => [];
}

const _image = ChatInputMedia(
  type: ChatInputMediaType.image,
  localPath: '/not-exist/shot.png',
  width: 200,
  height: 100,
);

final _zhangsan = UserInfoModel(userID: 'lzp2', userName: '张三');

void main() {
  late ChatComposerController composer;
  late WidgetRef ref;

  Future<void> pumpInputBar(WidgetTester tester) async {
    composer = ChatComposerController();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [messageListViewModelProvider.overrideWith(_FakeVM.new)],
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, widgetRef, _) {
                ref = widgetRef;
                return ChatInputBar(
                  conversationKey: const ConversationKey(
                    'conv1',
                    ZIMConversationType.peer,
                  ),
                  composerController: composer,
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// 模拟在成员列表里确认选人：更新集合 + 发出插入事件，
  /// 和三个聊天页里 onConfirmSelected 的做法一致
  Future<void> confirmAtUser(WidgetTester tester, UserInfoModel user) async {
    final current = ref.read(chatInputAtSomebodyProvider(null));
    ref.read(chatInputAtSomebodyProvider(null).notifier).state = {
      ...current,
      user.userID: user,
    };
    ref
        .read(chatInputAtInsertRequestProvider(null).notifier)
        .state = ChatAtInsertRequest(
      users: {user.userID: user},
      nonce: nextAtInsertNonce(),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('连续 @ 同一个人两次，两段 @xxx 都要插进去', (tester) async {
    await pumpInputBar(tester);

    await confirmAtUser(tester, _zhangsan);
    expect(composer.plainText, '@张三 ');

    // 第二次选同一个人：@集合没有变化，全靠插入事件驱动
    await confirmAtUser(tester, _zhangsan);
    expect(composer.plainText, '@张三 @张三 ');
  });

  testWidgets('先插图片再打字，然后 @，文案要落在图片下方那个文本块里', (tester) async {
    await pumpInputBar(tester);

    composer.insertMedia(_image);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '你好');
    await tester.pumpAndSettle();

    await confirmAtUser(tester, _zhangsan);

    expect(composer.textControllerAt(0).text, '');
    expect(composer.textControllerAt(1).text, '你好@张三 ');
    // 屏幕上会出现两处「@张三」：输入框里的正文，以及输入框上方的 @ 标签栏
    expect(find.textContaining('@张三'), findsNWidgets(2));
  });

  testWidgets('插入的 @文案要和集合里的显示名一致，气泡才能匹配出可点击区域', (tester) async {
    await pumpInputBar(tester);
    await confirmAtUser(tester, _zhangsan);

    final atSet = ref.read(chatInputAtSomebodyProvider(null));
    final displayName = atSet[_zhangsan.userID]!.userName;
    // TextMsgItem 是靠在消息文本里正则匹配 '@显示名' 来生成可点击 span 的，
    // 文本里没有这段，@xxx 就点不动
    expect(composer.plainText, contains('@$displayName'));
  });

  testWidgets('@ 之后焦点回到输入框，可以接着打字', (tester) async {
    await pumpInputBar(tester);
    await confirmAtUser(tester, _zhangsan);

    expect(composer.activeFocusNode.hasFocus, isTrue);
  });

  testWidgets('多块时删 @：只改当前块，不会把别的块的内容灌进来', (tester) async {
    await pumpInputBar(tester);

    // block0 打字 → 插图 → block1 打字，形成「文字 / 图片 / 文字」三段
    await tester.enterText(find.byType(TextField).at(0), '上面的字');
    await tester.pumpAndSettle();
    composer.insertMedia(_image);
    await tester.pumpAndSettle();
    await confirmAtUser(tester, _zhangsan);
    await tester.pumpAndSettle();

    expect(composer.textControllerAt(0).text, '上面的字');
    expect(composer.textControllerAt(1).text, '@张三 ');

    // 在 block1 里退格删掉 @张三 的一部分，触发 @ 移除逻辑
    await tester.enterText(find.byType(TextField).at(1), '@张三');
    await tester.pumpAndSettle();

    // 关键：block0 不能被 block1 的编辑影响
    expect(composer.textControllerAt(0).text, '上面的字');
    // 且 block1 里不能混进 block0 的内容
    expect(composer.textControllerAt(1).text, isNot(contains('上面的字')));
  });

  testWidgets('@xxx 在输入框里被染成主题色', (tester) async {
    await pumpInputBar(tester);
    await confirmAtUser(tester, _zhangsan);
    await tester.pumpAndSettle();

    final controller = composer.textControllerAt(0);
    final context = tester.element(find.byType(TextField).first);
    final span = controller.buildTextSpan(
      context: context,
      style: const TextStyle(color: Colors.black),
      withComposing: false,
    );

    final mentionSpans = <TextSpan>[];
    span.visitChildren((child) {
      if (child is TextSpan && child.text == '@张三') mentionSpans.add(child);
      return true;
    });

    expect(mentionSpans, hasLength(1));
    expect(
      mentionSpans.single.style!.color,
      Theme.of(context).colorScheme.primary,
    );
  });

  group('MentionTextEditingController.matchMentionEndingAt', () {
    test('光标贴着 @xxx 右侧时能认出整段', () {
      expect(
        MentionTextEditingController.matchMentionEndingAt('你好@张三', ['@张三']),
        '@张三',
      );
    });

    test('名字互为前缀时取更长的那个，避免只跳一半', () {
      expect(
        MentionTextEditingController.matchMentionEndingAt('@张三丰', [
          '@张三',
          '@张三丰',
        ]),
        '@张三丰',
      );
    });

    test('光标贴着 @xxx 左侧时也能认出整段（右移用）', () {
      expect(
        MentionTextEditingController.matchMentionStartingAt('@张三 后面', ['@张三']),
        '@张三',
      );
      expect(
        MentionTextEditingController.matchMentionStartingAt('@张三丰', [
          '@张三',
          '@张三丰',
        ]),
        '@张三丰',
      );
      expect(
        MentionTextEditingController.matchMentionStartingAt('你好@张三', ['@张三']),
        isNull,
      );
    });

    test('光标不在 @xxx 右侧时不干预光标移动', () {
      expect(
        MentionTextEditingController.matchMentionEndingAt('@张三 后面', ['@张三']),
        isNull,
      );
    });
  });
}
