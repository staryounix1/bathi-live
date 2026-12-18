import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zego_zim/zego_zim.dart';
import 'conver_list_cell.dart';

class ConverList extends StatefulWidget {
  final void Function(ZIMConversation conv) onConversationTap;
  ConverList({required this.onConversationTap});
  @override
  State<StatefulWidget> createState() => ConverListState();
}

class ConverListState extends State<ConverList> {
  final ScrollController scrollController = ScrollController();
  List<ZIMConversation> _converList = <ZIMConversation>[];

  @override
  void initState() {
    super.initState();
    getMoreConverList();
    registerConverUpdate();
  }

  /// 删除会话
  void _handleDelete(String conversationID) {
    setState(() {
      _converList.removeWhere((c) => c.conversationID == conversationID);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: scrollController,
      child: SingleChildScrollView(
        controller: scrollController,
        child: Column(
          children: _converList
              .map(
                (c) => ConverListCell(
                  c,
                  onDelete: _handleDelete,
                  onTogglePin: (id, isPinned) {
                    // 这里你可以处理置顶逻辑
                  },
                  onToggleMark: (id, isMarked) {
                    // 这里你可以处理标记逻辑
                  },
                  onTap: widget.onConversationTap,
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  /// 获取更多会话
  Future<void> getMoreConverList() async {
    ZIMConversationQueryConfig queryConfig = ZIMConversationQueryConfig()
      ..count = 20;

    if (_converList.isNotEmpty) {
      queryConfig.nextConversation = _converList.last;
    }

    try {
      ZIMConversationListQueriedResult result =
          await ZIM.getInstance()!.queryConversationList(queryConfig);
      setState(() {
        _converList.addAll(result.conversationList);
      });
    } on PlatformException catch (onError) {
      debugPrint("获取会话失败: $onError");
    }
  }

  /// 注册会话更新
  void registerConverUpdate() {
    // ⚠️ ZIMEventHandler.onXxx 是单槽静态回调，这里直接赋值会把 ConversationService
    // 注册的监听顶掉，导致新版会话列表收不到会话变更。本组件已被新版
    // ConversationListView 取代（menu_page 里的引用也已注释），先整体注释
    /*ZIMEventHandler.onConversationChanged = (zim, conversationChangeInfoList) {
      for (ZIMConversationChangeInfo changeInfo in conversationChangeInfoList) {
        switch (changeInfo.event) {
          case ZIMConversationEvent.added:
            setState(() {
              _converList.insert(0, changeInfo.conversation!);
            });
            break;
          case ZIMConversationEvent.updated:
            setState(() {
              final index = _converList.indexWhere(
                (c) =>
                    c.conversationID == changeInfo.conversation?.conversationID,
              );
              if (index != -1) {
                _converList[index] = changeInfo.conversation!;
              }
            });
            break;
          case ZIMConversationEvent.disabled:
          case ZIMConversationEvent.deleted:
            setState(() {
              _converList.removeWhere(
                (c) =>
                    c.conversationID == changeInfo.conversation?.conversationID,
              );
            });
            break;
          default:
        }
      }
    };*/
  }
}
