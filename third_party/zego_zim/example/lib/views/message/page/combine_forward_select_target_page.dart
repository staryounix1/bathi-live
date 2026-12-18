import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tuple/tuple.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/view_models/conversation/conversation_list_view_model_interface.dart';
import 'package:zego_zim_example/view_models/conversation/main_conversation_list_view_model.dart';
import 'package:zego_zim_example/view_models/conversation/channel_conversation_list_view_model.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';

class CombineForwardSelectTargetPage extends ConsumerStatefulWidget {
  /// ✅ 修改为三参数回调
  final void Function(ConversationModel selected, String title, String summary)
      onSelected;
  final String? communityID;

  const CombineForwardSelectTargetPage({
    super.key,
    required this.onSelected,
    this.communityID,
  });

  @override
  ConsumerState<CombineForwardSelectTargetPage> createState() =>
      _CombineForwardSelectTargetPageState();
}

class _CombineForwardSelectTargetPageState
    extends ConsumerState<CombineForwardSelectTargetPage> {
  String _searchQuery = '';
  String _title = '';
  String _summary = '';

  final ScrollController _scrollController = ScrollController();
  bool _hasTriggeredLoadMore = false;

  late ConversationListViewModel vm;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll > maxScroll - 300 && !_hasTriggeredLoadMore) {
      _hasTriggeredLoadMore = true;
      // TODO: 加载更多会话
      /*ref.read(conversationListProvider.notifier).loadMore().then((_) {
        Future.delayed(const Duration(milliseconds: 500), () {
          _hasTriggeredLoadMore = false;
        });
      });*/
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    vm = widget.communityID != null && widget.communityID!.isNotEmpty
        ? ref.read(
            channelConversationListViewModelProvider(
              widget.communityID!,
            ).notifier,
          )
        : ref.read(mainConversationListViewModelProvider.notifier);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SizedBox(
        width: 400,
        height: 600,
        child: Column(
          children: [
            _buildHeader(),
            const Divider(height: 1),
            _buildTextFields(),
            Expanded(
              child: FutureBuilder<Tuple2<List<ConversationModel>, int>>(
                future: vm.queryConversationList(
                  count: 20,
                  nextFlag: 0,
                ), // 一次性加载
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('加载失败：${snapshot.error}'));
                  }

                  final allList = snapshot.data?.item1 ?? [];
                  final filteredList = _searchQuery.isEmpty
                      ? allList
                      : allList
                          .where(
                            (conv) => conv.conversationName
                                .toLowerCase()
                                .contains(_searchQuery.toLowerCase()),
                          )
                          .toList();

                  if (filteredList.isEmpty) {
                    return const Center(
                      child: Text('暂无会话', style: TextStyle(color: Colors.grey)),
                    );
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final conv = filteredList[index];
                      return ListTile(
                        leading: SVGNetworkAvatar(
                          avatarUrl: conv.conversationAvatarUrl,
                          displayName: conv.conversationName,
                          type: AvatarType.group,
                        ),
                        title: Text(conv.conversationName),
                        onTap: () {
                          Navigator.of(context).pop();
                          widget.onSelected(conv, _title, _summary);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ✅ 顶部搜索栏
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: [
          const Text(
            '合并转发',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Expanded(
            flex: 3,
            child: TextField(
              decoration: const InputDecoration(
                hintText: '搜索',
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  /// ✅ 新增标题与概要输入框
  Widget _buildTextFields() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          TextField(
            decoration: const InputDecoration(
              labelText: '标题',
              hintText: '请输入转发标题',
              isDense: true,
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => _title = value,
          ),
          const SizedBox(height: 10),
          TextField(
            maxLines: 4,
            minLines: 2,
            decoration: const InputDecoration(
              labelText: '概要',
              hintText: '不填的情况下将会使用选中的消息内容作为概要',
              isDense: true,
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => _summary = value,
          ),
        ],
      ),
    );
  }
}
