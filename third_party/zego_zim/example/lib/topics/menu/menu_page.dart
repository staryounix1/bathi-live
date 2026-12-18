import 'dart:developer';

import 'package:badges/badges.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/providers/app_navigator.dart';
import 'package:zego_zim_example/topics/login/user_model.dart';
import 'package:zego_zim_example/topics/menu/items/group_list.dart';
import 'package:zego_zim_example/topics/menu/pop_button_menu/create_group_page.dart';
import 'package:zego_zim_example/topics/menu/pop_button_menu/create_peer_page.dart';
import 'package:zego_zim_example/topics/menu/pop_button_menu/create_room_page.dart';
import 'package:zego_zim_example/topics/menu/pop_button_menu/join_group_page.dart';
import 'package:zego_zim_example/topics/menu/pop_button_menu/join_room_page.dart';
import 'package:zego_zim_example/topics/menu/pop_button_menu/pop_button_menu.dart';
import 'package:zego_zim_example/theme/app_theme.dart';
import 'package:zego_zim_example/views/community/page/community_home_page.dart';
import 'package:zego_zim_example/views/community/page/community_channel_chat_page.dart';

import 'package:zego_zim_example/views/conversation/view/conversation_list_view.dart';
import 'package:zego_zim_example/views/friend/page/friend_list_page.dart';
import 'package:zego_zim_example/views/peer/page/peer_user_chat_page.dart';
import 'package:zego_zim_example/views/group/page/group_chat_page.dart';
import 'package:zego_zim_example/views/user/page/user_info_left_panel_page.dart';

import '../login/login_page.dart';

final RouteObserver<PageRoute> chatRouteObserver = RouteObserver<PageRoute>();

class MenuPage extends StatefulWidget {
  final Tuple2<String, ZIMConversationType>? routeConv;

  const MenuPage({super.key, this.routeConv});

  @override
  State<StatefulWidget> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  int _selectedIndex = 0;
  int _totalUnreadMsg = 0;
  bool _isDisconnected = false;
  bool _isConnecting = false;
  String _recentAppBarTitle = 'ZEGO IM';
  double _leftPanelWidth = 360; // 初始宽度
  final double _minLeftPanelWidth = 360;
  final double _maxLeftPanelWidth = 600;
  final double _minRightPanelWidth = 600;
  final double _userPanelWidth = 220;
  final double _dividerWidth = 6;

  // 用于主内容区域的独立 Navigator
  final GlobalKey<NavigatorState> mainNavigatorKey =
      GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> chatNavigatorKey =
      GlobalKey<NavigatorState>();

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 0) {
        _recentAppBarTitle = "Chat";
      } else if (index == 1) {
        _recentAppBarTitle = "Friend";
      } else if (index == 2) {
        _recentAppBarTitle = "Group List";
      } else if (index == 3) {
        _recentAppBarTitle = "Community";
      }
    });
  }

  void _onConversationTapped(
    ConversationModel conv,
    bool isNeedPreferQueryMsg,
  ) {
    final title =
        conv.conversationAlias.isNotEmpty
            ? conv.conversationAlias
            : conv.conversationName.isNotEmpty
            ? conv.conversationName
            : conv.conversationID;
    final conversationKey = conv.getConversationKey();

    final Widget chatPage;
    switch (conv.conversationType) {
      case ZIMConversationType.peer:
        chatPage = PeerUserChatPage(
          conversation: conv,
          conversationKey: conversationKey,
          title: title,
          isPreferQueryFromServer: isNeedPreferQueryMsg,
        );
        break;
      case ZIMConversationType.communityChannel:
        chatPage = CommunityChannelChatPage(
          conversation: conv,
          conversationKey: conversationKey,
          communityID: conv.relatedID,
          title: title,
        );
        break;
      default:
        chatPage = GroupChatPage(
          conversation: conv,
          conversationKey: conversationKey,
          groupID: conv.conversationID,
          title: title,
        );
        break;
    }
    AppNavigator.pushSmart(context, chatPage, toRight: true);
  }

  Widget? _converList;
  Widget? _friendList;
  GroupList? _groupList;

  Widget? recentItem() {
    switch (_selectedIndex) {
      case 0:
        _converList ??= ConversationListView(
          onTap: (conv) => _onConversationTapped(conv, false),
        );
        return _converList;
      case 1:
        _friendList ??= FriendListPage(onChat: _onFriendChatTapped);
        return _friendList;
      case 2:
        _groupList ??= GroupList();
        return _groupList;
      case 3:
        return const CommunityHomePage();
      default:
        return Container();
    }
  }

  void _onFriendChatTapped(ZIMFriendInfo friendInfo) {
    final conversation = ConversationModel.fromUserInfo(
      userInfo: friendInfo,
    ).copyWith(conversationAlias: friendInfo.friendAlias);
    _onConversationTapped(conversation, true);
  }

  bool get isShowBadge {
    return _totalUnreadMsg > 0;
  }

  void _jumpToConvMessagePage(
    String convID,
    ZIMConversationType convType,
  ) async {
    final ret = await ZIM.getInstance()!.queryConversation(convID, convType);
    _onConversationTapped(
      ConversationModel.fromConversation(conversation: ret.conversation),
      true,
    );
  }

  @override
  void initState() {
    super.initState();
    AppNavigator.register(
      leftKey: mainNavigatorKey,
      rightKey: chatNavigatorKey,
      onRightPageChanged: _handleRightPageChanged,
    );
    ZIMConversationTotalUnreadMessageCountQueryConfig config =
        ZIMConversationTotalUnreadMessageCountQueryConfig();
    ZIM
        .getInstance()!
        .queryConversationTotalUnreadMessageCount(config)
        .then((ZIMConversationTotalUnreadMessageCountQueriedResult result) {
          setState(() {
            _totalUnreadMsg = result.unreadMessageCount;
          });
        })
        .catchError((onError) {});
    registerZIMEvent();

    // 若有指定跳转页面（例如从离线推送点击进入），则直接进行一次跳转
    if (widget.routeConv != null) {
      _jumpToConvMessagePage(widget.routeConv!.item1, widget.routeConv!.item2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalWidth = MediaQuery.sizeOf(context).width;
    final isWideScreen = totalWidth >= AppNavigator.desktopBreakpoint;
    final maxLeftPanelWidth =
        isWideScreen
            ? (totalWidth -
                    _userPanelWidth -
                    _dividerWidth -
                    _minRightPanelWidth)
                .clamp(_minLeftPanelWidth, _maxLeftPanelWidth)
            : _maxLeftPanelWidth;
    final effectiveLeftPanelWidth = _leftPanelWidth.clamp(
      _minLeftPanelWidth,
      maxLeftPanelWidth,
    );

    Widget leftSideBuilder(BuildContext leftContext) {
      final isDesktop = AppNavigator.isWideScreen(leftContext);
      return Scaffold(
        appBar: AppBar(
          title: LayoutBuilder(
            builder: (context, constraints) {
              return SizedBox(
                height: kToolbarHeight, // 明确高度
                width: constraints.maxWidth, // 宽度由 AppBar 提供
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // 居中标题
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          _recentAppBarTitle,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ),
                    // 左侧状态图标
                    Positioned(
                      left: 0,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_isDisconnected)
                            IconButton(
                              icon: const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                              ),
                              onPressed: () async {
                                if (_isConnecting == true) return;
                                setState(() {
                                  _isConnecting = true;
                                  _isDisconnected = false;
                                });
                                try {
                                  await ZIM.getInstance()!.login(
                                    UserModel.shared().userInfo!.userID,
                                    ZIMLoginConfig(),
                                  );
                                  setState(() {
                                    _isConnecting = false;
                                    _isDisconnected = false;
                                  });
                                } on PlatformException catch (error) {
                                  setState(() {
                                    _isConnecting = false;
                                    _isDisconnected = true;
                                  });
                                  log(error.code.toString() + error.message!);
                                }
                              },
                            ),
                          if (_isConnecting)
                            Container(
                              width: 20,
                              height: 20,
                              margin: const EdgeInsets.only(left: 8),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2.0,
                                color: Colors.grey,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          backgroundColor: AppPalette.surface,
          actions: [
            if (_selectedIndex == 0 || _selectedIndex == 2)
              MenuRightPopButton(
                selectedIndex: _selectedIndex,
                onMenuSelected: (value) {
                  Widget? toPage;
                  switch (value) {
                    case 'createPeer':
                      toPage = CreatePeerPage();
                      break;
                    case 'createRoom':
                      toPage = CreateRoomPage();
                      break;
                    case 'joinRoom':
                      toPage = JoinRoomPage();
                      break;
                    case 'createGroup':
                      toPage = CreateGroupPage();
                      break;
                    case 'joinGroup':
                      toPage = JoinGroupPage();
                      break;
                    default:
                      break;
                  }
                  if (toPage != null) {
                    AppNavigator.push(context, toPage);
                  }
                },
              ),
          ],
        ),
        drawer:
            isDesktop
                ? null
                : UserInfoLeftPanelPage(
                  isDrawer: true,
                  onLogout: () async {
                    UserModel.release();
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setString('userID', '');
                    await prefs.setString('userName', '');
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: ((context) {
                          return LoginPage();
                        }),
                      ),
                      (route) => false,
                    );
                    AppNavigator.clearRightPageKey();
                  },
                ),
        body: recentItem() ?? const ColoredBox(color: AppPalette.surface),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Badge(
                showBadge: _totalUnreadMsg > 0,
                badgeContent: Text(
                  '$_totalUnreadMsg',
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
                child: const Icon(Icons.message),
              ),
              label: 'Message',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Friend',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.group),
              label: 'Group',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.people_alt_outlined),
              label: 'Community',
            ),
          ],
        ),
      );
    }

    final leftNavigator = Navigator(
      key: mainNavigatorKey,
      onGenerateInitialRoutes:
          (_, __) => [
            MaterialPageRoute(
              builder: (_) => Builder(builder: leftSideBuilder),
            ),
          ],
    );
    final rightNavigator = Navigator(
      key: chatNavigatorKey,
      observers: [chatRouteObserver, AppNavigator.rightObserver],
      onGenerateInitialRoutes:
          (_, __) => [
            MaterialPageRoute(
              builder: (_) => const ColoredBox(color: AppPalette.surface),
            ),
          ],
    );

    late final Widget bodyContent;

    if (isWideScreen) {
      bodyContent = Scaffold(
        body: Row(
          children: [
            if (isWideScreen)
              UserInfoLeftPanelPage(
                onLogout: () async {
                  UserModel.release();
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('userID', '');
                  await prefs.setString('userName', '');
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: ((context) {
                        return LoginPage();
                      }),
                    ),
                    (route) => false,
                  );
                  AppNavigator.clearRightPageKey();
                },
              ),
            ConstrainedBox(
              constraints: BoxConstraints(minWidth: _minLeftPanelWidth),
              child: SizedBox(
                width: effectiveLeftPanelWidth,
                child: leftNavigator,
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragUpdate: (details) {
                setState(() {
                  _leftPanelWidth += details.delta.dx;
                  if (_leftPanelWidth < _minLeftPanelWidth) {
                    _leftPanelWidth = _minLeftPanelWidth;
                  } else if (_leftPanelWidth > maxLeftPanelWidth) {
                    _leftPanelWidth = maxLeftPanelWidth;
                  }
                });
              },
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeColumn,
                child: Container(width: 6, color: AppPalette.divider),
              ),
            ),
            Expanded(
              flex: 3,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: _minRightPanelWidth),
                child: rightNavigator,
              ),
            ),
          ],
        ),
      );
    } else {
      // 两个 Navigator 始终挂载。压窄窗口时仅切换可见面板，当前聊天页、
      // 输入草稿和滚动位置都不会因为响应式布局变化而销毁。
      bodyContent = IndexedStack(
        index: AppNavigator.hasRightPage ? 1 : 0,
        children: [leftNavigator, rightNavigator],
      );
    }

    final canPopRoot =
        !AppNavigator.hasRightPage &&
        !(mainNavigatorKey.currentState?.canPop() ?? false);
    return PopScope(
      canPop: canPopRoot,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleSystemBack();
        }
      },
      child: bodyContent,
    );
  }

  void _handleRightPageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<bool> _handleSystemBack() async {
    if (AppNavigator.hasRightPage &&
        (chatNavigatorKey.currentState?.canPop() ?? false)) {
      chatNavigatorKey.currentState!.pop();
      return false;
    }
    if (mainNavigatorKey.currentState?.canPop() ?? false) {
      mainNavigatorKey.currentState!.pop();
      return false;
    }
    return true;
  }

  @override
  void dispose() {
    AppNavigator.unregister(leftKey: mainNavigatorKey);
    super.dispose();
  }

  registerZIMEvent() {
    ZIMEventHandler.onConversationTotalUnreadMessageCountUpdated = (
      zim,
      totalUnreadMessageCount,
    ) {
      setState(() {
        _totalUnreadMsg = totalUnreadMessageCount;
      });
    };

    ZIMEventHandler.onConnectionStateChanged = (
      zim,
      state,
      event,
      extendedData,
    ) {
      switch (state) {
        case ZIMConnectionState.connected:
          setState(() {
            _isConnecting = false;
            _isDisconnected = false;
          });
          break;
        case ZIMConnectionState.connecting:
          setState(() {
            _isConnecting = true;
            _isDisconnected = false;
          });
          break;
        case ZIMConnectionState.disconnected:
          setState(() {
            _isDisconnected = true;
            _isConnecting = false;
          });
          break;
        case ZIMConnectionState.reconnecting:
          setState(() {
            _isDisconnected = false;
            _isConnecting = true;
          });
          break;
      }
    };
  }
}
