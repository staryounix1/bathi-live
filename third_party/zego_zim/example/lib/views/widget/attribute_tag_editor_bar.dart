import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class AttributeTagEditorBar extends StatefulWidget {
  final String title;
  final Map<String, String> attributes;
  final double? fontSize;
  final void Function(
    Map<String, String> updatedAttributes,
    List<String> deletedKeys,
  )? onSubmit;

  const AttributeTagEditorBar({
    Key? key,
    required this.title,
    required this.attributes,
    this.fontSize,
    this.onSubmit,
  }) : super(key: key);

  @override
  State<AttributeTagEditorBar> createState() => _AttributeTagEditorBarState();
}

class _AttributeTagEditorBarState extends State<AttributeTagEditorBar> {
  late Map<String, String> _editedAttributes;
  final Set<String> _deletedKeys = {};
  final Set<String> _newlyAddedKeys = {};
  final Set<String> _changedKeys = {};
  bool _isDeleteMode = false;
  bool _isEdited = false;

  @override
  void initState() {
    super.initState();
    _editedAttributes = Map<String, String>.from(widget.attributes);
  }

  @override
  void didUpdateWidget(covariant AttributeTagEditorBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!mapEquals(oldWidget.attributes, widget.attributes)) {
      setState(() {
        _editedAttributes = Map<String, String>.from(widget.attributes);
        _deletedKeys.clear();
        _newlyAddedKeys.clear();
        _changedKeys.clear();
        _isDeleteMode = false;
        _isEdited = false;
      });
    }
  }

  void _enterDeleteMode() {
    setState(() {
      _isDeleteMode = !_isDeleteMode;
    });
  }

  void _addOrEditAttribute() async {
    String? key = '';
    String? value = '';
    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('添加或修改属性'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Key'),
                onChanged: (val) => key = val.trim(),
              ),
              TextField(
                decoration: const InputDecoration(labelText: 'Value'),
                onChanged: (val) => value = val.trim(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('确认'),
            ),
          ],
        );
      },
    );

    if (key != null && key!.isNotEmpty && value != null) {
      setState(() {
        final existedBefore = widget.attributes.containsKey(key);
        _editedAttributes[key!] = value!;
        _deletedKeys.remove(key);
        if (existedBefore) {
          _changedKeys.add(key!);
        } else {
          _newlyAddedKeys.add(key!);
        }
        _isEdited = true;
      });
    }
  }

  void _editValueOnly(String key, String currentValue) async {
    final controller = TextEditingController(text: currentValue);
    final newValue = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('修改 $key 的 Value'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Value'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (newValue != null && newValue != currentValue) {
      setState(() {
        _editedAttributes[key] = newValue;
        if (!widget.attributes.containsKey(key)) {
          _newlyAddedKeys.add(key);
        } else {
          _changedKeys.add(key);
        }
        _isEdited = true;
      });
    }
  }

  void _deleteKey(String key) {
    setState(() {
      _deletedKeys.add(key);
      _isEdited = true;
    });
  }

  void _cancelChanges() {
    setState(() {
      _editedAttributes = Map<String, String>.from(widget.attributes);
      _deletedKeys.clear();
      _newlyAddedKeys.clear();
      _changedKeys.clear();
      _isDeleteMode = false;
      _isEdited = false;
    });
  }

  void _submitChanges() {
    final updatedAttributes = <String, String>{};

    for (final key in {..._newlyAddedKeys, ..._changedKeys}) {
      if (_editedAttributes.containsKey(key)) {
        updatedAttributes[key] = _editedAttributes[key]!;
      }
    }

    for (final key in _deletedKeys) {
      _editedAttributes.remove(key);
    }

    widget.onSubmit?.call(updatedAttributes, _deletedKeys.toList());

    setState(() {
      _newlyAddedKeys.clear();
      _changedKeys.clear();
      _deletedKeys.clear();
      _isDeleteMode = false;
      _isEdited = false;
      _editedAttributes = Map<String, String>.from(_editedAttributes);
    });
  }

  @override
  Widget build(BuildContext context) {
    final visibleAttributes =
        _editedAttributes.keys.where((k) => !_deletedKeys.contains(k)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: widget.fontSize,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 30,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              ...visibleAttributes.map((key) {
                final val = _editedAttributes[key]!;
                final bgColor = _colorFromKey(key);
                final textColor = _getContrastingTextColor(bgColor);
                return Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: GestureDetector(
                    onTap:
                        _isDeleteMode ? null : () => _editValueOnly(key, val),
                    child: Chip(
                      label: Text(
                        '$key: $val',
                        style: TextStyle(color: textColor, fontSize: 12),
                      ),
                      visualDensity: VisualDensity.compact,
                      deleteIcon:
                          _isDeleteMode ? const Icon(Icons.close) : null,
                      onDeleted: _isDeleteMode ? () => _deleteKey(key) : null,
                      backgroundColor:
                          _isDeleteMode ? Colors.red.shade100 : bgColor,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                );
              }).toList(),
              if (!_isDeleteMode)
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  tooltip: '添加/编辑',
                  onPressed: _addOrEditAttribute,
                ),
              if (!_isEdited ||
                  !_newlyAddedKeys.any((k) => !_deletedKeys.contains(k)) &&
                      !_changedKeys.any((k) => !_deletedKeys.contains(k)))
                IconButton(
                  icon: Icon(
                    _isDeleteMode ? Icons.cancel : Icons.remove_circle_outline,
                    size: 18,
                  ),
                  tooltip: _isDeleteMode ? '退出删除' : '批量删除',
                  onPressed: _enterDeleteMode,
                ),
            ],
          ),
        ),
        if (_isEdited)
          Row(
            children: [
              const Spacer(),
              TextButton.icon(
                onPressed: _cancelChanges,
                icon: const Icon(Icons.cancel),
                label: const Text('取消'),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: _submitChanges,
                icon: const Icon(Icons.check_circle),
                label: const Text('提交'),
              ),
            ],
          ),
      ],
    );
  }

  Color _colorFromKey(String key) {
    final hash = key.hashCode;
    final r = (hash & 0xFF0000) >> 16;
    final g = (hash & 0x00FF00) >> 8;
    final b = (hash & 0x0000FF);
    return Color.fromARGB(
      255,
      200 + r % 55,
      200 + g % 55,
      200 + b % 55,
    ); // 保持亮色调
  }

  Color _getContrastingTextColor(Color bg) {
    final brightness = ThemeData.estimateBrightnessForColor(bg);
    return brightness == Brightness.dark ? Colors.white : Colors.black;
  }
}
