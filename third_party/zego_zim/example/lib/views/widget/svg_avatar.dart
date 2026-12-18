import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';

class SVGAvatarUtils {
  static String _getAvatarType(AvatarType type) {
    switch (type) {
      case AvatarType.user:
        return 'avataaars';
      case AvatarType.group:
        return 'icons';
      case AvatarType.identicon:
        return 'identicon';
      default:
        return '';
    }
  }

  static String getSVGAvatarUrlPrefix(AvatarType type) {
    return 'https://api.dicebear.com/9.x/${_getAvatarType(type)}/svg?seed=';
  }
}

class SVGNetworkAvatar extends StatelessWidget {
  //static const int USER = 0;
  //static const int GROUP = 1;

  final String avatarUrl; // 网络头像 URL
  final String displayName; // 用于生成 fallback 首字母
  final AvatarType type;
  final double size;
  final VoidCallback? onTap;

  SVGNetworkAvatar({
    Key? key,
    required this.avatarUrl,
    required this.displayName,
    required this.type,
    this.size = 40,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget avatarWidget;

    if (_isValidImageUrl(avatarUrl)) {
      // ✅ 情况 1：显示网络头像
      avatarWidget = CircleAvatar(
        radius: size / 2,
        backgroundImage: NetworkImage(avatarUrl),
      );
    } else if (avatarUrl.isNotEmpty) {
      // ✅ 情况 2：使用种子生成 SVG 头像
      //final svgUrl = 'https://avatars.dicebear.com/api/micah/$seed.svg';
      final svgUrl = '${SVGAvatarUtils.getSVGAvatarUrlPrefix(type)}$avatarUrl';
      avatarWidget = ClipOval(
        child: SvgPicture.network(
          svgUrl,
          width: size,
          height: size,
          placeholderBuilder: (context) => _buildInitialsFallback(),
          fit: BoxFit.cover,
        ),
      );
    } else {
      // ✅ 情况 3：默认字母头像
      avatarWidget = _buildInitialsFallback();
    }

    return GestureDetector(
      onTap: onTap, // 如果外部传入了回调，这里会被触发
      child: avatarWidget,
    );
  }

  Widget _buildInitialsFallback() {
    final initials = displayName.isNotEmpty
        ? displayName.characters.first.toUpperCase()
        : '?';
    final bgColor = _generateColorFromSeed(displayName);

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: bgColor,
      child: Text(
        initials,
        style: TextStyle(
          fontSize: size * 0.5,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // 🎨 用种子生成一个稳定的颜色
  Color _generateColorFromSeed(String input) {
    final hash = input.hashCode;
    final r = (hash & 0xFF0000) >> 16;
    final g = (hash & 0x00FF00) >> 8;
    final b = (hash & 0x0000FF);
    return Color.fromRGBO(r, g, b, 1.0);
  }

  // 🌐 判断是否为 URL 格式
  bool _isValidImageUrl(String input) {
    if (input.isEmpty) return false;
    final urlPattern = RegExp(
      r"^(https?:\/\/)?([\w-]+\.)+[\w-]+([\/\w\-._~:?#[\]@!$&'()*+,;=]*)?$",
    );
    return urlPattern.hasMatch(input);
  }

  /*String _getAvatarType() {
    switch (type) {
      case 0:
        return 'avataaars';
      case 1:
        return 'icons';
      default:
        return '';
    }
  }*/
}
