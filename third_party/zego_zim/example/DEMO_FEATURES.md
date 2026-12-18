# ZIM Flutter Demo 功能总结

> 基于 `example/lib` 当前代码通读整理（阅读日期：2026-07-29，分支 `develop`）。
> 描述的是 **Demo 已实现/已接入的功能**，不等于 SDK 全量能力。

---

## 1. 工程概览

| 项 | 说明 |
| --- | --- |
| 入口 | `lib/main.dart` → `SplashPage` → （已登录）`MenuPage` / （未登录）`LoginPage` |
| 状态管理 | `flutter_riverpod`（新代码）+ `setState`/`provider`（旧代码） |
| 目标平台 | Android / iOS / macOS / Windows / Web（`example/` 下均有平台目录） |
| AppID 配置 | `lib/key_center/key_center.dart`（`appID` / `appSign`），另有 `key_center/04_token_plugin` 的 Token 生成插件（当前登录流程中被注释） |
| 主要第三方依赖 | `flutter_riverpod`、`tuple`、`emoji_picker_flutter`、`photo_view`、`video_player`、`video_thumbnail`、`file_picker`、`image_picker`、`flutter_slidable`、`window_manager`、`tray_manager`、`badges`、`random_avatar`、`flutter_svg`、`shared_preferences` |

### 代码存在「两代」实现并存

- **旧版（`lib/topics/`）**：直接在 Widget 里调 `ZIM.getInstance()!.xxx`，覆盖登录、会话列表、群列表、房间、旧版单聊/群聊页与旧版群设置页。
- **新版（`lib/services` + `lib/view_models` + `lib/views` + `lib/models`）**：MVVM 分层，是目前主推的实现，单聊/群聊/社群/会话列表/用户面板都走新版。
- `MenuPage` 是两代的汇合点：左侧会话列表用新版 `ConversationListView`，群列表 Tab 仍是旧版 `GroupList`，房间相关入口仍是旧版页面。

---

## 2. 架构分层（新版）

```
View (views/)  ──watch──>  ViewModel (view_models/, Riverpod Notifier)
                                │ 调用
                                ▼
                    Service 接口 (services/modules/*_service_interface.dart)
                                │ 实现
                 ┌──────────────┴──────────────┐
        sdk/ 真实 ZIM 实现              mock/ 假数据实现
```

- `ZIMSDKService`（`services/zim_sdk_service.dart`）是单例聚合入口，按模块暴露 `UserService / CommunityService / CommunityChannelService / MessageService / ConversationService / GroupService`。
- 每个 Service 接口自带 **监听器注册/反注册**（`addXxxListener` / `removeXxxListener`），ZIM 的全局回调在 Service 内被转成业务 Model 后分发给多个 VM，解决「ZIMEventHandler 只能挂一个回调」的问题。
- `mock/` 下有 `MockMessageService`、`MockCommunityService`、`MockCommunityChannelService`，用于 SDK 能力未就绪时切换假数据；**当前构造里全部接的是真实 SDK 实现**，切 mock 需改 `ZIMSDKService._internal()`。

---

## 3. 已支持的功能

### 3.1 初始化 / 登录

- `ZIM.create(ZIMAppConfig)`、`destroy()`（Splash 页在有缓存用户时先销毁再重建实例）。
- 登录：UserID + UserName 登录；可开关 **Token 登录**（弹窗手填 Token）；`ZIMLoginConfig`。
- 自动登录：`shared_preferences` 记住 `userID` / `userName`，Splash 页静默登录并跳首页，失败回落登录页。
- 登出：清缓存 + 返回登录页（左侧用户面板和旧版 Drawer 都有入口）。
- 连接状态：监听 `onConnectionStateChanged`，顶部显示断连/重连中图标，点击可手动重登。

### 3.2 用户

- 查询自己的资料 `querySelfUserInfo`、批量查询用户资料 `queryUsersInfo`（支持是否走服务端）。
- 修改昵称 `updateUserName`、修改头像 `updateUserAvatarUrl`（SVG 随机头像选择器 `svg_avatar_picker`）、修改扩展信息 `updateUserExtendedData`。
- 监听 `onUserInfoUpdated` 实时刷新自己的资料。
- 左侧用户面板（`UserInfoLeftPanelPage`）：资料展示与编辑、个人描述详情、会话管理入口、Logout。

### 3.3 会话（Conversation）

- 会话列表分页拉取 `queryConversationList`（支持 `marks` / `conversationTypes` / 仅未读过滤）、置顶列表 `queryConversationPinnedList`、单会话查询 `queryConversation`。
- 总未读数查询与实时更新（`onConversationTotalUnreadMessageCountUpdated`，底部 Tab 角标）。
- 左滑菜单（`flutter_slidable`）：**免打扰**、**置顶/取消置顶**、**删除会话**。
- 删除全部会话（可选是否同时删服务端）、清空全部未读数、单会话清未读。
- 会话草稿 `setConversationDraft`（进聊天页回填输入框）。
- 会话标记 `setConversationMark`。
- 已读回执：`sendConversationMessageReceiptRead`。
- 会话变更监听：`onConversationChanged` / 会话信息变更 / 全部会话被删除，列表本地排序维护（`ConversationSortInfoModel`）。
- 会话列表 cell 会把最后一条消息渲染成摘要，包括文本/媒体/合并/自定义/**Tips 消息**（成员加入、退出、角色变更等系统提示的文案拼装）与表态摘要。

### 3.4 消息

**发送**

- 文本、图片、视频、文件、音频（媒体走 `FilePickerUtils` 选文件，图片/视频会先解析宽高再发）。
- 自定义消息（`CustomMsgFactory` 随机生成，含 `subType` / `searchedContent`）。
- 信令消息（`ZIMCommandMessage`）——用于「正在输入」。
- 合并消息（`ZIMCombineMessage`）：多选消息 → 合并转发到指定会话，可自定义标题与摘要（默认自动生成摘要）。
- 发送进度：`onMessageAttached` 先占位上屏 + `onMediaUploadingProgress` 上传进度条；支持 **取消发送** `cancelSendingMessage`；失败可 **重发**（`isRetrySend`）。
- @ 能力：@ 单人（成员选择页，Tag 栏可删）、**@所有人**，`mentionedUserIDs` / `isMentionAll` / `extendedData` 里带展示名。
- 输入区：Emoji 面板、桌面端 Enter 发送 / Shift+Ctrl+Enter 换行、多行输入。

**接收 / 更新**

- `onMessageReceived`（统一回调）、`onMessageSentStatusChanged`、`onMessageRevokeReceived`、`onMessageReactionsChanged`、`onMessageEdited`。
- 「正在输入…」浮层：解析 typing 信令，多人聚合展示，带过期与去抖（3s 去抖 / 5s 过期）。
- 发送状态图标：发送中、失败（可点重发）、已送达/已读（`ZIMMessageReceiptStatus`）。

**消息操作（长按菜单）**

- 撤回消息、添加表态、移除自己所有表态、查询表态用户列表（分页）、编辑消息、多选。
- 编辑：文本消息编辑（含重新设置 @ 列表）、自定义消息编辑（`message` / `subType` / `searchedContent`）。
- 表态：`addMessageReaction` / `deleteMessageReaction` / `deleteMessageAllReactions` / `queryMessageReactionUserList`，气泡下方渲染表态条。

**历史与搜索**

- 历史消息分页 `queryHistoryMessage`（前翻 / 后翻，`ZIMMessageQueryMode.general`，每页 20）。
- 本地消息搜索 `searchLocalMessages`：关键词（空格分隔多个）、消息顺序升/降序、消息类型多选、子消息类型（1–200）、发送者 UserID 多选、时间范围，结果页可翻页。
- 合并消息详情 `queryCombineMessageDetail`（单独详情页展示子消息）。

**消息渲染**

- 文本 / 图片（`photo_view`，可缩放拖拽的大图页）/ 视频（`video_player` 全屏播放 + 缩略图）/ 文件（下载进度）/ 音频 / 合并 / 自定义 / 撤回占位 / Tips 系统提示。
- 媒体下载 `downloadMediaFile`（原图、大图、缩略图、首帧等 `ZIMMediaFileType`），带下载进度条。

### 3.5 群组（Group）

- 新版 `GroupService` 目前只接了：`queryGroupMemberList`（分页）、`queryGroupMembers`（按 ID 批量）。
- 群成员 VM 里另外实现了：设置成员角色、转让群主、邀请入群、踢人、禁言成员、拉取禁言成员列表。
- 旧版 `topics/` 中另有：创建群、加入群、退出群、群列表 `queryGroupList`、修改群名、修改群公告、清空聊天记录 `deleteAllMessage`、群设置页。
- 群聊页：@ 成员选择走群成员列表分页、草稿保存、进入清未读。

### 3.6 社群 / 频道（Community & Channel）

**社群**

- 创建、加入（可设免打扰）、退出、解散。
- 已加入社群列表分页 `queryCommunityList`、社群详情 `queryCommunityInfo`。
- 资料管理：改名、改头像、改公告、设置/删除社群扩展属性（KV 编辑器）。
- 成员：分页成员列表（全部 / 仅禁言）、按 ID 批量查询、邀请入群、踢出、设置成员角色、设置成员昵称、转让群主、单人/批量禁言（含时长）。
- 社群级免打扰 `setCommunityNotificationStatus`。
- 事件：社群列表变更、社群信息更新、成员加入/退出、成员信息更新。

**频道**

- 创建频道、解散频道、频道列表分页、频道详情批量查询。
- 频道资料：改名、改头像、改公告、扩展属性增删。
- 频道类型区分：默认 / 公开 / 私密。
- 频道禁言：未禁言 / 普通禁言（仅群主管理员可发言）/ 全员禁言 / 自定义禁言（按角色 + 时长）；频道成员禁言。
- 频道会话能力：免打扰、清未读、草稿、频道成员列表、频道内本地消息搜索。
- 频道会话 ID 规则：`communityID@channelID`（见 `makeRealConversationID`）。
- 事件：频道列表变更、频道信息变更、频道详情更新。

### 3.7 房间（Room，仅旧版）

- 创建房间 `createRoom`、加入房间 `joinRoom`、房间消息收发（`onReceiveRoomMessage`）、房间历史消息。

### 3.8 UI / 平台能力

- **响应式双栏**：宽屏（>600 且右栏 ≥600）左右分栏 + 可拖拽分隔条调整左栏宽度（360–600）；窄屏切回单栏 + Drawer，切换时安全清空右侧 Navigator。
- 自定义导航封装 `AppNavigator`（左右双 Navigator、`pushSmart`、弹窗 push）。
- 桌面端：`window_manager` 设定窗口尺寸与关闭拦截；`tray_manager` 托盘图标 + 显示窗口/退出菜单。
- 统一错误提示 `APIErrorDialog` / `ErrorDiaLog`，通用输入弹窗、多行输入弹窗、Toast、KV 属性编辑器、UserID Tag 输入栏。
- 离线推送点击后可带会话参数直达聊天页（`MenuPage(routeConv:)`）。

---

## 4. SDK 接口覆盖（Demo 实际调用到的）

**用户**：`login` `logout` `querySelfUserInfo` `queryUsersInfo` `updateUserName` `updateUserAvatarUrl` `updateUserExtendedData`

**会话**：`queryConversationList` `queryConversationPinnedList` `queryConversation` `queryConversationTotalUnreadMessageCount` `deleteConversation` `deleteAllConversations` `updateConversationPinnedState` `setConversationNotificationStatus` `clearConversationUnreadMessageCount` `clearConversationTotalUnreadMessageCount` `sendConversationMessageReceiptRead` `setConversationDraft` `setConversationMark`

**消息**：`sendMessage` `cancelSendingMessage` `downloadMediaFile` `queryHistoryMessage` `revokeMessage` `editMessage` `deleteAllMessage` `searchLocalMessages` `queryCombineMessageDetail` `addMessageReaction` `deleteMessageReaction` `deleteMessageAllReactions` `queryMessageReactionUserList`

**群组**：`createGroup` `joinGroup` `leaveGroup` `queryGroupList` `queryGroupMemberList` `queryGroupMemberInfo` `updateGroupNotice`

**社群/频道**：`createCommunity` `joinCommunity` `leaveCommunity` `dismissCommunity` `queryCommunityList` `queryCommunityInfo` `queryCommunityMemberList` `queryCommunityMembers` `inviteUsersIntoCommunity` `kickCommunityMembers` `updateCommunityMemberRole` `transferCommunityOwner` `muteCommunityMembers` `updateCommunityName` `updateCommunityAvatarUrl` `updateCommunityNotice` `setCommunityAttributes` `deleteCommunityAttributes` `setCommunityNotificationStatus` `createCommunityChannel` `dismissCommunityChannel` `queryCommunityChannelList` `queryCommunityChannelsInfo` `updateCommunityChannelName` `updateCommunityChannelAvatarUrl` `updateCommunityChannelNotice` `setCommunityChannelAttributes` `deleteCommunityChannelAttributes` `muteCommunityChannels`

**房间**：`createRoom` `joinRoom`

**回调**：`onConnectionStateChanged` `onUserInfoUpdated` `onMessageReceived` `onMessageSentStatusChanged` `onMessageRevokeReceived` `onMessageReactionsChanged` `onMessageEdited` `onConversationChanged` `onConversationTotalUnreadMessageCountUpdated` `onConversationsAllDeleted` `onCommunityListChanged` `onCommunityInfoUpdated` `onCommunityMemberListChanged` `onCommunityMemberInfoUpdated` `onCommunityChannelListChanged` `onCommunityChannelInfoUpdated` +（旧版）`onReceivePeerMessage` `onReceiveGroupMessage` `onReceiveRoomMessage` `onGroupNameUpdated` `onGroupNoticeUpdated`

---

## 5. 未完成 / 遗留（代码里明确的 TODO 与注释）

- **删除单条消息**：长按菜单有「删除消息」，`case 'delete'` 是空 TODO，Service 层也没有 delete 接口。
- **逐条转发**：多选栏里被注释掉，注释说明「待 SDK 支持批量发送消息后处理」。
- **消息回复（Reply）**：`onMessageRepliedInfoChanged` / `onMessageRepliedCountChanged` 已声明但是空实现，UI 无入口。
- **已读回执变更** `onMessageReceiptChanged`、**消息删除通知** `onMessageDeleted`、**广播消息** `onBroadcastMessageReceived`：均为空实现或被注释。
- 收到新消息时自动清未读在 `MessageListViewModel._onMessageReceived` 里还是 TODO（目前靠页面级 `onShowNewMessage` 触发）。
- 单聊/群聊页右上角「详情」按钮当前是空实现（单聊的 `PeerUserDetailPage` 跳转被注释）。
- 表态弹窗 `_showEmojiReactionPopup` 为 TODO 占位。
- Token 登录在 Splash 自动登录路径中被注释（`TokenPlugin.makeToken`），只有登录页手填 Token 可用。
- 社群成员头像/昵称在消息列表里的补全是临时方案（`_updateVMMessage` 里的 TODO）。
- mock Service 已写好但未启用；`RouteList` 只注册了 `login_page`，基本未使用。
- 旧版 `topics/` 与新版 `views/` 并存，群列表 Tab、房间功能仍依赖旧实现。
