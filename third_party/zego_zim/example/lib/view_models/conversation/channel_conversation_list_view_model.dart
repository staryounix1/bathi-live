import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_change_info_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_sort_info_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/services/modules/community_channel_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/providers/conversation/selected_conversation_id_provider.dart';
import 'package:zego_zim_example/view_models/conversation/conversation_list_view_model_interface.dart';
import 'package:zego_zim_example/view_models/conversation/conversation_view_model.dart';

// 维护自己的会话列表，且该 VM 仅维护列表更新顺序，而每个会话的属性变更则交给各自的 Conversation VM 去响应
// ✅ Provider 定义
final channelConversationListViewModelProvider = AsyncNotifierProvider
    .autoDispose
    .family<
      ChannelConversationListViewModel,
      List<ConversationSortInfoModel>,
      String
    >(ChannelConversationListViewModel.new);

// ✅ ViewModel 实现
class ChannelConversationListViewModel
    extends
        AutoDisposeFamilyAsyncNotifier<List<ConversationSortInfoModel>, String>
    implements ConversationListViewModel {
  late ICommunityChannelService _communityChannelService;
  late String _communityID;
  late int nextFlag;
  ConversationKey? _lastOperatedConversationKey;

  @override
  Future<List<ConversationSortInfoModel>> build(String communityID) async {
    _communityChannelService =
        ref.read(ZIMSDKServiceProvider).getCommunityChannelService();
    _communityID = communityID;

    nextFlag = 0;
    ref.onDispose(() {
      print('[VM dispose] ChannelConversationListViewModel dispose.');
      // 取消监听该 VM 需要维护的数据回调
      _communityChannelService.removeCommunityChannelListChangedListener(
        _onConversationListChanged,
      );
      _communityChannelService.removeCommunityChannelInfoChangedListener(
        _onConversationInfoChanged,
      );

      // 主动销毁该 conv list 底下所维护的 conv vm。
      // conv VM 按 scope（= communityID）隔离，这些实例只有本社群的频道列表在用，
      // 主会话列表里的同一个频道会话用的是 mainConversationVMScope 那份，清理不会波及它。
      final convs = state.value;
      if (convs != null) {
        for (final conv in convs) {
          ref.invalidate(
            conversationVMProvider(conv.conversationKey.inScope(_communityID)),
          );
        }
      }
    });
    // 监听该 VM 需要维护的数据回调
    _communityChannelService.addCommunityChannelListChangedListener(
      _onConversationListChanged,
    );
    _communityChannelService.addCommunityChannelInfoChangedListener(
      _onConversationInfoChanged,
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
    final result = await _communityChannelService.queryCommunityChannelList(
      communityID: _communityID,
      count: count,
      nextFlag: nextFlag,
    );

    return result;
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
    //return await _communityChannelService.clearChannelUnreadMessageCount(conversationID: conversationKey.item1);
  }

  @override
  Future<void> clearConversationUnreadMessageCount({
    required ConversationKey conversationKey,
  }) async {
    return await _communityChannelService.clearChannelUnreadMessageCount(
      conversationID: conversationKey.item1,
    );
  }

  @override
  Future<void> notifyConversation({
    required isNotify,
    required ConversationKey conversationKey,
  }) async {
    return await _communityChannelService.setChannelNotificationStatus(
      conversationID: conversationKey.item1,
      status:
          isNotify
              ? ZIMConversationNotificationStatus.notify
              : ZIMConversationNotificationStatus.doNotDisturb,
    );
  }

  @override
  Future<void> deleteConversation({required ConversationKey conversationKey}) {
    // 频道会话无此功能
    throw UnimplementedError();
  }

  @override
  Future<void> pinConversation({
    required bool isPinned,
    required ConversationKey conversationKey,
  }) {
    // 频道会话无此功能
    throw UnimplementedError();
  }

  @override
  Future<void> setConversationMark({
    required int markType,
    required bool enable,
    required ConversationKey conversationKey,
  }) {
    // 频道会话不支持会话标记
    throw UnsupportedError('频道会话不支持会话标记');
  }

  @override
  Future<void> setConversationDraft({
    required String draft,
    required ConversationKey conversationKey,
  }) async {
    return await _communityChannelService.setChannelDraft(
      draft: draft,
      conversationID: conversationKey.item1,
    );
  }

  @override
  Future<void> createCommunityChannel({
    required String communityID,
    required String channelID,
    String? channelName,
    String? channelAvatarUrl,
    String? channelNotice,
    Map<String, String>? channelAttributes,
  }) async {
    return await _communityChannelService.createCommunityChannel(
      communityID: communityID,
      channelID: channelID,
      channelName: channelName,
      channelAvatarUrl: channelAvatarUrl,
      channelNotice: channelNotice,
      channelAttributes: channelAttributes,
    );
  }

  /// 把频道域（ZIMCommunityChannel）的数据写进本社群 scope 下的 conv VM。
  ///
  /// 同一个频道会话在主会话列表有另一份独立的 VM，那边由会话域数据维护，两边互不覆盖。
  /// 所以这里一律原样写入，不做任何字段保留——频道域没给的字段就该显示成没给。
  void _updateConversationVM(ConversationModel conv) {
    final vmKey = ConversationKey(
      conv.conversationID,
      conv.conversationType,
    ).inScope(_communityID);

    ref.read(conversationVMProvider(vmKey).notifier).updateConversation(conv);
  }

  Future<List<ConversationSortInfoModel>> _queryConversationList(
    int count,
    int queryNextFlag,
  ) async {
    // 初始化时加载会话列表
    final result = await _communityChannelService.queryCommunityChannelList(
      communityID: _communityID,
      count: count,
      nextFlag: queryNextFlag,
    );
    // 同 MainConversationListViewModel：翻页标记要写回字段，形参同名会导致翻页失效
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

  void _onConversationListChanged(
    List<ConversationChangeInfoModel> infoList,
    String communityID,
  ) {
    if (communityID != _communityID) {
      return;
    }

    final currentList = state.value ?? [];
    // 使用可变副本来处理变化，避免每次都对 state 频繁刷新
    final updatedList = [...currentList];

    for (final info in infoList) {
      final conversation = info.conversation;
      if (info.event == ListChangeEvent.added) {
        final convKey = ConversationKey(
          conversation.conversationID,
          conversation.conversationType,
        );
        final index = updatedList.indexWhere(
          (c) =>
              c.conversationKey.item1 == conversation.conversationID &&
              c.conversationKey.item2 == conversation.conversationType,
        );
        final updatedSortInfo = ConversationSortInfoModel(
          conversationKey: convKey,
          orderKey: conversation.orderKey,
        );
        if (index == -1) {
          updatedList.add(updatedSortInfo);
        } else {
          // added 也可能携带列表中已有频道的最新 orderKey。
          updatedList[index] = updatedSortInfo;
        }
        // added 一律用事件里的完整数据刷 VM——不能只在「不存在」时刷：社群频道首条消息常以 added 到达，
        // 而会话可能已被前序流程（如空 lastMsg 的频道）加入列表，此时若跳过 updateConversation，cell 会一直
        // 停在旧/空数据，直到下次 query 才好。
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

  void _onConversationInfoChanged(
    List<ConversationModel> infoList,
    String communityID,
  ) {
    if (communityID != _communityID) {
      return;
    }

    final currentList = state.value ?? [];
    // change info 的属性变化产生于 ConversationVM 内部，因此该 VM 下的 state 不会发生变化和刷新
    final updatedList = [...currentList];
    bool orderKeyChanged = false;

    for (final fullInfo in infoList) {
      // 更新已有社群（例如 name 变更）
      final index = updatedList.indexWhere(
        (c) =>
            c.conversationKey.item1 == fullInfo.conversationID &&
            c.conversationKey.item2 == fullInfo.conversationType,
      );
      if (index != -1) {
        final currentSortInfo = updatedList[index];
        if (currentSortInfo.orderKey != fullInfo.orderKey) {
          updatedList[index] = ConversationSortInfoModel(
            conversationKey: currentSortInfo.conversationKey,
            orderKey: fullInfo.orderKey,
          );
          orderKeyChanged = true;
        }
        _updateConversationVM(fullInfo);
      }

      // TODO: 等 SDK 优化完消息驱动未读数变更后去掉
      if (fullInfo.conversationID == _lastOperatedConversationKey?.item1) {
        if (_lastOperatedConversationKey != null &&
            fullInfo.unreadMessageCount > 0) {
          clearConversationUnreadMessageCount(
            conversationKey: _lastOperatedConversationKey!,
          );
        }
      }
    }

    if (orderKeyChanged) {
      state = AsyncData(sortConversationsByLatestOrderKey(updatedList));
    }
  }

  @override
  Future<void> deleteAllConversations({bool? isAlsoDeleteServerConversation}) {
    // TODO: implement deleteAllConversations
    throw UnimplementedError();
  }

  @override
  Future<void> clearTotalConversationUnreadMessageCount() {
    // TODO: implement clearTotalConversationUnreadMessageCount
    throw UnimplementedError();
  }
}
