// 📁 lib/views/pages/community_home_page.dart
import 'package:date_format/date_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/views/community/page/community_channel_chat_page.dart';
import 'package:zego_zim_example/views/community/page/community_show_member_list_page.dart';
import 'package:zego_zim_example/views/community/view/community_show_full_info_view.dart';
import 'package:zego_zim_example/views/community/view/community_switcher_view.dart';
import 'package:zego_zim_example/views/community/page/community_or_channel_create_page.dart';
import 'package:zego_zim_example/views/community/page/community_join_page.dart';
import 'package:zego_zim_example/views/community/page/community_join_application_page.dart';
import 'package:zego_zim_example/views/community/page/community_self_application_page.dart';
import 'package:zego_zim_example/views/community/page/community_application_page.dart';
import 'package:zego_zim_example/view_models/community/community_switcher_view_model.dart';
import 'package:zego_zim_example/view_models/community/visitor_community_list_view_model.dart';
import 'package:zego_zim_example/view_models/conversation/channel_conversation_list_view_model.dart';
import 'package:zego_zim_example/views/widget/api_error_dialog.dart';

class CommunityHomePage extends ConsumerStatefulWidget {
  const CommunityHomePage({Key? key}) : super(key: key);

  @override
  ConsumerState<CommunityHomePage> createState() => _CommunityHomePageState();
}

class _CommunityHomePageState extends ConsumerState<CommunityHomePage> {
  String? currentSelectedCommunityID;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          // 左侧社群选择栏
          CommunitySwitcherView(
            menuAddItems: const [
              {"value": "create", "label": "创建社群"},
              {"value": "join", "label": "加入社群"},
              {"value": "enterAsVisitor", "label": "以游客身份进入"},
              {"value": "applyJoin", "label": "申请入群"},
              {"value": "selfApplications", "label": "我的入群申请"},
            ],
            onCommunitySelected: (communityID) {
              currentSelectedCommunityID = communityID;
            },
            onAddButtonSelected: ((value) {
              switch (value) {
                case 'create':
                  AppNavigator.push(
                    context,
                    CommunityOrChannelCreatePage(
                      isChannel: false,
                      onSubmit: (id, name, avatar, notice, joinMode) {
                        _onSubmitCreateCommunity(
                          ref,
                          id,
                          name,
                          avatar,
                          notice,
                          joinMode,
                        );
                      },
                    ),
                  );
                  break;

                case 'join':
                  AppNavigator.push(
                    context,
                    CommunityJoinPage(
                      onSubmit: (id) {
                        _onSubmitJoinCommunity(ref, id);
                      },
                    ),
                  );
                  break;

                case 'enterAsVisitor':
                  AppNavigator.push(
                    context,
                    CommunityJoinPage(
                      title: '以游客身份进入社群',
                      onSubmit: (id) {
                        _onSubmitEnterCommunityAsVisitor(ref, id);
                      },
                    ),
                  );
                  break;

                case 'applyJoin':
                  AppNavigator.push(
                    context,
                    CommunityJoinApplicationPage(
                      onSubmit: (id, wording) {
                        _onSubmitSendJoinApplication(ref, id, wording);
                      },
                    ),
                  );
                  break;

                case 'selfApplications':
                  AppNavigator.push(
                    context,
                    const CommunitySelfApplicationPage(),
                  );
                  break;
              }
            }),
          ),

          // 中间频道列表区域
          Expanded(
            child: CommunityShowFullInfoView(
              onTapEnterChannel: (conversation, communityID) {
                final convKey = ConversationKey(
                  conversation.conversationID,
                  conversation.conversationType,
                );
                AppNavigator.pushSmart(
                  context,
                  CommunityChannelChatPage(
                    conversationKey: convKey,
                    conversation: conversation,
                    title: conversation.conversationName,
                    communityID: communityID,
                  ),
                  toRight: true,
                );
                _handleSelectedConversation(convKey);
              },
              onTapShowMoreMember: (communityID) {
                AppNavigator.push(
                  context,
                  CommunityShowMemberListPage(communityID: communityID),
                );
              },
              onTapReviewApplications: (communityID) {
                AppNavigator.push(
                  context,
                  CommunityApplicationPage(communityID: communityID),
                );
              },
              onTapCreateChannel: () {
                AppNavigator.push(
                  context,
                  CommunityOrChannelCreatePage(
                    isChannel: true,
                    onSubmit: (id, name, avatar, notice, joinMode) {
                      _onSubmitCreateChannel(ref, id, name, avatar, notice);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _onSubmitCreateCommunity(
    WidgetRef ref,
    String id,
    String name,
    String avatarUrl,
    String notice,
    ZIMCommunityJoinMode joinMode,
  ) {
    final vm = ref.read(communitySwitcherViewModelProvider.notifier);
    vm.createCommunity(
      id,
      communityName: name,
      communityAvatarUrl: avatarUrl,
      communityNotice: notice,
      joinMode: joinMode,
    );
  }

  void _onSubmitJoinCommunity(WidgetRef ref, String id) {
    final vm = ref.read(communitySwitcherViewModelProvider.notifier);
    vm.joinCommunity(id);
  }

  /// 以游客身份进入：SDK 不会抛 onCommunityListChanged，
  /// 所以由 VisitorCommunityListViewModel 自己把它记进内存列表
  void _onSubmitEnterCommunityAsVisitor(WidgetRef ref, String id) {
    ref
        .read(visitorCommunityListProvider.notifier)
        .enterAsVisitor(id)
        .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
  }

  void _onSubmitSendJoinApplication(WidgetRef ref, String id, String wording) {
    final vm = ref.read(communitySwitcherViewModelProvider.notifier);
    vm
        .sendCommunityJoinApplication(id, wording: wording)
        .then((_) => APIErrorDialog.handleAPICallSuccess())
        .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
  }

  void _onSubmitCreateChannel(
    WidgetRef ref,
    String id,
    String name,
    String avatarUrl,
    String notice,
  ) {
    final vm = ref.read(
      channelConversationListViewModelProvider(
        currentSelectedCommunityID!,
      ).notifier,
    );
    vm
        .createCommunityChannel(
          communityID: currentSelectedCommunityID!,
          channelID: id,
          channelName: name,
          channelAvatarUrl: avatarUrl,
          channelNotice: notice,
        )
        .catchError((error) => APIErrorDialog.handleAPICallFailed(error));
  }

  void _handleSelectedConversation(ConversationKey convKey) {
    final vm = ref.read(
      channelConversationListViewModelProvider(
        currentSelectedCommunityID!,
      ).notifier,
    );
    vm.selectedConversation(conversationKey: convKey);
  }
}
