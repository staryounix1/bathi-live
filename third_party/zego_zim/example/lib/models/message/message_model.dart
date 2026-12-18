import 'package:tuple/tuple.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/enums/enum_defines.dart';

// <localMessageID, senderUserID, orderKey>
typedef MessageKey = Tuple3<dynamic, String, int>;
typedef MessageSelectedReaction = Tuple2<MessageModel, String>;

class MessageModel {
  MessageType type;
  ZIMMessage zimMessage;
  // 用户属性展示相关属性
  String senderUserID;
  String senderUserName;
  String senderUserAvatarUrl;
  String senderUserExtendedData;
  // received info 属性
  bool isOfflineMessage;
  // progress 属性，-1 代表无需使用
  int currentUploadSize = 0;
  int currentDownloadOriginalFileSize = 0;

  int currentDownloadLargeImageSize = 0;
  int totalDownloadLargeImageSize = 0;
  int currentDownloadThumbnailSize = 0;
  int totalDownloadThumbnailSize = 0;
  int currentDownloadVideoFirstFrameSize = 0;
  int totalDownloadVideoFirstFrameSize = 0;

  MessageModel({
    required this.type,
    required this.zimMessage,
    this.senderUserID = '',
    this.senderUserName = '',
    this.senderUserAvatarUrl = '',
    this.senderUserExtendedData = '',
    this.isOfflineMessage = false,
    int? uploadSize,
    int? downloadOriginalFileSize,
    int? downloadLargeImageSize,
    int? downloadThumbnailSize,
    int? downloadVideoFirstFrameSize,
    int? totalLargeImageSize,
    int? totalThumbnailSize,
    int? totalVideoFirstFrameSize,
  }) {
    if (type == MessageType.image) {
      final imageMsg = (zimMessage as ZIMImageMessage);
      if (imageMsg.fileDownloadUrl.isNotEmpty) {
        currentUploadSize = -1;
      } else {
        currentUploadSize = uploadSize ?? 0;
      }
      if (imageMsg.fileLocalPath.isNotEmpty) {
        currentDownloadOriginalFileSize = -1;
      } else {
        currentDownloadOriginalFileSize = downloadOriginalFileSize ?? 0;
      }
      if (imageMsg.largeImageLocalPath.isNotEmpty) {
        currentDownloadLargeImageSize = -1;
        totalDownloadLargeImageSize = -1;
      } else {
        currentDownloadLargeImageSize = downloadLargeImageSize ?? 0;
        totalDownloadLargeImageSize = totalLargeImageSize ?? 0;
      }
      if (imageMsg.thumbnailLocalPath.isNotEmpty) {
        currentDownloadThumbnailSize = -1;
        totalDownloadThumbnailSize = -1;
      } else {
        currentDownloadThumbnailSize = downloadThumbnailSize ?? 0;
        totalDownloadThumbnailSize = totalThumbnailSize ?? 0;
      }
    } else if (type == MessageType.video) {
      final videoMsg = (zimMessage as ZIMVideoMessage);
      if (videoMsg.fileDownloadUrl.isNotEmpty) {
        currentUploadSize = -1;
      } else {
        currentUploadSize = uploadSize ?? 0;
      }
      if (videoMsg.fileLocalPath.isNotEmpty) {
        currentDownloadOriginalFileSize = -1;
      } else {
        currentDownloadOriginalFileSize = downloadOriginalFileSize ?? 0;
      }
      if (videoMsg.videoFirstFrameLocalPath.isNotEmpty) {
        currentDownloadVideoFirstFrameSize = -1;
        totalDownloadVideoFirstFrameSize = -1;
      } else {
        currentDownloadVideoFirstFrameSize = downloadVideoFirstFrameSize ?? 0;
        totalDownloadVideoFirstFrameSize = totalVideoFirstFrameSize ?? 0;
      }
    } else if (type == MessageType.file || type == MessageType.audio) {
      final mediaMsg = (zimMessage as ZIMMediaMessage);
      if (mediaMsg.fileDownloadUrl.isNotEmpty) {
        currentUploadSize = -1;
      } else {
        currentUploadSize = uploadSize ?? 0;
      }
      if (mediaMsg.fileLocalPath.isNotEmpty) {
        currentDownloadOriginalFileSize = -1;
      } else {
        currentDownloadOriginalFileSize = downloadOriginalFileSize ?? 0;
      }
    } else {
      currentUploadSize = -1;
      currentDownloadOriginalFileSize = -1;
      currentDownloadLargeImageSize = -1;
      totalDownloadLargeImageSize = -1;
      currentDownloadThumbnailSize = -1;
      totalDownloadThumbnailSize = -1;
      currentDownloadVideoFirstFrameSize = -1;
      totalDownloadVideoFirstFrameSize = -1;
    }
  }

  MessageModel copyWith({
    MessageType? type,
    ZIMMessage? zimMessage,
    String? senderUserID,
    String? senderUserName,
    String? senderUserAvatarUrl,
    String? senderUserExtendedData,
    bool? isOfflineMessage,
    int? uploadSize,
    int? downloadOriginalFileSize,
    int? downloadLargeImageSize,
    int? downloadThumbnailSize,
    int? downloadVideoFirstFrameSize,
    int? totalLargeImageSize,
    int? totalThumbnailSize,
    int? totalVideoFirstFrameSize,
    bool? isEditMode,
  }) {
    return MessageModel(
      type: type ?? this.type,
      zimMessage: zimMessage ?? this.zimMessage,
      senderUserID: senderUserID ?? this.senderUserID,
      senderUserName: senderUserName ?? this.senderUserName,
      senderUserAvatarUrl: senderUserAvatarUrl ?? this.senderUserAvatarUrl,
      senderUserExtendedData:
          senderUserExtendedData ?? this.senderUserExtendedData,
      isOfflineMessage: isOfflineMessage ?? this.isOfflineMessage,
      uploadSize: uploadSize ?? currentUploadSize,
      downloadOriginalFileSize:
          downloadOriginalFileSize ?? currentDownloadOriginalFileSize,
      downloadLargeImageSize:
          downloadLargeImageSize ?? currentDownloadLargeImageSize,
      downloadThumbnailSize:
          downloadThumbnailSize ?? currentDownloadThumbnailSize,
      downloadVideoFirstFrameSize:
          downloadVideoFirstFrameSize ?? currentDownloadVideoFirstFrameSize,
      totalLargeImageSize: totalLargeImageSize ?? totalDownloadLargeImageSize,
      totalThumbnailSize: totalThumbnailSize ?? totalDownloadThumbnailSize,
      totalVideoFirstFrameSize:
          totalVideoFirstFrameSize ?? totalDownloadVideoFirstFrameSize,
    );
  }

  void updateMsgType(MessageType type) {
    this.type = type;
  }

  void updateZIMMessage(ZIMMessage msg) {
    zimMessage = msg;
  }

  void updateCurrentUploadSize(int size) {
    currentUploadSize = size;
  }

  void updateCurrentDownloadSize(
    int currentSize,
    int totalSize,
    ZIMMediaFileType fileType,
  ) {
    if (fileType == ZIMMediaFileType.originalFile) {
      currentDownloadOriginalFileSize = currentSize;
    } else if (fileType == ZIMMediaFileType.largeImage) {
      currentDownloadLargeImageSize = currentSize;
      totalDownloadLargeImageSize = totalSize;
    } else if (fileType == ZIMMediaFileType.thumbnail) {
      currentDownloadThumbnailSize = currentSize;
      totalDownloadThumbnailSize = totalSize;
    } else if (fileType == ZIMMediaFileType.videoFirstFrame) {
      currentDownloadVideoFirstFrameSize = currentSize;
      totalDownloadVideoFirstFrameSize = totalSize;
    }
  }

  MessageKey getKey() {
    return MessageKey(
      zimMessage.localMessageID,
      zimMessage.senderUserID,
      zimMessage.orderKey,
    );
  }

  static bool compareMessage(ZIMMessage a, ZIMMessage b) {
    if (a.messageID == b.messageID && a.messageID != 0 && b.messageID != 0) {
      return true;
    } else {
      if (a.localMessageID == b.localMessageID &&
          a.senderUserID == b.senderUserID) {
        return true;
      }
    }
    return false;
  }

  static MessageType getMessageType(ZIMMessageType msgType) {
    switch (msgType) {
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
}
