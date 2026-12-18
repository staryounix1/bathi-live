import 'dart:developer';

import 'package:faker/faker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/topics/items/dia_log_items/error_dia_log.dart';
import 'package:zego_zim_example/topics/menu/menu_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<StatefulWidget> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isUseToken = false;
  String _token = "";
  GlobalKey<FormState> loginKey = GlobalKey<FormState>();
  ZIMUserInfo userInfo = ZIMUserInfo()..userName = faker.animal.name();
  late TextEditingController _userNameTextFieldCv;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _userNameTextFieldCv = TextEditingController(text: userInfo.userName);
  }

  @override
  void dispose() {
    _userNameTextFieldCv.dispose();
    super.dispose();
  }

  showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, //点击遮罩不关闭对话框
      builder: (context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              CircularProgressIndicator(),
              Padding(
                padding: const EdgeInsets.only(top: 26.0),
                child: Text("loading..."),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white10,
        shadowColor: Colors.transparent,
      ),
      body: GestureDetector(
        onTap: (() {
          FocusScope.of(context).requestFocus(FocusNode());
        }),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(10),
          child: Column(
            children: [
              Row(
                children: <Widget>[
                  const SizedBox(width: 50),
                  Image.asset(
                    'lib/images/liaotian.png',
                    width: 100,
                    height: 100,
                  ),
                  const SizedBox(width: 30),
                  const Text(
                    'ZEGO IM',
                    textScaleFactor: 1.8,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 52),
                margin: EdgeInsets.fromLTRB(20, 0, 20, 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey, width: 0.25),
                  borderRadius: BorderRadius.circular((20.0)),
                ),
                child: TextField(
                  textInputAction: TextInputAction.done,
                  onChanged: (value) {
                    userInfo.userID = value;
                  },
                  onEditingComplete: () {
                    FocusScope.of(context).unfocus();
                  },
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 14,
                    ),
                    border: InputBorder.none,
                    labelText: 'User ID',
                  ),
                ),
              ),
              SizedBox(height: 20),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 52),
                margin: EdgeInsets.fromLTRB(20, 0, 20, 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey, width: 0.25),
                  borderRadius: BorderRadius.circular((20.0)),
                ),
                child: TextField(
                  controller: _userNameTextFieldCv,
                  textInputAction: TextInputAction.done,
                  onChanged: (value) {
                    userInfo.userName = value;
                  },
                  onEditingComplete: () {
                    //TODO:发送点击事件
                    FocusScope.of(context).unfocus();
                  },
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 14,
                    ),
                    border: InputBorder.none,
                    labelText: 'User Name',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: EdgeInsets.only(right: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('use token'),
                    Switch(
                      value: _isUseToken,
                      onChanged: (onChanged) {
                        setState(() {
                          _isUseToken = onChanged;
                        });
                      },
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: (() async {
                  if (_isUseToken) {
                    showDialog<bool>(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text("please input token"),
                          content: Container(
                            width: double.maxFinite,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: Colors.grey,
                                width: 0.25,
                              ),
                              //borderRadius: BorderRadius.circular((20.0)),
                            ),
                            child: TextField(
                              textInputAction: TextInputAction.done,
                              onChanged: (value) {
                                _token = value;
                              },
                              onEditingComplete: () {
                                FocusScope.of(context).unfocus();
                              },
                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.only(
                                  top: 0,
                                  left: 15,
                                  right: 15,
                                ),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          actions: <Widget>[
                            TextButton(
                              onPressed: (() {
                                login(_token);
                                Navigator.of(context).pop();
                              }),
                              child: const Text('OK'),
                            ),
                          ],
                        );
                      },
                    );
                  } else {
                    login("");
                  }
                }),
                child: const Text('login'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  login(String token) async {
    try {
      showLoadingDialog();
      ZIMLoginConfig config = ZIMLoginConfig();
      config.token = token;
      config.userName = userInfo.userName;
      await ZIM.getInstance()!.login(userInfo.userID, config);
      final selfUserInfo =
          await ZIMSDKService().getUserService().querySelfUserInfo();
      Navigator.of(context).pop;
      log('success');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userID', userInfo.userID);
      await prefs.setString('userName', selfUserInfo.userName);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: ((context) {
            return MenuPage();
          }),
        ),
        (route) => false,
      );
    } on PlatformException catch (onError) {
      Navigator.of(context).pop();
      await ErrorDiaLog.showFailedDialog(
        context,
        onError.code,
        onError.message!,
      );
    }
  }
}
