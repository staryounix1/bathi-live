import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_change_info_model.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';

typedef OnConversationListChanged =
    void Function(List<ConversationChangeInfoModel> changedConvList);
typedef OnConversationInfoChanged =
    void Function(List<ConversationModel> changedConvInfoList);
typedef OnConversationsAllDeleted = void Function(int count);

abstract class IConversationService {
  final List<OnConversationListChanged> conversationListChangedListeners = [];
  final List<OnConversationInfoChanged> conversationInfoChangedListeners = [];
  final List<OnConversationsAllDeleted> conversationsAllDeletedListeners = [];

  Future<Tuple2<List<ConversationModel>, int>> queryConversationList({
    required int count,
    int? nextFlag,
    List<int>? marks,
    List<ZIMConversationType>? conversationTypes,
    bool? isOnlyUnreadConversation,
  });

  Future<Tuple2<List<ConversationModel>, int>> queryConversationPinnedList({
    required int count,
    int? nextFlag,
  });

  Future<ConversationModel> queryConversation({
    required String convID,
    required ZIMConversationType convType,
  });

  Future<int> queryConversationTotalUnreadMessageCount({
    List<int>? marks,
    List<ZIMConversationType>? conversationTypes,
  });

  Future<void> deleteConversation({
    required String conversationID,
    required ZIMConversationType conversationType,
    bool? isAlsoDeleteServerConversation,
  });

  Future<void> deleteAllConversations({bool? isAlsoDeleteServerConversation});

  Future<void> updateConversationPinnedState({
    required bool isPinned,
    required String conversationID,
    required ZIMConversationType conversationType,
  });

  Future<void> setConversationNotificationStatus({
    required ZIMConversationNotificationStatus status,
    required String conversationID,
    required ZIMConversationType conversationType,
  });

  Future<void> clearConversationUnreadMessageCount({
    required String conversationID,
    required ZIMConversationType conversationType,
  });

  Future<void> clearConversationTotalUnreadMessageCount();

  Future<void> sendConversationMessageReceiptRead({
    required String conversationID,
    required ZIMConversationType conversationType,
  });

  Future<void> setConversationDraft({
    required String draft,
    required String conversationID,
    required ZIMConversationType conversationType,
  });

  Future<void> setConversationMark({
    required int markType,
    required bool enable,
    required List<ZIMConversationBaseInfo> conversationInfos,
  });

  Future<void> setConversationMessageDestructDuration({
    required int duration,
    required String conversationID,
    required ZIMConversationType conversationType,
  });

  void addConversationListChangedListener(OnConversationListChanged listener) {
    conversationListChangedListeners.add(listener);
  }

  void removeConversationListChangedListener(
    OnConversationListChanged listener,
  ) {
    conversationListChangedListeners.remove(listener);
  }

  void addConversationInfoChangedListener(OnConversationInfoChanged listener) {
    conversationInfoChangedListeners.add(listener);
  }

  void removeConversationInfoChangedListener(
    OnConversationInfoChanged listener,
  ) {
    conversationInfoChangedListeners.remove(listener);
  }

  void addConversationsAllDeletedListener(OnConversationsAllDeleted listener) {
    conversationsAllDeletedListeners.add(listener);
  }

  void removeConversationsAllDeletedListener(
    OnConversationsAllDeleted listener,
  ) {
    conversationsAllDeletedListeners.remove(listener);
  }
}
