import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class ExpandableAttributeCard extends StatefulWidget {
  final Map<String, String> attributes;
  final String title;
  final void Function(
    Map<String, String> updatedAttributes,
    List<String> deletedKeys,
  )?
  onSubmit;

  const ExpandableAttributeCard({
    super.key,
    required this.attributes,
    required this.title,
    this.onSubmit,
  });

  @override
  State<ExpandableAttributeCard> createState() =>
      _ExpandableAttributeCardState();
}

class _ExpandableAttributeCardState extends State<ExpandableAttributeCard> {
  bool expanded = false;
  bool isEditing = false;
  bool isDeleting = false;
  late Map<String, String> originalAttributes;
  late Map<String, String> editedAttributes;
  Set<String> deletedKeys = {};
  Set<String> newlyAddedKeys = {}; // 仅本次新增的 key

  @override
  void initState() {
    super.initState();
    originalAttributes = Map<String, String>.from(widget.attributes);
    editedAttributes = Map<String, String>.from(widget.attributes);
  }

  @override
  void didUpdateWidget(covariant ExpandableAttributeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!mapEquals(widget.attributes, oldWidget.attributes)) {
      setState(() {
        originalAttributes = Map<String, String>.from(widget.attributes);
        editedAttributes = Map<String, String>.from(widget.attributes);
        deletedKeys.clear();
        newlyAddedKeys.clear();
      });
    }
  }

  void _startEditMode() {
    setState(() {
      expanded = true;
    });
    setState(() {
      isEditing = true;
      isDeleting = false;
      // expanded = true; // 设置或删除时强制展开
    });
  }

  void _startDeleteMode() {
    setState(() {
      expanded = true;
    });
    setState(() {
      isDeleting = true;
      isEditing = false;
      // expanded = true; // 设置或删除时强制展开
    });
  }

  void _cancelEditOrDelete() {
    setState(() {
      isEditing = false;
      isDeleting = false;
      editedAttributes = Map<String, String>.from(originalAttributes);
      deletedKeys.clear();
      newlyAddedKeys.clear();
    });
  }

  void _submitChanges() {
    final updatedAttributes = <String, String>{};
    for (var key in editedAttributes.keys) {
      if (deletedKeys.contains(key)) continue;
      final newValue = editedAttributes[key]!;
      final oldValue = originalAttributes[key];
      if (oldValue == null || newValue != oldValue) {
        updatedAttributes[key] = newValue;
      }
    }

    for (final key in deletedKeys) {
      editedAttributes.remove(key);
    }

    widget.onSubmit?.call(updatedAttributes, deletedKeys.toList());

    setState(() {
      isEditing = false;
      isDeleting = false;
      originalAttributes = Map<String, String>.from(editedAttributes);
      deletedKeys.clear();
      newlyAddedKeys.clear();
    });
  }

  void _deleteAttribute(String key) {
    setState(() {
      deletedKeys.add(key);
    });
  }

  void _addAttribute() {
    setState(() {
      String newKey = '';
      int i = 1;
      while (newKey.isEmpty || editedAttributes.containsKey(newKey)) {
        newKey = 'key$i';
        i++;
      }
      editedAttributes[newKey] = '';
      newlyAddedKeys.add(newKey);
    });
  }

  void _updateValue(String key, String value) {
    setState(() {
      editedAttributes[key] = value;
    });
  }

  void _updateNewKey(String oldKey, String newKey) {
    if (oldKey == newKey ||
        newKey.isEmpty ||
        editedAttributes.containsKey(newKey)) {
      return;
    }
    setState(() {
      final value = editedAttributes[oldKey]!;
      editedAttributes.remove(oldKey);
      editedAttributes[newKey] = value;
      newlyAddedKeys.remove(oldKey);
      newlyAddedKeys.add(newKey);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title),
            const SizedBox(height: 4),
            if (expanded && !isEditing && !isDeleting)
              Row(
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('设置'),
                    onPressed: () {
                      _startEditMode();
                      setState(() {
                        editedAttributes = Map<String, String>.from(
                          originalAttributes,
                        );
                      });
                    },
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text('删除'),
                    onPressed: () {
                      _startDeleteMode();
                      setState(() {
                        editedAttributes = Map<String, String>.from(
                          originalAttributes,
                        );
                        deletedKeys.clear();
                      });
                    },
                  ),
                ],
              ),
          ],
        ),
        initiallyExpanded: expanded,
        onExpansionChanged: (value) {
          setState(() {
            expanded = value;
            if (!value && (isEditing || isDeleting)) {
              // 折叠时退出编辑/删除模式并回滚数据
              isEditing = false;
              isDeleting = false;
              editedAttributes = Map<String, String>.from(originalAttributes);
              deletedKeys.clear();
              newlyAddedKeys.clear();
            }
          });
        },
        children: [
          for (var entry in editedAttributes.entries)
            if (!deletedKeys.contains(entry.key))
              isEditing || isDeleting
                  ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isEditing && newlyAddedKeys.contains(entry.key))
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              initialValue: entry.key,
                              decoration: const InputDecoration(
                                labelText: 'Key',
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 8,
                                ),
                              ),
                              onChanged:
                                  (value) => _updateNewKey(entry.key, value),
                            ),
                          )
                        else
                          Expanded(flex: 2, child: Text(entry.key)),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 4,
                          child:
                              isEditing
                                  ? TextFormField(
                                    initialValue: entry.value,
                                    decoration: const InputDecoration(
                                      labelText: 'Value',
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                    ),
                                    onChanged:
                                        (value) =>
                                            _updateValue(entry.key, value),
                                  )
                                  : Text(entry.value),
                        ),
                        const SizedBox(width: 8),
                        if (isDeleting)
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              size: 18,
                              color: Colors.redAccent,
                            ),
                            tooltip: 'Delete',
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _deleteAttribute(entry.key),
                          ),
                      ],
                    ),
                  )
                  : Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 2.0,
                    ),
                    child: Row(
                      children: [
                        Expanded(child: Text('${entry.key}: ${entry.value}')),
                        if (isDeleting)
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              size: 18,
                              color: Colors.redAccent,
                            ),
                            tooltip: 'Delete',
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => _deleteAttribute(entry.key),
                          ),
                      ],
                    ),
                  ),
          if (isEditing)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _addAttribute,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('添加属性'),
                style: TextButton.styleFrom(foregroundColor: Colors.blue),
              ),
            ),
          if (isEditing || isDeleting)
            Padding(
              padding: const EdgeInsets.only(right: 12, bottom: 12, top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: _cancelEditOrDelete,
                    icon: const Icon(Icons.cancel, size: 18),
                    label: const Text('取消'),
                    style: TextButton.styleFrom(foregroundColor: Colors.grey),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: _submitChanges,
                    icon: const Icon(Icons.check_circle, size: 18),
                    label: const Text('提交'),
                    style: TextButton.styleFrom(foregroundColor: Colors.green),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
