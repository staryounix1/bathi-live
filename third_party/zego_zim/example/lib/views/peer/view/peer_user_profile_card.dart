import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';

class PeerUserProfileCard extends StatelessWidget {
  final ZIMUserInfo userInfo;
  final ZIMFriendInfo? friendInfo;
  final String? conversationID;
  final EdgeInsetsGeometry margin;

  const PeerUserProfileCard({
    super.key,
    required this.userInfo,
    this.friendInfo,
    this.conversationID,
    this.margin = const EdgeInsets.symmetric(horizontal: 12),
  });

  @override
  Widget build(BuildContext context) {
    final latestUserInfo = friendInfo ?? userInfo;
    final displayName = formatPeerUserName(
      latestUserInfo,
      friendAlias: friendInfo?.friendAlias,
    );
    return Card(
      margin: margin,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SVGNetworkAvatar(
              avatarUrl: latestUserInfo.userAvatarUrl,
              displayName: displayName,
              type: AvatarType.user,
              size: 72,
            ),
            const SizedBox(height: 12),
            Text(displayName, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ProfileInfoRow(label: 'User ID', value: latestUserInfo.userID),
            ProfileInfoRow(label: 'User Name', value: latestUserInfo.userName),
            ProfileInfoRow(
              label: '个人资料',
              value: latestUserInfo.userExtendedData,
            ),
            ProfileInfoRow(label: '头像', value: latestUserInfo.userAvatarUrl),
            ProfileInfoRow(label: '用户类型', value: latestUserInfo.type.name),
            if (conversationID != null)
              ProfileInfoRow(label: 'Conversation ID', value: conversationID!),
            if (friendInfo != null) ...[
              ProfileInfoRow(label: '好友备注', value: friendInfo!.friendAlias),
              ProfileInfoRow(
                label: '好友属性',
                value: formatFriendAttributes(friendInfo!.friendAttributes),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ProfileInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const ProfileInfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(child: SelectableText(value.isEmpty ? '—' : value)),
        ],
      ),
    );
  }
}

String formatPeerUserName(ZIMUserInfo userInfo, {String? friendAlias}) {
  final userName =
      userInfo.userName.isNotEmpty ? userInfo.userName : userInfo.userID;
  if (friendAlias == null || friendAlias.isEmpty) return userName;
  return '$userName($friendAlias)';
}

String formatFriendAttributes(Map<String, String> attributes) {
  if (attributes.isEmpty) return '—';
  final entries =
      attributes.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
  return entries.map((entry) => '${entry.key}: ${entry.value}').join('\n');
}
