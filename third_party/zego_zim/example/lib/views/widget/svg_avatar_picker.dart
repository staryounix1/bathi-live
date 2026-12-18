import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/views/widget/svg_avatar.dart';

class SvgAvatarPicker extends StatefulWidget {
  final int avatarCount;
  final AvatarType avatarType;
  final void Function(String seed) onConfirmed;

  const SvgAvatarPicker({
    Key? key,
    this.avatarCount = 12,
    required this.avatarType,
    required this.onConfirmed,
  }) : super(key: key);

  @override
  State<SvgAvatarPicker> createState() => _SvgAvatarPickerState();
}

class _SvgAvatarPickerState extends State<SvgAvatarPicker> {
  late final List<String> _seeds;
  String? _selectedSeed;

  @override
  void initState() {
    super.initState();
    final random = Random();
    _seeds = List.generate(
      widget.avatarCount,
      (_) => random.nextInt(1 << 32).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Material(
        color: Colors.black54,
        child: Center(
          child: Container(
            width: min(size.width * 0.8, 360),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    itemCount: _seeds.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemBuilder: (context, index) {
                      final seed = _seeds[index];
                      final url =
                          '${SVGAvatarUtils.getSVGAvatarUrlPrefix(widget.avatarType)}$seed';
                      final isSelected = _selectedSeed == seed;
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedSeed = seed;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SvgPicture.network(url, fit: BoxFit.contain),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('取消'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _selectedSeed == null
                            ? null
                            : () {
                                widget.onConfirmed(_selectedSeed!);
                                Navigator.of(context).pop();
                              },
                        child: const Text('确认选择'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
