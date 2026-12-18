import 'package:tuple/tuple.dart';

import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_change_info_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/services/modules/conversation_service_interface.dart';

class ConversationService extends IConversationService {
  static final ConversationService _instance = ConversationService._internal();
  factory ConversationService() => _instance;

  ConversationService._internal() {
    ZIMEventHandler.onConversationChanged = _onConversationChanged;
    ZIMEventHandler.onConversationsAllDeleted = _onConversationsAllDeleted;
  }

  @override
  Future<void> clearConversationTotalUnreadMessageCount() async {
    return await ZIM.getInstance()!.clearConversationTotalUnreadMessageCount();
  }

  @override
  Future<void> clearConversationUnreadMessageCount({
    required String conversationID,
    required ZIMConversationType conversationType,
  }) async {
    await ZIM.getInstance()!.clearConversationUnreadMessageCount(
      conversationID,
      conversationType,
    );
    return;
  }

  @override
  Future<void> deleteAllConversations({
    bool? isAlsoDeleteServerConversation,
  }) async {
    return await ZIM.getInstance()!.deleteAllConversations(
      ZIMConversationDeleteConfig(
        isAlsoDeleteServerConversation: isAlsoDeleteServerConversation ?? true,
      ),
    );
  }

  @override
  Future<void> deleteConversation({
    required String conversationID,
    required ZIMConversationType conversationType,
    bool? isAlsoDeleteServerConversation,
  }) async {
    await ZIM.getInstance()!.deleteConversation(
      conversationID,
      conversationType,
      ZIMConversationDeleteConfig(
        isAlsoDeleteServerConversation: isAlsoDeleteServerConversation ?? true,
      ),
    );

    return;
  }

  @override
  Future<ConversationModel> queryConversation({
    required String convID,
    required ZIMConversationType convType,
  }) async {
    final ret = await ZIM.getInstance()!.queryConversation(convID, convType);
    return ConversationModel.fromConversation(conversation: ret.conversation);
  }

  @override
  Future<Tuple2<List<ConversationModel>, int>> queryConversationList({
    required int count,
    int? nextFlag,
    List<int>? marks,
    List<ZIMConversationType>? conversationTypes,
    bool? isOnlyUnreadConversation,
  }) async {
    // TODO: NextFlag
    ZIMConversation? nextConversation =
        nextFlag != null && nextFlag > 0
            ? ZIMConversation(orderKey: nextFlag)
            : null;
    final ret = await ZIM.getInstance()!.queryConversationList(
      ZIMConversationQueryConfig(
        count: count,
        nextConversation: nextConversation,
      ),
      ZIMConversationFilterOption(
        marks: marks,
        conversationTypes: conversationTypes,
        isOnlyUnreadConversation: isOnlyUnreadConversation ?? false,
      ),
    );
    List<ConversationModel> conversationModelList = [];
    for (final conversation in ret.conversationList) {
      conversationModelList.add(
        ConversationModel.fromConversation(conversation: conversation),
      );
    }

    return Tuple2(
      conversationModelList,
      ret.conversationList.isNotEmpty ? ret.conversationList.last.orderKey : 0,
    );
  }

  @override
  Future<Tuple2<List<ConversationModel>, int>> queryConversationPinnedList({
    required int count,
    int? nextFlag,
  }) async {
    ZIMConversation? nextConversation =
        nextFlag != null && nextFlag > 0
            ? ZIMConversation(orderKey: nextFlag)
            : null;
    final ret = await ZIM.getInstance()!.queryConversationPinnedList(
      ZIMConversationQueryConfig(
        count: count,
        nextConversation: nextConversation,
      ),
    );
    List<ConversationModel> conversationModelList = [];
    for (final conversation in ret.conversationList) {
      conversationModelList.add(
        ConversationModel.fromConversation(conversation: conversation),
      );
    }

    return Tuple2(
      conversationModelList,
      ret.conversationList.isNotEmpty ? ret.conversationList.last.orderKey : 0,
    );
  }

  @override
  Future<int> queryConversationTotalUnreadMessageCount({
    List<int>? marks,
    List<ZIMConversationType>? conversationTypes,
  }) async {
    final ret = await ZIM
        .getInstance()!
        .queryConversationTotalUnreadMessageCount(
          ZIMConversationTotalUnreadMessageCountQueryConfig(
            marks: marks,
            conversationTypes: conversationTypes,
          ),
        );
    return ret.unreadMessageCount;
  }

  @override
  Future<void> sendConversationMessageReceiptRead({
    required String conversationID,
    required ZIMConversationType conversationType,
  }) async {
    await ZIM.getInstance()!.sendConversationMessageReceiptRead(
      conversationID,
      conversationType,
    );
    return;
  }

  @override
  Future<void> setConversationDraft({
    required String draft,
    required String conversationID,
    required ZIMConversationType conversationType,
  }) async {
    await ZIM.getInstance()!.setConversationDraft(
      draft,
      conversationID,
      conversationType,
    );
    return;
  }

  @override
  Future<void> setConversationMark({
    required int markType,
    required bool enable,
    required List<ZIMConversationBaseInfo> conversationInfos,
  }) async {
    final ret = await ZIM.getInstance()!.setConversationMark(
      markType,
      enable,
      conversationInfos,
    );
    if (ret.failedConversationInfos.isNotEmpty) {
      final failed = ret.failedConversationInfos.first;
      throw StateError(
        '会话 ${failed.conversationID} 标记失败（${failed.conversationType.name}）',
      );
    }
    return;
  }

  @override
  Future<void> setConversationMessageDestructDuration({
    required int duration,
    required String conversationID,
    required ZIMConversationType conversationType,
  }) async {
    await ZIM.getInstance()!.setConversationMessageDestructDuration(
      duration: duration,
      conversationID: conversationID,
      conversationType: conversationType,
    );
    return;
  }

  @override
  Future<void> setConversationNotificationStatus({
    required ZIMConversationNotificationStatus status,
    required String conversationID,
    required ZIMConversationType conversationType,
  }) async {
    await ZIM.getInstance()!.setConversationNotificationStatus(
      status,
      conversationID,
      conversationType,
    );
    return;
  }

  @override
  Future<void> updateConversationPinnedState({
    required bool isPinned,
    required String conversationID,
    required ZIMConversationType conversationType,
  }) async {
    await ZIM.getInstance()!.updateConversationPinnedState(
      isPinned,
      conversationID,
      conversationType,
    );
    return;
  }

  void _onConversationChanged(
    ZIM zim,
    List<ZIMConversationChangeInfo> convInfoList,
  ) {
    List<ConversationChangeInfoModel> listChangeInfoModelList = [];
    List<ConversationModel> infoUpdateModelList = [];
    for (final convInfo in convInfoList) {
      if (convInfo.action == ZIMConversationListChangeAction.added ||
          convInfo.action == ZIMConversationListChangeAction.deleted) {
        listChangeInfoModelList.add(
          ConversationChangeInfoModel(
            event:
                convInfo.action == ZIMConversationListChangeAction.added
                    ? ListChangeEvent.added
                    : ListChangeEvent.deleted,
            conversation: ConversationModel.fromConversation(
              conversation: convInfo.conversation!,
            ),
            communityID: '',
          ),
        );
      } else {
        infoUpdateModelList.add(
          ConversationModel.fromConversation(
            conversation: convInfo.conversation!,
          ),
        );
      }
    }
    if (listChangeInfoModelList.isNotEmpty) {
      for (final listener in conversationListChangedListeners) {
        listener(listChangeInfoModelList);
      }
    }
    if (infoUpdateModelList.isNotEmpty) {
      for (final listener in conversationInfoChangedListeners) {
        listener(infoUpdateModelList);
      }
    }
  }

  void _onConversationsAllDeleted(
    ZIM zim,
    ZIMConversationsAllDeletedInfo info,
  ) {
    for (final listener in conversationsAllDeletedListeners) {
      listener(info.count);
    }
  }
}
