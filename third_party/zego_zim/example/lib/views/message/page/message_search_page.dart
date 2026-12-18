import 'package:flutter/material.dart';
import 'package:zego_zim/zego_zim.dart';

class MessageSearchPage extends StatefulWidget {
  final void Function(ZIMMessageSearchConfig config) onSearch;

  const MessageSearchPage({Key? key, required this.onSearch}) : super(key: key);

  @override
  State<MessageSearchPage> createState() => _MessageSearchPageState();
}

class _MessageSearchPageState extends State<MessageSearchPage> {
  // ---------------------
  // 状态字段
  // ---------------------
  String _keywords = '';
  ZIMMessageOrder _order = ZIMMessageOrder.descending;
  final int _count = 30;

  final List<ZIMMessageType> _messageTypes = [];
  final List<int> _subMessageTypes = [];
  final List<String> _senderUserIDs = [];

  DateTime? _startTime;
  DateTime? _endTime;
  bool _manualTimeInput = false;

  // ---------------------
  // 构建方法
  // ---------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('消息搜索'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildKeywordInput(),
            _buildOrderSelector(),
            _buildMessageTypeSelector(),
            _buildSubMessageTypeSelector(),
            _buildSenderIDSelector(),
            _buildTimeRangeSelector(),
            const SizedBox(height: 30),
            _buildSearchButton(),
          ],
        ),
      ),
    );
  }

  // ---------------------
  // 构建搜索配置
  // ---------------------
  ZIMMessageSearchConfig _buildSearchConfig() {
    final config = ZIMMessageSearchConfig();
    config.count = _count;
    config.order = _order;
    config.keywords =
        _keywords.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    config.messageTypes = _messageTypes;
    config.subMessageTypes = _subMessageTypes;
    config.senderUserIDs = _senderUserIDs;
    config.startTime = _startTime?.millisecondsSinceEpoch ?? 0;
    config.endTime = _endTime?.millisecondsSinceEpoch ?? 0;
    return config;
  }

  // ===========================================================
  // ✅ 以下是各个 UI 区块的封装
  // ===========================================================

  /// 1️⃣ 关键词输入框
  Widget _buildKeywordInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '关键词（多个以空格分隔）',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: const InputDecoration(
            hintText: '输入关键词，例如：Hello 世界',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _keywords = v),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  /// 2️⃣ 升降序下拉框
  Widget _buildOrderSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('消息顺序', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButton<ZIMMessageOrder>(
          isExpanded: true,
          value: _order,
          items: const [
            DropdownMenuItem(
              value: ZIMMessageOrder.descending,
              child: Text('降序（新消息在前）'),
            ),
            DropdownMenuItem(
              value: ZIMMessageOrder.ascending,
              child: Text('升序（旧消息在前）'),
            ),
          ],
          onChanged: (v) => setState(() => _order = v!),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  /// 3️⃣ 消息类型选择（标签样式可多选）
  Widget _buildMessageTypeSelector() {
    final messageTypeMap = {
      ZIMMessageType.text: '文本',
      ZIMMessageType.image: '图片',
      ZIMMessageType.video: '视频',
      ZIMMessageType.audio: '语音',
      ZIMMessageType.file: '文件',
      ZIMMessageType.combine: '合并',
      ZIMMessageType.custom: '自定义',
      ZIMMessageType.multiple: '组合',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('消息类型（可多选）', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: messageTypeMap.entries.map((entry) {
            final isSelected = _messageTypes.contains(entry.key);
            return FilterChip(
              label: Text(entry.value),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _messageTypes.add(entry.key);
                  } else {
                    _messageTypes.remove(entry.key);
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  /// 4️⃣ 子类型输入框（支持多个数字）
  /// 子消息类型输入框（支持多个，用空格或逗号分隔）
  Widget _buildSubMessageTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '子消息类型（1–200，可多个，用空格或逗号分隔）',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: const InputDecoration(
            hintText: '例如：1 2 3 或 10,20,30',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.text,
          onChanged: (text) {
            final list = text
                .split(RegExp(r'[ ,，]+')) // 支持空格、英文逗号、中文逗号
                .map((e) => int.tryParse(e))
                .whereType<int>()
                .where((v) => v >= 1 && v <= 200)
                .toList();
            setState(() {
              _subMessageTypes
                ..clear()
                ..addAll(list);
            });
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }
  /*Widget _buildSubMessageTypeSelector() {
    final controller = TextEditingController(
      text: _subMessageTypes.join(' '),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('子消息类型（1 - 200，可多个）',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.text,
          decoration: const InputDecoration(
            hintText: '示例：1 2 3',
            border: OutlineInputBorder(),
          ),
          onChanged: (text) {
            final list = text
                .split(RegExp(r'\s+'))
                .map((e) => int.tryParse(e))
                .whereType<int>()
                .where((v) => v >= 1 && v <= 200)
                .toList();
            setState(() {
              _subMessageTypes
                ..clear()
                ..addAll(list);
            });
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }*/

  /// 5️⃣ 发送者 ID（多个，用空格或逗号分隔）
  Widget _buildSenderIDSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '发送者 UserID（可多个，用空格或逗号分隔）',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: const InputDecoration(
            hintText: '如：user_a user_b user_c',
            border: OutlineInputBorder(),
          ),
          onChanged: (text) {
            final list = text
                .split(RegExp(r'[ ,，]+')) // 支持空格、逗号、中文逗号
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList();
            setState(() {
              _senderUserIDs
                ..clear()
                ..addAll(list);
            });
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  /// 6️⃣ 时间范围选择（日期或时间戳）
  Widget _buildTimeRangeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('时间范围（可选）', style: TextStyle(fontWeight: FontWeight.bold)),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: !_manualTimeInput
                    ? () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _startTime ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) setState(() => _startTime = picked);
                      }
                    : null,
                child: Text(
                  _startTime == null
                      ? '开始时间（可选）'
                      : _manualTimeInput
                          ? '${_startTime!.millisecondsSinceEpoch}'
                          : _startTime!.toString().split(' ').first,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: !_manualTimeInput
                    ? () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _endTime ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) setState(() => _endTime = picked);
                      }
                    : null,
                child: Text(
                  _endTime == null
                      ? '结束时间（可选）'
                      : _manualTimeInput
                          ? '${_endTime!.millisecondsSinceEpoch}'
                          : _endTime!.toString().split(' ').first,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              icon: const Icon(Icons.swap_horiz, size: 18),
              label: Text(_manualTimeInput ? '切换为日期选择' : '手动输入时间戳'),
              onPressed: () {
                setState(() {
                  _manualTimeInput = !_manualTimeInput;
                });
              },
            ),
          ],
        ),
        if (_manualTimeInput)
          Column(
            children: [
              TextField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '开始时间戳（毫秒）',
                  hintText: '如 1730877600000',
                ),
                onChanged: (v) {
                  final ts = int.tryParse(v);
                  if (ts != null) {
                    setState(
                      () =>
                          _startTime = DateTime.fromMillisecondsSinceEpoch(ts),
                    );
                  }
                },
              ),
              const SizedBox(height: 8),
              TextField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '结束时间戳（毫秒）',
                  hintText: '如 1730890000000',
                ),
                onChanged: (v) {
                  final ts = int.tryParse(v);
                  if (ts != null) {
                    setState(
                      () => _endTime = DateTime.fromMillisecondsSinceEpoch(ts),
                    );
                  }
                },
              ),
            ],
          ),
        const SizedBox(height: 20),
      ],
    );
  }

  /// 7️⃣ 搜索按钮
  Widget _buildSearchButton() {
    return Center(
      child: ElevatedButton.icon(
        icon: const Icon(Icons.search),
        label: const Text('开始搜索'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
        ),
        onPressed: () {
          final config = _buildSearchConfig();
          widget.onSearch(config);
        },
      ),
    );
  }
}
