import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim_example/view_models/community/community_switcher_view_model.dart';

class CommunityJoinPage extends ConsumerStatefulWidget {
  final void Function(String id)? onSubmit;

  /// 页面标题。以游客身份进入也复用这个页面 —— 同样是输入一个社群 ID
  final String title;

  const CommunityJoinPage({this.onSubmit, this.title = '加入一个社群', super.key});

  @override
  ConsumerState<CommunityJoinPage> createState() => _CommunityJoinPageState();
}

class _CommunityJoinPageState extends ConsumerState<CommunityJoinPage> {
  final TextEditingController _idController = TextEditingController();

  bool get canSubmit => _idController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _idController.addListener(() {
      setState(() {
        //canSubmit = _idController.text.trim().isNotEmpty;
      }); // 刷新确认按钮状态
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  void _onConfirm() {
    final id = _idController.text.trim();
    widget.onSubmit?.call(id);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: canSubmit ? _onConfirm : null,
            child: Text(
              '确认',
              style: TextStyle(
                color: canSubmit ? Colors.blue : Colors.grey,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          controller: _idController,
          decoration: const InputDecoration(
            labelText: '输入社群ID',
            border: OutlineInputBorder(),
          ),
        ),
      ),
    );
  }
}
