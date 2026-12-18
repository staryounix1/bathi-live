import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';

import '../../items/avatar_items/user_avatar_item.dart';
import '../../login/login_page.dart';

class Left_drawer extends StatefulWidget {
  const Left_drawer({Key? key}) : super(key: key);

  @override
  State<Left_drawer> createState() => _Left_drawerState();
}

class _Left_drawerState extends State<Left_drawer> {
  UserInfoModel? _userInfo;

  @override
  void initState() {
    super.initState();
    _loadSelfUserInfo();
  }

  void _loadSelfUserInfo() async {
    try {
      final userInfo =
          await ZIMSDKService().getUserService().querySelfUserInfo();
      setState(() {
        _userInfo = userInfo;
      });
    } catch (e) {
      print("获取用户信息失败: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 60.0),
              child: Row(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: UserAvatarItem(
                      seed:
                          (_userInfo != null &&
                                  _userInfo!.userAvatarUrl.isNotEmpty)
                              ? _userInfo!.userAvatarUrl
                              : "default_avatar", // 默认头像种子
                      size: 40.0,
                      onSelected: (String newSeed) async {
                        try {
                          await ZIMSDKService()
                              .getUserService()
                              .updateUserAvatarUrl(userAvatarUrl: newSeed);
                          setState(() {
                            if (_userInfo != null) {
                              _userInfo = _userInfo!.copyWith(
                                userAvatarUrl: newSeed,
                              );
                            }
                          });
                        } catch (e) {
                          print("更新头像失败: $e");
                        }
                      },
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userInfo?.userName ?? '',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(_userInfo?.userID ?? ''),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                children: <Widget>[
                  ListTile(
                    leading: const Icon(Icons.arrow_back),
                    title: const Text('logout'),
                    onTap: () async {
                      try {
                        await ZIMSDKService().getUserService().logout();
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('userID', '');
                        await prefs.setString('userName', '');
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: ((context) {
                              return LoginPage();
                            }),
                          ),
                          (route) => false,
                        );
                      } on PlatformException catch (onError) {
                        log('log out error');
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------

class LeftPanel extends StatefulWidget {
  const LeftPanel({Key? key}) : super(key: key);

  @override
  State<LeftPanel> createState() => _LeftPanelState();
}

class _LeftPanelState extends State<LeftPanel> {
  UserInfoModel? _userInfo;

  @override
  void initState() {
    super.initState();
    _loadSelfUserInfo();
  }

  void _loadSelfUserInfo() async {
    try {
      final userInfo =
          await ZIMSDKService().getUserService().querySelfUserInfo();
      setState(() {
        _userInfo = userInfo;
      });
    } catch (e) {
      print("获取用户信息失败: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Color.fromARGB(255, 245, 248, 255),
      child: Container(
        width: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 50.0),
              child: Row(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: UserAvatarItem(
                      seed:
                          (_userInfo != null &&
                                  _userInfo!.userAvatarUrl.isNotEmpty)
                              ? _userInfo!.userAvatarUrl
                              : "default_avatar", // 默认头像种子
                      size: 40.0,
                      onSelected: (String newSeed) async {
                        try {
                          await ZIMSDKService()
                              .getUserService()
                              .updateUserAvatarUrl(userAvatarUrl: newSeed);
                          setState(() {
                            if (_userInfo != null) {
                              _userInfo = _userInfo!.copyWith(
                                userAvatarUrl: newSeed,
                              );
                            }
                          });
                        } catch (e) {
                          print("更新头像失败: $e");
                        }
                      },
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userInfo?.userName ?? '',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(_userInfo?.userID ?? ''),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                children: <Widget>[
                  ListTile(
                    leading: const Icon(Icons.arrow_back),
                    title: const Text('logout'),
                    onTap: () async {
                      try {
                        await ZIMSDKService().getUserService().logout();
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('userID', '');
                        await prefs.setString('userName', '');
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: ((context) {
                              return LoginPage();
                            }),
                          ),
                          (route) => false,
                        );
                      } on PlatformException catch (onError) {
                        log('log out error');
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
