import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';

/// 聊天页保存草稿的公共逻辑，覆盖两种「离开聊天页」的时机：
///
/// - 页面被移出路由栈（返回列表、切换到别的会话）：走 [deactivate]。
///   不能放在 dispose()：那时 element 已经 defunct，ref 会抛
///   "Cannot use ref after the widget was disposed"。
/// - App 退到后台：走 [didChangeAppLifecycleState]。进程可能被系统直接回收，
///   届时 deactivate 不会执行，所以必须在这里补存一次。
///
/// 各聊天页所属的会话域不同（主会话列表 / 社群频道列表），因此实际写入
/// 交由各页实现 [writeDraft]。
mixin ChatDraftMixin<T extends ConsumerStatefulWidget>
    on ConsumerState<T>, WidgetsBindingObserver {
  String _typingText = '';
  // 已写入 SDK 的草稿，避免重复设置。不能拿页面持有的 conversation.draft 来比，
  // 那是进页面时的快照，之后不会更新。
  String _savedDraft = '';

  /// 各页实现：把草稿写进自己所属会话域的 VM
  Future<void> writeDraft(String draft);

  /// 各页实现：日志用，标识当前会话
  String get draftConversationID;

  /// 进入页面时用会话已有的草稿做初始化
  void initDraft(String draft) {
    _typingText = draft;
    _savedDraft = draft;
  }

  /// 接到 MessageChatView 的 onTypingText
  void onDraftTextChanged(String text) {
    _typingText = text;
  }

  /// 消息发出后清空草稿
  void clearDraft() {
    _typingText = '';
    saveDraft();
  }

  void saveDraft() {
    if (_savedDraft == _typingText) {
      return;
    }
    _savedDraft = _typingText;
    final draft = _typingText;

    // 注意不能 await：deactivate 时页面正在销毁。但错误必须落地，
    // 否则设置草稿失败会变成未捕获的 Future 异常，界面上完全无感知。
    writeDraft(draft).then((_) {
      print('[DEMO] 草稿设置成功. convID: $draftConversationID, draft: "$draft"');
    }).catchError((error) {
      print('[DEMO] 草稿设置失败. convID: $draftConversationID, error: $error');
      APIErrorDialog.handleAPICallFailed(error);
    });
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void deactivate() {
    saveDraft();

    super.deactivate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // hidden 在 paused 之前触发，是移动端进入后台前能拿到的最后时机；
    // 桌面端隐藏窗口只有 hidden，两个都监听。
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      saveDraft();
    }
  }
}
