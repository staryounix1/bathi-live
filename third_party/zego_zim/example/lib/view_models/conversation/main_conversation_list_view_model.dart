import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_change_info_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/services/modules/conversation_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/providers/conversation/selected_conversation_id_provider.dart';
import 'package:zego_zim_example/view_models/conversation/conversation_list_view_model_interface.dart';
import 'package:zego_zim_example/view_models/conversation/conversation_view_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_sort_info_model.dart';

// 维护自己的会话列表，且该 VM 仅维护列表更新顺序，而每个会话的属性变更则交给各自的 Conversation VM 去响应
// ✅ Provider 定义
final mainConversationListViewModelProvider = AsyncNotifierProvider.autoDispose<
  MainConversationListViewModel,
  List<ConversationSortInfoModel>
>(MainConversationListViewModel.new);

// ✅ ViewModel 实现
class MainConversationListViewModel
    extends AutoDisposeAsyncNotifier<List<ConversationSortInfoModel>>
    implements ConversationListViewModel {
  late IConversationService _conversationService;
  late int nextFlag;
  ConversationKey? _lastOperatedConversationKey;

  @override
  Future<List<ConversationSortInfoModel>> build() async {
    _conversationService =
        ref.read(ZIMSDKServiceProvider).getConversationService();

    nextFlag = 0;
    ref.onDispose(() {
      print('[VM dispose] MainConversationListViewModel dispose.');
      // 取消监听该 VM 需要维护的数据回调
      _conversationService.removeConversationListChangedListener(
        _onConversationListChanged,
      );
      _conversationService.removeConversationInfoChangedListener(
        _onConversationInfoChanged,
      );
      _conversationService.removeConversationsAllDeletedListener(
        _onConversationsAllDeleted,
      );

      // 主动销毁该 conv list 底下所维护的 conv vm。
      // conv VM 已按 scope 隔离，本列表的 VM 只有本列表在用，可以全部清理，
      // 频道会话也不例外——社群页用的是另一个 scope 的实例，不受影响。
      final convs = state.value;
      if (convs != null) {
        for (final conv in convs) {
          ref.invalidate(
            conversationVMProvider(
              conv.conversationKey.inScope(mainConversationVMScope),
            ),
          );
        }
      }
    });
    // 监听该 VM 需要维护的数据回调
    _conversationService.addConversationListChangedListener(
      _onConversationListChanged,
    );
    _conversationService.addConversationInfoChangedListener(
      _onConversationInfoChanged,
    );
    _conversationService.addConversationsAllDeletedListener(
      _onConversationsAllDeleted,
    );

    return await _queryConversationList(20, 0);
  }

  // 对外暴露直接获取 conversation list 对象数组接口，无需操作 state 本身
  @override
  Future<Tuple2<List<ConversationModel>, int>> queryConversationList({
    required int count,
    required int nextFlag,
  }) async {
    // 初始化时加载会话列表
    return await _conversationService.queryConversationList(
      count: count,
      nextFlag: nextFlag,
    );
  }

  // 手动刷新
  @override
  Future<void> refreshConversationList() async {
    print('触发手动刷新');
    state = await AsyncValue.guard(() async {
      return await _queryConversationList(20, 0);
    });
  }

  // 加载下一页会话
  @override
  Future<void> loadNextPageConversation() async {
    final currentList = state.value ?? [];
    state = await AsyncValue.guard(() async {
      final nextPage = await _queryConversationList(20, nextFlag);
      final latestList = state.value ?? currentList;
      return _appendConversationPage(latestList, nextPage);
    });
  }

  List<ConversationSortInfoModel> _appendConversationPage(
    List<ConversationSortInfoModel> currentList,
    List<ConversationSortInfoModel> nextPage,
  ) {
    final mergedList = [...currentList];
    for (final item in nextPage) {
      final alreadyExists = mergedList.any(
        (current) =>
            current.conversationKey.item1 == item.conversationKey.item1 &&
            current.conversationKey.item2 == item.conversationKey.item2,
      );
      if (!alreadyExists) {
        mergedList.add(item);
      }
    }
    return sortConversationsByLatestOrderKey(mergedList);
  }

  // 选中一个会话
  @override
  Future<void> selectedConversation({
    required ConversationKey conversationKey,
  }) async {
    final selectedIDVM = ref.read(selectedConversationIDProvider.notifier);
    selectedIDVM.state = conversationKey;
    _lastOperatedConversationKey = conversationKey;

    return;
    //return await _conversationService.clearConversationUnreadMessageCount(conversationID: conversationKey.item1, conversationType: conversationKey.item2);
  }

  @override
  Future<void> deleteConversation({
    required ConversationKey conversationKey,
  }) async {
    return await _conversationService.deleteConversation(
      conversationID: conversationKey.item1,
      conversationType: conversationKey.item2,
    );
  }

  @override
  Future<void> deleteAllConversations({
    bool? isAlsoDeleteServerConversation,
  }) async {
    return await _conversationService.deleteAllConversations(
      isAlsoDeleteServerConversation: isAlsoDeleteServerConversation,
    );
  }

  @override
  Future<void> pinConversation({
    required bool isPinned,
    required ConversationKey conversationKey,
  }) async {
    return await _conversationService.updateConversationPinnedState(
      isPinned: isPinned,
      conversationID: conversationKey.item1,
      conversationType: conversationKey.item2,
    );
  }

  @override
  Future<void> setConversationMark({
    required int markType,
    required bool enable,
    required ConversationKey conversationKey,
  }) {
    return _conversationService.setConversationMark(
      markType: markType,
      enable: enable,
      conversationInfos: [
        ZIMConversationBaseInfo(
          conversationID: conversationKey.item1,
          conversationType: conversationKey.item2,
        ),
      ],
    );
  }

  @override
  Future<void> notifyConversation({
    required isNotify,
    required ConversationKey conversationKey,
  }) async {
    return await _conversationService.setConversationNotificationStatus(
      conversationID: conversationKey.item1,
      conversationType: conversationKey.item2,
      status:
          isNotify
              ? ZIMConversationNotificationStatus.notify
              : ZIMConversationNotificationStatus.doNotDisturb,
    );
  }

  @override
  Future<void> clearConversationUnreadMessageCount({
    required ConversationKey conversationKey,
  }) async {
    return await _conversationService.clearConversationUnreadMessageCount(
      conversationID: conversationKey.item1,
      conversationType: conversationKey.item2,
    );
  }

  @override
  Future<void> clearTotalConversationUnreadMessageCount() async {
    return await _conversationService
        .clearConversationTotalUnreadMessageCount();
  }

  @override
  Future<void> setConversationDraft({
    required String draft,
    required ConversationKey conversationKey,
  }) async {
    return await _conversationService.setConversationDraft(
      draft: draft,
      conversationID: conversationKey.item1,
      conversationType: conversationKey.item2,
    );
  }

  /// 把会话域（ZIMConversation）的数据写进本列表 scope 下的 conv VM。
  ///
  /// 频道会话在社群页有另一份独立的 VM，那边由频道域数据维护，两边互不覆盖。
  /// 所以这里一律原样写入，不做任何字段保留——会话域没给的字段就该显示成没给，
  /// 这样才能暴露出 SDK 在某一域缺字段的问题。
  void _updateConversationVM(ConversationModel conv) {
    final vmKey = ConversationKey(
      conv.conversationID,
      conv.conversationType,
    ).inScope(mainConversationVMScope);

    ref.read(conversationVMProvider(vmKey).notifier).updateConversation(conv);
  }

  Future<List<ConversationSortInfoModel>> _queryConversationList(
    int count,
    int queryNextFlag,
  ) async {
    // 初始化时加载会话列表
    final result = await _conversationService.queryConversationList(
      count: count,
      nextFlag: queryNextFlag,
    );
    // 翻页锚点是本页最后一条会话的 orderKey，必须写回字段。
    // 此前形参与字段同名，赋值只改到了形参，导致 nextFlag 恒为 0、上拉一直重复拉第一页
    if (result.item2 > 0) {
      nextFlag = result.item2;
    }
    for (final conv in result.item1) {
      _updateConversationVM(conv);
    }
    return sortConversationsByLatestOrderKey(
      result.item1.map(
        (e) => ConversationSortInfoModel(
          conversationKey: ConversationKey(
            e.conversationID,
            e.conversationType,
          ),
          orderKey: e.orderKey,
        ),
      ),
    );
  }

  void _onConversationListChanged(List<ConversationChangeInfoModel> infoList) {
    final currentList = state.value ?? [];
    // 使用可变副本来处理变化，避免每次都对 state 频繁刷新
    final updatedList = [...currentList];

    for (final info in infoList) {
      final conversation = info.conversation;
      if (info.event == ListChangeEvent.added) {
        final index = updatedList.indexWhere(
          (c) =>
              c.conversationKey.item1 == conversation.conversationID &&
              c.conversationKey.item2 == conversation.conversationType,
        );
        final updatedSortInfo = ConversationSortInfoModel(
          conversationKey: ConversationKey(
            conversation.conversationID,
            conversation.conversationType,
          ),
          orderKey: conversation.orderKey,
        );
        if (index == -1) {
          updatedList.add(updatedSortInfo);
        } else {
          // added 也可能携带列表中已有会话的最新 orderKey，不能只刷新会话详情。
          updatedList[index] = updatedSortInfo;
        }
        // added 事件本身携带完整会话数据（lastMsg/orderKey），须灌进该会话的 VM——否则 cell watch 到的仍是
        // fromEmpty 的空 ConversationVM，UI 显示空 lastMsg，直到下次 query 才被 :214 的 updateConversation 补上。
        // 无论会话是否已在列表里都要刷（社群频道首条消息常以 added 到达、且会话可能已被前序流程加入列表）。
        _updateConversationVM(conversation);
      } else if (info.event == ListChangeEvent.deleted) {
        // 移除指定 ID 的会话
        updatedList.removeWhere(
          (c) =>
              c.conversationKey.item1 == conversation.conversationID &&
              c.conversationKey.item2 == conversation.conversationType,
        );
      }
    }
    // 会自动触发所有 ref.watch(myProvider) 的地方更新
    state = AsyncData(sortConversationsByLatestOrderKey(updatedList));

    if (_lastOperatedConversationKey != null &&
        infoList.any(
          (c) =>
              c.conversation.conversationID ==
                  _lastOperatedConversationKey!.item1 &&
              c.conversation.conversationType ==
                  _lastOperatedConversationKey!.item2 &&
              c.event == ListChangeEvent.deleted,
        )) {
      // 取消选中所操作过 del 的最后一个会话
      selectedConversation(
        conversationKey: const ConversationKey('', ZIMConversationType.unknown),
      );
    }
  }

  void _onConversationInfoChanged(List<ConversationModel> infoList) {
    final currentList = state.value ?? [];
    final updatedList = [...currentList];
    bool orderKeyChanged = false;

    for (final fullInfo in infoList) {
      final index = updatedList.indexWhere(
        (c) =>
            c.conversationKey.item1 == fullInfo.conversationID &&
            c.conversationKey.item2 == fullInfo.conversationType,
      );
      if (index != -1) {
        final currentConvSortInfo = updatedList[index];
        if (currentConvSortInfo.orderKey != fullInfo.orderKey) {
          // 更新该元素的 orderKey
          updatedList[index] = ConversationSortInfoModel(
            conversationKey: currentConvSortInfo.conversationKey,
            orderKey: fullInfo.orderKey,
          );
          orderKeyChanged = true;
        }

        // 通知该会话 VM 更新信息
        _updateConversationVM(fullInfo);
      }
    }

    if (orderKeyChanged) {
      // 即使相对位置未变化，也要把最新 orderKey 写回 state，供后续事件正确比较。
      state = AsyncData(sortConversationsByLatestOrderKey(updatedList));
    }
  }

  void _onConversationsAllDeleted(int count) {
    refreshConversationList();
    print('本次共删除会话数：$count');
  }

  @override
  Future<void> createCommunityChannel({
    required String communityID,
    required String channelID,
    String? channelName,
    String? channelAvatarUrl,
    String? channelNotice,
    Map<String, String>? channelAttributes,
  }) {
    // TODO: implement createCommunityChannel
    throw UnimplementedError();
  }
}
