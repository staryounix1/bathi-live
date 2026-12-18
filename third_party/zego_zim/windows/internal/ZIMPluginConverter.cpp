#include "ZIMPluginConverter.h"

ZIMMessageType ZIMMessage::*get(ZIM_FriendlyGet_msgType);
template struct Rob<ZIM_FriendlyGet_msgType, &ZIMMessage::type>;

long long ZIMMessage::*get(ZIM_FriendlyGet_messageID);
template struct Rob<ZIM_FriendlyGet_messageID, &ZIMMessage::messageID>;

long long ZIMMessage::*get(ZIM_FriendlyGet_localMessageID);
template struct Rob<ZIM_FriendlyGet_localMessageID, &ZIMMessage::localMessageID>;

std::string ZIMMessage::*get(ZIM_FriendlyGet_senderUserID);
template struct Rob<ZIM_FriendlyGet_senderUserID, &ZIMMessage::senderUserID>;

std::string ZIMMessage::*get(ZIM_FriendlyGet_cbInnerID);
template struct Rob<ZIM_FriendlyGet_cbInnerID, &ZIMMessage::cbInnerID>;

std::string ZIMMessage::*get(ZIM_FriendlyGet_conversationID);
template struct Rob<ZIM_FriendlyGet_conversationID, &ZIMMessage::conversationID>;

ZIMConversationType ZIMMessage::*get(ZIM_FriendlyGet_conversationType);
template struct Rob<ZIM_FriendlyGet_conversationType, &ZIMMessage::conversationType>;

long long ZIMMessage::*get(ZIM_FriendlyGet_messageSeq);
template struct Rob<ZIM_FriendlyGet_messageSeq, &ZIMMessage::messageSeq>;

ZIMMessageDirection ZIMMessage::*get(ZIM_FriendlyGet_direction);
template struct Rob<ZIM_FriendlyGet_direction, &ZIMMessage::direction>;

ZIMMessageSentStatus ZIMMessage::*get(ZIM_FriendlyGet_sentStatus);
template struct Rob<ZIM_FriendlyGet_sentStatus, &ZIMMessage::sentStatus>;

unsigned long long ZIMMessage::*get(ZIM_FriendlyGet_timestamp);
template struct Rob<ZIM_FriendlyGet_timestamp, &ZIMMessage::timestamp>;

long long ZIMMessage::*get(ZIM_FriendlyGet_orderKey);
template struct Rob<ZIM_FriendlyGet_orderKey, &ZIMMessage::orderKey>;

bool ZIMMessage::*get(ZIM_FriendlyGet_isUserInserted);
template struct Rob<ZIM_FriendlyGet_isUserInserted, &ZIMMessage::isUserInserted>;

bool ZIMMessage::*get(ZIM_FriendlyGet_isBroadcastMessage);
template struct Rob<ZIM_FriendlyGet_isBroadcastMessage, &ZIMMessage::isBroadcastMessage>;

bool ZIMMessage::*get(ZIM_FriendlyGet_isServerMessage);
template struct Rob<ZIM_FriendlyGet_isServerMessage, &ZIMMessage::isServerMessage>;

bool ZIMMessage::*get(ZIM_FriendlyGet_isGroupTargetedMessage);
template struct Rob<ZIM_FriendlyGet_isGroupTargetedMessage, &ZIMMessage::isGroupTargetedMessage>;

std::shared_ptr<ZIMMessageRepliedInfo> ZIMMessage::*get(ZIM_FriendlyGet_repliedInfo);
template struct Rob<ZIM_FriendlyGet_repliedInfo, &ZIMMessage::repliedInfo>;

unsigned int ZIMMessage::*get(ZIM_FriendlyGet_rootRepliedCount);
template struct Rob<ZIM_FriendlyGet_rootRepliedCount, &ZIMMessage::rootRepliedCount>;

std::string ZIMMediaMessage::*get(ZIM_FriendlyGet_fileUID);
template struct Rob<ZIM_FriendlyGet_fileUID, &ZIMMediaMessage::fileUID>;

long long ZIMMediaMessage::*get(ZIM_FriendlyGet_fileSize);
template struct Rob<ZIM_FriendlyGet_fileSize, &ZIMMediaMessage::fileSize>;

std::string ZIMImageMessage::*get(ZIM_FriendlyGet_largeImageLocalPath);
template struct Rob<ZIM_FriendlyGet_largeImageLocalPath, &ZIMImageMessage::largeImageLocalPath>;

std::string ZIMImageMessage::*get(ZIM_FriendlyGet_thumbnailLocalPath);
template struct Rob<ZIM_FriendlyGet_thumbnailLocalPath, &ZIMImageMessage::thumbnailLocalPath>;

std::string ZIMVideoMessage::*get(ZIM_FriendlyGet_videoFirstFrameLocalPath);
template struct Rob<ZIM_FriendlyGet_videoFirstFrameLocalPath,
                    &ZIMVideoMessage::videoFirstFrameLocalPath>;

unsigned int ZIMImageMessage::*get(ZIM_FriendlyGet_originalImageWidth);
template struct Rob<ZIM_FriendlyGet_originalImageWidth, &ZIMImageMessage::originalImageWidth>;

unsigned int ZIMImageMessage::*get(ZIM_FriendlyGet_originalImageHeight);
template struct Rob<ZIM_FriendlyGet_originalImageHeight, &ZIMImageMessage::originalImageHeight>;

unsigned int ZIMImageMessage::*get(ZIM_FriendlyGet_largeImageWidth);
template struct Rob<ZIM_FriendlyGet_largeImageWidth, &ZIMImageMessage::largeImageWidth>;

unsigned int ZIMImageMessage::*get(ZIM_FriendlyGet_largeImageHeight);
template struct Rob<ZIM_FriendlyGet_largeImageHeight, &ZIMImageMessage::largeImageHeight>;

unsigned int ZIMImageMessage::*get(ZIM_FriendlyGet_thumbnailWidth);
template struct Rob<ZIM_FriendlyGet_thumbnailWidth, &ZIMImageMessage::thumbnailWidth>;

unsigned int ZIMImageMessage::*get(ZIM_FriendlyGet_thumbnailHeight);
template struct Rob<ZIM_FriendlyGet_thumbnailHeight, &ZIMImageMessage::thumbnailHeight>;

unsigned int ZIMVideoMessage::*get(ZIM_FriendlyGet_videoFirstFrameWidth);
template struct Rob<ZIM_FriendlyGet_videoFirstFrameWidth, &ZIMVideoMessage::videoFirstFrameWidth>;

unsigned int ZIMVideoMessage::*get(ZIM_FriendlyGet_videoFirstFrameHeight);
template struct Rob<ZIM_FriendlyGet_videoFirstFrameHeight, &ZIMVideoMessage::videoFirstFrameHeight>;

ZIMRevokeType ZIMRevokeMessage::*get(ZIM_FriendlyGet_revokeType);
template struct Rob<ZIM_FriendlyGet_revokeType, &ZIMRevokeMessage::revokeType>;

unsigned long long ZIMRevokeMessage::*get(ZIM_FriendlyGet_revokeTimestamp);
template struct Rob<ZIM_FriendlyGet_revokeTimestamp, &ZIMRevokeMessage::revokeTimestamp>;

ZIMMessageType ZIMRevokeMessage::*get(ZIM_FriendlyGet_originalMessageType);
template struct Rob<ZIM_FriendlyGet_originalMessageType, &ZIMRevokeMessage::originalMessageType>;

ZIMMessageRevokeStatus ZIMRevokeMessage::*get(ZIM_FriendlyGet_revokeStatus);
template struct Rob<ZIM_FriendlyGet_revokeStatus, &ZIMRevokeMessage::revokeStatus>;

std::string ZIMRevokeMessage::*get(ZIM_FriendlyGet_operatedUserID);
template struct Rob<ZIM_FriendlyGet_operatedUserID, &ZIMRevokeMessage::operatedUserID>;

std::string ZIMRevokeMessage::*get(ZIM_FriendlyGet_originalTextMessageContent);
template struct Rob<ZIM_FriendlyGet_originalTextMessageContent,
                    &ZIMRevokeMessage::originalTextMessageContent>;

std::string ZIMRevokeMessage::*get(ZIM_FriendlyGet_revokeExtendedData);
template struct Rob<ZIM_FriendlyGet_revokeExtendedData, &ZIMRevokeMessage::revokeExtendedData>;

std::string ZIMCombineMessage::*get(ZIM_FriendlyGet_combineID);
template struct Rob<ZIM_FriendlyGet_combineID, &ZIMCombineMessage::combineID>;

ZIMMessageReceiptStatus ZIMMessage::*get(ZIM_FriendlyGet_receiptStatus);
template struct Rob<ZIM_FriendlyGet_receiptStatus, &ZIMMessage::receiptStatus>;

std::string ZIMMessage::*get(ZIM_FriendlyGet_editorUserID);
template struct Rob<ZIM_FriendlyGet_editorUserID, &ZIMMessage::editorUserID>;

long long ZIMMessage::*get(ZIM_FriendlyGet_editedTime);
template struct Rob<ZIM_FriendlyGet_editedTime, &ZIMMessage::editedTime>;

std::string ZIMMessage::*get(ZIM_FriendlyGet_pinnedUserID);
template struct Rob<ZIM_FriendlyGet_pinnedUserID, &ZIMMessage::pinnedUserID>;

long long ZIMMessage::*get(ZIM_FriendlyGet_pinnedTime);
template struct Rob<ZIM_FriendlyGet_pinnedTime, &ZIMMessage::pinnedTime>;

std::unordered_map<std::string, std::string> ZIMPluginConverter::cnvFTMapToSTLMap(FTMap ftMap) {
    std::unordered_map<std::string, std::string> stlMap;
    for (auto &ftObj : ftMap) {
        auto key = std::get<std::string>(ftObj.first);
        auto value = std::get<std::string>(ftObj.second);

        stlMap[key] = value;
    }

    return stlMap;
}

int32_t ZIMPluginConverter::cnvFTValueToInt32(flutter::EncodableValue value) {
    int32_t num = 0;
    if (std::holds_alternative<int32_t>(value)) {
        num = std::get<int32_t>(value);
    } else if (std::holds_alternative<int64_t>(value)) {
        num = (int32_t)std::get<int64_t>(value);
    }
    return num;
}

int64_t ZIMPluginConverter::cnvFTValueToInt64(flutter::EncodableValue value) {
    int64_t num = 0;
    if (std::holds_alternative<int32_t>(value)) {
        num = (int64_t)std::get<int32_t>(value);
    } else if (std::holds_alternative<int64_t>(value)) {
        num = std::get<int64_t>(value);
    }
    return num;
}

FTMap ZIMPluginConverter::cnvSTLMapToFTMap(
    const std::unordered_map<std::string, std::string> &map) {
    FTMap ftMap;
    for (auto &obj : map) {
        auto key = FTValue(obj.first);
        auto value = FTValue(obj.second);

        ftMap[key] = value;
    }

    return ftMap;
}

FTArray ZIMPluginConverter::cnvStlVectorToFTArray(const std::vector<long long> &vec) {
    FTArray ftArray;
    for (auto &value : vec) {
        ftArray.emplace_back(FTValue((int64_t)value));
    }

    return ftArray;
}

FTArray ZIMPluginConverter::cnvStlVectorToFTArray(const std::vector<int> &vec) {
    FTArray ftArray;
    for (auto &value : vec) {
        ftArray.emplace_back(FTValue((int32_t)value));
    }

    return ftArray;
}

FTArray ZIMPluginConverter::cnvStlVectorToFTArray(const std::vector<std::string> &vec) {
    FTArray ftArray;
    for (auto &str : vec) {
        ftArray.emplace_back(FTValue(str));
    }

    return ftArray;
}

std::vector<std::string> ZIMPluginConverter::cnvFTArrayToStlVector(FTArray ftArray) {
    std::vector<std::string> vec;
    for (auto &strObj : ftArray) {
        auto str = std::get<std::string>(strObj);
        vec.emplace_back(str);
    }

    return vec;
}

std::vector<int> ZIMPluginConverter::cnvFTArrayToStlVectorIntValue(FTArray ftArray) {
    std::vector<int> vec;
    for (auto &intObj : ftArray) {
        auto intValue = std::get<int32_t>(intObj);
        vec.emplace_back(intValue);
    }
    return vec;
}

std::vector<long long> ZIMPluginConverter::cnvFTArrayToInt64Vec(FTArray ftArray) {
    std::vector<long long> vec;
    for (auto &intObj : ftArray) {
        auto intValue = cnvFTValueToInt64(intObj);
        vec.emplace_back(intValue);
    }
    return vec;
}

std::vector<ZIMGroupMemberRole> ZIMPluginConverter::cnvFTArrayToStlVectorInt(FTArray ftArray) {
    std::vector<ZIMGroupMemberRole> vec;
    for (auto &intObj : ftArray) {
        auto intValue = cnvFTValueToInt32(intObj);
        vec.emplace_back(intValue);
    }
    return vec;
}

FTMap ZIMPluginConverter::cnvZIMMessageRootRepliedCountInfoToMap(
    const ZIMMessageRootRepliedCountInfo &info) {

    FTMap infoMap;
    infoMap[FTValue("conversationID")] = FTValue(info.conversationID);
    infoMap[FTValue("conversationType")] = FTValue(info.conversationType);
    infoMap[FTValue("messageID")] = FTValue(info.messageID);
    infoMap[FTValue("count")] = FTValue(static_cast<int32_t>(info.count));

    return infoMap;
}

FTArray ZIMPluginConverter::cnvZIMMessageRootRepliedCountInfoListToArray(
    const std::vector<ZIMMessageRootRepliedCountInfo> &infos) {

    FTArray infoArray;

    for (const auto &info : infos) {
        infoArray.emplace_back(cnvZIMMessageRootRepliedCountInfoToMap(info));
    }

    return infoArray;
}

zim::ZIMConversationBaseInfo ZIMPluginConverter::oZIMConversationBaseInfo(FTMap ftmap) {
    auto convID = std::get<std::string>(ftmap[FTValue("conversationID")]);
    auto convType =
        static_cast<ZIMConversationType>(cnvFTValueToInt32(ftmap[FTValue("conversationType")]));

    return ZIMConversationBaseInfo(convID, convType);
}

std::vector<zim::ZIMConversationBaseInfo>
ZIMPluginConverter::oZIMConversationBaseInfoList(FTArray ftArray) {
    std::vector<zim::ZIMConversationBaseInfo> infos;

    for (auto &info : ftArray) {
        infos.emplace_back(oZIMConversationBaseInfo(std::get<FTMap>(info)));
    }

    return infos;
}

zim::ZIMConversationExtendedData ZIMPluginConverter::oZIMConversationExtendedData(FTMap ftmap) {
    auto convID = std::get<std::string>(ftmap[FTValue("conversationID")]);
    auto convType =
        static_cast<ZIMConversationType>(cnvFTValueToInt32(ftmap[FTValue("conversationType")]));
    auto extendedData = std::get<std::string>(ftmap[FTValue("extendedData")]);

    return ZIMConversationExtendedData(convID, convType, extendedData);
}

std::vector<zim::ZIMConversationExtendedData>
ZIMPluginConverter::oZIMConversationExtendedDataList(FTArray ftArray) {
    std::vector<zim::ZIMConversationExtendedData> infos;

    for (auto &info : ftArray) {
        infos.emplace_back(oZIMConversationExtendedData(std::get<FTMap>(info)));
    }

    return infos;
}

FTMap ZIMPluginConverter::mZIMConversationBaseInfo(const ZIMConversationBaseInfo &info) {
    FTMap convBaseInfoMap;

    convBaseInfoMap[FTValue("conversationID")] = FTValue(info.conversationID);
    convBaseInfoMap[FTValue("conversationType")] = FTValue(info.conversationType);

    return convBaseInfoMap;
}

FTArray ZIMPluginConverter::aZIMConversationBaseInfoList(
    const std::vector<ZIMConversationBaseInfo> &infos) {
    FTArray infoList;

    for (const auto &info : infos) {
        infoList.emplace_back(mZIMConversationBaseInfo(info));
    }

    return infoList;
}

zim::ZIMConversationFilterOption ZIMPluginConverter::oZIMConversationFilterOption(FTMap ftmap) {

    zim::ZIMConversationFilterOption option;

    FTArray markArray = std::get<FTArray>(ftmap[FTValue("marks")]);
    for (auto &intObj : markArray) {
        auto intValue = std::get<int32_t>(intObj);
        option.marks.emplace_back(intValue);
    }
    FTArray convTypeArray = std::get<FTArray>(ftmap[FTValue("conversationTypes")]);
    for (auto &intObj : convTypeArray) {
        auto intValue = std::get<int32_t>(intObj);
        option.conversationTypes.emplace_back(static_cast<ZIMConversationType>(intValue));
    }
    option.isOnlyUnreadConversation = std::get<bool>(ftmap[FTValue("isOnlyUnreadConversation")]);
    option.pinnedFilter = (ZIMConversationPinnedFilter)ZIMPluginConverter::cnvFTValueToInt32(
        ftmap[FTValue("pinnedFilter")]);
    return option;
}

zim::ZIMConversationTotalUnreadMessageCountQueryConfig
ZIMPluginConverter::oZIMConversationTotalUnreadCountQueryConfig(FTMap ftmap) {

    zim::ZIMConversationTotalUnreadMessageCountQueryConfig config;

    FTArray markArray = std::get<FTArray>(ftmap[FTValue("marks")]);
    for (auto &intObj : markArray) {
        auto intValue = std::get<int32_t>(intObj);
        config.marks.emplace_back(intValue);
    }
    FTArray convTypeArray = std::get<FTArray>(ftmap[FTValue("conversationTypes")]);
    for (auto &intObj : convTypeArray) {
        auto intValue = std::get<int32_t>(intObj);
        config.conversationTypes.emplace_back(static_cast<ZIMConversationType>(intValue));
    }
    return config;
}

zim::ZIMMessageEditConfig ZIMPluginConverter::oZIMMessageEditConfig(FTMap ftmap) {
    zim::ZIMMessageEditConfig config;

    return config;
}

zim::ZIMSendingMessageCancelConfig ZIMPluginConverter::oZIMSendingMessageCancelConfig(FTMap ftmap) {
    zim::ZIMSendingMessageCancelConfig config;

    return config;
}

FTMap ZIMPluginConverter::cnvZIMUserInfoObjectToMap(const ZIMUserInfo &userInfo) {
    FTMap userInfoMap;
    userInfoMap[FTValue("userID")] = FTValue(userInfo.userID);
    userInfoMap[FTValue("userName")] = FTValue(userInfo.userName);
    userInfoMap[FTValue("userAvatarUrl")] = FTValue(userInfo.userAvatarUrl);
    userInfoMap[FTValue("userExtendedData")] = FTValue(userInfo.userExtendedData);
    userInfoMap[FTValue("type")] = FTValue(userInfo.type);

    return userInfoMap;
}

flutter::EncodableValue
ZIMPluginConverter::cnvZIMUserInfoPtrToObj(const std::shared_ptr<ZIMUserInfo> userPtr) {
    if (!userPtr) {
        return FTValue(std::monostate());
    }

    FTMap userInfoMap;
    userInfoMap[FTValue("userID")] = FTValue(userPtr->userID);
    userInfoMap[FTValue("userName")] = FTValue(userPtr->userName);
    userInfoMap[FTValue("userAvatarUrl")] = FTValue(userPtr->userAvatarUrl);
    userInfoMap[FTValue("userExtendedData")] = FTValue(userPtr->userExtendedData);
    userInfoMap[FTValue("type")] = FTValue(userPtr->type);

    if (userPtr->type == ZIMUserInfoType::ZIM_USER_INFO_TYPE_GROUP_SIMPLE_MEMBER) {
        auto group_simple_member = std::static_pointer_cast<ZIMGroupMemberSimpleInfo>(userPtr);
        userInfoMap[FTValue("memberNickname")] = FTValue(group_simple_member->memberNickname);
        userInfoMap[FTValue("memberRole")] = FTValue(group_simple_member->memberRole);
    } else if (userPtr->type == ZIMUserInfoType::ZIM_USER_INFO_TYPE_GROUP_MEMBER) {
        auto groupMemberInfo = std::static_pointer_cast<ZIMGroupMemberInfo>(userPtr);
        userInfoMap[FTValue("memberNickname")] = FTValue(groupMemberInfo->memberNickname);
        userInfoMap[FTValue("memberRole")] = FTValue(groupMemberInfo->memberRole);
        userInfoMap[FTValue("muteExpiredTime")] = FTValue(groupMemberInfo->muteExpiredTime);
    } else if (userPtr->type == ZIMUserInfoType::ZIM_USER_INFO_TYPE_COMMUNITY_SIMPLE_MEMBER) {
        auto communityMemberSimpleInfo =
            std::static_pointer_cast<ZIMCommunityMemberSimpleInfo>(userPtr);
        userInfoMap[FTValue("memberRole")] = FTValue(communityMemberSimpleInfo->memberRole);
    } else if (userPtr->type == ZIMUserInfoType::ZIM_USER_INFO_TYPE_COMMUNITY_MEMBER) {
        auto communityMemberInfo = std::static_pointer_cast<ZIMCommunityMemberInfo>(userPtr);
        userInfoMap[FTValue("memberRole")] = FTValue(communityMemberInfo->memberRole);
    } else if (userPtr->type == ZIMUserInfoType::ZIM_USER_INFO_TYPE_FRIEND) {
        auto friendInfo = std::static_pointer_cast<ZIMFriendInfo>(userPtr);
        userInfoMap[FTValue("friendAlias")] = FTValue(friendInfo->friendAlias);
        userInfoMap[FTValue("createTime")] = FTValue(friendInfo->createTime);
        userInfoMap[FTValue("wording")] = FTValue(friendInfo->wording);
        userInfoMap[FTValue("friendAttributes")] = cnvSTLMapToFTMap(friendInfo->friendAttributes);
    }

    return userInfoMap;
}

FTArray ZIMPluginConverter::cnvZIMUserInfoPtrListToArray(
    const std::vector<std::shared_ptr<ZIMUserInfo>> userInfoList) {
    FTArray userInfoListArray;

    for (const auto &userInfo : userInfoList) {
        userInfoListArray.emplace_back(cnvZIMUserInfoPtrToObj(userInfo));
    }

    return userInfoListArray;
}

FTMap ZIMPluginConverter::cnvZIMRoomMemberInfoObjectToMap(const ZIMRoomMemberInfo &userInfo) {
    FTMap userInfoMap;
    userInfoMap[FTValue("userID")] = FTValue(userInfo.userID);
    userInfoMap[FTValue("userName")] = FTValue(userInfo.userName);
    userInfoMap[FTValue("userAvatarUrl")] = FTValue(userInfo.userAvatarUrl);
    userInfoMap[FTValue("userExtendedData")] = FTValue(userInfo.userExtendedData);
    return userInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMUserFullInfoObjectToMap(const ZIMUserFullInfo &userFullInfo) {
    FTMap userFullInfoMap;
    userFullInfoMap[FTValue("baseInfo")] = cnvZIMUserInfoObjectToMap(userFullInfo.baseInfo);

    return userFullInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMErrorUserInfoToMap(const ZIMErrorUserInfo &errorUserInfo) {
    FTMap errorUserInfoMap;
    errorUserInfoMap[FTValue("userID")] = FTValue(errorUserInfo.userID);
    errorUserInfoMap[FTValue("reason")] = FTValue((int32_t)errorUserInfo.reason);

    return errorUserInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMErrorObjectToMap(const ZIMError &errorInfo) {
    FTMap errorInfoMap;
    errorInfoMap[FTValue("code")] = FTValue(errorInfo.code);
    errorInfoMap[FTValue("message")] = FTValue(errorInfo.message);

    return errorInfoMap;
}

FTArray ZIMPluginConverter::cnvZIMUserListToArray(const std::vector<ZIMUserInfo> &userInfoList) {
    FTArray userInfoListArray;
    for (auto &userInfo : userInfoList) {
        FTMap userInfoMap = cnvZIMUserInfoObjectToMap(userInfo);
        userInfoListArray.emplace_back(userInfoMap);
    }

    return userInfoListArray;
}

FTArray ZIMPluginConverter::cnvZIMFriendInfoToArray(const std::vector<ZIMFriendInfo> &infoList) {
    FTArray userInfoListArray;
    for (auto &userInfo : infoList) {
        FTMap userInfoMap = cnvZIMFriendInfoToMap(userInfo);
        userInfoListArray.emplace_back(userInfoMap);
    }

    return userInfoListArray;
}

FTArray ZIMPluginConverter::cnvZIMFriendApplicationInfoToArray(
    const std::vector<ZIMFriendApplicationInfo> &infoList) {
    FTArray userInfoListArray;
    for (auto &userInfo : infoList) {
        FTMap userInfoMap = cnvZIMFriendApplicationInfoToMap(userInfo);
        userInfoListArray.emplace_back(userInfoMap);
    }

    return userInfoListArray;
}

FTArray ZIMPluginConverter::cnvZIMRoomMemberInfoListToArray(
    const std::vector<ZIMRoomMemberInfo> &roomMemberInfoList) {
    FTArray userInfoListArray;
    for (auto &userInfo : roomMemberInfoList) {
        FTMap userInfoMap = cnvZIMRoomMemberInfoObjectToMap(userInfo);
        userInfoListArray.emplace_back(userInfoMap);
    }

    return userInfoListArray;
}

FTArray
ZIMPluginConverter::cnvZIMErrorUserListToArray(const std::vector<ZIMErrorUserInfo> &errorUserList) {
    FTArray errorUserListArray;
    for (auto &errorUserInfo : errorUserList) {
        FTMap errorInfoMap = cnvZIMErrorUserInfoToMap(errorUserInfo);
        errorUserListArray.emplace_back(errorInfoMap);
    }

    return errorUserListArray;
}

FTArray ZIMPluginConverter::cnvZIMConversationListToArray(
    const std::vector<std::shared_ptr<ZIMConversation>> &converationList) {
    FTArray conversationListArray;
    for (auto &conversation : converationList) {
        FTMap convMap = cnvZIMConversationToMap(conversation);
        conversationListArray.emplace_back(convMap);
    }

    return conversationListArray;
}

FTMap ZIMPluginConverter::cnvZIMConversationToMap(
    const std::shared_ptr<ZIMConversation> &conversation) {
    FTMap conversationMap;
    conversationMap[FTValue("conversationID")] = FTValue(conversation->conversationID);
    conversationMap[FTValue("conversationName")] = FTValue(conversation->conversationName);
    conversationMap[FTValue("conversationAlias")] = FTValue(conversation->conversationAlias);
    conversationMap[FTValue("conversationAvatarUrl")] =
        FTValue(conversation->conversationAvatarUrl);
    conversationMap[FTValue("type")] = FTValue(conversation->type);
    conversationMap[FTValue("notificationStatus")] = FTValue(conversation->notificationStatus);
    conversationMap[FTValue("unreadMessageCount")] =
        FTValue((int32_t)conversation->unreadMessageCount);
    conversationMap[FTValue("orderKey")] = FTValue(conversation->orderKey);
    conversationMap[FTValue("lastMessage")] =
        cnvZIMMessageObjectToMap(conversation->lastMessage.get());
    conversationMap[FTValue("isPinned")] = FTValue(conversation->isPinned);
    conversationMap[FTValue("pinnedTime")] = FTValue(conversation->pinnedTime);
    conversationMap[FTValue("mentionedInfoList")] =
        cnvZIMMessageMentionedInfoToMap(conversation->mentionedInfoList);
    conversationMap[FTValue("draft")] = FTValue(conversation->draft);
    conversationMap[FTValue("marks")] = FTValue(cnvStlVectorToFTArray(conversation->marks));
    if (zim::ZIMConversationType::ZIM_CONVERSATION_TYPE_GROUP == conversation->type) {
        auto groupConv = std::static_pointer_cast<ZIMGroupConversation>(conversation);
        conversationMap[FTValue("mutedExpiredTime")] = FTValue(groupConv->mutedExpiredTime);
        conversationMap[FTValue("isDisabled")] = FTValue(groupConv->isDisabled);
    }
    conversationMap[FTValue("readMessageSeq")] = FTValue(conversation->readMessageSeq);
    conversationMap[FTValue("isConversationDisabled")] =
        FTValue(conversation->isConversationDisabled);
    conversationMap[FTValue("selfMutedExpiredTime")] = FTValue(conversation->selfMutedExpiredTime);
    conversationMap[FTValue("messageDestructDuration")] =
        FTValue((int32_t)conversation->messageDestructDuration);
    conversationMap[FTValue("relatedID")] = FTValue(conversation->relatedID);
    conversationMap[FTValue("extendedData")] = FTValue(conversation->extendedData);
    return conversationMap;
}

FTMap ZIMPluginConverter::cnvZIMFileCacheInfoToMap(const ZIMFileCacheInfo &fileCacheInfo) {
    FTMap fileCacheInfoMap;
    fileCacheInfoMap[FTValue("totalFileSize")] = FTValue((int64_t)fileCacheInfo.totalFileSize);
    return fileCacheInfoMap;
}

FTArray ZIMPluginConverter::cnvZIMConversationChangeInfoListToArray(
    const std::vector<ZIMConversationChangeInfo> &convInfoList) {
    FTArray convInfoArray;
    for (auto &convInfo : convInfoList) {
        FTMap convInfoMap;
        convInfoMap[FTValue("event")] = FTValue(convInfo.event);
        convInfoMap[FTValue("action")] = FTValue(convInfo.action);
        if (convInfo.conversation) {
            convInfoMap[FTValue("conversation")] =
                ZIMPluginConverter::cnvZIMConversationToMap(convInfo.conversation);
        } else {
            convInfoMap[FTValue("conversation")] = FTValue(std::monostate());
        }

        convInfoArray.emplace_back(convInfoMap);
    }

    return convInfoArray;
}

FTArray ZIMPluginConverter::cnvZIMMessageSentStatusChangeInfoListToArray(
    const std::vector<ZIMMessageSentStatusChangeInfo> &messageSentStatusChangeInfoList) {
    FTArray messageSentStatusInfoArray;
    for (auto &messageSentStatusChangeInfo : messageSentStatusChangeInfoList) {
        FTMap messageSentStatusChangeInfoMap;
        messageSentStatusChangeInfoMap[FTValue("status")] =
            FTValue(messageSentStatusChangeInfo.status);
        messageSentStatusChangeInfoMap[FTValue("message")] =
            cnvZIMMessageObjectToMap(messageSentStatusChangeInfo.message.get());
        messageSentStatusChangeInfoMap[FTValue("reason")] =
            FTValue(messageSentStatusChangeInfo.reason);
        messageSentStatusInfoArray.emplace_back(messageSentStatusChangeInfoMap);
    }

    return messageSentStatusInfoArray;
}

FTArray ZIMPluginConverter::cnvZIMMessagePinStatusChangeInfoListToArray(
    const std::vector<ZIMMessagePinStatusChangeInfo> &infos) {
    FTArray messagePinStatusInfoArray;
    for (auto &info : infos) {
        FTMap changeInfoMap;
        changeInfoMap[FTValue("pinStatus")] = FTValue(info.pinStatus);
        changeInfoMap[FTValue("message")] = cnvZIMMessageObjectToMap(info.message.get());
        messagePinStatusInfoArray.emplace_back(changeInfoMap);
    }

    return messagePinStatusInfoArray;
}

flutter::EncodableValue ZIMPluginConverter::cnvZIMTipsMessageChangeInfoToMap(
    const std::shared_ptr<ZIMTipsMessageChangeInfo> changeInfo) {
    if (!changeInfo) {
        return FTValue(std::monostate());
    }

    FTMap changeInfoMap;
    changeInfoMap[FTValue("type")] = FTValue(changeInfo->getType());

    auto notConstPtr = std::const_pointer_cast<ZIMTipsMessageChangeInfo>(changeInfo);

    bool isGroupChangeInfo = false;
    bool isGroupMemberChangeInfo = false;
    bool isGroupMessagePinChangeInfo = false;
    switch (changeInfo->getType()) {
    case ZIM_TIPS_MESSAGE_CHANGE_INFO_TYPE_GROUP_DATA_CHANGED:
    case ZIM_TIPS_MESSAGE_CHANGE_INFO_TYPE_GROUP_NOTICE_CHANGED:
    case ZIM_TIPS_MESSAGE_CHANGE_INFO_TYPE_GROUP_NAME_CHANGED:
    case ZIM_TIPS_MESSAGE_CHANGE_INFO_TYPE_GROUP_AVATAR_URL_CHANGED:
    case ZIM_TIPS_MESSAGE_CHANGE_INFO_TYPE_GROUP_MUTE_CHANGED:
        isGroupChangeInfo = true;
        break;

    case ZIM_TIPS_MESSAGE_CHANGE_INFO_TYPE_GROUP_OWNER_TRANSFERRED:
    case ZIM_TIPS_MESSAGE_CHANGE_INFO_TYPE_GROUP_MEMBER_ROLE_CHANGED:
    case ZIM_TIPS_MESSAGE_CHANGE_INFO_TYPE_GROUP_MEMBER_MUTE_CHANGED:
        isGroupMemberChangeInfo = true;
        break;

    case ZIM_TIPS_MESSAGE_CHANGE_INFO_TYPE_GROUP_MESSAGE_PIN_INFO_CHANGED:
    case ZIM_TIPS_MESSAGE_CHANGE_INFO_TYPE_COMMUNITY_CHANNEL_MESSAGE_PIN_INFO_CHANGED:
        isGroupMessagePinChangeInfo = true;
        break;

    case ZIM_TIPS_MESSAGE_CHANGE_INFO_TYPE_UNKNOWN:
    default:
        break;
    }

    if (isGroupChangeInfo) {
        auto groupChangeInfo = std::static_pointer_cast<ZIMTipsMessageGroupChangeInfo>(notConstPtr);
        changeInfoMap[FTValue("groupDataFlag")] =
            FTValue((int32_t)(groupChangeInfo->getGroupDataFlag()));
        changeInfoMap[FTValue("groupName")] = FTValue(groupChangeInfo->getGroupName());
        changeInfoMap[FTValue("groupNotice")] = FTValue(groupChangeInfo->getGroupNotice());
        changeInfoMap[FTValue("groupAvatarUrl")] = FTValue(groupChangeInfo->getGroupAvatarUrl());
        changeInfoMap[FTValue("groupMutedInfo")] =
            FTValue(cnvZIMGroupMuteInfoPtrToObj(groupChangeInfo->getGroupMutedInfo()));
    }

    if (isGroupMemberChangeInfo) {
        auto groupMemberChangeInfo =
            std::static_pointer_cast<ZIMTipsMessageGroupMemberChangeInfo>(notConstPtr);
        changeInfoMap[FTValue("muteExpiredTime")] =
            FTValue((int64_t)(groupMemberChangeInfo->getMuteExpiredTime()));
        changeInfoMap[FTValue("memberRole")] =
            FTValue((int32_t)(groupMemberChangeInfo->getMemberRole()));
        if (groupMemberChangeInfo->groupNewOwner != nullptr) {
            changeInfoMap[FTValue("groupNewOwner")] =
                cnvZIMGroupMemberSimpleInfoToMap(groupMemberChangeInfo->groupNewOwner);
        }
    }

    if (isGroupMessagePinChangeInfo) {
        auto pinStatusChangeInfo =
            std::static_pointer_cast<ZIMTipsMessagePinStatusChangeInfo>(notConstPtr);
        changeInfoMap[FTValue("isPinned")] = FTValue(pinStatusChangeInfo->getIsPinned());
    }

    return changeInfoMap;
}

flutter::EncodableValue ZIMPluginConverter::cnvZIMMessageObjectToMap(ZIMMessage *message) {
    FTMap messageMap;
    if (!message) {
        return FTValue(std::monostate());
    }

    messageMap[FTValue("type")] = FTValue(message->getType());
    messageMap[FTValue("messageID")] = FTValue(message->getMessageID());
    messageMap[FTValue("localMessageID")] = FTValue(message->getLocalMessageID());
    messageMap[FTValue("senderUserID")] = FTValue(message->getSenderUserID());
    messageMap[FTValue("conversationID")] = FTValue(message->getConversationID());
    messageMap[FTValue("direction")] = FTValue(message->getDirection());
    messageMap[FTValue("sentStatus")] = FTValue(message->getSentStatus());
    messageMap[FTValue("conversationType")] = FTValue(message->getConversationType());
    messageMap[FTValue("timestamp")] = FTValue((int64_t)message->getTimestamp());
    messageMap[FTValue("messageSeq")] = FTValue(message->getMessageSeq());
    messageMap[FTValue("orderKey")] = FTValue(message->getOrderKey());
    messageMap[FTValue("isUserInserted")] = FTValue(message->getIsUserInserted());
    messageMap[FTValue("receiptStatus")] = FTValue(message->getReceiptStatus());
    messageMap[FTValue("extendedData")] = FTValue(message->extendedData);
    messageMap[FTValue("localExtendedData")] = FTValue(message->localExtendedData);
    messageMap[FTValue("reactions")] =
        ZIMPluginConverter::cnvZIMMessageReactionListToArray(message->reactions);
    messageMap[FTValue("isBroadcastMessage")] = FTValue(message->getIsBroadcastMessage());
    messageMap[FTValue("isMentionAll")] = FTValue(message->isMentionAll);
    messageMap[FTValue("isServerMessage")] = FTValue(message->getIsServerMessage());
    messageMap[FTValue("mentionedUserIDs")] = cnvStlVectorToFTArray(message->mentionedUserIDs);
    messageMap[FTValue("cbInnerID")] = FTValue(message->getCbInnerID());
    messageMap[FTValue("repliedInfo")] =
        FTValue(ZIMPluginConverter::cnvZIMMessageRepliedInfoToMap(message->getRepliedInfo()));
    messageMap[FTValue("rootRepliedCount")] = FTValue((int32_t)message->getRootRepliedCount());
    messageMap[FTValue("editorUserID")] = FTValue(message->getEditorUserID());
    messageMap[FTValue("editedTime")] = FTValue(message->getEditedTime());
    messageMap[FTValue("isGroupTargetedMessage")] = FTValue(message->getIsGroupTargetedMessage());
    messageMap[FTValue("pinnedUserID")] = FTValue(message->getPinnedUserID());
    messageMap[FTValue("pinnedTime")] = FTValue(message->getPinnedTime());
    messageMap[FTValue("destructTime")] = FTValue(message->getDestructTime());
    if (message->getType() >= ZIM_MESSAGE_TYPE_IMAGE &&
        message->getType() <= ZIM_MESSAGE_TYPE_VIDEO) {
        auto mediaMessage = (ZIMMediaMessage *)message;
        messageMap[FTValue("fileLocalPath")] = FTValue(mediaMessage->fileLocalPath);
        messageMap[FTValue("fileDownloadUrl")] = FTValue(mediaMessage->fileDownloadUrl);
        messageMap[FTValue("fileUID")] = FTValue(mediaMessage->getFileUID());
        messageMap[FTValue("fileName")] = FTValue(mediaMessage->fileName);
        messageMap[FTValue("fileSize")] = FTValue(mediaMessage->getFileSize());
    }

    switch (message->getType()) {
    case ZIM_MESSAGE_TYPE_TEXT: {
        auto textMessage = (ZIMTextMessage *)message;
        messageMap[FTValue("message")] = FTValue(textMessage->message);
        break;
    }
    case ZIM_MESSAGE_TYPE_COMMAND: {
        auto commandMessage = (ZIMCommandMessage *)message;
        messageMap[FTValue("message")] = FTValue(commandMessage->message);
        break;
    }
    case ZIM_MESSAGE_TYPE_BARRAGE: {
        auto barrageMessage = (ZIMBarrageMessage *)message;
        messageMap[FTValue("message")] = FTValue(barrageMessage->message);
        break;
    }
    case ZIM_MESSAGE_TYPE_FILE:
        break;
    case ZIM_MESSAGE_TYPE_IMAGE: {
        auto imageMessage = (ZIMImageMessage *)message;
        messageMap[FTValue("thumbnailDownloadUrl")] = FTValue(imageMessage->thumbnailDownloadUrl);
        messageMap[FTValue("thumbnailLocalPath")] = FTValue(imageMessage->getThumbnailLocalPath());
        messageMap[FTValue("largeImageDownloadUrl")] = FTValue(imageMessage->largeImageDownloadUrl);
        messageMap[FTValue("largeImageLocalPath")] =
            FTValue(imageMessage->getLargeImageLocalPath());
        messageMap[FTValue("originalImageWidth")] =
            FTValue((int32_t)imageMessage->getOriginalImageWidth());
        messageMap[FTValue("originalImageHeight")] =
            FTValue((int32_t)imageMessage->getOriginalImageHeight());
        messageMap[FTValue("largeImageWidth")] =
            FTValue((int32_t)imageMessage->getLargeImageWidth());
        messageMap[FTValue("largeImageHeight")] =
            FTValue((int32_t)imageMessage->getLargeImageHeight());
        messageMap[FTValue("thumbnailWidth")] = FTValue((int32_t)imageMessage->getThumbnailWidth());
        messageMap[FTValue("thumbnailHeight")] =
            FTValue((int32_t)imageMessage->getThumbnailHeight());
        break;
    }
    case ZIM_MESSAGE_TYPE_AUDIO: {
        auto audioMessage = (ZIMAudioMessage *)message;
        messageMap[FTValue("audioDuration")] = FTValue((int64_t)audioMessage->audioDuration);
        break;
    }
    case ZIM_MESSAGE_TYPE_VIDEO: {
        auto videoMessage = (ZIMVideoMessage *)message;
        messageMap[FTValue("videoDuration")] = FTValue((int64_t)videoMessage->videoDuration);
        messageMap[FTValue("videoFirstFrameDownloadUrl")] =
            FTValue(videoMessage->videoFirstFrameDownloadUrl);
        messageMap[FTValue("videoFirstFrameLocalPath")] =
            FTValue(videoMessage->getVideoFirstFrameLocalPath());
        messageMap[FTValue("videoFirstFrameWidth")] =
            FTValue((int32_t)videoMessage->getVideoFirstFrameWidth());
        messageMap[FTValue("videoFirstFrameHeight")] =
            FTValue((int32_t)videoMessage->getVideoFirstFrameHeight());
        break;
    }
    case ZIM_MESSAGE_TYPE_CUSTOM: {
        auto customMessage = (ZIMCustomMessage *)message;
        messageMap[FTValue("message")] = FTValue(customMessage->message);
        messageMap[FTValue("searchedContent")] = FTValue(customMessage->searchedContent);
        messageMap[FTValue("subType")] = FTValue((int32_t)customMessage->subType);
        break;
    }
    case ZIM_MESSAGE_TYPE_REVOKE: {
        auto revokeMessage = (ZIMRevokeMessage *)message;
        messageMap[FTValue("revokeType")] = FTValue(revokeMessage->getRevokeType());
        messageMap[FTValue("revokeStatus")] = FTValue(revokeMessage->getRevokeStatus());
        messageMap[FTValue("originalMessageType")] =
            FTValue(revokeMessage->getOriginalMessageType());
        messageMap[FTValue("revokeTimestamp")] =
            FTValue((int64_t)revokeMessage->getRevokeTimestamp());
        messageMap[FTValue("operatedUserID")] = FTValue(revokeMessage->getOperatedUserID());
        messageMap[FTValue("originalTextMessageContent")] =
            FTValue(revokeMessage->getOriginalTextMessageContent());
        messageMap[FTValue("revokeExtendedData")] = FTValue(revokeMessage->getRevokeExtendedData());
        break;
    }
    case ZIM_MESSAGE_TYPE_COMBINE: {
        auto combineMessage = (ZIMCombineMessage *)message;
        messageMap[FTValue("title")] = FTValue(combineMessage->title);
        messageMap[FTValue("summary")] = FTValue(combineMessage->summary);
        messageMap[FTValue("combineID")] = FTValue(combineMessage->getCombineID());
        auto messageArray =
            ZIMPluginConverter::cnvZIMMessageListToArray(combineMessage->messageList);
        messageMap[FTValue("messageList")] = messageArray;
        break;
    }
    case ZIM_MESSAGE_TYPE_TIPS: {
        auto tipsMessage = static_cast<ZIMTipsMessage *>(message);
        messageMap[FTValue("event")] = FTValue(tipsMessage->getEvent());
        messageMap[FTValue("operatedUser")] =
            FTValue(cnvZIMUserInfoPtrToObj(tipsMessage->getOperatedUser()));
        messageMap[FTValue("targetUserList")] =
            FTValue(cnvZIMUserInfoPtrListToArray(tipsMessage->getTargetUserList()));
        if (tipsMessage->getChangeInfo() == nullptr) {
            messageMap[FTValue("changeInfo")] = FTValue(std::monostate());
        } else {
            messageMap[FTValue("changeInfo")] =
                FTValue(cnvZIMTipsMessageChangeInfoToMap(tipsMessage->getChangeInfo()));
        }
        break;
    }
    case ZIM_MESSAGE_TYPE_MULTIPLE: {
        auto multipleMessage = static_cast<ZIMMultipleMessage *>(message);
        auto messageInfoArray =
            ZIMPluginConverter::cnvZIMMessageLiteInfoListToArray(multipleMessage->messageInfoList);
        auto failedIndexList =
            ZIMPluginConverter::cnvStlVectorToFTArray(multipleMessage->failedIndexList);
        messageMap[FTValue("messageInfoList")] = messageInfoArray;
        messageMap[FTValue("failedIndexList")] = failedIndexList;
        break;
    }
    case ZIM_MESSAGE_TYPE_UNKNOWN:
    default:
        break;
    }

    return messageMap;
}

flutter::EncodableValue ZIMPluginConverter::cnvZIMMessageRepliedInfoToMap(
    const std::shared_ptr<ZIMMessageRepliedInfo> &repliedInfoPtr) {
    if (!repliedInfoPtr) {
        return FTValue(std::monostate());
    }

    FTMap infoMap;
    infoMap[FTValue("messageID")] = FTValue(repliedInfoPtr->messageID);
    infoMap[FTValue("messageSeq")] = FTValue(repliedInfoPtr->messageSeq);
    infoMap[FTValue("senderUserID")] = FTValue(repliedInfoPtr->senderUserID);
    infoMap[FTValue("sentTime")] = FTValue((int64_t)repliedInfoPtr->sentTime);
    infoMap[FTValue("state")] = FTValue(repliedInfoPtr->state);
    infoMap[FTValue("messageInfo")] = cnvZIMMessageLiteInfoToMap(repliedInfoPtr->messageInfo);

    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMMessageLiteInfoToMap(
    const std::shared_ptr<ZIMMessageLiteInfo> &infoPtr) {
    FTMap infoMap;
    if (!infoPtr) {
        return infoMap;
    }

    auto type = infoPtr->type;
    infoMap[FTValue("type")] = FTValue(type);
    switch (type) {
    case ZIM_MESSAGE_TYPE_TEXT: {
        auto textLiteInfo = std::static_pointer_cast<ZIMTextMessageLiteInfo>(infoPtr);
        infoMap[FTValue("message")] = FTValue(textLiteInfo->message);
        break;
    }
    case ZIM_MESSAGE_TYPE_CUSTOM: {
        auto customLiteInfo = std::static_pointer_cast<ZIMCustomMessageLiteInfo>(infoPtr);
        infoMap[FTValue("message")] = FTValue(customLiteInfo->message);
        infoMap[FTValue("subType")] = FTValue(static_cast<int32_t>(customLiteInfo->subType));
        infoMap[FTValue("searchedContent")] = FTValue(customLiteInfo->searchedContent);
        break;
    }
    case ZIM_MESSAGE_TYPE_COMBINE: {
        auto cbLiteInfo = std::static_pointer_cast<ZIMCombineMessageLiteInfo>(infoPtr);
        infoMap[FTValue("title")] = FTValue(cbLiteInfo->title);
        infoMap[FTValue("summary")] = FTValue(cbLiteInfo->summary);
        break;
    }
    case ZIM_MESSAGE_TYPE_IMAGE: {
        auto imageLiteInfo = std::static_pointer_cast<ZIMImageMessageLiteInfo>(infoPtr);
        infoMap[FTValue("originalImageWidth")] =
            FTValue((int32_t)imageLiteInfo->originalImageWidth);
        infoMap[FTValue("originalImageHeight")] =
            FTValue((int32_t)imageLiteInfo->originalImageHeight);
        infoMap[FTValue("largeImageDownloadUrl")] = FTValue(imageLiteInfo->largeImageDownloadUrl);
        infoMap[FTValue("largeImageLocalPath")] = FTValue(imageLiteInfo->largeImageLocalPath);
        infoMap[FTValue("largeImageWidth")] =
            FTValue(static_cast<int32_t>(imageLiteInfo->largeImageWidth));
        infoMap[FTValue("largeImageHeight")] =
            FTValue(static_cast<int32_t>(imageLiteInfo->largeImageHeight));
        infoMap[FTValue("thumbnailDownloadUrl")] = FTValue(imageLiteInfo->thumbnailDownloadUrl);
        infoMap[FTValue("thumbnailLocalPath")] = FTValue(imageLiteInfo->thumbnailLocalPath);
        infoMap[FTValue("thumbnailWidth")] =
            FTValue(static_cast<int32_t>(imageLiteInfo->thumbnailWidth));
        infoMap[FTValue("thumbnailHeight")] =
            FTValue(static_cast<int32_t>(imageLiteInfo->thumbnailHeight));
        break;
    }
    case ZIM_MESSAGE_TYPE_FILE: {
        break;
    }
    case ZIM_MESSAGE_TYPE_AUDIO: {
        auto audioLiteInfo = std::static_pointer_cast<ZIMAudioMessageLiteInfo>(infoPtr);
        infoMap[FTValue("audioDuration")] =
            FTValue(static_cast<int32_t>(audioLiteInfo->audioDuration));
        break;
    }
    case ZIM_MESSAGE_TYPE_VIDEO: {
        auto videoLiteInfo = std::static_pointer_cast<ZIMVideoMessageLiteInfo>(infoPtr);
        infoMap[FTValue("videoDuration")] =
            FTValue(static_cast<int32_t>(videoLiteInfo->videoDuration));
        infoMap[FTValue("videoFirstFrameDownloadUrl")] =
            FTValue(videoLiteInfo->videoFirstFrameDownloadUrl);
        infoMap[FTValue("videoFirstFrameLocalPath")] =
            FTValue(videoLiteInfo->videoFirstFrameLocalPath);
        infoMap[FTValue("videoFirstFrameWidth")] =
            FTValue((int32_t)videoLiteInfo->videoFirstFrameWidth);
        infoMap[FTValue("videoFirstFrameHeight")] =
            FTValue((int32_t)videoLiteInfo->videoFirstFrameHeight);
        break;
    }
    case ZIM_MESSAGE_TYPE_MULTIPLE: {
        auto multipleLiteInfo = std::static_pointer_cast<ZIMMultipleMessageLiteInfo>(infoPtr);
        auto messageInfoArray =
            ZIMPluginConverter::cnvZIMMessageLiteInfoListToArray(multipleLiteInfo->messageInfoList);
        infoMap[FTValue("messageInfoList")] = messageInfoArray;
        break;
    }
    case ZIM_MESSAGE_TYPE_UNKNOWN:
    default:
        break;
    }

    if (type >= ZIM_MESSAGE_TYPE_IMAGE && type <= ZIM_MESSAGE_TYPE_VIDEO) {
        auto mediaLiteInfo = std::static_pointer_cast<ZIMMediaMessageLiteInfo>(infoPtr);
        infoMap[FTValue("fileLocalPath")] = FTValue(mediaLiteInfo->fileLocalPath);
        infoMap[FTValue("fileDownloadUrl")] = FTValue(mediaLiteInfo->fileDownloadUrl);
        infoMap[FTValue("fileName")] = FTValue(mediaLiteInfo->fileName);
        infoMap[FTValue("fileSize")] = FTValue(mediaLiteInfo->fileSize);
    }

    return infoMap;
}

FTArray ZIMPluginConverter::cnvZIMMessageLiteInfoListToArray(
    const std::vector<std::shared_ptr<ZIMMessageLiteInfo>> &infoPtrList) {
    FTArray messageInfoArray;
    for (const auto &messageInfo : infoPtrList) {
        auto messageMap = cnvZIMMessageLiteInfoToMap(messageInfo);
        if (std::holds_alternative<FTMap>(FTValue(messageMap))) {
            messageInfoArray.emplace_back(messageMap);
        }
    }

    return messageInfoArray;
}

FTMap ZIMPluginConverter::cnvZIMMessageRootRepliedInfoToMap(const ZIMMessageRootRepliedInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("state")] = FTValue(info.state);
    infoMap[FTValue("senderUserID")] = FTValue(info.senderUserID);
    infoMap[FTValue("sentTime")] = FTValue((int64_t)info.sentTime);
    infoMap[FTValue("repliedCount")] = FTValue((int32_t)info.repliedCount);
    infoMap[FTValue("message")] = FTValue(cnvZIMMessageObjectToMap(info.message.get()));

    return infoMap;
}

ZIMConversationDeleteConfig
ZIMPluginConverter::cnvZIMConversationDeleteConfigToObject(FTMap configMap) {
    ZIMConversationDeleteConfig config;
    config.isAlsoDeleteServerConversation =
        std::get<bool>(configMap[FTValue("isAlsoDeleteServerConversation")]);

    return config;
}

std::shared_ptr<ZIMConversation>
ZIMPluginConverter::cnvZIMConversationToObject(FTMap conversationMap) {
    std::shared_ptr<ZIMConversation> conversationPtr = std::make_shared<ZIMConversation>();

    conversationPtr->conversationID =
        std::get<std::string>(conversationMap[FTValue("conversationID")]);
    conversationPtr->conversationName =
        std::get<std::string>(conversationMap[FTValue("conversationName")]);
    conversationPtr->conversationAlias =
        std::get<std::string>(conversationMap[FTValue("conversationAlias")]);
    conversationPtr->conversationAvatarUrl =
        std::get<std::string>(conversationMap[FTValue("conversationAvatarUrl")]);
    conversationPtr->isPinned = std::get<bool>(conversationMap[FTValue("isPinned")]);
    conversationPtr->pinnedTime =
        (long long)ZIMPluginConverter::cnvFTValueToInt64(conversationMap[FTValue("pinnedTime")]);
    conversationPtr->type = (ZIMConversationType)ZIMPluginConverter::cnvFTValueToInt32(
        conversationMap[FTValue("type")]);
    conversationPtr->notificationStatus =
        (ZIMConversationNotificationStatus)ZIMPluginConverter::cnvFTValueToInt32(
            conversationMap[FTValue("notificationStatus")]);
    conversationPtr->unreadMessageCount = (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
        conversationMap[FTValue("unreadMessageCount")]);
    conversationPtr->orderKey =
        (long long)ZIMPluginConverter::cnvFTValueToInt64(conversationMap[FTValue("orderKey")]);
    conversationPtr->draft = std::get<std::string>(conversationMap[FTValue("draft")]);
    conversationPtr->readMessageSeq = cnvFTValueToInt64(conversationMap[FTValue("readMessageSeq")]);
    conversationPtr->isConversationDisabled =
        std::get<bool>(conversationMap[FTValue("isConversationDisabled")]);
    conversationPtr->selfMutedExpiredTime = (long long)ZIMPluginConverter::cnvFTValueToInt64(
        conversationMap[FTValue("selfMutedExpiredTime")]);
    conversationPtr->messageDestructDuration =
        ZIMPluginConverter::cnvFTValueToInt32(conversationMap[FTValue("messageDestructDuration")]);
    conversationPtr->relatedID = std::get<std::string>(conversationMap[FTValue("relatedID")]);

    if (std::holds_alternative<std::monostate>(conversationMap[FTValue("lastMessage")])) {
        conversationPtr->lastMessage = nullptr;
    } else {
        conversationPtr->lastMessage =
            cnvZIMMessageToObject(std::get<FTMap>(conversationMap[FTValue("lastMessage")]));
    }
    return conversationPtr;
}

std::shared_ptr<ZIMMessage> ZIMPluginConverter::cnvZIMMessageToObject(FTMap messageMap) {
    std::shared_ptr<ZIMMessage> messagePtr = nullptr;

    ZIMMessageType msgType =
        (ZIMMessageType)ZIMPluginConverter::cnvFTValueToInt32(messageMap[FTValue("type")]);
    switch (msgType) {
    case zim::ZIM_MESSAGE_TYPE_UNKNOWN: {
        messagePtr = std::make_shared<ZIMMessage>();
        break;
    }
    case zim::ZIM_MESSAGE_TYPE_TEXT: {
        messagePtr = std::make_shared<ZIMTextMessage>();
        auto textMessagePtr = std::static_pointer_cast<ZIMTextMessage>(messagePtr);
        textMessagePtr->message = std::get<std::string>(messageMap[FTValue("message")]);
        break;
    }
    case zim::ZIM_MESSAGE_TYPE_COMMAND: {
        messagePtr = std::make_shared<ZIMCommandMessage>();
        auto commandMessage = std::static_pointer_cast<ZIMCommandMessage>(messagePtr);
        commandMessage->message = std::get<std::vector<uint8_t>>(messageMap[FTValue("message")]);
        break;
    }
    case zim::ZIM_MESSAGE_TYPE_IMAGE: {
        messagePtr = std::make_shared<ZIMImageMessage>(
            std::get<std::string>(messageMap[FTValue("fileLocalPath")]));
        auto imageMessagePtr = std::static_pointer_cast<ZIMImageMessage>(messagePtr);
        imageMessagePtr->largeImageDownloadUrl =
            std::get<std::string>(messageMap[FTValue("largeImageDownloadUrl")]);
        imageMessagePtr->thumbnailDownloadUrl =
            std::get<std::string>(messageMap[FTValue("thumbnailDownloadUrl")]);
        (*imageMessagePtr.get()).*get(ZIM_FriendlyGet_largeImageLocalPath()) =
            std::get<std::string>(messageMap[FTValue("largeImageLocalPath")]);
        (*imageMessagePtr.get()).*get(ZIM_FriendlyGet_thumbnailLocalPath()) =
            std::get<std::string>(messageMap[FTValue("thumbnailLocalPath")]);
        (*imageMessagePtr.get()).*get(ZIM_FriendlyGet_originalImageWidth()) =
            (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
                messageMap[FTValue("originalImageWidth")]);
        (*imageMessagePtr.get()).*get(ZIM_FriendlyGet_originalImageHeight()) =
            (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
                messageMap[FTValue("originalImageHeight")]);
        (*imageMessagePtr.get()).*get(ZIM_FriendlyGet_largeImageWidth()) =
            (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
                messageMap[FTValue("largeImageWidth")]);
        (*imageMessagePtr.get()).*get(ZIM_FriendlyGet_largeImageHeight()) =
            (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
                messageMap[FTValue("largeImageHeight")]);
        (*imageMessagePtr.get()).*get(ZIM_FriendlyGet_thumbnailWidth()) =
            (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
                messageMap[FTValue("thumbnailWidth")]);
        (*imageMessagePtr.get()).*get(ZIM_FriendlyGet_thumbnailHeight()) =
            (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
                messageMap[FTValue("thumbnailHeight")]);
        break;
    }
    case zim::ZIM_MESSAGE_TYPE_FILE: {
        messagePtr = std::make_shared<ZIMFileMessage>(
            std::get<std::string>(messageMap[FTValue("fileLocalPath")]));
        break;
    }
    case zim::ZIM_MESSAGE_TYPE_AUDIO: {
        messagePtr = std::make_shared<ZIMAudioMessage>(
            std::get<std::string>(messageMap[FTValue("fileLocalPath")]),
            (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
                messageMap[FTValue("audioDuration")]));
        break;
    }
    case zim::ZIM_MESSAGE_TYPE_VIDEO: {
        messagePtr = std::make_shared<ZIMVideoMessage>(
            std::get<std::string>(messageMap[FTValue("fileLocalPath")]),
            (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
                messageMap[FTValue("videoDuration")]));
        auto videoMessagePtr = std::static_pointer_cast<ZIMVideoMessage>(messagePtr);
        videoMessagePtr->videoFirstFrameDownloadUrl =
            std::get<std::string>(messageMap[FTValue("videoFirstFrameDownloadUrl")]);
        (*videoMessagePtr.get()).*get(ZIM_FriendlyGet_videoFirstFrameLocalPath()) =
            std::get<std::string>(messageMap[FTValue("videoFirstFrameLocalPath")]);
        (*videoMessagePtr.get()).*get(ZIM_FriendlyGet_videoFirstFrameWidth()) =
            ZIMPluginConverter::cnvFTValueToInt32(messageMap[FTValue("videoFirstFrameWidth")]);
        (*videoMessagePtr.get()).*get(ZIM_FriendlyGet_videoFirstFrameHeight()) =
            ZIMPluginConverter::cnvFTValueToInt32(messageMap[FTValue("videoFirstFrameHeight")]);
        break;
    }
    case zim::ZIM_MESSAGE_TYPE_BARRAGE: {
        messagePtr = std::make_shared<ZIMBarrageMessage>();
        auto barrageMessage = std::static_pointer_cast<ZIMBarrageMessage>(messagePtr);
        barrageMessage->message = std::get<std::string>(messageMap[FTValue("message")]);
        break;
    }
    case zim::ZIM_MESSAGE_TYPE_CUSTOM: {
        messagePtr = std::make_shared<ZIMCustomMessage>("", 0);
        auto customMessage = std::static_pointer_cast<ZIMCustomMessage>(messagePtr);
        customMessage->message = std::get<std::string>(messageMap[FTValue("message")]);
        customMessage->searchedContent =
            std::get<std::string>(messageMap[FTValue("searchedContent")]);
        customMessage->subType =
            (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(messageMap[FTValue("subType")]);
        break;
    }
    case zim::ZIM_MESSAGE_TYPE_REVOKE: {
        messagePtr = std::make_shared<ZIMRevokeMessage>();
        auto revokeMessagePtr = std::static_pointer_cast<ZIMRevokeMessage>(messagePtr);
        (*revokeMessagePtr.get()).*get(ZIM_FriendlyGet_revokeType()) =
            (ZIMRevokeType)ZIMPluginConverter::cnvFTValueToInt32(messageMap[FTValue("revokeType")]);
        (*revokeMessagePtr.get()).*get(ZIM_FriendlyGet_revokeTimestamp()) =
            (unsigned long long)ZIMPluginConverter::cnvFTValueToInt64(
                messageMap[FTValue("revokeTimestamp")]);
        (*revokeMessagePtr.get()).*get(ZIM_FriendlyGet_originalMessageType()) =
            (ZIMMessageType)ZIMPluginConverter::cnvFTValueToInt32(
                messageMap[FTValue("originalMessageType")]);
        (*revokeMessagePtr.get()).*get(ZIM_FriendlyGet_revokeStatus()) =
            (ZIMMessageRevokeStatus)ZIMPluginConverter::cnvFTValueToInt32(
                messageMap[FTValue("revokeStatus")]);
        (*revokeMessagePtr.get()).*get(ZIM_FriendlyGet_operatedUserID()) =
            std::get<std::string>(messageMap[FTValue("operatedUserID")]);
        (*revokeMessagePtr.get()).*get(ZIM_FriendlyGet_originalTextMessageContent()) =
            std::get<std::string>(messageMap[FTValue("originalTextMessageContent")]);
        (*revokeMessagePtr.get()).*get(ZIM_FriendlyGet_revokeExtendedData()) =
            std::get<std::string>(messageMap[FTValue("revokeExtendedData")]);
        break;
    }
    case zim::ZIM_MESSAGE_TYPE_COMBINE: {
        messagePtr = std::make_shared<ZIMCombineMessage>();
        auto combineMessagePtr = std::static_pointer_cast<ZIMCombineMessage>(messagePtr);
        if (std::holds_alternative<FTArray>(messageMap[FTValue("messageList")])) {
            for (auto &msg : std::get<FTArray>(messageMap[FTValue("messageList")])) {
                if (std::holds_alternative<FTMap>(msg)) {
                    combineMessagePtr->messageList.emplace_back(
                        cnvZIMMessageToObject(std::get<FTMap>(msg)));
                }
            }
        }
        combineMessagePtr->title = std::get<std::string>(messageMap[FTValue("title")]);
        combineMessagePtr->summary = std::get<std::string>(messageMap[FTValue("summary")]);
        (*combineMessagePtr.get()).*get(ZIM_FriendlyGet_combineID()) =
            std::get<std::string>(messageMap[FTValue("combineID")]);
        break;
    }
    case zim::ZIM_MESSAGE_TYPE_TIPS: {
        messagePtr = std::make_shared<ZIMTipsMessage>();
        break;
    }
    case zim::ZIM_MESSAGE_TYPE_MULTIPLE: {
        messagePtr = std::make_shared<ZIMMultipleMessage>();
        auto multipleMessagePtr = std::static_pointer_cast<ZIMMultipleMessage>(messagePtr);
        if (std::holds_alternative<FTArray>(messageMap[FTValue("messageInfoList")])) {
            for (auto &msgLiteInfo : std::get<FTArray>(messageMap[FTValue("messageInfoList")])) {
                if (std::holds_alternative<FTMap>(msgLiteInfo)) {
                    multipleMessagePtr->messageInfoList.emplace_back(
                        cnvZIMMessageLiteInfoToObject(std::get<FTMap>(msgLiteInfo)));
                }
            }
        }
        if (std::holds_alternative<FTArray>(messageMap[FTValue("failedIndexList")])) {
            auto failedIndexListDart = std::get<FTArray>(messageMap[FTValue("failedIndexList")]);
            multipleMessagePtr->failedIndexList =
                cnvFTArrayToStlVectorIntValue(failedIndexListDart);
        }
        break;
    }
    default:
        break;
    }
    if (msgType >= ZIM_MESSAGE_TYPE_IMAGE && msgType <= ZIM_MESSAGE_TYPE_VIDEO) {
        auto mediaMessagePtr = std::static_pointer_cast<ZIMMediaMessage>(messagePtr);
        mediaMessagePtr->fileDownloadUrl =
            std::get<std::string>(messageMap[FTValue("fileDownloadUrl")]);
        mediaMessagePtr->fileName = std::get<std::string>(messageMap[FTValue("fileName")]);
        (*mediaMessagePtr.get()).*get(ZIM_FriendlyGet_fileUID()) =
            std::get<std::string>(messageMap[FTValue("fileUID")]);
        (*mediaMessagePtr.get()).*get(ZIM_FriendlyGet_fileSize()) =
            (long long)ZIMPluginConverter::cnvFTValueToInt64(messageMap[FTValue("fileSize")]);
    }

    (*messagePtr.get()).*get(ZIM_FriendlyGet_msgType()) = msgType;
    (*messagePtr.get()).*get(ZIM_FriendlyGet_senderUserID()) =
        std::get<std::string>(messageMap[FTValue("senderUserID")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_conversationID()) =
        std::get<std::string>(messageMap[FTValue("conversationID")]);
    messagePtr->extendedData = std::get<std::string>(messageMap[FTValue("extendedData")]);
    messagePtr->localExtendedData = std::get<std::string>(messageMap[FTValue("localExtendedData")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_direction()) =
        (ZIMMessageDirection)ZIMPluginConverter::cnvFTValueToInt32(
            messageMap[FTValue("direction")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_sentStatus()) =
        (ZIMMessageSentStatus)ZIMPluginConverter::cnvFTValueToInt32(
            messageMap[FTValue("sentStatus")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_conversationType()) =
        (ZIMConversationType)ZIMPluginConverter::cnvFTValueToInt32(
            messageMap[FTValue("conversationType")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_isUserInserted()) =
        (bool)std::get<bool>(messageMap[FTValue("isUserInserted")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_messageID()) =
        (long long)ZIMPluginConverter::cnvFTValueToInt64(messageMap[FTValue("messageID")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_localMessageID()) =
        (long long)ZIMPluginConverter::cnvFTValueToInt64(messageMap[FTValue("localMessageID")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_messageSeq()) =
        (long long)ZIMPluginConverter::cnvFTValueToInt64(messageMap[FTValue("messageSeq")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_timestamp()) =
        (unsigned long long)ZIMPluginConverter::cnvFTValueToInt64(messageMap[FTValue("timestamp")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_orderKey()) =
        (long long)ZIMPluginConverter::cnvFTValueToInt64(messageMap[FTValue("orderKey")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_receiptStatus()) =
        (ZIMMessageReceiptStatus)ZIMPluginConverter::cnvFTValueToInt32(
            messageMap[FTValue("receiptStatus")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_isBroadcastMessage()) =
        (bool)std::get<bool>(messageMap[FTValue("isBroadcastMessage")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_cbInnerID()) =
        std::get<std::string>(messageMap[FTValue("cbInnerID")]);
    messagePtr->isMentionAll = (bool)std::get<bool>(messageMap[FTValue("isMentionAll")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_isServerMessage()) =
        (bool)std::get<bool>(messageMap[FTValue("isServerMessage")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_isGroupTargetedMessage()) =
        (bool)std::get<bool>(messageMap[FTValue("isGroupTargetedMessage")]);
    messagePtr->mentionedUserIDs =
        cnvFTArrayToStlVector(std::get<FTArray>(messageMap[FTValue("mentionedUserIDs")]));
    if (std::holds_alternative<FTMap>(messageMap[FTValue("repliedInfo")])) {
        (*messagePtr.get()).*get(ZIM_FriendlyGet_repliedInfo()) =
            cnvZIMMessageRepliedInfoToObject(std::get<FTMap>(messageMap[FTValue("repliedInfo")]));
    }

    (*messagePtr.get()).*get(ZIM_FriendlyGet_rootRepliedCount()) =
        (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
            messageMap[FTValue("rootRepliedCount")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_editorUserID()) =
        std::get<std::string>(messageMap[FTValue("editorUserID")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_editedTime()) =
        (long long)ZIMPluginConverter::cnvFTValueToInt64(messageMap[FTValue("editedTime")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_pinnedUserID()) =
        std::get<std::string>(messageMap[FTValue("pinnedUserID")]);
    (*messagePtr.get()).*get(ZIM_FriendlyGet_pinnedTime()) =
        (long long)ZIMPluginConverter::cnvFTValueToInt64(messageMap[FTValue("pinnedTime")]);
    messagePtr->destructTime =
        (long long)ZIMPluginConverter::cnvFTValueToInt64(messageMap[FTValue("destructTime")]);

    return messagePtr;
}

ZIMLoginConfig ZIMPluginConverter::cnvZIMLoginConfigToObject(FTMap configMap) {
    ZIMLoginConfig loginConfig;
    loginConfig.userName = std::get<std::string>(configMap[FTValue("userName")]);
    loginConfig.token = std::get<std::string>(configMap[FTValue("token")]);
    loginConfig.isOfflineLogin = std::get<bool>(configMap[FTValue("isOfflineLogin")]);
    loginConfig.customStatus = std::get<std::string>(configMap[FTValue("customStatus")]);
    loginConfig.customStatusDuration =
        cnvFTValueToInt64(configMap[FTValue("customStatusDuration")]);
    return loginConfig;
}

std::shared_ptr<ZIMPushConfig> ZIMPluginConverter::cnvZIMPushConfigToObject(
    FTMap configMap, std::shared_ptr<ZIMVoIPConfig> &voIPConfigPtr,
    std::shared_ptr<ZIMOfflinePushPrivateMessageTemplate> &templatePtr) {
    auto config = std::make_shared<ZIMPushConfig>();
    config->title = std::get<std::string>(configMap[FTValue("title")]);
    config->content = std::get<std::string>(configMap[FTValue("content")]);
    config->payload = std::get<std::string>(configMap[FTValue("payload")]);
    config->resourcesID = std::get<std::string>(configMap[FTValue("resourcesID")]);
    config->threadID = std::get<std::string>(configMap[FTValue("threadID")]);
    config->enableBadge = std::get<bool>(configMap[FTValue("enableBadge")]);
    config->badgeIncrement =
        ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("badgeIncrement")]);

    if (std::holds_alternative<std::monostate>(configMap[FTValue("voIPConfig")])) {
        voIPConfigPtr = nullptr;
        config->voIPConfig = nullptr;
    } else {
        voIPConfigPtr =
            cnvZIMVoIPConfigConfigToObject(std::get<FTMap>(configMap[FTValue("voIPConfig")]));
        config->voIPConfig = voIPConfigPtr.get();
    }

    if (std::holds_alternative<std::monostate>(configMap[FTValue("privateMessageTemplate")])) {
        templatePtr = nullptr;
        config->privateMessageTemplate = nullptr;
    } else {
        templatePtr = cnvZIMOfflinePushPrivateMessageTemplateToObject(
            std::get<FTMap>(configMap[FTValue("privateMessageTemplate")]));
        config->privateMessageTemplate = templatePtr.get();
    }
    return config;
}

FTArray ZIMPluginConverter::cnvZIMMessageListToArray(
    const std::vector<std::shared_ptr<ZIMMessage>> &messageList) {
    FTArray messageArray;
    for (auto &message : messageList) {
        auto messageMap = cnvZIMMessageObjectToMap(message.get());
        if (std::holds_alternative<FTMap>(messageMap)) {
            messageArray.emplace_back(messageMap);
        }
    }

    return messageArray;
}

FTMap ZIMPluginConverter::cnvZIMMessageReceiptInfoToMap(
    const ZIMMessageReceiptInfo &messageReceiptInfo) {
    FTMap infoMap;

    infoMap[FTValue("conversationType")] = FTValue(messageReceiptInfo.conversationType);
    infoMap[FTValue("conversationID")] = FTValue(messageReceiptInfo.conversationID);
    infoMap[FTValue("messageID")] = FTValue((int64_t)messageReceiptInfo.messageID);
    infoMap[FTValue("status")] = FTValue(messageReceiptInfo.status);
    infoMap[FTValue("readMemberCount")] = FTValue((int32_t)messageReceiptInfo.readMemberCount);
    infoMap[FTValue("unreadMemberCount")] = FTValue((int32_t)messageReceiptInfo.unreadMemberCount);
    infoMap[FTValue("deliveredMemberCount")] =
        FTValue((int32_t)messageReceiptInfo.deliveredMemberCount);
    infoMap[FTValue("isSelfOperated")] = FTValue(messageReceiptInfo.isSelfOperated);
    infoMap[FTValue("readTime")] = FTValue((int64_t)messageReceiptInfo.readTime);
    return infoMap;
}

FTArray ZIMPluginConverter::cnvZIMMessageReceiptInfoListToArray(
    const std::vector<ZIMMessageReceiptInfo> &infos) {
    FTArray infosArray;
    for (auto &info : infos) {
        auto infoMap = cnvZIMMessageReceiptInfoToMap(info);
        infosArray.emplace_back(infoMap);
    }
    return infosArray;
}

std::vector<std::shared_ptr<ZIMMessage>>
ZIMPluginConverter::cnvZIMMessageArrayToObjectList(FTArray messageArray) {
    std::vector<std::shared_ptr<ZIMMessage>> messageList;

    for (auto &messageMap : messageArray) {
        if (std::holds_alternative<FTMap>(messageMap)) {
            auto messagePtr =
                ZIMPluginConverter::cnvZIMMessageToObject(std::get<FTMap>(messageMap));
            messageList.emplace_back(messagePtr);
        }
    }

    return messageList;
}

ZIMRoomInfo ZIMPluginConverter::cnvZIMRoomInfoToObject(FTMap infoMap) {
    ZIMRoomInfo roomInfo;
    roomInfo.roomID = std::get<std::string>(infoMap[FTValue("roomID")]);
    roomInfo.roomName = std::get<std::string>(infoMap[FTValue("roomName")]);

    return roomInfo;
}

FTMap ZIMPluginConverter::cnvZIMRoomInfoToMap(const ZIMRoomInfo &roomInfo) {
    FTMap roomInfoMap;
    roomInfoMap[FTValue("roomID")] = FTValue(roomInfo.roomID);
    roomInfoMap[FTValue("roomName")] = FTValue(roomInfo.roomName);

    return roomInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMRoomFullInfoToMap(const ZIMRoomFullInfo &roomInfo) {
    FTMap roomFullInfoMap;

    auto roomInfoMap = cnvZIMRoomInfoToMap(roomInfo.baseInfo);
    roomFullInfoMap[FTValue("baseInfo")] = roomInfoMap;

    return roomFullInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMRoomAttributesUpdateInfoToMap(
    const ZIMRoomAttributesUpdateInfo &updateInfo) {
    FTMap roomAttrInfoMap;
    roomAttrInfoMap[FTValue("action")] = FTValue((int32_t)updateInfo.action);
    roomAttrInfoMap[FTValue("roomAttributes")] = cnvSTLMapToFTMap(updateInfo.roomAttributes);

    return roomAttrInfoMap;
}

FTArray ZIMPluginConverter::cnvZIMRoomAttributesUpdateInfoListToArray(
    const std::vector<ZIMRoomAttributesUpdateInfo> &updateInfoList) {
    FTArray roomAttrInfoArray;
    for (auto &updateInfo : updateInfoList) {
        FTMap updateInfoMap = cnvZIMRoomAttributesUpdateInfoToMap(updateInfo);
        roomAttrInfoArray.emplace_back(updateInfoMap);
    }

    return roomAttrInfoArray;
}

ZIMRoomMemberAttributesSetConfig
ZIMPluginConverter::cnvZIMRoomMemberAttributesSetConfigToObject(FTMap configMap) {
    ZIMRoomMemberAttributesSetConfig config;
    config.isDeleteAfterOwnerLeft = std::get<bool>(configMap[FTValue("isDeleteAfterOwnerLeft")]);
    return config;
}

ZIMRoomMemberAttributesQueryConfig
ZIMPluginConverter::cnvZIMRoomMemberAttributesQueryConfigToObject(FTMap configMap) {
    ZIMRoomMemberAttributesQueryConfig config;
    config.nextFlag = std::get<std::string>(configMap[FTValue("nextFlag")]);
    config.count = ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("count")]);
    return config;
}

FTMap ZIMPluginConverter::cnvZIMRoomMemberAttributesInfoToMap(
    const ZIMRoomMemberAttributesInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("userID")] = info.userID;
    infoMap[FTValue("attributes")] = cnvSTLMapToFTMap(info.attributes);
    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMRoomMemberAttributesOperatedInfoToMap(
    const ZIMRoomMemberAttributesOperatedInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("attributesInfo")] =
        ZIMPluginConverter::cnvZIMRoomMemberAttributesInfoToMap(info.attributesInfo);
    infoMap[FTValue("errorKeys")] = ZIMPluginConverter::cnvStlVectorToFTArray(info.errorKeys);
    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMRoomMemberAttributesUpdateInfoToMap(
    const ZIMRoomMemberAttributesUpdateInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("attributesInfo")] =
        ZIMPluginConverter::cnvZIMRoomMemberAttributesInfoToMap(info.attributesInfo);
    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMRoomOperatedInfoToMap(const ZIMRoomOperatedInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("userID")] = info.userID;
    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMGroupInfoToMap(const ZIMGroupInfo &groupInfo) {
    FTMap groupInfoMap;
    groupInfoMap[FTValue("groupID")] = groupInfo.groupID;
    groupInfoMap[FTValue("groupName")] = groupInfo.groupName;
    groupInfoMap[FTValue("groupAvatarUrl")] = groupInfo.groupAvatarUrl;

    return groupInfoMap;
}

FTArray ZIMPluginConverter::cnvZIMGroupListToArray(const std::vector<ZIMGroup> &groupList) {
    FTArray groupArray;
    for (auto &group : groupList) {
        FTMap groupMap;
        groupMap[FTValue("baseInfo")] = cnvZIMGroupInfoToMap(group.baseInfo);
        groupMap[FTValue("notificationStatus")] = FTValue((int32_t)group.notificationStatus);
        groupMap[FTValue("groupAlias")] = group.groupAlias;

        groupArray.emplace_back(groupMap);
    }

    return groupArray;
}

FTMap ZIMPluginConverter::cnvZIMGroupOperatedInfoToMap(const ZIMGroupOperatedInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("userID")] = FTValue(info.userID);
    infoMap[FTValue("userName")] = FTValue(info.userName);
    infoMap[FTValue("memberNickname")] = FTValue(info.memberNickname);
    infoMap[FTValue("memberRole")] = FTValue((int32_t)info.memberRole);

    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMGroupVerifyInfoToMap(const ZIMGroupVerifyInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("joinMode")] = FTValue((int32_t)info.joinMode);
    infoMap[FTValue("inviteMode")] = FTValue((int32_t)info.inviteMode);
    infoMap[FTValue("beInviteMode")] = FTValue((int32_t)info.beInviteMode);
    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMGroupAttributesUpdateInfoToMap(
    const ZIMGroupAttributesUpdateInfo &updateInfo) {
    FTMap updateInfoMap;
    updateInfoMap[FTValue("action")] = FTValue(updateInfo.action);
    updateInfoMap[FTValue("groupAttributes")] = cnvSTLMapToFTMap(updateInfo.groupAttributes);

    return updateInfoMap;
}

FTArray ZIMPluginConverter::cnvZIMGroupAttributesUpdateInfoListToArray(
    const std::vector<ZIMGroupAttributesUpdateInfo> &updateInfoList) {
    FTArray updateInfoArray;
    for (auto &updateInfo : updateInfoList) {
        FTMap updateInfoMap = cnvZIMGroupAttributesUpdateInfoToMap(updateInfo);
        updateInfoArray.emplace_back(updateInfoMap);
    }

    return updateInfoArray;
}

FTMap ZIMPluginConverter::convZIMGroupEnterInfo(const ZIMGroupEnterInfo &groupEnterInfo) {
    FTMap groupEnterInfoMap;

    groupEnterInfoMap[FTValue("enterTime")] = FTValue((int64_t)groupEnterInfo.enterTime);
    groupEnterInfoMap[FTValue("enterType")] = FTValue((int32_t)groupEnterInfo.enterType);
    if (groupEnterInfo.operatedUser != nullptr) {
        groupEnterInfoMap[FTValue("operatedUser")] =
            cnvZIMGroupMemberSimpleInfoToMap(groupEnterInfo.operatedUser);
    }
    return groupEnterInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMGroupMemberInfoToMap(const ZIMGroupMemberInfo &memberInfo) {
    FTMap groupMemberInfoMap;

    groupMemberInfoMap[FTValue("userID")] = FTValue(memberInfo.userID);
    groupMemberInfoMap[FTValue("userName")] = FTValue(memberInfo.userName);
    groupMemberInfoMap[FTValue("userAvatarUrl")] = FTValue(memberInfo.userAvatarUrl);
    groupMemberInfoMap[FTValue("userExtendedData")] = FTValue(memberInfo.userExtendedData);
    groupMemberInfoMap[FTValue("memberNickname")] = FTValue(memberInfo.memberNickname);
    groupMemberInfoMap[FTValue("memberRole")] = FTValue((int32_t)memberInfo.memberRole);
    groupMemberInfoMap[FTValue("muteExpiredTime")] = FTValue((int64_t)memberInfo.muteExpiredTime);
    groupMemberInfoMap[FTValue("groupEnterInfo")] =
        convZIMGroupEnterInfo(memberInfo.groupEnterInfo);

    return groupMemberInfoMap;
}

FTArray ZIMPluginConverter::cnvZIMGroupMemberInfoListToArray(
    const std::vector<ZIMGroupMemberInfo> &memberList) {
    FTArray groupMemberArray;

    for (auto &groupMemberInfo : memberList) {
        FTMap groupMemberMap = cnvZIMGroupMemberInfoToMap(groupMemberInfo);
        groupMemberArray.emplace_back(groupMemberMap);
    }
    return groupMemberArray;
}

FTMap ZIMPluginConverter::cnvZIMGroupFullInfoToMap(const ZIMGroupFullInfo &groupInfo) {
    FTMap groupFullInfoMap;

    groupFullInfoMap[FTValue("baseInfo")] = cnvZIMGroupInfoToMap(groupInfo.baseInfo);
    groupFullInfoMap[FTValue("groupNotice")] = FTValue(groupInfo.groupNotice);
    groupFullInfoMap[FTValue("groupAlias")] = FTValue(groupInfo.groupAlias);
    groupFullInfoMap[FTValue("groupAttributes")] = cnvSTLMapToFTMap(groupInfo.groupAttributes);
    groupFullInfoMap[FTValue("notificationStatus")] =
        FTValue((int32_t)groupInfo.notificationStatus);
    groupFullInfoMap[FTValue("mutedInfo")] = cnvZIMGroupMuteInfoToMap(groupInfo.mutedInfo);
    groupFullInfoMap[FTValue("verifyInfo")] = cnvZIMGroupVerifyInfoToMap(groupInfo.verifyInfo);
    groupFullInfoMap[FTValue("createTime")] = FTValue(groupInfo.createTime);
    groupFullInfoMap[FTValue("maxMemberCount")] = FTValue(groupInfo.maxMemberCount);

    return groupFullInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMCallUserInfoToMap(const ZIMCallUserInfo &userInfo) {
    FTMap userInfoMap;
    userInfoMap[FTValue("userID")] = FTValue(userInfo.userID);
    userInfoMap[FTValue("state")] = FTValue((int32_t)userInfo.state);
    userInfoMap[FTValue("extendedData")] = FTValue(userInfo.extendedData);
    return userInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMCallInfoToMap(const ZIMCallInfo &callInfo) {
    FTMap callInfoMap;
    callInfoMap[FTValue("callID")] = FTValue(callInfo.callID);
    callInfoMap[FTValue("caller")] = FTValue(callInfo.caller);
    callInfoMap[FTValue("inviter")] = FTValue(callInfo.inviter);
    callInfoMap[FTValue("createTime")] = FTValue((int64_t)callInfo.createTime);
    //callInfoMap[FTValue("callDuration")] = FTValue((int64_t)callInfo.callDuration);
    //callInfoMap[FTValue("userDuration")] = FTValue((int64_t)callInfo.userDuration);
    //callInfoMap[FTValue("timeout")] = FTValue((int32_t)callInfo.timeout);
    callInfoMap[FTValue("endTime")] = FTValue((int64_t)callInfo.endTime);
    callInfoMap[FTValue("state")] = FTValue((int32_t)callInfo.state);
    callInfoMap[FTValue("mode")] = FTValue((int32_t)callInfo.mode);
    callInfoMap[FTValue("callUserList")] = cnvZIMCallUserInfoListToArray(callInfo.callUserList);
    callInfoMap[FTValue("extendedData")] = FTValue(callInfo.extendedData);

    return callInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMCallInvitationCreatedInfoToMap(
    const ZIMCallInvitationCreatedInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("mode")] = FTValue((int32_t)info.mode);
    infoMap[FTValue("caller")] = FTValue(info.caller);
    infoMap[FTValue("extendedData")] = FTValue(info.extendedData);
    infoMap[FTValue("timeout")] = FTValue((int32_t)info.timeout);
    infoMap[FTValue("createTime")] = FTValue((int64_t)info.createTime);
    infoMap[FTValue("callUserList")] = cnvZIMCallUserInfoListToArray(info.callUserList);
    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMCallEndSentInfoToMap(const ZIMCallEndedSentInfo &callEndSentInfo) {
    FTMap callInfoMap;
    callInfoMap[FTValue("createTime")] = FTValue((int64_t)callEndSentInfo.createTime);
    callInfoMap[FTValue("acceptTime")] = FTValue((int64_t)callEndSentInfo.acceptTime);
    callInfoMap[FTValue("endTime")] = FTValue((int64_t)callEndSentInfo.endTime);
    //callInfoMap[FTValue("callDuration")] = FTValue((int64_t)callEndedSentInfo.callDuration);
    //callInfoMap[FTValue("userDuration")] = FTValue((int64_t)callEndedSentInfo.userDuration);

    return callInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMCallJoinSentInfoToMap(const ZIMCallJoinSentInfo &callJoinSentInfo) {
    FTMap callInfoMap;
    callInfoMap[FTValue("createTime")] = FTValue((int64_t)callJoinSentInfo.createTime);
    callInfoMap[FTValue("joinTime")] = FTValue((int64_t)callJoinSentInfo.joinTime);
    callInfoMap[FTValue("extendedData")] = FTValue(callJoinSentInfo.extendedData);
    callInfoMap[FTValue("callUserList")] =
        cnvZIMCallUserInfoListToArray(callJoinSentInfo.callUserList);

    return callInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMCallQuitSentInfoToMap(const ZIMCallQuitSentInfo &callQuitSentInfo) {
    FTMap callInfoMap;
    callInfoMap[FTValue("createTime")] = FTValue((int64_t)callQuitSentInfo.createTime);
    callInfoMap[FTValue("acceptTime")] = FTValue((int64_t)callQuitSentInfo.acceptTime);
    callInfoMap[FTValue("quitTime")] = FTValue((int64_t)callQuitSentInfo.quitTime);

    return callInfoMap;
}

FTArray ZIMPluginConverter::cnvZIMErrorUserInfoListToArray(
    const std::vector<ZIMErrorUserInfo> &errorUserInfoList) {
    FTArray errorUserInfoArray;
    for (auto &user : errorUserInfoList) {
        FTMap userMap = cnvZIMErrorUserInfoToMap(user);
        errorUserInfoArray.emplace_back(userMap);
    }

    return errorUserInfoArray;
}

FTArray ZIMPluginConverter::cnvZIMCallUserInfoListToArray(
    const std::vector<ZIMCallUserInfo> &callUserList) {
    FTArray callUserArray;
    for (auto &user : callUserList) {
        FTMap userMap = cnvZIMCallUserInfoToMap(user);
        callUserArray.emplace_back(userMap);
    }

    return callUserArray;
}

FTMap ZIMPluginConverter::cnvZIMCallInvitationSentInfoToMap(const ZIMCallInvitationSentInfo &info) {
    FTMap sentInfoMap;
    sentInfoMap[FTValue("timeout")] = FTValue((int32_t)info.timeout);
    sentInfoMap[FTValue("errorUserList")] = cnvZIMErrorUserInfoListToArray(info.errorUserList);

    return sentInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMCallingInvitationSentInfoToMap(
    const ZIMCallingInvitationSentInfo &info) {
    FTMap sentInfoMap;
    sentInfoMap[FTValue("errorUserList")] = cnvZIMErrorUserInfoListToArray(info.errorUserList);

    return sentInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMCallInvitationEndedInfoToMap(
    const ZIMCallInvitationEndedInfo &info) {
    FTMap sentInfoMap;
    sentInfoMap[FTValue("caller")] = FTValue(info.caller);
    sentInfoMap[FTValue("operatedUserID")] = FTValue(info.operatedUserID);
    sentInfoMap[FTValue("extendedData")] = FTValue(info.extendedData);
    sentInfoMap[FTValue("mode")] = FTValue((int32_t)info.mode);
    sentInfoMap[FTValue("endTime")] = FTValue((int64_t)info.endTime);
    return sentInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMCallUserStateChangedInfoToMap(
    const ZIMCallUserStateChangeInfo &info) {
    FTMap sentInfoMap;
    sentInfoMap[FTValue("callUserList")] = cnvZIMCallUserInfoListToArray(info.callUserList);
    return sentInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMCallInvitationTimeoutInfoToMap(
    const ZIMCallInvitationTimeoutInfo &info) {
    FTMap sentInfoMap;
    sentInfoMap[FTValue("mode")] = FTValue((int32_t)info.mode);
    return sentInfoMap;
}

ZIMRoomAdvancedConfig ZIMPluginConverter::cnvZIMRoomAdvancedConfigToObject(FTMap configMap) {
    ZIMRoomAdvancedConfig config;
    config.roomDestroyDelayTime =
        ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("roomDestroyDelayTime")]);

    auto roomAttrsMap = std::get<FTMap>(configMap[FTValue("roomAttributes")]);
    for (auto &roomAttr : roomAttrsMap) {
        auto key = std::get<std::string>(roomAttr.first);
        auto value = std::get<std::string>(roomAttr.second);
        config.roomAttributes[key] = value;
    }

    return config;
}

ZIMRoomMemberQueryConfig ZIMPluginConverter::cnvZIMRoomMemberQueryConfigToObject(FTMap configMap) {
    ZIMRoomMemberQueryConfig config;
    config.count = ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("count")]);
    config.nextFlag = std::get<std::string>(configMap[FTValue("nextFlag")]);

    return config;
}

ZIMRoomAttributesSetConfig
ZIMPluginConverter::cnvZIMRoomAttributesSetConfigToObject(FTMap configMap) {
    ZIMRoomAttributesSetConfig config;
    config.isDeleteAfterOwnerLeft = std::get<bool>(configMap[FTValue("isDeleteAfterOwnerLeft")]);
    config.isForce = std::get<bool>(configMap[FTValue("isForce")]);
    config.isUpdateOwner = std::get<bool>(configMap[FTValue("isUpdateOwner")]);

    return config;
}

ZIMRoomAttributesDeleteConfig
ZIMPluginConverter::cnvZIMRoomAttributesDeleteConfigToObject(FTMap configMap) {
    ZIMRoomAttributesDeleteConfig config;
    config.isForce = std::get<bool>(configMap[FTValue("isForce")]);

    return config;
}

ZIMRoomAttributesBatchOperationConfig
ZIMPluginConverter::cnvZIMRoomAttributesBatchOperationConfigToObject(FTMap configMap) {
    ZIMRoomAttributesBatchOperationConfig config;
    config.isDeleteAfterOwnerLeft = std::get<bool>(configMap[FTValue("isDeleteAfterOwnerLeft")]);
    config.isForce = std::get<bool>(configMap[FTValue("isForce")]);
    config.isUpdateOwner = std::get<bool>(configMap[FTValue("isUpdateOwner")]);

    return config;
}

ZIMGroupInfo ZIMPluginConverter::cnvZIMGroupInfoToObject(FTMap infoMap) {
    ZIMGroupInfo info;
    info.groupID = std::get<std::string>(infoMap[FTValue("groupID")]);
    info.groupName = std::get<std::string>(infoMap[FTValue("groupName")]);
    info.groupAvatarUrl = std::get<std::string>(infoMap[FTValue("groupAvatarUrl")]);

    return info;
}

ZIMGroupAdvancedConfig ZIMPluginConverter::cnvZIMGroupAdvancedConfigToObject(FTMap configMap) {
    ZIMGroupAdvancedConfig config;
    config.groupNotice = std::get<std::string>(configMap[FTValue("groupNotice")]);
    if (std::holds_alternative<std::monostate>(configMap[FTValue("groupAttributes")])) {
        config.groupAttributes = std::unordered_map<std::string, std::string>();
    } else {
        config.groupAttributes =
            cnvFTMapToSTLMap(std::get<FTMap>(configMap[FTValue("groupAttributes")]));
    }
    config.maxMemberCount =
        (int)ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("maxMemberCount")]);
    config.joinMode =
        (ZIMGroupJoinMode)ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("joinMode")]);
    config.inviteMode =
        (ZIMGroupInviteMode)ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("inviteMode")]);
    config.beInviteMode = (ZIMGroupBeInviteMode)ZIMPluginConverter::cnvFTValueToInt32(
        configMap[FTValue("beInviteMode")]);
    return config;
}

ZIMGroupMemberQueryConfig
ZIMPluginConverter::cnvZIMGroupMemberQueryConfigToObject(FTMap configMap) {
    ZIMGroupMemberQueryConfig config;
    config.count = (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("count")]);
    config.nextFlag =
        (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("nextFlag")]);

    return config;
}

ZIMGroupMessageReceiptMemberQueryConfig
ZIMPluginConverter::cnvZIMGroupMessageReceiptMemberQueryConfigMapToObject(FTMap configMap) {
    ZIMGroupMessageReceiptMemberQueryConfig config;
    config.count = std::get<int32_t>(configMap[FTValue("count")]);
    config.nextFlag = std::get<int32_t>(configMap[FTValue("nextFlag")]);
    return config;
}

ZIMGroupMessageReceiptMemberListQueryConfig
ZIMPluginConverter::cnvZIMGroupMessageReceiptMemberListQueryConfigMapToObject(FTMap configMap) {
    ZIMGroupMessageReceiptMemberListQueryConfig config;

    config.nextFlag = std::get<int32_t>(configMap[FTValue("nextFlag")]);
    config.filterType = static_cast<ZIMMessageReceiptFilterType>(
        std::get<int32_t>(configMap[FTValue("filterType")]));
    return config;
}

ZIMMessageSearchConfig ZIMPluginConverter::cnvZIMMessageSearchConfigMapToObject(FTMap configMap) {
    ZIMMessageSearchConfig config;
    std::shared_ptr<ZIMMessage> nextMessagePtr = nullptr;
    if (std::holds_alternative<std::monostate>(configMap[FTValue("nextMessage")])) {
        config.nextMessage = nullptr;
    } else {
        auto nextMessageMap = std::get<FTMap>(configMap[FTValue("nextMessage")]);
        nextMessagePtr = ZIMPluginConverter::cnvZIMMessageToObject(nextMessageMap);
        config.nextMessage = nextMessagePtr;
    }
    config.count = (unsigned int)std::get<int32_t>(configMap[FTValue("count")]);
    config.order = (ZIMMessageOrder)std::get<int32_t>(configMap[FTValue("order")]);
    config.keywords = ZIMPluginConverter::cnvFTArrayToStlVector(
        std::get<FTArray>(configMap[FTValue("keywords")]));
    config.senderUserIDs = ZIMPluginConverter::cnvFTArrayToStlVector(
        std::get<FTArray>(configMap[FTValue("senderUserIDs")]));
    for (auto &msgTypeObj : std::get<FTArray>(configMap[FTValue("messageTypes")])) {
        auto msgType = (ZIMMessageType)std::get<int32_t>(msgTypeObj);
        config.messageTypes.emplace_back(msgType);
    }
    for (auto &subMsgTypeObj : std::get<FTArray>(configMap[FTValue("subMessageTypes")])) {
        auto subMsgType = (unsigned int)std::get<int32_t>(subMsgTypeObj);
        config.subMessageTypes.emplace_back(subMsgType);
    }
    config.startTime = cnvFTValueToInt64(configMap[FTValue("startTime")]);
    config.endTime = cnvFTValueToInt64(configMap[FTValue("endTime")]);

    return config;
}

ZIMConversationSearchConfig
ZIMPluginConverter::cnvZIMConversationSearchConfigMapToObject(FTMap configMap) {
    ZIMConversationSearchConfig config;
    config.mode =
        static_cast<ZIMConversationSearchMode>(std::get<int32_t>(configMap[FTValue("mode")]));
    config.nextFlag = (unsigned int)std::get<int32_t>(configMap[FTValue("nextFlag")]);
    config.totalConversationCount = std::get<int32_t>(configMap[FTValue("totalConversationCount")]);
    config.conversationMessageCount =
        std::get<int32_t>(configMap[FTValue("conversationMessageCount")]);
    config.keywords = ZIMPluginConverter::cnvFTArrayToStlVector(
        std::get<FTArray>(configMap[FTValue("keywords")]));
    config.senderUserIDs = ZIMPluginConverter::cnvFTArrayToStlVector(
        std::get<FTArray>(configMap[FTValue("senderUserIDs")]));

    for (auto &msgTypeObj : std::get<FTArray>(configMap[FTValue("messageTypes")])) {
        auto msgType = (ZIMMessageType)std::get<int32_t>(msgTypeObj);
        config.messageTypes.emplace_back(msgType);
    }

    for (auto &subMsgTypeObj : std::get<FTArray>(configMap[FTValue("subMessageTypes")])) {
        auto subMsgType = (unsigned int)std::get<int32_t>(subMsgTypeObj);
        config.subMessageTypes.emplace_back(subMsgType);
    }

    config.startTime = cnvFTValueToInt64(configMap[FTValue("startTime")]);
    config.endTime = cnvFTValueToInt64(configMap[FTValue("endTime")]);

    return config;
}

ZIMGroupSearchConfig ZIMPluginConverter::cnvZIMGroupSearchConfigMapToObject(FTMap configMap) {
    ZIMGroupSearchConfig config;
    config.nextFlag = (unsigned int)std::get<int32_t>(configMap[FTValue("nextFlag")]);
    config.count = std::get<int32_t>(configMap[FTValue("count")]);
    config.keywords = ZIMPluginConverter::cnvFTArrayToStlVector(
        std::get<FTArray>(configMap[(FTValue("keywords"))]));
    config.isAlsoMatchGroupMemberUserName =
        std::get<bool>(configMap[FTValue("isAlsoMatchGroupMemberUserName")]);
    config.isAlsoMatchGroupMemberNickname =
        std::get<bool>(configMap[FTValue("isAlsoMatchGroupMemberNickname")]);

    return config;
}

std::shared_ptr<ZIMOfflinePushPrivateMessageTemplate>
ZIMPluginConverter::cnvZIMOfflinePushPrivateMessageTemplateToObject(FTMap configMap) {
    std::shared_ptr<ZIMOfflinePushPrivateMessageTemplate> config =
        std::make_shared<ZIMOfflinePushPrivateMessageTemplate>();
    config->templateID = std::get<std::string>(configMap[FTValue("templateID")]);
    config->titleParameters = std::get<std::string>(configMap[FTValue("titleParameters")]);
    config->contentParameters = std::get<std::string>(configMap[FTValue("contentParameters")]);
    return config;
}

std::shared_ptr<ZIMVoIPConfig> ZIMPluginConverter::cnvZIMVoIPConfigConfigToObject(FTMap configMap) {
    std::shared_ptr<ZIMVoIPConfig> config = std::make_shared<ZIMVoIPConfig>();
    config->iOSVoIPHandleType =
        (ZIMCXHandleType)std::get<int32_t>(configMap[FTValue("iOSVoIPHandleType")]);
    config->iOSVoIPHandleValue = std::get<std::string>(configMap[FTValue("iOSVoIPHandleValue")]);
    config->iOSVoIPHasVideo = std::get<bool>(configMap[FTValue("iOSVoIPHasVideo")]);

    return config;
}

ZIMGroupMemberSearchConfig
ZIMPluginConverter::cnvZIMGroupMemberSearchConfigMapToObject(FTMap configMap) {
    ZIMGroupMemberSearchConfig config;
    config.nextFlag = (unsigned int)std::get<int32_t>(configMap[FTValue("nextFlag")]);
    config.count = std::get<int32_t>(configMap[FTValue("count")]);
    config.keywords = ZIMPluginConverter::cnvFTArrayToStlVector(
        std::get<FTArray>(configMap[FTValue("keywords")]));
    config.isAlsoMatchGroupMemberNickname =
        std::get<bool>(configMap[FTValue("isAlsoMatchGroupMemberNickname")]);

    return config;
}

FTArray ZIMPluginConverter::cnvZIMConversationSearchInfoListToArray(
    const std::vector<ZIMConversationSearchInfo> &conversationSearchInfoList) {
    FTArray searchInfoArray;
    for (auto &convInfo : conversationSearchInfoList) {
        FTMap convSearchInfoMap;
        convSearchInfoMap[FTValue("conversationID")] = FTValue(convInfo.conversationID);
        convSearchInfoMap[FTValue("conversationType")] = FTValue(convInfo.conversationType);
        convSearchInfoMap[FTValue("conversation")] =
            ZIMPluginConverter::cnvZIMConversationToMap(convInfo.conversation);
        convSearchInfoMap[FTValue("totalMessageCount")] =
            FTValue((int32_t)convInfo.totalMessageCount);
        convSearchInfoMap[FTValue("messageList")] =
            ZIMPluginConverter::cnvZIMMessageListToArray(convInfo.messageList);
        searchInfoArray.emplace_back(convSearchInfoMap);
    }

    return searchInfoArray;
}

FTMap ZIMPluginConverter::cnvZIMConversationsAllDeletedInfoToMap(
    const ZIMConversationsAllDeletedInfo &info) {
    FTMap sentInfoMap;
    sentInfoMap[FTValue("count")] = FTValue((int32_t)info.count);
    return sentInfoMap;
}

FTArray ZIMPluginConverter::cnvZIMGroupSearchInfoListToArray(
    const std::vector<ZIMGroupSearchInfo> &groupSearchInfoList) {
    FTArray searchInfoArray;
    for (auto &groupSearchInfo : groupSearchInfoList) {
        FTMap groupSearchInfoMap;
        groupSearchInfoMap[FTValue("groupInfo")] =
            ZIMPluginConverter::cnvZIMGroupInfoToMap(groupSearchInfo.groupInfo);
        groupSearchInfoMap[FTValue("userList")] =
            ZIMPluginConverter::cnvZIMGroupMemberInfoListToArray(groupSearchInfo.userList);
        searchInfoArray.emplace_back(groupSearchInfoMap);
    }

    return searchInfoArray;
}

FTMap ZIMPluginConverter::cnvZIMMessageReactionToMap(const ZIMMessageReaction &reaction) {
    FTMap reactionMap;
    reactionMap[FTValue("conversationID")] = FTValue(reaction.conversationID);
    reactionMap[FTValue("conversationType")] = FTValue(reaction.conversationType);
    reactionMap[FTValue("messageID")] = FTValue(reaction.messageID);
    reactionMap[FTValue("messageSeq")] = FTValue(reaction.messageSeq);
    reactionMap[FTValue("totalCount")] = FTValue((int32_t)reaction.totalCount);
    reactionMap[FTValue("reactionType")] = FTValue(reaction.reactionType);
    reactionMap[FTValue("isSelfIncluded")] = FTValue(reaction.isSelfIncluded);
    reactionMap[FTValue("userList")] =
        FTValue(ZIMPluginConverter::cnvZIMMessageReactionUserInfoListToArray(reaction.userList));
    reactionMap[FTValue("sumCount")] = FTValue((int32_t)reaction.sumCount);
    return reactionMap;
}

FTArray ZIMPluginConverter::cnvZIMMessageMentionedInfoToMap(
    const std::vector<ZIMMessageMentionedInfo> &infoList) {
    FTArray array;
    for (auto &info : infoList) {
        FTMap map;
        map[FTValue("type")] = FTValue(info.type);
        map[FTValue("fromUserID")] = FTValue(info.fromUserID);
        map[FTValue("messageID")] = FTValue(info.messageID);
        map[FTValue("messageSeq")] = FTValue(info.messageSeq);
        array.emplace_back(map);
    }
    return array;
}

FTMap ZIMPluginConverter::cnvZIMMessageReactionUserInfoToMap(
    const ZIMMessageReactionUserInfo &userInfo) {
    FTMap reactionMap;
    reactionMap[FTValue("userID")] = FTValue(userInfo.userID);
    return reactionMap;
}

FTMap ZIMPluginConverter::cnvZIMMessageDeletedInfoToMap(const ZIMMessageDeletedInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("conversationID")] = FTValue(info.conversationID);
    infoMap[FTValue("conversationType")] = FTValue(info.conversationType);
    infoMap[FTValue("messageDeleteType")] = FTValue(info.messageDeleteType);
    infoMap[FTValue("messageList")] =
        ZIMPluginConverter::cnvZIMMessageListToArray(info.messageList);
    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMMessageReceivedInfoToMap(const ZIMMessageReceivedInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("isOfflineMessage")] = FTValue(info.isOfflineMessage);
    infoMap[FTValue("conversationID")] = FTValue(info.conversationID);
    infoMap[FTValue("conversationType")] = FTValue(info.conversationType);
    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMGroupMuteInfoToMap(const ZIMGroupMuteInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("mode")] = FTValue(info.mode);
    infoMap[FTValue("expiredTime")] = FTValue((int64_t)info.expiredTime);
    infoMap[FTValue("roles")] = ZIMPluginConverter::cnvStlVectorToFTArray(info.roles);
    return infoMap;
}

flutter::EncodableValue
ZIMPluginConverter::cnvZIMGroupMuteInfoPtrToObj(const std::shared_ptr<ZIMGroupMuteInfo> infoPtr) {
    if (!infoPtr) {
        return FTValue(std::monostate());
    }

    FTMap muteInfoMap;

    muteInfoMap[FTValue("mode")] = FTValue(infoPtr->mode);
    muteInfoMap[FTValue("expiredTime")] = FTValue((int64_t)infoPtr->expiredTime);
    muteInfoMap[FTValue("roles")] = ZIMPluginConverter::cnvStlVectorToFTArray(infoPtr->roles);
    return muteInfoMap;
}

FTArray ZIMPluginConverter::cnvZIMMessageReactionListToArray(
    const std::vector<ZIMMessageReaction> &reactionList) {
    FTArray reactionArray;
    for (auto &reaction : reactionList) {
        FTMap reactionMap = ZIMPluginConverter::cnvZIMMessageReactionToMap(reaction);
        reactionArray.emplace_back(reactionMap);
    }
    return reactionArray;
}

FTArray ZIMPluginConverter::cnvZIMMessageReactionUserInfoListToArray(
    const std::vector<ZIMMessageReactionUserInfo> &reactionUserInfoList) {
    FTArray reactionUserInfoArray;
    for (auto &userInfo : reactionUserInfoList) {
        FTMap userInfoMap = ZIMPluginConverter::cnvZIMMessageReactionUserInfoToMap(userInfo);
        reactionUserInfoArray.emplace_back(userInfoMap);
    }
    return reactionUserInfoArray;
}

FTMap ZIMPluginConverter::mZIMMessageReactionSimpleInfo(const ZIMMessageReactionSimpleInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("reactionType")] = FTValue(info.reactionType);
    infoMap[FTValue("sumCount")] = FTValue((int32_t)info.sumCount);

    return infoMap;
}

FTArray ZIMPluginConverter::mZIMMessageReactionSimpleInfoList(
    const std::vector<ZIMMessageReactionSimpleInfo> &infoList) {
    FTArray simpleInfoArray;
    for (const auto &simpleInfo : infoList) {
        FTMap simpleInfoMap = ZIMPluginConverter::mZIMMessageReactionSimpleInfo(simpleInfo);
        simpleInfoArray.emplace_back(simpleInfoMap);
    }

    return simpleInfoArray;
}

FTArray ZIMPluginConverter::cnvZIMMessageReactionUserInfoListToArrayByUserFullInfoList(
    const std::vector<ZIMMessageReactionUserFullInfo> &infoList) {
    FTArray userInfoArray;
    for (const auto &userInfo : infoList) {
        FTMap userInfoMap;
        userInfoMap[FTValue("userID")] = FTValue(userInfo.userID);
        userInfoArray.emplace_back(userInfoMap);
    }

    return userInfoArray;
}

FTMap ZIMPluginConverter::mZIMMessageReactionUserFullInfo(
    const ZIMMessageReactionUserFullInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("userID")] = FTValue(info.userID);
    infoMap[FTValue("reactions")] =
        ZIMPluginConverter::mZIMMessageReactionSimpleInfoList(info.reactions);

    return infoMap;
}

FTArray ZIMPluginConverter::mZIMMessageReactionUserFullInfoList(
    const std::vector<ZIMMessageReactionUserFullInfo> &infoList) {
    FTArray userInfoArray;
    for (const auto &userInfo : infoList) {
        FTMap userInfoMap = ZIMPluginConverter::mZIMMessageReactionUserFullInfo(userInfo);
        userInfoArray.emplace_back(userInfoMap);
    }

    return userInfoArray;
}

FTMap ZIMPluginConverter::mZIMMessageReactionUserChangeInfo(
    const ZIMMessageReactionUserChangeInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("userID")] = FTValue(info.userID);
    infoMap[FTValue("reactionType")] = FTValue(info.reactionType);
    infoMap[FTValue("action")] = FTValue(info.action);
    infoMap[FTValue("sumCount")] = FTValue((int32_t)info.sumCount);

    return infoMap;
}

FTArray ZIMPluginConverter::mZIMMessageReactionUserChangeInfoList(
    const std::vector<ZIMMessageReactionUserChangeInfo> &infoList) {
    FTArray changeInfoArray;
    for (const auto &changeInfo : infoList) {
        FTMap changeInfoMap = ZIMPluginConverter::mZIMMessageReactionUserChangeInfo(changeInfo);
        changeInfoArray.emplace_back(changeInfoMap);
    }

    return changeInfoArray;
}

FTMap ZIMPluginConverter::mZIMMessageReactionChangeInfo(const ZIMMessageReactionChangeInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("message")] = ZIMPluginConverter::cnvZIMMessageObjectToMap(info.message.get());
    infoMap[FTValue("userChangeInfoList")] =
        ZIMPluginConverter::mZIMMessageReactionUserChangeInfoList(info.userChangeInfoList);

    return infoMap;
}

FTArray ZIMPluginConverter::mZIMMessageReactionChangeInfoList(
    const std::vector<ZIMMessageReactionChangeInfo> &infoList) {
    FTArray changeInfoArray;
    for (const auto &changeInfo : infoList) {
        FTMap changeInfoMap = ZIMPluginConverter::mZIMMessageReactionChangeInfo(changeInfo);
        changeInfoArray.emplace_back(changeInfoMap);
    }

    return changeInfoArray;
}

ZIMMessageReactionUserQueryConfig
ZIMPluginConverter::cnvZIMMessageReactionUserQueryConfigMapToObject(FTMap configMap) {
    ZIMMessageReactionUserQueryConfig config;
    config.nextFlag =
        (unsigned long long)ZIMPluginConverter::cnvFTValueToInt64(configMap[FTValue("nextFlag")]);
    config.count = (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("count")]);
    config.reactionType = std::get<std::string>(configMap[FTValue("reactionType")]);
    return config;
}

ZIMMessageReactionAddConfig ZIMPluginConverter::mZIMMessageReactionAddConfig(FTMap configMap) {
    ZIMMessageReactionAddConfig config;
    config.increaseCount =
        ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("increaseCount")]);

    return config;
}

ZIMBlacklistQueryConfig ZIMPluginConverter::cnvZIMBlacklistQueryConfigToObject(FTMap configMap) {
    ZIMBlacklistQueryConfig config;
    config.count = (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("count")]);
    config.nextFlag =
        (unsigned int)ZIMPluginConverter::cnvFTValueToInt64(configMap[FTValue("nextFlag")]);
    return config;
}

ZIMGroupMuteConfig ZIMPluginConverter::cnvZIMGroupMuteConfigToObject(FTMap configMap) {
    ZIMGroupMuteConfig config;
    config.mode = (ZIMGroupMuteMode)std::get<int32_t>(configMap[FTValue("mode")]);
    config.duration = std::get<int32_t>(configMap[FTValue("duration")]);
    config.roles = ZIMPluginConverter::cnvFTArrayToStlVectorInt(
        std::get<FTArray>(configMap[FTValue("roles")]));
    return config;
}

ZIMGroupJoinApplicationSendConfig
ZIMPluginConverter::cnvZIMGroupJoinApplicationSendConfigToObject(FTMap configMap) {
    ZIMGroupJoinApplicationSendConfig config{};
    config.wording = std::get<std::string>(configMap[FTValue("wording")]);
    if (std::holds_alternative<std::monostate>(configMap[FTValue("pushConfig")])) {
        config.pushConfig = nullptr;
    } else {
        std::shared_ptr<ZIMPushConfig> pushConfigPtr = nullptr;
        std::shared_ptr<ZIMVoIPConfig> voIPConfigPtr = nullptr;
        std::shared_ptr<ZIMOfflinePushPrivateMessageTemplate> templatePtr = nullptr;
        pushConfigPtr = ZIMPluginConverter::cnvZIMPushConfigToObject(
            std::get<FTMap>(configMap[FTValue("pushConfig")]), voIPConfigPtr, templatePtr);
        config.pushConfig = pushConfigPtr.get();
    }
    return config;
}

ZIMGroupJoinApplicationAcceptConfig
ZIMPluginConverter::cnvZIMGroupJoinApplicationAcceptConfigToObject(FTMap configMap) {
    ZIMGroupJoinApplicationAcceptConfig config{};
    if (std::holds_alternative<std::monostate>(configMap[FTValue("pushConfig")])) {
        config.pushConfig = nullptr;
    } else {
        std::shared_ptr<ZIMPushConfig> pushConfigPtr = nullptr;
        std::shared_ptr<ZIMVoIPConfig> voIPConfigPtr = nullptr;
        std::shared_ptr<ZIMOfflinePushPrivateMessageTemplate> templatePtr = nullptr;
        pushConfigPtr = ZIMPluginConverter::cnvZIMPushConfigToObject(
            std::get<FTMap>(configMap[FTValue("pushConfig")]), voIPConfigPtr, templatePtr);
        config.pushConfig = pushConfigPtr.get();
    }
    return config;
}

ZIMGroupJoinApplicationRejectConfig
ZIMPluginConverter::cnvZIMGroupJoinApplicationRejectConfigToObject(FTMap configMap) {
    ZIMGroupJoinApplicationRejectConfig config{};
    if (std::holds_alternative<std::monostate>(configMap[FTValue("pushConfig")])) {
        config.pushConfig = nullptr;
    } else {
        std::shared_ptr<ZIMPushConfig> pushConfigPtr = nullptr;
        std::shared_ptr<ZIMVoIPConfig> voIPConfigPtr = nullptr;
        std::shared_ptr<ZIMOfflinePushPrivateMessageTemplate> templatePtr = nullptr;
        pushConfigPtr = ZIMPluginConverter::cnvZIMPushConfigToObject(
            std::get<FTMap>(configMap[FTValue("pushConfig")]), voIPConfigPtr, templatePtr);
        config.pushConfig = pushConfigPtr.get();
    }
    return config;
}

ZIMGroupInviteApplicationSendConfig
ZIMPluginConverter::cnvZIMGroupInviteApplicationSendConfigToObject(FTMap configMap) {
    ZIMGroupInviteApplicationSendConfig config{};
    config.wording = std::get<std::string>(configMap[FTValue("wording")]);
    if (std::holds_alternative<std::monostate>(configMap[FTValue("pushConfig")])) {
        config.pushConfig = nullptr;
    } else {
        std::shared_ptr<ZIMPushConfig> pushConfigPtr = nullptr;
        std::shared_ptr<ZIMVoIPConfig> voIPConfigPtr = nullptr;
        std::shared_ptr<ZIMOfflinePushPrivateMessageTemplate> templatePtr = nullptr;
        pushConfigPtr = ZIMPluginConverter::cnvZIMPushConfigToObject(
            std::get<FTMap>(configMap[FTValue("pushConfig")]), voIPConfigPtr, templatePtr);
        config.pushConfig = pushConfigPtr.get();
    }
    return config;
}

ZIMGroupInviteApplicationAcceptConfig
ZIMPluginConverter::cnvZIMGroupInviteApplicationAcceptConfigToObject(FTMap configMap) {
    ZIMGroupInviteApplicationAcceptConfig config;
    if (std::holds_alternative<std::monostate>(configMap[FTValue("pushConfig")])) {
        config.pushConfig = nullptr;
    } else {
        std::shared_ptr<ZIMPushConfig> pushConfigPtr = nullptr;
        std::shared_ptr<ZIMVoIPConfig> voIPConfigPtr = nullptr;
        std::shared_ptr<ZIMOfflinePushPrivateMessageTemplate> templatePtr = nullptr;
        pushConfigPtr = ZIMPluginConverter::cnvZIMPushConfigToObject(
            std::get<FTMap>(configMap[FTValue("pushConfig")]), voIPConfigPtr, templatePtr);
        config.pushConfig = pushConfigPtr.get();
    }
    return config;
}

ZIMGroupInviteApplicationRejectConfig
ZIMPluginConverter::cnvZIMGroupInviteApplicationRejectConfigToObject(FTMap configMap) {
    ZIMGroupInviteApplicationRejectConfig config;
    if (std::holds_alternative<std::monostate>(configMap[FTValue("pushConfig")])) {
        config.pushConfig = nullptr;
    } else {
        std::shared_ptr<ZIMPushConfig> pushConfigPtr = nullptr;
        std::shared_ptr<ZIMVoIPConfig> voIPConfigPtr = nullptr;
        std::shared_ptr<ZIMOfflinePushPrivateMessageTemplate> templatePtr = nullptr;
        pushConfigPtr = ZIMPluginConverter::cnvZIMPushConfigToObject(
            std::get<FTMap>(configMap[FTValue("pushConfig")]), voIPConfigPtr, templatePtr);
        config.pushConfig = pushConfigPtr.get();
    }
    return config;
}

ZIMGroupApplicationListQueryConfig
ZIMPluginConverter::cnvZIMGroupApplicationListQueryConfigToObject(FTMap configMap) {
    ZIMGroupApplicationListQueryConfig config;
    config.nextFlag =
        (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("nextFlag")]);
    config.count = (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("count")]);
    return config;
}

// 个人申请列表的配置类只含 nextFlag；count 走顶层独立参数，不在本转换内处理
ZIMGroupSelfApplicationListQueryConfig
ZIMPluginConverter::cnvZIMGroupSelfApplicationListQueryConfigToObject(FTMap configMap) {
    ZIMGroupSelfApplicationListQueryConfig config;
    // nextFlag 为 64 位（与回调输出 unsigned long long 对齐）
    config.nextFlag = ZIMPluginConverter::cnvFTValueToInt64(configMap[FTValue("nextFlag")]);
    return config;
}

ZIMGroupMemberMuteConfig ZIMPluginConverter::cnvZIMGroupMemberMuteConfigToObject(FTMap configMap) {
    ZIMGroupMemberMuteConfig config;
    config.duration = std::get<int32_t>(configMap[FTValue("duration")]);
    return config;
}

ZIMGroupMemberMutedListQueryConfig
ZIMPluginConverter::cnvZIMGroupMemberMutedListQueryConfigToObject(FTMap configMap) {
    ZIMGroupMemberMutedListQueryConfig config;
    config.nextFlag =
        (unsigned long long)ZIMPluginConverter::cnvFTValueToInt64(configMap[FTValue("nextFlag")]);
    config.count = (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("count")]);
    return config;
}

ZIMFileCacheClearConfig ZIMPluginConverter::cnvZIMFileCacheClearConfigToObject(FTMap configMap) {
    ZIMFileCacheClearConfig config;
    config.endTime =
        (unsigned long long)ZIMPluginConverter::cnvFTValueToInt64(configMap[FTValue("endTime")]);
    return config;
}

ZIMFileCacheQueryConfig ZIMPluginConverter::cnvZIMFileCacheQueryConfigToObject(FTMap configMap) {
    ZIMFileCacheQueryConfig config;
    config.endTime =
        (unsigned long long)ZIMPluginConverter::cnvFTValueToInt64(configMap[FTValue("endTime")]);
    return config;
}

ZIMUserStatusSubscribeConfig
ZIMPluginConverter::cnvZIMUserStatusSubscribeConfigToObject(FTMap map) {
    ZIMUserStatusSubscribeConfig config;
    config.subscriptionDuration =
        ZIMPluginConverter::cnvFTValueToInt32(map[FTValue("subscriptionDuration")]);
    return config;
}

ZIMSubscribedUserStatusQueryConfig
ZIMPluginConverter::cnvZIMSubscribedUserStatusQueryConfigToObject(FTMap map) {
    ZIMSubscribedUserStatusQueryConfig config;
    auto userIDs = std::get<FTArray>(map[FTValue("userIDs")]);
    std::vector<std::string> userIDsVec;
    for (auto &userIDValue : userIDs) {
        auto userID = std::get<std::string>(userIDValue);
        userIDsVec.emplace_back(userID);
    }
    config.userIDs = userIDsVec;
    return config;
}

ZIMUserCustomStatusUpdateConfig
ZIMPluginConverter::oZIMUserCustomStatusUpdateConfig(FTMap configMap) {

    ZIMUserCustomStatusUpdateConfig config;
    config.duration = ZIMPluginConverter::cnvFTValueToInt64(configMap[FTValue("duration")]);

    return config;
}

ZIMUserOfflinePushDoNotDisturbRule
ZIMPluginConverter::cnvZIMUserOfflinePushDoNotDisturbRuleToObject(FTMap ruleMap) {
    ZIMUserOfflinePushDoNotDisturbRule rule;
    rule.enabled = std::get<bool>(ruleMap[FTValue("enabled")]);
    rule.startHour = cnvFTValueToInt32(ruleMap[FTValue("startHour")]);
    rule.startMinute = cnvFTValueToInt32(ruleMap[FTValue("startMinute")]);
    rule.endHour = cnvFTValueToInt32(ruleMap[FTValue("endHour")]);
    rule.endMinute = cnvFTValueToInt32(ruleMap[FTValue("endMinute")]);
    rule.repeatMode = static_cast<ZIMUserOfflinePushDoNotDisturbRepeatMode>(
        cnvFTValueToInt32(ruleMap[FTValue("repeatMode")]));
    rule.customRepeatDays = cnvFTValueToInt32(ruleMap[FTValue("customRepeatDays")]);
    rule.onceEndTimestamp = cnvFTValueToInt64(ruleMap[FTValue("onceEndTimestamp")]);
    rule.timeZoneID = std::get<std::string>(ruleMap[FTValue("timeZoneID")]);
    return rule;
}

ZIMUserOfflinePushRule ZIMPluginConverter::cnvZIMUserOfflinePushRuleToObject(FTMap ruleMap) {
    ZIMUserOfflinePushRule offlinePushRule;
    offlinePushRule.onlinePlatforms = ZIMPluginConverter::cnvFTArrayToStlVectorIntValue(
        std::get<FTArray>(ruleMap[FTValue("onlinePlatforms")]));
    offlinePushRule.notToReceiveOfflinePushPlatforms =
        ZIMPluginConverter::cnvFTArrayToStlVectorIntValue(
            std::get<FTArray>(ruleMap[FTValue("notToReceiveOfflinePushPlatforms")]));
    offlinePushRule.offlinePushEnabled =
        std::get<bool>(ruleMap[FTValue("offlinePushEnabled")]);
    offlinePushRule.messageOfflinePushEnabled =
        std::get<bool>(ruleMap[FTValue("messageOfflinePushEnabled")]);
    offlinePushRule.callOfflinePushEnabled =
        std::get<bool>(ruleMap[FTValue("callOfflinePushEnabled")]);
    offlinePushRule.doNotDisturbRule =
        cnvZIMUserOfflinePushDoNotDisturbRuleToObject(
            std::get<FTMap>(ruleMap[FTValue("doNotDisturbRule")]));
    return offlinePushRule;
}

ZIMFriendAddConfig ZIMPluginConverter::cnvZIMFriendAddConfigToObject(FTMap configMap) {
    ZIMFriendAddConfig config;
    config.wording = std::get<std::string>(configMap[FTValue("wording")]);
    config.friendAlias = std::get<std::string>(configMap[FTValue("friendAlias")]);

    auto attrsMap = std::get<FTMap>(configMap[FTValue("friendAttributes")]);
    for (auto &attr : attrsMap) {
        auto key = std::get<std::string>(attr.first);
        auto value = std::get<std::string>(attr.second);
        config.friendAttributes[key] = value;
    }
    return config;
}

ZIMFriendApplicationAcceptConfig
ZIMPluginConverter::cnvZIMFriendApplicationAcceptConfigToObject(FTMap configMap) {
    ZIMFriendApplicationAcceptConfig config;
    config.friendAlias = std::get<std::string>(configMap[FTValue("friendAlias")]);
    auto attrsMap = std::get<FTMap>(configMap[FTValue("friendAttributes")]);
    for (auto &attr : attrsMap) {
        auto key = std::get<std::string>(attr.first);
        auto value = std::get<std::string>(attr.second);
        config.friendAttributes[key] = value;
    }
    return config;
}

ZIMMessageSendConfig ZIMPluginConverter::oZIMMessageSendConfig(
    FTMap configMap, std::shared_ptr<ZIMPushConfig> &pushConfigPtr,
    std::shared_ptr<ZIMVoIPConfig> &voIPConfigPtr,
    std::shared_ptr<ZIMOfflinePushPrivateMessageTemplate> &templatePtr) {
    ZIMMessageSendConfig config;

    config.priority =
        (ZIMMessagePriority)ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("priority")]);
    config.hasReceipt = std::get<bool>(configMap[FTValue("hasReceipt")]);
    config.isNotifyMentionedUsers = std::get<bool>(configMap[FTValue("isNotifyMentionedUsers")]);
    config.isRetrySend = std::get<bool>(configMap[FTValue("isRetrySend")]);
    config.disableUnreadMessageCount =
        std::get<bool>(configMap[FTValue("disableUnreadMessageCount")]);
    config.isAllowMultipleMessagePartialFailed =
        std::get<bool>(configMap[FTValue("isAllowMultipleMessagePartialFailed")]);
    config.toPeerUserID = std::get<std::string>(configMap[FTValue("toPeerUserID")]);
    if (std::holds_alternative<std::monostate>(configMap[FTValue("pushConfig")])) {
        config.pushConfig = nullptr;
    } else {
        pushConfigPtr = ZIMPluginConverter::cnvZIMPushConfigToObject(
            std::get<FTMap>(configMap[FTValue("pushConfig")]), voIPConfigPtr, templatePtr);
        config.pushConfig = pushConfigPtr.get();
    }

    return config;
}

ZIMMessageRepliedListQueryConfig
ZIMPluginConverter::oZIMMessageRepliedListQueryConfig(FTMap configMap) {
    ZIMMessageRepliedListQueryConfig config;

    config.count = static_cast<unsigned int>(cnvFTValueToInt32(configMap[FTValue("count")]));
    config.nextFlag =
        static_cast<unsigned long long>(cnvFTValueToInt64(configMap[FTValue("nextFlag")]));

    return config;
}

ZIMMediaDownloadConfig ZIMPluginConverter::oZIMMediaDownloadConfig(FTMap configMap) {
    ZIMMediaDownloadConfig config;

    config.messageInfoIndex =
        static_cast<unsigned int>(cnvFTValueToInt32(configMap[FTValue("messageInfoIndex")]));

    return config;
}

std::shared_ptr<ZIMMessageRepliedInfo>
ZIMPluginConverter::cnvZIMMessageRepliedInfoToObject(FTMap infoMap) {
    std::shared_ptr<ZIMMessageRepliedInfo> infoPtr = std::make_shared<ZIMMessageRepliedInfo>();
    infoPtr->state = (ZIMMessageRepliedInfoState)cnvFTValueToInt32(infoMap[FTValue("state")]);
    infoPtr->messageInfo = ZIMPluginConverter::cnvZIMMessageLiteInfoToObject(
        std::get<FTMap>(infoMap[FTValue("messageInfo")]));
    infoPtr->senderUserID = std::get<std::string>(infoMap[FTValue("senderUserID")]);
    infoPtr->sentTime = (unsigned long long)cnvFTValueToInt64(infoMap[FTValue("sentTime")]);
    infoPtr->messageID = cnvFTValueToInt64(infoMap[FTValue("messageID")]);
    infoPtr->messageSeq = cnvFTValueToInt64(infoMap[FTValue("messageSeq")]);

    return infoPtr;
}

std::shared_ptr<ZIMMessageLiteInfo>
ZIMPluginConverter::cnvZIMMessageLiteInfoToObject(FTMap infoMap) {
    std::shared_ptr<ZIMMessageLiteInfo> infoPtr;

    ZIMMessageType msgType =
        (ZIMMessageType)ZIMPluginConverter::cnvFTValueToInt32(infoMap[FTValue("type")]);
    switch (msgType) {
    case ZIM_MESSAGE_TYPE_TEXT: {
        infoPtr = std::make_shared<ZIMTextMessageLiteInfo>();
        auto textLiteInfo = std::static_pointer_cast<ZIMTextMessageLiteInfo>(infoPtr);
        textLiteInfo->message = std::get<std::string>(infoMap[FTValue("message")]);
        break;
    }
    case ZIM_MESSAGE_TYPE_CUSTOM: {
        infoPtr = std::make_shared<ZIMCustomMessageLiteInfo>();
        auto customLiteInfo = std::static_pointer_cast<ZIMCustomMessageLiteInfo>(infoPtr);
        customLiteInfo->message = std::get<std::string>(infoMap[FTValue("message")]);
        customLiteInfo->subType =
            (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(infoMap[FTValue("subType")]);
        customLiteInfo->searchedContent =
            std::get<std::string>(infoMap[FTValue("searchedContent")]);
        break;
    }
    case ZIM_MESSAGE_TYPE_COMBINE: {
        infoPtr = std::make_shared<ZIMCombineMessageLiteInfo>();
        auto cbLiteInfo = std::static_pointer_cast<ZIMCombineMessageLiteInfo>(infoPtr);
        cbLiteInfo->title = std::get<std::string>(infoMap[FTValue("title")]);
        cbLiteInfo->summary = std::get<std::string>(infoMap[FTValue("summary")]);
        break;
    }
    case ZIM_MESSAGE_TYPE_REVOKE: {
        infoPtr = std::make_shared<ZIMRevokeMessageLiteInfo>();
        break;
    }
    case ZIM_MESSAGE_TYPE_IMAGE: {
        infoPtr = std::make_shared<ZIMImageMessageLiteInfo>();
        auto imageLiteInfo = std::static_pointer_cast<ZIMImageMessageLiteInfo>(infoPtr);
        imageLiteInfo->originalImageWidth = (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
            infoMap[FTValue("originalImageWidth")]);
        imageLiteInfo->originalImageHeight = (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
            infoMap[FTValue("originalImageHeight")]);
        imageLiteInfo->largeImageDownloadUrl =
            std::get<std::string>(infoMap[FTValue("largeImageDownloadUrl")]);
        imageLiteInfo->largeImageLocalPath =
            std::get<std::string>(infoMap[FTValue("largeImageLocalPath")]);
        imageLiteInfo->largeImageWidth = (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
            infoMap[FTValue("largeImageWidth")]);
        imageLiteInfo->largeImageHeight = (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
            infoMap[FTValue("largeImageHeight")]);
        imageLiteInfo->thumbnailDownloadUrl =
            std::get<std::string>(infoMap[FTValue("thumbnailDownloadUrl")]);
        imageLiteInfo->thumbnailLocalPath =
            std::get<std::string>(infoMap[FTValue("thumbnailLocalPath")]);
        imageLiteInfo->thumbnailWidth =
            (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(infoMap[FTValue("thumbnailWidth")]);
        imageLiteInfo->thumbnailHeight = (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
            infoMap[FTValue("thumbnailHeight")]);
        break;
    }
    case ZIM_MESSAGE_TYPE_FILE: {
        infoPtr = std::make_shared<ZIMFileMessageLiteInfo>();
        break;
    }
    case ZIM_MESSAGE_TYPE_AUDIO: {
        infoPtr = std::make_shared<ZIMAudioMessageLiteInfo>();
        auto audioLiteInfo = std::static_pointer_cast<ZIMAudioMessageLiteInfo>(infoPtr);
        audioLiteInfo->audioDuration =
            (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(infoMap[FTValue("audioDuration")]);
        break;
    }
    case ZIM_MESSAGE_TYPE_VIDEO: {
        infoPtr = std::make_shared<ZIMVideoMessageLiteInfo>();
        auto videoLiteInfo = std::static_pointer_cast<ZIMVideoMessageLiteInfo>(infoPtr);
        videoLiteInfo->videoDuration =
            (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(infoMap[FTValue("videoDuration")]);
        videoLiteInfo->videoFirstFrameDownloadUrl =
            std::get<std::string>(infoMap[FTValue("videoFirstFrameDownloadUrl")]);
        videoLiteInfo->videoFirstFrameLocalPath =
            std::get<std::string>(infoMap[FTValue("videoFirstFrameLocalPath")]);
        videoLiteInfo->videoFirstFrameWidth = (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
            infoMap[FTValue("videoFirstFrameWidth")]);
        videoLiteInfo->videoFirstFrameHeight = (unsigned int)ZIMPluginConverter::cnvFTValueToInt32(
            infoMap[FTValue("videoFirstFrameHeight")]);
        break;
    }
    case ZIM_MESSAGE_TYPE_MULTIPLE: {
        infoPtr = std::make_shared<ZIMMultipleMessageLiteInfo>();
        auto multipleLiteInfo = std::static_pointer_cast<ZIMMultipleMessageLiteInfo>(infoPtr);
        if (std::holds_alternative<FTArray>(infoMap[FTValue("messageInfoList")])) {
            for (auto &msgLiteInfo : std::get<FTArray>(infoMap[FTValue("messageInfoList")])) {
                if (std::holds_alternative<FTMap>(msgLiteInfo)) {
                    multipleLiteInfo->messageInfoList.emplace_back(
                        cnvZIMMessageLiteInfoToObject(std::get<FTMap>(msgLiteInfo)));
                }
            }
        }
        break;
    }
    case ZIM_MESSAGE_TYPE_UNKNOWN:
    default:
        infoPtr = std::make_shared<ZIMMessageLiteInfo>();
        break;
    }

    if (msgType >= ZIM_MESSAGE_TYPE_IMAGE && msgType <= ZIM_MESSAGE_TYPE_VIDEO) {
        auto mediaLiteInfo = std::static_pointer_cast<ZIMMediaMessageLiteInfo>(infoPtr);
        mediaLiteInfo->fileName = std::get<std::string>(infoMap[FTValue("fileName")]);
        mediaLiteInfo->fileSize =
            ZIMPluginConverter::cnvFTValueToInt64(infoMap[FTValue("fileSize")]);
        mediaLiteInfo->fileDownloadUrl = std::get<std::string>(infoMap[FTValue("fileDownloadUrl")]);
        mediaLiteInfo->fileLocalPath = std::get<std::string>(infoMap[FTValue("fileLocalPath")]);
    }

    return infoPtr;
}

std::vector<zim::ZIMMessageMentionedInfo>
ZIMPluginConverter::oZIMMessageMentionedInfoList(FTArray array) {
    std::vector<ZIMMessageMentionedInfo> infoList;

    for (auto &item : array) {
        if (std::holds_alternative<FTMap>(item)) {
            FTMap map = std::get<FTMap>(item);
            ZIMMessageMentionedInfo info;

            if (map.find(FTValue("type")) != map.end()) {
                info.type =
                    static_cast<ZIMMessageMentionedType>(std::get<int32_t>(map[FTValue("type")]));
            }

            if (map.find(FTValue("fromUserID")) != map.end()) {
                info.fromUserID = std::get<std::string>(map[FTValue("fromUserID")]);
            }

            if (map.find(FTValue("messageID")) != map.end()) {
                info.messageID = ZIMPluginConverter::cnvFTValueToInt64(map[FTValue("messageID")]);
            }

            if (map.find(FTValue("messageSeq")) != map.end()) {
                info.messageSeq = ZIMPluginConverter::cnvFTValueToInt64(map[FTValue("messageSeq")]);
            }

            infoList.emplace_back(info);
        }
    }

    return infoList;
}

ZIMFriendSearchConfig ZIMPluginConverter::cnvZIMFriendSearchConfigToObject(FTMap configMap) {
    ZIMFriendSearchConfig config;
    config.count = cnvFTValueToInt32(configMap[FTValue("count")]);
    config.nextFlag = cnvFTValueToInt32(configMap[FTValue("nextFlag")]);
    config.keywords = ZIMPluginConverter::cnvFTArrayToStlVector(
        std::get<FTArray>(configMap[FTValue("keywords")]));
    config.isAlsoMatchFriendAlias = std::get<bool>(configMap[FTValue("isAlsoMatchFriendAlias")]);
    return config;
}

std::shared_ptr<ZIMUserInfo> ZIMPluginConverter::cnvZIMUserInfoToObject(FTMap infoMap) {

    auto userType = static_cast<ZIMUserInfoType>(cnvFTValueToInt32(infoMap[FTValue("type")]));

    std::shared_ptr<ZIMUserInfo> info;

    if (userType == ZIMUserInfoType::ZIM_USER_INFO_TYPE_GROUP_SIMPLE_MEMBER) {

        auto simpleInfo = std::make_shared<ZIMGroupMemberSimpleInfo>();

        simpleInfo->memberNickname = std::get<std::string>(infoMap[FTValue("memberNickname")]);

        simpleInfo->memberRole = cnvFTValueToInt32(infoMap[FTValue("memberRole")]);

        info = simpleInfo;

    } else if (userType == ZIMUserInfoType::ZIM_USER_INFO_TYPE_GROUP_MEMBER) {

        auto memberInfo = std::make_shared<ZIMGroupMemberInfo>();

        memberInfo->memberNickname = std::get<std::string>(infoMap[FTValue("memberNickname")]);

        memberInfo->memberRole = cnvFTValueToInt32(infoMap[FTValue("memberRole")]);

        memberInfo->muteExpiredTime = cnvFTValueToInt64(infoMap[FTValue("muteExpiredTime")]);

        info = memberInfo;

    } else if (userType == ZIMUserInfoType::ZIM_USER_INFO_TYPE_COMMUNITY_SIMPLE_MEMBER) {

        auto communitySimpleInfo = std::make_shared<ZIMCommunityMemberSimpleInfo>();

        communitySimpleInfo->memberRole = cnvFTValueToInt32(infoMap[FTValue("memberRole")]);

        info = communitySimpleInfo;

    } else if (userType == ZIMUserInfoType::ZIM_USER_INFO_TYPE_COMMUNITY_MEMBER) {

        auto communityMemberInfo = std::make_shared<ZIMCommunityMemberInfo>();

        communityMemberInfo->memberRole = cnvFTValueToInt32(infoMap[FTValue("memberRole")]);

        info = communityMemberInfo;

    } else if (userType == ZIMUserInfoType::ZIM_USER_INFO_TYPE_FRIEND) {
        auto friendInfo = std::make_shared<ZIMFriendInfo>();
        friendInfo->friendAlias = std::get<std::string>(infoMap[FTValue("friendAlias")]);
        friendInfo->createTime = cnvFTValueToInt64(infoMap[FTValue("createTime")]);
        friendInfo->wording = std::get<std::string>(infoMap[FTValue("wording")]);
        auto attrsMap = std::get<FTMap>(infoMap[FTValue("friendAttributes")]);
        for (auto &attr : attrsMap) {
            auto key = std::get<std::string>(attr.first);
            auto value = std::get<std::string>(attr.second);
            friendInfo->friendAttributes[key] = value;
        }
        info = friendInfo;
    }
    if (!info) {
        return nullptr;
    }
    info->type = userType;
    info->userID = std::get<std::string>(infoMap[FTValue("userID")]);
    info->userName = std::get<std::string>(infoMap[FTValue("userName")]);
    info->userAvatarUrl = std::get<std::string>(infoMap[FTValue("userAvatarUrl")]);
    info->userExtendedData = std::get<std::string>(infoMap[FTValue("userExtendedData")]);

    return info;
}

ZIMFriendApplicationListQueryConfig
ZIMPluginConverter::cnvZIMFriendApplicationListQueryConfigToObject(FTMap infoMap) {
    ZIMFriendApplicationListQueryConfig config;
    config.count = cnvFTValueToInt32(infoMap[FTValue("count")]);
    config.nextFlag = cnvFTValueToInt32(infoMap[FTValue("nextFlag")]);
    return config;
}

ZIMFriendApplicationRejectConfig
ZIMPluginConverter::cnvZIMFriendApplicationRejectConfigToObject(FTMap infoMap) {
    ZIMFriendApplicationRejectConfig config;
    return config;
}

ZIMFriendDeleteConfig ZIMPluginConverter::cnvZIMFriendDeleteConfigToObject(FTMap infoMap) {
    ZIMFriendDeleteConfig config;
    config.type = (ZIMFriendDeleteType)cnvFTValueToInt32(infoMap[FTValue("type")]);
    return config;
}

ZIMFriendInfo ZIMPluginConverter::cnvZIMFriendInfoToObject(FTMap infoMap) {
    ZIMFriendInfo info;
    info.userID = std::get<std::string>(infoMap[FTValue("userID")]);
    info.userName = std::get<std::string>(infoMap[FTValue("userName")]);
    info.userAvatarUrl = std::get<std::string>(infoMap[FTValue("userAvatarUrl")]);
    info.userExtendedData = std::get<std::string>(infoMap[FTValue("userExtendedData")]);
    info.friendAlias = std::get<std::string>(infoMap[FTValue("friendAlias")]);
    info.createTime = cnvFTValueToInt64(infoMap[FTValue("createTime")]);
    info.wording = std::get<std::string>(infoMap[FTValue("wording")]);
    auto attrsMap = std::get<FTMap>(infoMap[FTValue("friendAttributes")]);
    for (auto &attr : attrsMap) {
        auto key = std::get<std::string>(attr.first);
        auto value = std::get<std::string>(attr.second);
        info.friendAttributes[key] = value;
    }
    return info;
}

ZIMFriendListQueryConfig ZIMPluginConverter::cnvZIMFriendListQueryConfigToObject(FTMap infoMap) {
    ZIMFriendListQueryConfig config;
    config.count = cnvFTValueToInt32(infoMap[FTValue("count")]);
    config.nextFlag = cnvFTValueToInt32(infoMap[FTValue("nextFlag")]);
    return config;
}

ZIMFriendApplicationSendConfig
ZIMPluginConverter::cnvZIMFriendApplicationSendConfigToObject(FTMap infoMap) {
    ZIMFriendApplicationSendConfig config;
    config.wording = std::get<std::string>(infoMap[FTValue("wording")]);
    config.friendAlias = std::get<std::string>(infoMap[FTValue("friendAlias")]);
    auto attrsMap = std::get<FTMap>(infoMap[FTValue("friendAttributes")]);
    for (auto &attr : attrsMap) {
        auto key = std::get<std::string>(attr.first);
        auto value = std::get<std::string>(attr.second);
        config.friendAttributes[key] = value;
    }
    return config;
}

ZIMFriendRelationInfo ZIMPluginConverter::cnvZIMFriendRelationInfoToObject(FTMap infoMap) {
    ZIMFriendRelationInfo info;
    info.userID = std::get<std::string>(infoMap[FTValue("userID")]);
    info.type = (ZIMUserRelationType)cnvFTValueToInt32(infoMap[FTValue("type")]);
    return info;
}

ZIMFriendApplicationInfo ZIMPluginConverter::cnvZIMFriendApplicationInfoToObject(FTMap infoMap) {
    ZIMFriendApplicationInfo info;
    auto apUser = cnvZIMUserInfoToObject(std::get<FTMap>(infoMap[FTValue("applyUser")]));
    info.applyUser = apUser ? *apUser : ZIMUserInfo();
    info.wording = std::get<std::string>(infoMap[FTValue("wording")]);
    info.createTime = cnvFTValueToInt64(infoMap[FTValue("createTime")]);
    info.updateTime = cnvFTValueToInt64(infoMap[FTValue("updateTime")]);
    info.type = (ZIMFriendApplicationType)cnvFTValueToInt32(infoMap[FTValue("type")]);
    info.state = (ZIMFriendApplicationState)cnvFTValueToInt32(infoMap[FTValue("state")]);
    return info;
}

FTMap ZIMPluginConverter::cnvZIMFriendApplicationInfoToMap(const ZIMFriendApplicationInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("applyUser")] = cnvZIMUserInfoObjectToMap(info.applyUser);
    infoMap[FTValue("wording")] = FTValue(info.wording);
    infoMap[FTValue("createTime")] = FTValue(info.createTime);
    infoMap[FTValue("updateTime")] = FTValue(info.updateTime);
    infoMap[FTValue("type")] = FTValue((int32_t)info.type);
    infoMap[FTValue("state")] = FTValue((int32_t)info.state);
    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMGroupMemberSimpleInfoToMap(
    std::shared_ptr<ZIMGroupMemberSimpleInfo> operatedUser) {
    FTMap infoMap;
    infoMap[FTValue("userID")] = FTValue(operatedUser->userID);
    infoMap[FTValue("userName")] = FTValue(operatedUser->userName);
    infoMap[FTValue("userAvatarUrl")] = FTValue(operatedUser->userAvatarUrl);
    infoMap[FTValue("userExtendedData")] = FTValue(operatedUser->userExtendedData);
    infoMap[FTValue("memberNickname")] = FTValue(operatedUser->memberNickname);
    infoMap[FTValue("memberRole")] = FTValue((int32_t)operatedUser->memberRole);
    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMGroupApplicationInfoToMap(const ZIMGroupApplicationInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("groupInfo")] = cnvZIMGroupInfoToMap(info.groupInfo);
    infoMap[FTValue("applyUser")] = cnvZIMUserInfoObjectToMap(info.applyUser);
    if (info.operatedUser != nullptr) {
        infoMap[FTValue("operatedUser")] = cnvZIMGroupMemberSimpleInfoToMap(info.operatedUser);
    }
    infoMap[FTValue("wording")] = FTValue(info.wording);
    infoMap[FTValue("createTime")] = FTValue((int64_t)info.createTime);
    infoMap[FTValue("updateTime")] = FTValue((int64_t)info.updateTime);
    infoMap[FTValue("type")] = FTValue((int32_t)info.type);
    infoMap[FTValue("state")] = FTValue((int32_t)info.state);
    return infoMap;
}

FTArray ZIMPluginConverter::cnvZIMGroupApplicationInfoToArray(
    const std::vector<ZIMGroupApplicationInfo> &infoList) {
    FTArray infoListArray;
    for (auto &info : infoList) {
        FTMap infoMap = cnvZIMGroupApplicationInfoToMap(info);
        infoListArray.emplace_back(infoMap);
    }
    return infoListArray;
}

FTMap ZIMPluginConverter::cnvZIMUserOfflinePushDoNotDisturbRuleToMap(
    const ZIMUserOfflinePushDoNotDisturbRule &rule) {
    FTMap infoMap;
    infoMap[FTValue("enabled")] = FTValue(rule.enabled);
    infoMap[FTValue("startHour")] = FTValue(rule.startHour);
    infoMap[FTValue("startMinute")] = FTValue(rule.startMinute);
    infoMap[FTValue("endHour")] = FTValue(rule.endHour);
    infoMap[FTValue("endMinute")] = FTValue(rule.endMinute);
    infoMap[FTValue("repeatMode")] = FTValue(static_cast<int32_t>(rule.repeatMode));
    infoMap[FTValue("customRepeatDays")] = FTValue(static_cast<int32_t>(rule.customRepeatDays));
    infoMap[FTValue("onceEndTimestamp")] = FTValue(static_cast<int64_t>(rule.onceEndTimestamp));
    infoMap[FTValue("timeZoneID")] = FTValue(rule.timeZoneID);
    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMUserOfflinePushRuleToMap(
    const ZIMUserOfflinePushRule &offlinePushRule) {
    FTMap infoMap;
    infoMap[FTValue("onlinePlatforms")] = cnvStlVectorToFTArray(offlinePushRule.onlinePlatforms);
    infoMap[FTValue("notToReceiveOfflinePushPlatforms")] =
        cnvStlVectorToFTArray(offlinePushRule.notToReceiveOfflinePushPlatforms);
    infoMap[FTValue("offlinePushEnabled")] = FTValue(offlinePushRule.offlinePushEnabled);
    infoMap[FTValue("messageOfflinePushEnabled")] =
        FTValue(offlinePushRule.messageOfflinePushEnabled);
    infoMap[FTValue("callOfflinePushEnabled")] = FTValue(offlinePushRule.callOfflinePushEnabled);
    infoMap[FTValue("doNotDisturbRule")] =
        cnvZIMUserOfflinePushDoNotDisturbRuleToMap(offlinePushRule.doNotDisturbRule);
    return infoMap;
}
FTMap ZIMPluginConverter::cnvZIMUserRuleToMap(const ZIMUserRule &rule) {
    FTMap infoMap;
    infoMap[FTValue("offlinePushRule")] = cnvZIMUserOfflinePushRuleToMap(rule.offlinePushRule);
    return infoMap;
}
FTMap ZIMPluginConverter::cnvZIMSelfUserInfoToMap(const ZIMSelfUserInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("userRule")] = cnvZIMUserRuleToMap(info.userRule);
    infoMap[FTValue("userFullInfo")] = cnvZIMUserFullInfoObjectToMap(info.userFullInfo);
    infoMap[FTValue("userStatus")] = cnvZIMUserStatusToMap(info.userStatus);
    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMUserStatusToMap(const ZIMUserStatus &status) {
    FTMap statusMap;
    statusMap[FTValue("userID")] = FTValue(status.userID);
    statusMap[FTValue("onlineStatus")] = FTValue((int32_t)status.onlineStatus);
    statusMap[FTValue("customStatus")] = FTValue(status.customStatus);
    statusMap[FTValue("onlinePlatforms")] = cnvStlVectorToFTArray(status.onlinePlatforms);
    statusMap[FTValue("lastUpdateTime")] = (int64_t)status.lastUpdateTime;
    statusMap[FTValue("lastOnlineStatusUpdateTime")] = (int64_t)status.lastOnlineStatusUpdateTime;
    statusMap[FTValue("lastCustomStatusUpdateTime")] = (int64_t)status.lastCustomStatusUpdateTime;
    statusMap[FTValue("customStatusExpiredTime")] = (int64_t)status.customStatusExpiredTime;
    return statusMap;
}

FTArray
ZIMPluginConverter::cnvZIMUserStatusListToBasicList(const std::vector<ZIMUserStatus> &statusList) {
    FTArray array;
    for (auto &status : statusList) {
        FTMap map = cnvZIMUserStatusToMap(status);
        array.emplace_back(map);
    }
    return array;
}

FTMap ZIMPluginConverter::cnvZIMUserStatusSubscriptionToMap(
    const ZIMUserStatusSubscription &subscription) {
    FTMap map;
    map[FTValue("userStatus")] = cnvZIMUserStatusToMap(subscription.userStatus);
    map[FTValue("subscribeExpiredTime")] = (int64_t)subscription.subscribeExpiredTime;
    return map;
}

FTArray ZIMPluginConverter::cnvZIMUserStatusSubscriptionListToBasicList(
    const std::vector<ZIMUserStatusSubscription> &subscriptionList) {
    FTArray array;
    for (auto &subscription : subscriptionList) {
        FTMap map = cnvZIMUserStatusSubscriptionToMap(subscription);
        array.emplace_back(map);
    }
    return array;
}

FTMap ZIMPluginConverter::cnvZIMFriendInfoToMap(const ZIMFriendInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("userID")] = FTValue(info.userID);
    infoMap[FTValue("userName")] = FTValue(info.userName);
    infoMap[FTValue("userAvatarUrl")] = FTValue(info.userAvatarUrl);
    infoMap[FTValue("userExtendedData")] = FTValue(info.userExtendedData);
    infoMap[FTValue("friendAlias")] = FTValue(info.friendAlias);
    infoMap[FTValue("createTime")] = FTValue(info.createTime);
    infoMap[FTValue("wording")] = FTValue(info.wording);
    infoMap[FTValue("friendAttributes")] = cnvSTLMapToFTMap(info.friendAttributes);
    return infoMap;
}

FTMap ZIMPluginConverter::cnvZIMFriendRelationInfoToMap(const ZIMFriendRelationInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("type")] = FTValue((int32_t)info.type);
    infoMap[FTValue("userID")] = FTValue(info.userID);
    return infoMap;
}

FTMap ZIMPluginConverter::mZIMCommunityInfo(const ZIMCommunityInfo &info) {
    FTMap infoMap;

    infoMap[FTValue("communityID")] = info.communityID;
    infoMap[FTValue("communityName")] = info.communityName;
    infoMap[FTValue("communityAvatarUrl")] = info.communityAvatarUrl;

    return infoMap;
}

ZIMCommunityInfo ZIMPluginConverter::oZIMCommunityInfo(FTMap infoMap) {
    ZIMCommunityInfo info;

    info.communityID = std::get<std::string>(infoMap[FTValue("communityID")]);
    info.communityName = std::get<std::string>(infoMap[FTValue("communityName")]);
    info.communityAvatarUrl = std::get<std::string>(infoMap[FTValue("communityAvatarUrl")]);

    return info;
}

FTMap ZIMPluginConverter::mZIMCommunity(ZIMCommunity info) {
    FTMap infoMap;

    infoMap[FTValue("baseInfo")] = mZIMCommunityInfo(info.baseInfo);
    infoMap[FTValue("totalUnreadMessageCount")] = FTValue((int32_t)info.totalUnreadMessageCount);

    return infoMap;
}

FTArray ZIMPluginConverter::mmZIMCommunityListToArray(const std::vector<ZIMCommunity> &infoList) {
    FTArray infoArray;

    for (auto &info : infoList) {
        FTMap infoMap = ZIMPluginConverter::mZIMCommunity(info);
        infoArray.emplace_back(infoMap);
    }

    return infoArray;
}

FTMap ZIMPluginConverter::cnvZIMCommunityVerifyInfoToMap(const ZIMCommunityVerifyInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("joinMode")] = FTValue((int32_t)info.joinMode);
    return infoMap;
}

FTMap ZIMPluginConverter::mZIMCommunityFullInfo(const ZIMCommunityFullInfo &info) {
    FTMap infoMap;

    infoMap[FTValue("baseInfo")] = mZIMCommunityInfo(info.baseInfo);
    infoMap[FTValue("communityNotice")] = info.communityNotice;
    infoMap[FTValue("communityAttributes")] = cnvSTLMapToFTMap(info.communityAttributes);
    infoMap[FTValue("createTime")] = static_cast<int64_t>(info.createTime);
    infoMap[FTValue("creatorUserID")] = info.creatorUserID;
    infoMap[FTValue("currentMemberCount")] = FTValue((int32_t)info.currentMemberCount);
    infoMap[FTValue("notificationStatus")] = static_cast<int>(info.notificationStatus);
    infoMap[FTValue("verifyInfo")] = cnvZIMCommunityVerifyInfoToMap(info.verifyInfo);
    infoMap[FTValue("visitorAccessInfo")] =
        cnvZIMCommunityVisitorAccessInfoToMap(info.visitorAccessInfo);

    return infoMap;
}

FTArray ZIMPluginConverter::mZIMCommunityFullInfoListToArray(
    const std::vector<ZIMCommunityFullInfo> &infoList) {
    FTArray infoArray;

    for (auto &info : infoList) {
        FTMap infoMap = ZIMPluginConverter::mZIMCommunityFullInfo(info);
        infoArray.emplace_back(infoMap);
    }

    return infoArray;
}

ZIMCommunityJoinApplicationSendConfig
ZIMPluginConverter::cnvZIMCommunityJoinApplicationSendConfigToObject(FTMap configMap) {
    ZIMCommunityJoinApplicationSendConfig config{};
    config.wording = std::get<std::string>(configMap[FTValue("wording")]);
    if (std::holds_alternative<std::monostate>(configMap[FTValue("pushConfig")])) {
        config.pushConfig = nullptr;
    } else {
        std::shared_ptr<ZIMPushConfig> pushConfigPtr = nullptr;
        std::shared_ptr<ZIMVoIPConfig> voIPConfigPtr = nullptr;
        std::shared_ptr<ZIMOfflinePushPrivateMessageTemplate> templatePtr = nullptr;
        pushConfigPtr = ZIMPluginConverter::cnvZIMPushConfigToObject(
            std::get<FTMap>(configMap[FTValue("pushConfig")]), voIPConfigPtr, templatePtr);
        config.pushConfig = pushConfigPtr.get();
    }
    return config;
}

ZIMCommunityJoinApplicationCancelConfig
ZIMPluginConverter::cnvZIMCommunityJoinApplicationCancelConfigToObject(FTMap configMap) {
    ZIMCommunityJoinApplicationCancelConfig config{};
    return config;
}

ZIMCommunityJoinApplicationAcceptConfig
ZIMPluginConverter::cnvZIMCommunityJoinApplicationAcceptConfigToObject(FTMap configMap) {
    ZIMCommunityJoinApplicationAcceptConfig config{};
    if (std::holds_alternative<std::monostate>(configMap[FTValue("pushConfig")])) {
        config.pushConfig = nullptr;
    } else {
        std::shared_ptr<ZIMPushConfig> pushConfigPtr = nullptr;
        std::shared_ptr<ZIMVoIPConfig> voIPConfigPtr = nullptr;
        std::shared_ptr<ZIMOfflinePushPrivateMessageTemplate> templatePtr = nullptr;
        pushConfigPtr = ZIMPluginConverter::cnvZIMPushConfigToObject(
            std::get<FTMap>(configMap[FTValue("pushConfig")]), voIPConfigPtr, templatePtr);
        config.pushConfig = pushConfigPtr.get();
    }
    return config;
}

ZIMCommunityJoinApplicationRejectConfig
ZIMPluginConverter::cnvZIMCommunityJoinApplicationRejectConfigToObject(FTMap configMap) {
    ZIMCommunityJoinApplicationRejectConfig config{};
    if (std::holds_alternative<std::monostate>(configMap[FTValue("pushConfig")])) {
        config.pushConfig = nullptr;
    } else {
        std::shared_ptr<ZIMPushConfig> pushConfigPtr = nullptr;
        std::shared_ptr<ZIMVoIPConfig> voIPConfigPtr = nullptr;
        std::shared_ptr<ZIMOfflinePushPrivateMessageTemplate> templatePtr = nullptr;
        pushConfigPtr = ZIMPluginConverter::cnvZIMPushConfigToObject(
            std::get<FTMap>(configMap[FTValue("pushConfig")]), voIPConfigPtr, templatePtr);
        config.pushConfig = pushConfigPtr.get();
    }
    return config;
}

ZIMCommunityApplicationListQueryConfig
ZIMPluginConverter::cnvZIMCommunityApplicationListQueryConfigToObject(FTMap configMap) {
    ZIMCommunityApplicationListQueryConfig config{};
    config.nextFlag = ZIMPluginConverter::cnvFTValueToInt64(configMap[FTValue("nextFlag")]);
    return config;
}

FTArray ZIMPluginConverter::mZIMCommunityChangeInfoListToArray(
    const std::vector<ZIMCommunityChangeInfo> &infoList) {
    FTArray infoArray;

    for (auto &info : infoList) {
        FTMap infoMap;
        infoMap[FTValue("action")] = FTValue(info.action);
        infoMap[FTValue("community")] = ZIMPluginConverter::mZIMCommunity(info.community);
        infoArray.emplace_back(infoMap);
    }

    return infoArray;
}

FTArray ZIMPluginConverter::mZIMCommunityFullInfoUpdateInfoListToArray(
    const std::vector<ZIMCommunityFullInfoUpdateInfo> &infoList) {
    FTArray infoArray;

    for (auto &info : infoList) {
        FTMap infoMap;
        infoMap[FTValue("communityInfo")] =
            ZIMPluginConverter::mZIMCommunityFullInfo(info.communityInfo);
        infoArray.emplace_back(infoMap);
    }

    return infoArray;
}

ZIMCommunityCreateConfig ZIMPluginConverter::oZIMCommunityCreateConfig(FTMap configMap) {
    ZIMCommunityCreateConfig config;

    config.communityNotice = std::get<std::string>(configMap[FTValue("communityNotice")]);
    if (std::holds_alternative<std::monostate>(configMap[FTValue("communityAttributes")])) {
        config.communityAttributes = std::unordered_map<std::string, std::string>();
    } else {
        config.communityAttributes =
            cnvFTMapToSTLMap(std::get<FTMap>(configMap[FTValue("communityAttributes")]));
    }

    config.joinMode =
        (ZIMCommunityJoinMode)ZIMPluginConverter::cnvFTValueToInt32(configMap[FTValue("joinMode")]);

    return config;
}

FTMap ZIMPluginConverter::cnvZIMCommunityVisitorAccessInfoToMap(
    const ZIMCommunityVisitorAccessInfo &info) {
    FTMap infoMap;
    infoMap[FTValue("fetchMessageCount")] = FTValue((int32_t)info.fetchMessageCount);
    infoMap[FTValue("fetchMessageDuration")] = static_cast<int64_t>(info.fetchMessageDuration);
    return infoMap;
}

ZIMCommunityListQueryConfig ZIMPluginConverter::oZIMCommunityListQueryConfig(FTMap ftmap) {
    ZIMCommunityListQueryConfig config;
    config.nextFlag = cnvFTValueToInt64(ftmap[FTValue("nextFlag")]);
    return config;
}

ZIMCommunityMemberListQueryConfig
ZIMPluginConverter::oZIMCommunityMemberListQueryConfig(FTMap ftmap) {
    ZIMCommunityMemberListQueryConfig config;
    config.channelID = std::get<std::string>(ftmap[FTValue("channelID")]);
    config.isMutedMember = std::get<bool>(ftmap[FTValue("isMutedMember")]);
    config.nextFlag = cnvFTValueToInt64(ftmap[FTValue("nextFlag")]);
    return config;
}

ZIMCommunityChannelListQueryConfig
ZIMPluginConverter::oZIMCommunityChannelListQueryConfig(FTMap ftmap) {
    ZIMCommunityChannelListQueryConfig config;
    config.nextFlag = cnvFTValueToInt64(ftmap[FTValue("nextFlag")]);
    return config;
}

ZIMCommunityMemberMuteConfig ZIMPluginConverter::oZIMCommunityMemberMuteConfig(FTMap ftmap) {
    ZIMCommunityMemberMuteConfig config;
    config.channelID = std::get<std::string>(ftmap[FTValue("channelID")]);
    config.duration = static_cast<unsigned int>(
        ZIMPluginConverter::cnvFTValueToInt32(ftmap[FTValue("duration")]));
    return config;
}

ZIMCommunityChannelMuteConfig ZIMPluginConverter::oZIMCommunityChannelMuteConfig(FTMap ftmap) {
    ZIMCommunityChannelMuteConfig config;
    config.mode =
        (ZIMCommunityChannelMuteMode)ZIMPluginConverter::cnvFTValueToInt32(ftmap[FTValue("mode")]);
    config.roles =
        ZIMPluginConverter::cnvFTArrayToStlVectorInt(std::get<FTArray>(ftmap[FTValue("roles")]));
    config.duration = static_cast<unsigned int>(
        ZIMPluginConverter::cnvFTValueToInt32(ftmap[FTValue("duration")]));
    return config;
}

FTMap ZIMPluginConverter::mZIMCommunityMemberMuteInfo(const ZIMCommunityMemberMuteInfo &info) {
    FTMap muteInfoMap;

    muteInfoMap[FTValue("muteExpiredTime")] = FTValue((int64_t)info.muteExpiredTime);
    muteInfoMap[FTValue("muteType")] = FTValue((int32_t)info.muteType);
    muteInfoMap[FTValue("channelID")] = FTValue(info.channelID);

    return muteInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMCommunityEnterInfoToMap(
    const ZIMCommunityMemberEnterInfo &enterInfo) {
    FTMap enterInfoMap;

    enterInfoMap[FTValue("enterTime")] = FTValue((int64_t)enterInfo.enterTime);
    enterInfoMap[FTValue("enterType")] = FTValue((int32_t)enterInfo.enterType);
    enterInfoMap[FTValue("operatedUserID")] = FTValue(enterInfo.operatedUserID);

    return enterInfoMap;
}

FTMap ZIMPluginConverter::cnvZIMCommunityMemberInfoToMap(const ZIMCommunityMemberInfo &memberInfo) {
    FTMap communityMemberInfoMap;

    // 基类 ZIMUserInfo 字段
    communityMemberInfoMap[FTValue("userID")] = FTValue(memberInfo.userID);
    communityMemberInfoMap[FTValue("userName")] = FTValue(memberInfo.userName);
    communityMemberInfoMap[FTValue("userAvatarUrl")] = FTValue(memberInfo.userAvatarUrl);
    communityMemberInfoMap[FTValue("userExtendedData")] = FTValue(memberInfo.userExtendedData);

    // ZIMCommunityMemberInfo 字段
    communityMemberInfoMap[FTValue("memberRole")] = FTValue((int32_t)memberInfo.memberRole);
    // 嵌套结构转换
    communityMemberInfoMap[FTValue("muteInfo")] =
        ZIMPluginConverter::mZIMCommunityMemberMuteInfo(memberInfo.muteInfo);
    communityMemberInfoMap[FTValue("enterInfo")] =
        cnvZIMCommunityEnterInfoToMap(memberInfo.enterInfo);

    return communityMemberInfoMap;
}

FTArray ZIMPluginConverter::mZIMCommunityMemberInfoList(
    const std::vector<ZIMCommunityMemberInfo> &memberList) {
    FTArray memberInfoArray;

    for (const auto &member : memberList) {
        memberInfoArray.emplace_back(cnvZIMCommunityMemberInfoToMap(member));
    }

    return memberInfoArray;
}

FTMap ZIMPluginConverter::mZIMCommunityMemberSimpleInfo(const ZIMCommunityMemberSimpleInfo &info) {
    FTMap memberInfoMap;

    // 基类 ZIMUserInfo 字段
    memberInfoMap[FTValue("userID")] = FTValue(info.userID);
    memberInfoMap[FTValue("userName")] = FTValue(info.userName);
    memberInfoMap[FTValue("userAvatarUrl")] = FTValue(info.userAvatarUrl);
    memberInfoMap[FTValue("userExtendedData")] = FTValue(info.userExtendedData);

    // ZIMCommunityMemberSimpleInfo 字段
    memberInfoMap[FTValue("memberRole")] = FTValue((int32_t)info.memberRole);

    return memberInfoMap;
}

FTMap ZIMPluginConverter::mZIMCommunityMemberStateChangeInfo(
    const ZIMCommunityMemberStateChangeInfo &info) {
    FTMap infoMap;

    infoMap[FTValue("state")] = FTValue((int32_t)info.state);
    infoMap[FTValue("action")] = FTValue((int32_t)info.action);
    infoMap[FTValue("memberInfo")] =
        ZIMPluginConverter::mZIMCommunityMemberSimpleInfo(info.memberInfo);

    return infoMap;
}

FTArray ZIMPluginConverter::mZIMCommunityMemberStateChangeInfoList(
    const std::vector<ZIMCommunityMemberStateChangeInfo> &infoList) {
    FTArray memberInfoArray;

    for (const auto &memberInfo : infoList) {
        memberInfoArray.emplace_back(mZIMCommunityMemberStateChangeInfo(memberInfo));
    }

    return memberInfoArray;
}

FTMap ZIMPluginConverter::mZIMCommunityMemberInfoUpdateInfo(
    const ZIMCommunityMemberInfoUpdateInfo &info) {
    FTMap infoMap;

    infoMap[FTValue("memberInfo")] =
        ZIMPluginConverter::cnvZIMCommunityMemberInfoToMap(info.memberInfo);

    return infoMap;
}

FTArray ZIMPluginConverter::mZIMCommunityMemberInfoUpdateInfoList(
    const std::vector<ZIMCommunityMemberInfoUpdateInfo> &infoList) {
    FTArray memberInfoArray;

    for (const auto &memberInfo : infoList) {
        memberInfoArray.emplace_back(mZIMCommunityMemberInfoUpdateInfo(memberInfo));
    }

    return memberInfoArray;
}

FTMap ZIMPluginConverter::mZIMCommunityChannelInfo(const ZIMCommunityChannelInfo &info) {
    FTMap infoMap;

    infoMap[FTValue("channelID")] = FTValue(info.channelID);
    infoMap[FTValue("channelType")] = FTValue(static_cast<int32_t>(info.channelType));
    infoMap[FTValue("channelName")] = FTValue(info.channelName);
    infoMap[FTValue("channelAvatarUrl")] = FTValue(info.channelAvatarUrl);
    infoMap[FTValue("communityID")] = FTValue(info.communityID);

    return infoMap;
}

ZIMCommunityChannelInfo ZIMPluginConverter::oZIMCommunityChannelInfo(FTMap infoMap) {
    ZIMCommunityChannelInfo info;

    info.channelID = std::get<std::string>(infoMap[FTValue("channelID")]);
    info.channelType =
        static_cast<ZIMCommunityChannelType>(std::get<int32_t>(infoMap[FTValue("channelType")]));
    info.channelName = std::get<std::string>(infoMap[FTValue("channelName")]);
    info.channelAvatarUrl = std::get<std::string>(infoMap[FTValue("channelAvatarUrl")]);
    info.communityID = std::get<std::string>(infoMap[FTValue("communityID")]);

    return info;
}

FTMap ZIMPluginConverter::mZIMCommunityChannelMuteInfo(const ZIMCommunityChannelMuteInfo &info) {
    FTMap infoMap;

    infoMap[FTValue("mode")] = FTValue(static_cast<int32_t>(info.mode));
    infoMap[FTValue("expiredTime")] = FTValue(static_cast<int64_t>(info.expiredTime));
    infoMap[FTValue("roles")] = cnvStlVectorToFTArray(info.roles);
    return infoMap;
}

FTMap ZIMPluginConverter::mZIMCommunityChannelFullInfo(const ZIMCommunityChannelFullInfo &info) {
    FTMap infoMap;

    infoMap[FTValue("baseInfo")] = mZIMCommunityChannelInfo(info.baseInfo);
    infoMap[FTValue("createTime")] = FTValue(static_cast<int64_t>(info.createTime));
    infoMap[FTValue("creatorUserID")] = FTValue(info.creatorUserID);
    infoMap[FTValue("channelNotice")] = FTValue(info.channelNotice);
    infoMap[FTValue("channelAttributes")] = cnvSTLMapToFTMap(info.channelAttributes);
    infoMap[FTValue("currentMemberCount")] = FTValue((int32_t)info.currentMemberCount);
    infoMap[FTValue("muteInfo")] = mZIMCommunityChannelMuteInfo(info.muteInfo);
    return infoMap;
}

FTArray ZIMPluginConverter::mZIMCommunityChannelFullInfoList(
    const std::vector<ZIMCommunityChannelFullInfo> &infoList) {
    FTArray infoArray;

    for (const auto &info : infoList) {
        infoArray.emplace_back(mZIMCommunityChannelFullInfo(info));
    }

    return infoArray;
}

FTMap ZIMPluginConverter::mZIMCommunityChannel(const ZIMCommunityChannel &channel) {
    FTMap channelMap;

    channelMap[FTValue("baseInfo")] = mZIMCommunityChannelInfo(channel.baseInfo);
    channelMap[FTValue("channelAttributes")] = cnvSTLMapToFTMap(channel.channelAttributes);
    channelMap[FTValue("conversationID")] = FTValue(channel.conversationID);
    channelMap[FTValue("notificationStatus")] =
        FTValue(static_cast<int32_t>(channel.notificationStatus));
    channelMap[FTValue("unreadMessageCount")] = FTValue((int32_t)channel.unreadMessageCount);
    channelMap[FTValue("draft")] = FTValue(channel.draft);
    channelMap[FTValue("lastMessage")] = cnvZIMMessageObjectToMap(channel.lastMessage.get());
    channelMap[FTValue("mentionedInfoList")] =
        cnvZIMMessageMentionedInfoToMap(channel.mentionedInfoList);
    channelMap[FTValue("selfMutedExpiredTime")] = FTValue((int64_t)channel.selfMutedExpiredTime);

    return channelMap;
}

ZIMCommunityChannel ZIMPluginConverter::oZIMCommunityChannel(FTMap channelMap) {
    ZIMCommunityChannel channel;

    channel.baseInfo = oZIMCommunityChannelInfo(std::get<FTMap>(channelMap[FTValue("baseInfo")]));

    if (std::holds_alternative<FTMap>(channelMap[FTValue("channelAttributes")])) {
        channel.channelAttributes =
            cnvFTMapToSTLMap(std::get<FTMap>(channelMap[FTValue("channelAttributes")]));
    }

    channel.conversationID = std::get<std::string>(channelMap[FTValue("conversationID")]);
    channel.notificationStatus = static_cast<ZIMConversationNotificationStatus>(
        std::get<int32_t>(channelMap[FTValue("notificationStatus")]));
    channel.unreadMessageCount = std::get<int32_t>(channelMap[FTValue("unreadMessageCount")]);

    channel.draft = std::get<std::string>(channelMap[FTValue("draft")]);
    if (std::holds_alternative<FTMap>(channelMap[FTValue("lastMessage")])) {
        channel.lastMessage =
            cnvZIMMessageToObject(std::get<FTMap>(channelMap[FTValue("lastMessage")]));
    }

    auto mentionedInfoArray = std::get<FTArray>(channelMap[FTValue("mentionedInfoList")]);
    channel.mentionedInfoList = oZIMMessageMentionedInfoList(mentionedInfoArray);

    return channel;
}

FTMap ZIMPluginConverter::mZIMCommunityChannelCreateConfig(
    const ZIMCommunityChannelCreateConfig &config) {
    FTMap configMap;

    configMap[FTValue("channelNotice")] = FTValue(config.channelNotice);
    configMap[FTValue("channelAttributes")] = cnvSTLMapToFTMap(config.channelAttributes);

    return configMap;
}

ZIMCommunityChannelCreateConfig
ZIMPluginConverter::oZIMCommunityChannelCreateConfig(FTMap configMap) {
    ZIMCommunityChannelCreateConfig config;

    config.channelNotice = std::get<std::string>(configMap[FTValue("channelNotice")]);

    if (std::holds_alternative<FTMap>(configMap[FTValue("channelAttributes")])) {
        config.channelAttributes =
            cnvFTMapToSTLMap(std::get<FTMap>(configMap[FTValue("channelAttributes")]));
    }

    return config;
}

FTMap ZIMPluginConverter::mZIMCommunityChannelChangeInfo(
    const ZIMCommunityChannelChangeInfo &changeInfo) {
    FTMap changeInfoMap;

    changeInfoMap[FTValue("action")] = FTValue(static_cast<int32_t>(changeInfo.action));
    changeInfoMap[FTValue("channel")] = mZIMCommunityChannel(changeInfo.channel);

    return changeInfoMap;
}

ZIMCommunityChannelChangeInfo
ZIMPluginConverter::oZIMCommunityChannelChangeInfo(FTMap changeInfoMap) {
    ZIMCommunityChannelChangeInfo changeInfo;

    changeInfo.action = static_cast<ZIMCommunityChannelListChangeAction>(
        std::get<int32_t>(changeInfoMap[FTValue("action")]));
    changeInfo.channel = oZIMCommunityChannel(std::get<FTMap>(changeInfoMap[FTValue("channel")]));

    return changeInfo;
}

FTMap ZIMPluginConverter::mZIMCommunityChannelFullInfoUpdateInfo(
    const ZIMCommunityChannelFullInfoUpdateInfo &updateInfo) {
    FTMap updateInfoMap;

    updateInfoMap[FTValue("channelInfo")] = mZIMCommunityChannelFullInfo(updateInfo.channelInfo);

    return updateInfoMap;
}

FTArray
ZIMPluginConverter::mZIMCommunityChannelList(const std::vector<ZIMCommunityChannel> &channelList) {
    FTArray channelArray;

    for (const auto &channel : channelList) {
        channelArray.emplace_back(mZIMCommunityChannel(channel));
    }

    return channelArray;
}

std::vector<ZIMCommunityChannel>
ZIMPluginConverter::oZIMCommunityChannelList(FTArray channelArray) {
    std::vector<ZIMCommunityChannel> channelList;

    for (const auto &channelValue : channelArray) {
        auto channel = oZIMCommunityChannel(std::get<FTMap>(channelValue));
        channelList.emplace_back(channel);
    }

    return channelList;
}

FTArray ZIMPluginConverter::mZIMCommunityChannelChangeInfoList(
    const std::vector<ZIMCommunityChannelChangeInfo> &changeInfoList) {
    FTArray changeInfoArray;

    for (const auto &changeInfo : changeInfoList) {
        changeInfoArray.emplace_back(mZIMCommunityChannelChangeInfo(changeInfo));
    }

    return changeInfoArray;
}

FTMap ZIMPluginConverter::mZIMCommunityListChangedEventResult(
    const ZIMCommunityListChangedEventResult &result) {
    FTMap resultMap;

    resultMap[FTValue("changeInfoList")] =
        ZIMPluginConverter::mZIMCommunityChangeInfoListToArray(result.changeInfoList);

    return resultMap;
}

FTMap ZIMPluginConverter::cnvZIMCommunityApplicationInfoToMap(
    const ZIMCommunityApplicationInfo &applicationInfo) {
    FTMap infoMap;

    infoMap[FTValue("applyID")] = FTValue((int64_t)applicationInfo.applyID);
    infoMap[FTValue("type")] = FTValue((int32_t)applicationInfo.type);
    infoMap[FTValue("state")] = FTValue((int32_t)applicationInfo.state);
    infoMap[FTValue("communityInfo")] = mZIMCommunityInfo(applicationInfo.communityInfo);
    infoMap[FTValue("applyUser")] = cnvZIMUserInfoObjectToMap(applicationInfo.applyUser);
    infoMap[FTValue("operatedUserID")] = applicationInfo.operatedUserID;
    infoMap[FTValue("wording")] = applicationInfo.wording;
    infoMap[FTValue("createTime")] = FTValue((int64_t)applicationInfo.createTime);
    infoMap[FTValue("updateTime")] = FTValue((int64_t)applicationInfo.updateTime);

    return infoMap;
}

FTArray ZIMPluginConverter::cnvZIMCommunityApplicationInfoListToArray(
    const std::vector<ZIMCommunityApplicationInfo> &applicationInfoList) {
    FTArray infoArray;

    for (auto &applicationInfo : applicationInfoList) {
        infoArray.emplace_back(cnvZIMCommunityApplicationInfoToMap(applicationInfo));
    }

    return infoArray;
}

FTMap ZIMPluginConverter::cnvZIMCommunityApplicationChangeInfoToMap(
    const ZIMCommunityApplicationChangeInfo &changeInfo) {
    FTMap changeInfoMap;

    changeInfoMap[FTValue("action")] = FTValue((int32_t)changeInfo.action);
    changeInfoMap[FTValue("applicationInfo")] =
        cnvZIMCommunityApplicationInfoToMap(changeInfo.applicationInfo);

    return changeInfoMap;
}

FTArray ZIMPluginConverter::cnvZIMCommunityApplicationChangeInfoListToArray(
    const std::vector<ZIMCommunityApplicationChangeInfo> &changeInfoList) {
    FTArray changeInfoArray;

    for (auto &changeInfo : changeInfoList) {
        changeInfoArray.emplace_back(cnvZIMCommunityApplicationChangeInfoToMap(changeInfo));
    }

    return changeInfoArray;
}

ZIMCommunitySelfApplicationListQueryConfig
ZIMPluginConverter::cnvZIMCommunitySelfApplicationListQueryConfigToObject(FTMap configMap) {
    ZIMCommunitySelfApplicationListQueryConfig config{};
    config.nextFlag = ZIMPluginConverter::cnvFTValueToInt64(configMap[FTValue("nextFlag")]);
    return config;
}

FTMap ZIMPluginConverter::mZIMCommunitySelfApplicationListChangedEventResult(
    const ZIMCommunitySelfApplicationListChangedEventResult &result) {
    FTMap resultMap;

    resultMap[FTValue("changeInfoList")] =
        ZIMPluginConverter::cnvZIMCommunityApplicationChangeInfoListToArray(result.changeInfoList);

    return resultMap;
}

FTMap ZIMPluginConverter::mZIMCommunityApplicationListChangedEventResult(
    const ZIMCommunityApplicationListChangedEventResult &result) {
    FTMap resultMap;

    resultMap[FTValue("communityID")] = FTValue(result.communityID);
    resultMap[FTValue("changeInfoList")] =
        ZIMPluginConverter::cnvZIMCommunityApplicationChangeInfoListToArray(result.changeInfoList);

    return resultMap;
}

FTMap ZIMPluginConverter::mZIMCommunityInfoUpdatedEventResult(
    const ZIMCommunityInfoUpdatedEventResult &result) {
    FTMap resultMap;

    resultMap[FTValue("updateInfoList")] =
        ZIMPluginConverter::mZIMCommunityFullInfoUpdateInfoListToArray(result.updateInfoList);

    return resultMap;
}

FTMap ZIMPluginConverter::mZIMCommunityMemberStateChangedEventResult(
    const ZIMCommunityMemberStateChangedEventResult &result) {
    FTMap resultMap;

    resultMap[FTValue("changeInfoList")] =
        ZIMPluginConverter::mZIMCommunityMemberStateChangeInfoList(result.changeInfoList);
    resultMap[FTValue("communityID")] = FTValue(result.communityID);

    return resultMap;
}

FTMap ZIMPluginConverter::mZIMCommunityMemberInfoUpdatedEventResult(
    const ZIMCommunityMemberInfoUpdatedEventResult &result) {
    FTMap resultMap;

    resultMap[FTValue("updateInfoList")] =
        ZIMPluginConverter::mZIMCommunityMemberInfoUpdateInfoList(result.updateInfoList);
    resultMap[FTValue("communityID")] = FTValue(result.communityID);

    return resultMap;
}

FTMap ZIMPluginConverter::mZIMCommunityChannelListChangedEventResult(
    const ZIMCommunityChannelListChangedEventResult &result) {
    FTMap resultMap;

    FTArray channelChangedInfoArray;
    for (const auto &changeInfo : result.changeInfoList) {
        channelChangedInfoArray.emplace_back(mZIMCommunityChannelChangeInfo(changeInfo));
    }
    resultMap[FTValue("changeInfoList")] = channelChangedInfoArray;
    resultMap[FTValue("communityID")] = FTValue(result.communityID);

    return resultMap;
}

FTMap ZIMPluginConverter::mZIMCommunityChannelInfoUpdatedEventResult(
    const ZIMCommunityChannelInfoUpdatedEventResult &result) {
    FTMap resultMap;

    FTArray updateInfoArray;
    for (const auto &updateInfo : result.updateInfoList) {
        updateInfoArray.emplace_back(mZIMCommunityChannelFullInfoUpdateInfo(updateInfo));
    }
    resultMap[FTValue("updateInfoList")] = updateInfoArray;
    resultMap[FTValue("communityID")] = FTValue(result.communityID);

    return resultMap;
}

FTMap ZIMPluginConverter::mZIMMessageReceivedEventResult(
    const ZIMMessageReceivedEventResult &result) {
    FTMap resultMap;

    resultMap[FTValue("messageList")] =
        ZIMPluginConverter::cnvZIMMessageListToArray(result.messageList);
    resultMap[FTValue("receivedInfo")] =
        ZIMPluginConverter::cnvZIMMessageReceivedInfoToMap(result.receivedInfo);

    return resultMap;
}

FTMap ZIMPluginConverter::mZIMMessageReactionsChangedEventResult(
    const ZIMMessageReactionsChangedEventResult &result) {
    FTMap resultMap;

    resultMap[FTValue("reactions")] =
        ZIMPluginConverter::cnvZIMMessageReactionListToArray(result.reactions);
    resultMap[FTValue("changeInfoList")] =
        ZIMPluginConverter::mZIMMessageReactionChangeInfoList(result.changeInfoList);

    return resultMap;
}
