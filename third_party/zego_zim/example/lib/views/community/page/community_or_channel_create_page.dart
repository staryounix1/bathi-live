import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';
import 'package:zego_zim_example/views/widget/svg_avatar_picker.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/view_models/community/community_switcher_view_model.dart';

class CommunityOrChannelCreatePage extends ConsumerStatefulWidget {
  final void Function(
    String id,
    String name,
    String avatarUrl,
    String notice,
    ZIMCommunityJoinMode joinMode,
  )? onSubmit;
  final bool isChannel;

  const CommunityOrChannelCreatePage({
    required this.isChannel,
    this.onSubmit,
    super.key,
  });

  @override
  ConsumerState<CommunityOrChannelCreatePage> createState() =>
      _CommunityOrChannelCreatePageState();
}

class _CommunityOrChannelCreatePageState
    extends ConsumerState<CommunityOrChannelCreatePage> {
  final idController = TextEditingController();
  final nameController = TextEditingController();
  final noticeController = TextEditingController();
  bool canSubmit = false;
  late String addCommunityAvatarUrl = '';
  ZIMCommunityJoinMode _joinMode = ZIMCommunityJoinMode.any;

  @override
  void initState() {
    super.initState();

    nameController.addListener(() {
      setState(() {
        canSubmit = nameController.text.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    idController.dispose();
    nameController.dispose();
    noticeController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    final communityID = idController.text.trim();
    final communityName = nameController.text.trim();
    final communityNotice = noticeController.text.trim();

    widget.onSubmit?.call(
      communityID,
      communityName,
      addCommunityAvatarUrl,
      communityNotice,
      _joinMode,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isChannel ? '创建一个频道' : '创建一个社群'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: canSubmit ? _onSubmit : null,
            child: Text(
              '确认',
              style: TextStyle(color: canSubmit ? Colors.blue : Colors.grey),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            const SizedBox(height: 24),

            /// -----------------------------
            /// 头像选择区域
            /// -----------------------------
            Row(
              children: [
                Text(
                  widget.isChannel ? '频道头像' : '社群头像',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(width: 24),
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: ref.context,
                      barrierDismissible: true,
                      builder: (_) => SvgAvatarPicker(
                        avatarType: widget.isChannel
                            ? AvatarType.identicon
                            : AvatarType.group,
                        avatarCount: 16,
                        onConfirmed: (seed) {
                          setState(() {
                            addCommunityAvatarUrl = seed;
                          });
                        },
                      ),
                    );
                  },
                  child: addCommunityAvatarUrl.isNotEmpty
                      ? SizedBox(
                          width: 80,
                          height: 80,
                          child: SVGNetworkAvatar(
                            avatarUrl: addCommunityAvatarUrl,
                            displayName: '',
                            type: widget.isChannel
                                ? AvatarType.identicon
                                : AvatarType.group,
                          ),
                        )
                      : Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFE0E0E0),
                          ),
                          child: const Center(child: Text('点击添加')),
                        ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            /// -----------------------------
            /// 🆕 新增：社区 ID（可选）
            /// -----------------------------
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  widget.isChannel ? '频道 ID（可选）' : '社群 ID（可选）',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: TextField(
                    controller: idController,
                    maxLength: 64,
                    decoration: const InputDecoration(
                      hintText: '留空则系统自动生成',
                      counterText: '',
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            /// -----------------------------
            /// 名称输入框
            /// -----------------------------
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  widget.isChannel ? '频道名称' : '社群名称',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: TextField(
                    controller: nameController,
                    maxLength: 50,
                    decoration: const InputDecoration(
                      hintText: '请输入',
                      counterText: '',
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            /// -----------------------------
            /// 公告输入框
            /// -----------------------------
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isChannel ? '频道公告' : '社群公告',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: TextField(
                    controller: noticeController,
                    maxLines: 4,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      hintText: '请输入',
                      counterText: '',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            if (!widget.isChannel) ...[
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    '加入模式',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: DropdownButton<ZIMCommunityJoinMode>(
                      isExpanded: true,
                      value: _joinMode,
                      items: const [
                        DropdownMenuItem(
                          value: ZIMCommunityJoinMode.any,
                          child: Text('自由加入'),
                        ),
                        DropdownMenuItem(
                          value: ZIMCommunityJoinMode.auth,
                          child: Text('审核加入'),
                        ),
                        DropdownMenuItem(
                          value: ZIMCommunityJoinMode.forbid,
                          child: Text('禁止加入'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _joinMode = value;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
