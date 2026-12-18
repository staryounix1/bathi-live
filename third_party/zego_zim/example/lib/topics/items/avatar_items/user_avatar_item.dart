import 'package:flutter/material.dart';
import 'package:random_avatar/random_avatar.dart';

class UserAvatarItem extends StatefulWidget {
  final String? seed; // 初始种子
  final String? url; // 网络图片
  final double size;
  final Function(String selectedSeed)? onSelected;

  const UserAvatarItem({
    Key? key,
    this.seed,
    this.url,
    this.size = 55,
    this.onSelected,
  }) : super(key: key);

  @override
  _UserAvatarItemState createState() => _UserAvatarItemState();
}

class _UserAvatarItemState extends State<UserAvatarItem> {
  late String _selectedSeed;
  late List<String> _seeds;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    _selectedSeed = widget.seed ??
        (widget.url == null ? "default_avatar" : ""); // seed 为空且 url 为空时赋默认值
  }

  @override
  void didUpdateWidget(covariant UserAvatarItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 父组件传入的 seed 变化时更新 _selectedSeed
    if (widget.seed != null && widget.seed != _selectedSeed) {
      setState(() {
        _selectedSeed = widget.seed!;
      });
    }
  }

  void _toggleOverlay() {
    if (widget.onSelected == null) return;
    _seeds = List.generate(
      20,
      (index) => "avatar_${DateTime.now().millisecondsSinceEpoch}_$index",
    );
    if (_overlayEntry == null) {
      _showOverlay();
    } else {
      _removeOverlay();
    }
  }

  void _showOverlay() {
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context)?.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    Offset offset = renderBox.localToGlobal(Offset.zero);
    Size size = renderBox.size;

    return OverlayEntry(
      builder: (context) => GestureDetector(
        onTap: _removeOverlay, // 点击外部关闭
        behavior: HitTestBehavior.translucent,
        child: Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              Positioned(
                left: offset.dx,
                top: offset.dy + size.height + 5,
                width: 300,
                child: Material(
                  color: Colors.white,
                  elevation: 4,
                  borderRadius: BorderRadius.circular(8),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: _seeds.length,
                    itemBuilder: (context, index) {
                      final seed = _seeds[index];
                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedSeed = seed);
                          widget.onSelected?.call(seed);
                          _removeOverlay();
                        },
                        child: RandomAvatar(
                          seed,
                          trBackground: false,
                          height: 50,
                          width: 50,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget avatarChild;
    if (widget.url != null && widget.url!.isNotEmpty) {
      avatarChild = Image.network(
        widget.url!,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.cover,
      );
    } else {
      avatarChild = RandomAvatar(
        _selectedSeed,
        trBackground: false,
        height: widget.size,
        width: widget.size,
      );
    }

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggleOverlay,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: avatarChild,
          ),
        ),
      ),
    );
  }
}
