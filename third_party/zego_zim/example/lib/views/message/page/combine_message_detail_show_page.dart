import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/conversation/conversation_model.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/view_models/message/message_list_view_model.dart';
import 'package:zego_zim_example/views/message/view/combine_message_detail_view.dart';
import 'package:zego_zim_example/views/message/view/message_list_view.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

class CombineMessageDetailShowPage extends ConsumerStatefulWidget {
  final MessageModel combineMessage;
  final Future<Map<String, UserInfoModel>> Function(Set<String>)?
      onGetUsersInfo;

  const CombineMessageDetailShowPage({
    super.key,
    required this.combineMessage,
    this.onGetUsersInfo,
  });

  @override
  ConsumerState<CombineMessageDetailShowPage> createState() =>
      _CombineMessageDetailShowPageState();
}

class _CombineMessageDetailShowPageState
    extends ConsumerState<CombineMessageDetailShowPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final zimCbMsg = widget.combineMessage.zimMessage as ZIMCombineMessage;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(zimCbMsg.title),
        leading: BackButton(),
      ),
      body: CombineMessageDetailView(
        combineMessage: widget.combineMessage,
        onGetUsersInfo: widget.onGetUsersInfo,
      ),
    );
  }
}
