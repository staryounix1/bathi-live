import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CommunityJoinApplicationPage extends ConsumerStatefulWidget {
  final void Function(String id, String wording)? onSubmit;
  const CommunityJoinApplicationPage({this.onSubmit, super.key});

  @override
  ConsumerState<CommunityJoinApplicationPage> createState() =>
      _CommunityJoinApplicationPageState();
}

class _CommunityJoinApplicationPageState
    extends ConsumerState<CommunityJoinApplicationPage> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _wordingController = TextEditingController();

  bool get canSubmit => _idController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _idController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _wordingController.dispose();
    super.dispose();
  }

  void _onConfirm() {
    final id = _idController.text.trim();
    final wording = _wordingController.text.trim();
    widget.onSubmit?.call(id, wording);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('申请加入社群'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: canSubmit ? _onConfirm : null,
            child: Text(
              '发送申请',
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _idController,
              decoration: const InputDecoration(
                labelText: '输入社群ID',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _wordingController,
              decoration: const InputDecoration(
                labelText: '申请附言（可选，审核加入时展示）',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '提示：目标社群的加入模式为「审核加入」时，直接加入会失败，可通过发送申请等待管理员审批。',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
