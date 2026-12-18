import 'dart:math';
import 'package:flutter/services.dart';
import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';
import 'package:zego_zim_example/models/message/message_model.dart';
import 'package:zego_zim_example/services/modules/message_service_interface.dart';
import 'package:zego_zim_example/models/user/user_info_model.dart';

class MockMessageService extends IMessageService {
  static final MockMessageService _instance = MockMessageService._internal();
  factory MockMessageService() => _instance;
  static int generatedMsgSeq = 1;
  static int generatedOrderKey = 1;
  MockMessageService._internal() {
    // TODO: 初始化监听回调
  }

  static int getNewMsgSeq() {
    return generatedMsgSeq++;
  }

  static int getCurrentMsgSeq() {
    return generatedMsgSeq;
  }

  static int getNewOrderKey() {
    return generatedOrderKey++;
  }

  static int generate10DigitRandomInt() {
    final random = Random();
    const min = 10000000; // 10 位最小数
    const max = 99999999;

    return min + random.nextInt(max - min);
  }

  final List<MessageModel> _fakeMessageList = [
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(message: '你好呀哈哈哈')
            ..timestamp = DateTime.now().millisecondsSinceEpoch - 1000 * 5 * 61
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp1'
            ..direction = ZIMMessageDirection.send
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey()
            ..reactions = [
              ZIMMessageReaction(
                reactionType: '😄',
                conversationID: '123',
                conversationType: ZIMConversationType.group,
                messageID: generate10DigitRandomInt(),
                messageSeq: getCurrentMsgSeq(),
                totalCount: 1,
                isSelfIncluded: false,
                userList: [ZIMMessageReactionUserInfo(userID: 'lzp2')],
                sumCount: 0,
              ),
            ],
      senderUserName: '虾滑 1 号',
      senderUserAvatarUrl: 'abc',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(message: '啊，你是谁呢？？')
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp2'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 2 号',
      senderUserAvatarUrl: 'def',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(message: '啊，你是谁呢？？')
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp2'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 2 号',
      senderUserAvatarUrl: 'def',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(message: '啊，你是谁呢？？')
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp2'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 2 号',
      senderUserAvatarUrl: 'def',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(message: '啊，你是谁呢？？')
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp2'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 2 号',
      senderUserAvatarUrl: 'def',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(message: '啊，你是谁呢？？')
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp2'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 2 号',
      senderUserAvatarUrl: 'def',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(message: '啊，你是谁呢？？')
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp2'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 2 号',
      senderUserAvatarUrl: 'def',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(message: '啊，你是谁呢？？')
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp2'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 2 号',
      senderUserAvatarUrl: 'def',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(message: '啊，你是谁呢？？')
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp2'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 2 号',
      senderUserAvatarUrl: 'def',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(
              message:
                  '啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？啊，你是谁呢？？',
            )
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp2'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 2 号',
      senderUserAvatarUrl: 'def',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(
              message:
                  '测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度测试最大文本气泡框长度！！',
            )
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp1'
            ..direction = ZIMMessageDirection.send
            ..sentStatus = ZIMMessageSentStatus.success
            ..receiptStatus = ZIMMessageReceiptStatus.processing
            ..orderKey = getNewOrderKey()
            ..reactions = [
              ZIMMessageReaction(
                reactionType: '👍🏻',
                conversationID: '123',
                conversationType: ZIMConversationType.group,
                messageID: generate10DigitRandomInt(),
                messageSeq: getCurrentMsgSeq(),
                totalCount: 7,
                isSelfIncluded: true,
                userList: [
                  ZIMMessageReactionUserInfo(userID: '虾滑 1 号'),
                  ZIMMessageReactionUserInfo(userID: '虾滑 2 号'),
                  ZIMMessageReactionUserInfo(userID: '虾滑 3 号'),
                  ZIMMessageReactionUserInfo(userID: '虾滑 4 号'),
                  ZIMMessageReactionUserInfo(userID: '虾滑 5 号'),
                  ZIMMessageReactionUserInfo(userID: '虾滑 6 号'),
                  ZIMMessageReactionUserInfo(userID: '虾滑 7 号'),
                ],
                sumCount: 0,
              ),
              ZIMMessageReaction(
                reactionType: '😄',
                conversationID: '123',
                conversationType: ZIMConversationType.group,
                messageID: generate10DigitRandomInt(),
                messageSeq: getCurrentMsgSeq(),
                totalCount: 9,
                isSelfIncluded: true,
                userList: [
                  ZIMMessageReactionUserInfo(userID: 'lzp1'),
                  ZIMMessageReactionUserInfo(userID: 'lzp2'),
                  ZIMMessageReactionUserInfo(userID: 'lzp3'),
                  ZIMMessageReactionUserInfo(userID: 'lzp4'),
                  ZIMMessageReactionUserInfo(userID: 'lzp5'),
                  ZIMMessageReactionUserInfo(userID: 'lzp6'),
                  ZIMMessageReactionUserInfo(userID: 'lzp7'),
                  ZIMMessageReactionUserInfo(userID: 'lzp8'),
                  ZIMMessageReactionUserInfo(userID: 'lzp9'),
                ],
                sumCount: 0,
              ),
              ZIMMessageReaction(
                reactionType: '🤔',
                conversationID: '123',
                conversationType: ZIMConversationType.group,
                messageID: generate10DigitRandomInt(),
                messageSeq: getCurrentMsgSeq(),
                totalCount: 2,
                isSelfIncluded: true,
                userList: [
                  ZIMMessageReactionUserInfo(userID: 'lzp1'),
                  ZIMMessageReactionUserInfo(userID: 'lzp2'),
                ],
                sumCount: 0,
              ),
            ],
      senderUserName: '虾滑 1 号',
      senderUserAvatarUrl: 'abc',
    ),
    MessageModel(
      type: MessageType.revoke,
      zimMessage:
          ZIMRevokeMessage(
              revokeType: ZIMRevokeType.twoWay,
              revokeTimestamp: DateTime.now().millisecondsSinceEpoch,
              operatedUserID: 'lzp1',
              originalTextMessageContent: '你爹是我',
              originalMessageType: ZIMMessageType.text,
              revokeExtendedData: 'revoke-msg-ext-data',
              revokeStatus: ZIMMessageRevokeStatus.selfRevoke,
            )
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp1'
            ..direction = ZIMMessageDirection.send
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 1 号',
      senderUserAvatarUrl: 'abc',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(message: '信号很差')
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = 0
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = 0
            ..senderUserID = 'lzp1'
            ..direction = ZIMMessageDirection.send
            ..sentStatus = ZIMMessageSentStatus.sending
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 1 号',
      senderUserAvatarUrl: 'abc',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(message: '我是你爹')
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = 0
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = 0
            ..senderUserID = 'lzp1'
            ..direction = ZIMMessageDirection.send
            ..sentStatus = ZIMMessageSentStatus.failed
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 1 号',
      senderUserAvatarUrl: 'abc',
    ),
    MessageModel(
      type: MessageType.audio,
      zimMessage:
          ZIMAudioMessage('aaa', audioDuration: 10)
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = 0
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = 0
            ..senderUserID = 'lzp1'
            ..direction = ZIMMessageDirection.send
            ..sentStatus = ZIMMessageSentStatus.failed
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 1 号',
      senderUserAvatarUrl: 'abc',
    ),
    MessageModel(
      type: MessageType.image,
      zimMessage:
          ZIMImageMessage(
              '',
              thumbnailDownloadUrl:
                  'https://access-zfpxy-global-dual.coolzcloud.com/zim/file_access?AppId=291905050&Cluster=smbeta&Uid=4bcc66dd-fb8a-49Ng5mylu003-8b84-d8a9f1113e2&Type=simple',
              largeImageDownloadUrl:
                  'https://access-zfpxy-global-dual.coolzcloud.com/zim/file_access?AppId=291905050&Cluster=smbeta&Uid=4bcc66dd-fb8a-49Ng5mylu003-8b84-d8a9f1113e2&Type=larger',
              originalImageWidth: 800,
              originalImageHeight: 600,
              largeImageWidth: 800,
              largeImageHeight: 600,
              thumbnailWidth: 264,
              thumbnailHeight: 198,
            )
            ..fileDownloadUrl =
                'https://access-zfpxy-global-dual.coolzcloud.com/zim/file_access?AppId=291905050&Cluster=smbeta&Uid=4bcc66dd-fb8a-49Ng5mylu003-8b84-d8a9f1113e2&Type='
            ..fileSize = 1920000
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp2'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 2 号',
      senderUserAvatarUrl: 'def',
      downloadOriginalFileSize: (1920000 / 4).toInt(),
      downloadLargeImageSize: (1920000 / 2).toInt(),
      totalLargeImageSize: 1920000,
    ),
    MessageModel(
      type: MessageType.video,
      zimMessage:
          ZIMVideoMessage(
              '',
              videoDuration: 300,
              videoFirstFrameDownloadUrl:
                  'https://access-zfpxy-global-dual.coolzcloud.com/zim/file_access?AppId=291905050&Cluster=smbeta&Uid=24f801a6-13bbRe-418b-9664-3f7a0c3407f&Type=simple',
              videoFirstFrameWidth: 264,
              videoFirstFrameHeight: 198,
            )
            ..fileDownloadUrl =
                'ttps://access-zfpxy-global-dual.coolzcloud.com/zim/file_access?AppId=291905050&Cluster=smbeta&Uid=24f801a6-13bbRe-418b-9664-3f7a0c3407f&Type='
            ..fileSize = 1920000
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp2'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey()
            ..reactions = [
              ZIMMessageReaction(
                reactionType: '🤔',
                conversationID: '123',
                conversationType: ZIMConversationType.group,
                messageID: generate10DigitRandomInt(),
                messageSeq: getCurrentMsgSeq(),
                totalCount: 2,
                isSelfIncluded: true,
                userList: [
                  ZIMMessageReactionUserInfo(userID: 'lzp1'),
                  ZIMMessageReactionUserInfo(userID: 'lzp2'),
                ],
                sumCount: 0,
              ),
            ],
      senderUserName: '虾滑 2 号',
      senderUserAvatarUrl: 'def',
    ),
    MessageModel(
      type: MessageType.image,
      zimMessage:
          ZIMImageMessage('')
            ..fileDownloadUrl =
                'https://access-zfpxy-global-dual.coolzcloud.com/zim/file_access?AppId=291905050&Cluster=smbeta&Uid=61d1dcea-6548-fRHwxOIXx0lQDYCP451e-942e-c8e83fbcabf&Type='
            ..fileSize = 1920000
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp1'
            ..direction = ZIMMessageDirection.send
            ..sentStatus = ZIMMessageSentStatus.sending
            ..orderKey = getNewOrderKey()
            ..originalImageWidth = 800
            ..originalImageHeight = 1421,
      senderUserName: '虾滑 1 号',
      senderUserAvatarUrl: 'abc',
      uploadSize: 420000,
    ),
    MessageModel(
      type: MessageType.combine,
      zimMessage:
          ZIMCombineMessage(
              title: '合并消息',
              summary:
                  '[{\"n\": \"虾滑 4 号\", \"t\": \"???测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度\"},'
                  '{\"n\": \"虾滑 4 号\", \"t\": \"[图片]\"},'
                  '{\"n\": \"虾滑 4 号\", \"t\": \"[视频]\"},'
                  '{\"n\": \"虾滑 4 号\", \"t\": \"[文件]\"},'
                  '{\"n\": \"虾滑 4 号\", \"t\": \"你好\"},'
                  '{\"n\": \"虾滑 4 号\", \"t\": \"1234567891011121131415\"}]',
              messageList: [],
            )
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp3'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey()
            ..reactions = [
              ZIMMessageReaction(
                reactionType: '👍🏻',
                conversationID: '123',
                conversationType: ZIMConversationType.group,
                messageID: generate10DigitRandomInt(),
                messageSeq: getCurrentMsgSeq(),
                totalCount: 7,
                isSelfIncluded: true,
                userList: [
                  ZIMMessageReactionUserInfo(userID: 'lzp1'),
                  ZIMMessageReactionUserInfo(userID: 'lzp2'),
                  ZIMMessageReactionUserInfo(userID: 'lzp3'),
                  ZIMMessageReactionUserInfo(userID: 'lzp4'),
                  ZIMMessageReactionUserInfo(userID: 'lzp5'),
                  ZIMMessageReactionUserInfo(userID: 'lzp6'),
                  ZIMMessageReactionUserInfo(userID: 'lzp7'),
                ],
                sumCount: 0,
              ),
              ZIMMessageReaction(
                reactionType: '😄',
                conversationID: '123',
                conversationType: ZIMConversationType.group,
                messageID: generate10DigitRandomInt(),
                messageSeq: getCurrentMsgSeq(),
                totalCount: 5,
                isSelfIncluded: true,
                userList: [
                  ZIMMessageReactionUserInfo(userID: 'lzp1'),
                  ZIMMessageReactionUserInfo(userID: 'lzp2'),
                  ZIMMessageReactionUserInfo(userID: 'lzp3'),
                  ZIMMessageReactionUserInfo(userID: 'lzp4'),
                  ZIMMessageReactionUserInfo(userID: 'lzp5'),
                ],
                sumCount: 0,
              ),
              ZIMMessageReaction(
                reactionType: '🤔',
                conversationID: '123',
                conversationType: ZIMConversationType.group,
                messageID: generate10DigitRandomInt(),
                messageSeq: getCurrentMsgSeq(),
                totalCount: 2,
                isSelfIncluded: true,
                userList: [
                  ZIMMessageReactionUserInfo(userID: 'lzp1'),
                  ZIMMessageReactionUserInfo(userID: 'lzp2'),
                ],
                sumCount: 0,
              ),
            ],
      senderUserName: '虾滑 3 号',
      senderUserAvatarUrl: 'ghi',
    ),
  ];

  final List<MessageModel> _fakeCombineMsgDetailList = [
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(
              message:
                  '???测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度测试最大超过长度',
            )
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = 0
            ..senderUserID = 'lzp4'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 4 号',
      senderUserAvatarUrl: 'xyz',
    ),
    MessageModel(
      type: MessageType.image,
      zimMessage:
          ZIMImageMessage('')
            ..fileDownloadUrl =
                'https://access-zfpxy-global-dual.coolzcloud.com/zim/file_access?AppId=291905050&Cluster=smbeta&Uid=cc42235c-8089-4833-be7f-b2b98fc976d&Type='
            ..largeImageDownloadUrl =
                'https://access-zfpxy-global-dual.coolzcloud.com/zim/file_access?AppId=291905050&Cluster=smbeta&Uid=cc42235c-8089-4833-be7f-b2b98fc976d&Type=larger'
            ..thumbnailDownloadUrl =
                'https://access-zfpxy-global-dual.coolzcloud.com/zim/file_access?AppId=291905050&Cluster=smbeta&Uid=cc42235c-8089-4833-be7f-b2b98fc976d&Type=simple'
            ..fileSize = 1920000
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp4'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey()
            ..originalImageWidth = 800
            ..originalImageHeight = 1200
            ..largeImageWidth = 720
            ..largeImageHeight = 1280
            ..thumbnailWidth = 198
            ..thumbnailHeight = 297,
      senderUserName: '虾滑 4 号',
      senderUserAvatarUrl: 'xyz',
      uploadSize: 420000,
    ),
    MessageModel(
      type: MessageType.video,
      zimMessage:
          ZIMVideoMessage(
              '',
              videoDuration: 300,
              videoFirstFrameDownloadUrl:
                  'https://access-zfpxy-global-dual.coolzcloud.com/zim/file_access?AppId=291905050&Cluster=smbeta&Uid=24f801a6-13bbRe-418b-9664-3f7a0c3407f&Type=simple',
              videoFirstFrameWidth: 264,
              videoFirstFrameHeight: 198,
            )
            ..fileDownloadUrl =
                'ttps://access-zfpxy-global-dual.coolzcloud.com/zim/file_access?AppId=291905050&Cluster=smbeta&Uid=24f801a6-13bbRe-418b-9664-3f7a0c3407f&Type='
            ..fileSize = 1920000
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp4'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 4 号',
      senderUserAvatarUrl: 'xyz',
    ),
    MessageModel(
      type: MessageType.file,
      zimMessage:
          ZIMFileMessage('')
            ..fileName =
                '【大鹏2天】古城定向寻宝团建-海上皮划艇-天幕烧烤BBQ-入住金尊假日酒店-大帆船德州扑克赛-丛林越野车二日游.pdf'
            ..fileSize = 45000000
            ..fileLocalPath =
                '/Users/lizhanpeng/Downloads/【大鹏2天】古城定向寻宝团建-海上皮划艇-天幕烧烤BBQ-入住金尊 假日酒店-大帆船德州扑克赛-丛林越野车二日游.pdf'
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp4'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 4 号',
      senderUserAvatarUrl: 'xyz',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(message: '你好')
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp4'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 4 号',
      senderUserAvatarUrl: 'xyz',
    ),
    MessageModel(
      type: MessageType.text,
      zimMessage:
          ZIMTextMessage(message: '1234567891011121131415')
            ..timestamp = DateTime.now().millisecondsSinceEpoch
            ..messageID = generate10DigitRandomInt()
            ..localMessageID = generate10DigitRandomInt()
            ..messageSeq = getNewMsgSeq()
            ..senderUserID = 'lzp4'
            ..direction = ZIMMessageDirection.receive
            ..sentStatus = ZIMMessageSentStatus.success
            ..orderKey = getNewOrderKey(),
      senderUserName: '虾滑 4 号',
      senderUserAvatarUrl: 'xyz',
    ),
  ];

  @override
  Future<void> downloadMediaFile({
    required MessageModel message,
    required ZIMMediaFileType fileType,
    int messageInfoIndex = 0,
    OnMediaDownloadingProgress? onMediaDownloading,
  }) {
    // TODO: implement downloadMediaFile
    throw UnimplementedError();
  }

  @override
  Future<MessageModel> replyMessage({
    required ZIMMessage message,
    required ZIMMessage toOriginalMessage,
    required String conversationID,
    required ZIMConversationType conversationType,
    String? peerUserID,
    bool hasReceipt = false,
    OnMessageAttached? onAttached,
    OnMediaMessageUploadingProgress? onMediaUploading,
  }) {
    // TODO: implement replyMessage
    throw UnimplementedError();
  }

  @override
  Future<ZIMMessageRepliedListQueriedResult> queryMessageRepliedList({
    required ZIMMessage message,
    required int count,
    int nextFlag = 0,
  }) {
    // TODO: implement queryMessageRepliedList
    throw UnimplementedError();
  }

  @override
  Future<void> pinMessage({
    required ZIMMessage message,
    required bool isPinned,
    bool disableAutoReplace = false,
  }) {
    // TODO: implement pinMessage
    throw UnimplementedError();
  }

  @override
  Future<List<MessageModel>> queryPinnedMessageList({
    required String conversationID,
    required ZIMConversationType conversationType,
  }) {
    // TODO: implement queryPinnedMessageList
    throw UnimplementedError();
  }

  @override
  Future<List<MessageModel>> queryMessagesBySeqs({
    required List<int> messageSeqs,
    required String conversationID,
    required ZIMConversationType conversationType,
  }) {
    // TODO: implement queryMessagesBySeqs
    throw UnimplementedError();
  }

  @override
  Future<List<MessageModel>> queryHistoryMessageList({
    required String conversationID,
    required ZIMConversationType conversationType,
    required int count,
    ZIMMessage? nextMessage,
    bool isReverse = true,
    ZIMMessageQueryMode mode = ZIMMessageQueryMode.general,
  }) async {
    final total = _fakeMessageList.length;

    if (count >= total) {
      return _fakeMessageList;
    }

    if (isReverse) {
      // 从后往前取：取最后 count 个元素
      return _fakeMessageList.sublist(total - count);
    } else {
      // 从前往后取：取最前面 count 个元素
      return _fakeMessageList.sublist(0, count);
    }
  }

  @override
  Future<MessageModel> sendMessage({
    required ZIMMessage message,
    required String conversationID,
    required ZIMConversationType conversationType,
    String? peerUserID,
    bool? isResend,
    bool hasReceipt = false,
    bool disableUnreadMessageCount = false,
    OnMessageAttached? onAttached,
    OnMediaMessageUploadingProgress? onMediaUploading,
  }) async {
    final msgModel = MessageModel(
      type: saveConvertZIMMsgType(message.type),
      zimMessage: message,
      //TODO: 暂时先 hardcode，后续需要动态获取
      senderUserID: 'lzp1',
      senderUserName: '虾滑 1 号',
      senderUserAvatarUrl: 'abc',
    );
    // 构造入库后的本地属性
    msgModel.zimMessage.localMessageID = generate10DigitRandomInt();
    msgModel.zimMessage.orderKey = getNewOrderKey();
    msgModel.zimMessage.direction = ZIMMessageDirection.send;
    msgModel.zimMessage.senderUserID = msgModel.senderUserID;
    msgModel.zimMessage.sentStatus = ZIMMessageSentStatus.sending;
    msgModel.zimMessage.receiptStatus =
        hasReceipt
            ? ZIMMessageReceiptStatus.processing
            : ZIMMessageReceiptStatus.none;
    onAttached?.call(msgModel);

    if (msgModel.type == MessageType.text) {
      // 构造多次上传 progress 的属性，用定时器多次调用
      await Future.delayed(const Duration(seconds: 1));
    } else if (msgModel.type == MessageType.image) {
      // 模拟上传进度：每 200 ms 增加 5%，分成 20 份
      var totalSize = (msgModel.zimMessage as ZIMMediaMessage).fileSize;
      double uploaded = 0;
      var chunkSize = totalSize / 20;

      for (int i = 1; i <= 20; i++) {
        await Future.delayed(const Duration(milliseconds: 200));
        uploaded += chunkSize;
        msgModel.currentUploadSize = uploaded.toInt();
        onMediaUploading?.call(msgModel);
      }
    }

    // 构造发送成功的属性
    msgModel.zimMessage.messageID = generate10DigitRandomInt();
    msgModel.zimMessage.messageSeq = getNewMsgSeq();
    msgModel.zimMessage.timestamp = DateTime.now().millisecondsSinceEpoch;
    if (msgModel.zimMessage.sentStatus == ZIMMessageSentStatus.sending) {
      msgModel.zimMessage.sentStatus = ZIMMessageSentStatus.success;
    }

    if (message.type != ZIMMessageType.command) {
      _fakeMessageList.add(msgModel);
    }
    return msgModel;
  }

  @override
  Future<void> cancelSendingMessage({required MessageModel message}) async {
    message.zimMessage.sentStatus = ZIMMessageSentStatus.failed;
    for (final listener in onMessageParamsChangedListeners) {
      listener([message]);
    }
    return;
  }

  @override
  Future<void> revokeMessage({required MessageModel message}) async {
    if (message.zimMessage.sentStatus != ZIMMessageSentStatus.success) {
      throw PlatformException(code: "-1", message: 'do not revoke failed msg');
    }
    if (message.zimMessage.type == ZIMMessageType.revoke ||
        message.zimMessage.type == ZIMMessageType.tips) {
      throw PlatformException(code: "-2", message: 'unsupported msg type');
    }

    final oldMsgType = message.zimMessage.type;
    final oldZIMMessage = message.zimMessage;
    message.type = MessageType.revoke;
    message.zimMessage = ZIMRevokeMessage(
      revokeType: ZIMRevokeType.twoWay,
      revokeStatus: ZIMMessageRevokeStatus.selfRevoke,
      revokeExtendedData: 'revoke-ext',
      revokeTimestamp: DateTime.now().millisecondsSinceEpoch,
      operatedUserID: message.senderUserID,
      originalMessageType: oldMsgType,
      originalTextMessageContent:
          oldMsgType == ZIMMessageType.text
              ? (oldZIMMessage as ZIMTextMessage).message
              : '',
    );

    for (final listener in onMessageParamsChangedListeners) {
      listener([message]);
    }
    return;
  }

  @override
  Future<void> deleteMessages({
    required List<ZIMMessage> messageList,
    required String conversationID,
    required ZIMConversationType conversationType,
    required ZIMMessageDeleteConfig config,
  }) async {
    final deletedInfo = ZIMMessageDeletedInfo(
      conversationID: conversationID,
      conversationType: conversationType,
      messageDeleteType: ZIMMessageDeleteType.messageListDeleted,
      messageList: messageList,
    );
    for (final listener in onMessageDeletedListeners) {
      listener(deletedInfo);
    }
    return;
  }

  @override
  Future<void> editMessage({required MessageModel message}) async {
    for (final listener in onMessageParamsChangedListeners) {
      listener([message]);
    }
    return;
  }

  @override
  Future<void> sendMessageReceiptsRead({
    required List<ZIMMessage> messageList,
    required String conversationID,
    required ZIMConversationType conversationType,
  }) async {
    for (final message in messageList) {
      message.receiptStatus = ZIMMessageReceiptStatus.done;
    }
  }

  @override
  Future<void> addMessageReaction({
    required String reaction,
    required MessageModel message,
    int? increateCount,
  }) async {
    final index = message.zimMessage.reactions.indexWhere(
      (m) => reaction == m.reactionType,
    );
    if (index != -1) {
      final r = message.zimMessage.reactions[index];
      if (r.isSelfIncluded) {
        throw PlatformException(code: "-1", message: "already reaction");
      } else {
        r.userList.add(ZIMMessageReactionUserInfo(userID: 'lzp1'));
        r.isSelfIncluded = true;
      }
    } else {
      message.zimMessage.reactions.add(
        ZIMMessageReaction(
          reactionType: reaction,
          conversationID: 'lzp1',
          conversationType: ZIMConversationType.group,
          messageID: 123,
          messageSeq: getCurrentMsgSeq(),
          totalCount: 1,
          isSelfIncluded: true,
          userList: [ZIMMessageReactionUserInfo(userID: 'lzp1')],
          sumCount: 0,
        ),
      );
    }

    for (final listener in onMessageParamsChangedListeners) {
      listener([message]);
    }
    return;
  }

  @override
  Future<void> removeMessageReaction({
    required String reaction,
    required MessageModel message,
  }) async {
    final index = message.zimMessage.reactions.indexWhere(
      (m) => reaction == m.reactionType,
    );
    if (index != -1) {
      final exists = message.zimMessage.reactions[index].userList.any(
        (u) => u.userID == 'lzp1',
      );
      if (exists) {
        message.zimMessage.reactions[index].userList.removeWhere(
          (u) => u.userID == 'lzp1',
        );
      } else {
        throw PlatformException(
          code: "-1",
          message: "reaction type do not exists your reaction",
        );
      }
      message.zimMessage.reactions[index].isSelfIncluded = false;
      print(
        '当前 ${message.zimMessage.reactions[index].reactionType} 表态剩下的用户数: ${message.zimMessage.reactions[index].userList.length}',
      );
      if (message.zimMessage.reactions[index].userList.isEmpty) {
        print('当前 ${message.zimMessage.reactions[index].reactionType} 表态已空');
        message.zimMessage.reactions.removeWhere(
          (r) => r.reactionType == reaction,
        );
      }
    } else {
      throw PlatformException(
        code: "-2",
        message: "reaction type is not exists",
      );
    }

    for (final listener in onMessageParamsChangedListeners) {
      listener([message]);
    }
    return;
  }

  @override
  Future<List<MessageModel>> queryCombineMessageDetail({
    required MessageModel rootMessage,
  }) async {
    return _fakeCombineMsgDetailList;
  }

  @override
  Future<Tuple2<List<MessageModel>, ZIMMessage?>> searchLocalMessage({
    required String conversationID,
    required ZIMConversationType conversationType,
    required int count,
    ZIMMessage? nextMessage,
    ZIMMessageSearchConfig? config,
  }) {
    // TODO: implement searchLocalMessage
    throw UnimplementedError();
  }

  @override
  Future<Tuple2<List<UserInfoModel>, int?>> queryMessageReactionUserList({
    required String reaction,
    required MessageModel message,
    required int count,
    int? nextFlag,
  }) {
    // TODO: implement queryMessageReactionUserList
    throw UnimplementedError();
  }

  MessageType saveConvertZIMMsgType(ZIMMessageType type) {
    switch (type) {
      case ZIMMessageType.text:
        return MessageType.text;
      case ZIMMessageType.image:
        return MessageType.image;
      case ZIMMessageType.file:
        return MessageType.file;
      case ZIMMessageType.audio:
        return MessageType.audio;
      case ZIMMessageType.video:
        return MessageType.video;
      case ZIMMessageType.revoke:
        return MessageType.revoke;
      case ZIMMessageType.tips:
        return MessageType.tips;
      case ZIMMessageType.combine:
        return MessageType.combine;
      case ZIMMessageType.multiple:
        return MessageType.multiple;
      case ZIMMessageType.custom:
        return MessageType.custom;
      case ZIMMessageType.barrage:
        return MessageType.barrage;
      case ZIMMessageType.command:
        return MessageType.command;
      case ZIMMessageType.unknown:
      default:
        return MessageType.unknown;
    }
  }

  @override
  Future<void> removeMessageAllReactions({required MessageModel message}) {
    // TODO: implement removeMessageAllReactions
    throw UnimplementedError();
  }
}
