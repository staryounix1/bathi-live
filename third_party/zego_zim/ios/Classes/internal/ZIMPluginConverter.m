#import "ZIMPluginConverter.h"

#if TARGET_OS_IOS
#import <Flutter/Flutter.h>
#elif TARGET_OS_MAC
#import <FlutterMacOS/FlutterMacOS.h>
#endif

@interface ZIMPluginConverter ()

@end

@implementation ZIMPluginConverter

+ (nullable ZIMAppConfig *)oZIMAppConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMAppConfig *config = [[ZIMAppConfig alloc] init];
    config.appID = [[configDic safeObjectForKey:@"appID"] unsignedIntValue];
    config.appSign = [configDic safeObjectForKey:@"appSign"];
    return config;
}

+ (nullable ZIMLoginConfig *)oZIMLoginConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMLoginConfig *config = [[ZIMLoginConfig alloc] init];
    config.userName = [configDic objectForKey:@"userName"];
    config.token = [configDic objectForKey:@"token"];
    config.isOfflineLogin = [[configDic objectForKey:@"isOfflineLogin"] boolValue];
    config.customStatus = [configDic objectForKey:@"customStatus"];
    config.customStatusDuration = [[configDic objectForKey:@"customStatusDuration"] longLongValue];
    return config;
}

+ (nullable ZIMUsersInfoQueryConfig *)oZIMUserInfoQueryConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMUsersInfoQueryConfig *config = [[ZIMUsersInfoQueryConfig alloc] init];
    config.isQueryFromServer = [[configDic safeObjectForKey:@"isQueryFromServer"] boolValue];
    return config;
}

+ (nullable ZIMUserCustomStatusUpdateConfig *)oZIMUserCustomStatusUpdateConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMUserCustomStatusUpdateConfig *config = [[ZIMUserCustomStatusUpdateConfig alloc] init];
    config.duration = [[configDic safeObjectForKey:@"duration"] longLongValue];
    return config;
}

+ (nullable NSDictionary *)mZIMErrorObject:(nullable ZIMError *)errorInfo {
    if (errorInfo == nil || errorInfo == NULL || [errorInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *errorInfoDic = [[NSMutableDictionary alloc] init];
    [errorInfoDic safeSetObject:[NSNumber numberWithInt:(int)errorInfo.code] forKey:@"code"];
    [errorInfoDic safeSetObject:errorInfo.message forKey:@"message"];
    return errorInfoDic;
}

+ (nullable NSDictionary *)mZIMUserFullInfo:(nullable ZIMUserFullInfo *)userFullInfo {
    if (userFullInfo == nil || userFullInfo == NULL || [userFullInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *userFullInfoDic = [[NSMutableDictionary alloc] init];
    NSDictionary *baseInfodic = [ZIMPluginConverter mZIMUserInfo:userFullInfo.baseInfo];
    [userFullInfoDic safeSetObject:baseInfodic forKey:@"baseInfo"];
    return userFullInfoDic;
}

+ (nullable NSDictionary *)mZIMUserInfo:(nullable ZIMUserInfo *)userInfo {
    if (userInfo == nil || userInfo == NULL || [userInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *userInfoDic = [[NSMutableDictionary alloc] init];
    [userInfoDic safeSetObject:userInfo.userID forKey:@"userID"];
    [userInfoDic safeSetObject:userInfo.userName forKey:@"userName"];
    if (userInfo.userAvatarUrl != nil) {
        [userInfoDic safeSetObject:userInfo.userAvatarUrl forKey:@"userAvatarUrl"];
    } else {
        [userInfoDic safeSetObject:@"" forKey:@"userAvatarUrl"];
    }
    if (userInfo.userExtendedData != nil) {
        [userInfoDic safeSetObject:userInfo.userExtendedData forKey:@"userExtendedData"];
    } else {
        [userInfoDic safeSetObject:@"" forKey:@"userExtendedData"];
    }
    [userInfoDic safeSetObject:[NSNumber numberWithInt:(int)userInfo.type] forKey:@"type"];
    if ([userInfo isKindOfClass:[ZIMGroupMemberSimpleInfo class]]) {
        ZIMGroupMemberSimpleInfo *subInfo = (ZIMGroupMemberSimpleInfo *)userInfo;
        [userInfoDic setObject:subInfo.memberNickname forKey:@"memberNickname"];
        [userInfoDic setObject:@(subInfo.memberRole) forKey:@"memberRole"];
    } else if ([userInfo isKindOfClass:[ZIMGroupMemberInfo class]]) {
        ZIMGroupMemberInfo *subInfo = (ZIMGroupMemberInfo *)userInfo;
        [userInfoDic setObject:subInfo.memberNickname forKey:@"memberNickname"];
        [userInfoDic setObject:@(subInfo.memberRole) forKey:@"memberRole"];
        [userInfoDic setObject:@(subInfo.muteExpiredTime) forKey:@"muteExpiredTime"];
    } else if ([userInfo isKindOfClass:[ZIMFriendInfo class]]) {
        ZIMFriendInfo *subInfo = (ZIMFriendInfo *)userInfo;
        [userInfoDic setObject:subInfo.friendAlias forKey:@"friendAlias"];
        [userInfoDic setObject:@(subInfo.createTime) forKey:@"createTime"];
        [userInfoDic setObject:subInfo.wording forKey:@"wording"];
        [userInfoDic setObject:subInfo.friendAttributes forKey:@"friendAttributes"];
    } else if ([userInfo isKindOfClass:[ZIMCommunityMemberInfo class]]) {
        ZIMCommunityMemberInfo *subInfo = (ZIMCommunityMemberInfo *)userInfo;
        [userInfoDic setObject:@(subInfo.memberRole) forKey:@"memberRole"];
    } else if ([userInfo isKindOfClass:[ZIMCommunityMemberSimpleInfo class]]) {
        ZIMCommunityMemberSimpleInfo *subInfo = (ZIMCommunityMemberSimpleInfo *)userInfo;
        [userInfoDic setObject:@(subInfo.memberRole) forKey:@"memberRole"];
    }
    return userInfoDic;
}

+ (nullable NSDictionary *)mZIMGroupMemberSimpleInfo:
    (nullable ZIMGroupMemberSimpleInfo *)groupMemberSimpleInfo {
    if (groupMemberSimpleInfo == nil || groupMemberSimpleInfo == NULL ||
        [groupMemberSimpleInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *groupMemberSimpleInfoDic = [[NSMutableDictionary alloc] init];
    [groupMemberSimpleInfoDic safeSetObject:groupMemberSimpleInfo.memberNickname
                                     forKey:@"memberNickname"];
    [groupMemberSimpleInfoDic safeSetObject:groupMemberSimpleInfo.userID forKey:@"userID"];
    [groupMemberSimpleInfoDic safeSetObject:groupMemberSimpleInfo.userName forKey:@"userName"];
    [groupMemberSimpleInfoDic safeSetObject:groupMemberSimpleInfo.userAvatarUrl
                                     forKey:@"userAvatarUrl"];
    [groupMemberSimpleInfoDic safeSetObject:groupMemberSimpleInfo.userExtendedData
                                     forKey:@"userExtendedData"];
    [groupMemberSimpleInfoDic
        safeSetObject:[NSNumber numberWithInt:(int)groupMemberSimpleInfo.memberRole]
               forKey:@"memberRole"];
    return groupMemberSimpleInfoDic;
}

+ (nullable NSDictionary *)mZIMRoomMemberInfo:(nullable ZIMRoomMemberInfo *)userInfo {
    if (userInfo == nil || userInfo == NULL || [userInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *userInfoDic = [[NSMutableDictionary alloc] init];
    [userInfoDic safeSetObject:userInfo.userID forKey:@"userID"];
    [userInfoDic safeSetObject:userInfo.userName forKey:@"userName"];
    [userInfoDic safeSetObject:userInfo.userAvatarUrl forKey:@"userAvatarUrl"];
    [userInfoDic safeSetObject:userInfo.userExtendedData forKey:@"userExtendedData"];
    return userInfoDic;
}

+ (nullable NSArray *)mZIMUserInfoList:(nullable NSArray<ZIMUserInfo *> *)userInfoList {
    if (userInfoList == nil || userInfoList == NULL || [userInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicZIMUserInfoList = [[NSMutableArray alloc] init];
    for (ZIMUserInfo *userInfo in userInfoList) {
        NSDictionary *userInfoDic = [ZIMPluginConverter mZIMUserInfo:userInfo];
        [basicZIMUserInfoList safeAddObject:userInfoDic];
    }
    return basicZIMUserInfoList;
}

+ (nullable NSArray *)mZIMRoomMemberInfoList:(nullable NSArray<ZIMRoomMemberInfo *> *)userInfoList {
    if (userInfoList == nil || userInfoList == NULL || [userInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicZIMUserInfoList = [[NSMutableArray alloc] init];
    for (ZIMRoomMemberInfo *userInfo in userInfoList) {
        NSDictionary *userInfoDic = [ZIMPluginConverter mZIMRoomMemberInfo:userInfo];
        [basicZIMUserInfoList safeAddObject:userInfoDic];
    }
    return basicZIMUserInfoList;
}

+ (nullable NSDictionary *)mZIMUserOfflinePushRule:
    (nullable ZIMUserOfflinePushRule *)offlinePushRule {
    if (offlinePushRule == nil || offlinePushRule == NULL ||
        [offlinePushRule isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *dic = [[NSMutableDictionary alloc] init];
    [dic setObject:offlinePushRule.onlinePlatforms forKey:@"onlinePlatforms"];
    [dic setObject:offlinePushRule.notToReceiveOfflinePushPlatforms
            forKey:@"notToReceiveOfflinePushPlatforms"];
    [dic setObject:@(offlinePushRule.offlinePushEnabled) forKey:@"offlinePushEnabled"];
    [dic setObject:@(offlinePushRule.messageOfflinePushEnabled)
            forKey:@"messageOfflinePushEnabled"];
    [dic setObject:@(offlinePushRule.callOfflinePushEnabled) forKey:@"callOfflinePushEnabled"];
    [dic setObject:[ZIMPluginConverter mZIMUserOfflinePushDoNotDisturbRule:
                             offlinePushRule.doNotDisturbRule]
            forKey:@"doNotDisturbRule"];
    return dic;
}

+ (nullable NSDictionary *)mZIMUserOfflinePushDoNotDisturbRule:
    (nullable ZIMUserOfflinePushDoNotDisturbRule *)rule {
    if (rule == nil || rule == NULL || [rule isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *dic = [[NSMutableDictionary alloc] init];
    [dic setObject:@(rule.enabled) forKey:@"enabled"];
    [dic setObject:@(rule.startHour) forKey:@"startHour"];
    [dic setObject:@(rule.startMinute) forKey:@"startMinute"];
    [dic setObject:@(rule.endHour) forKey:@"endHour"];
    [dic setObject:@(rule.endMinute) forKey:@"endMinute"];
    [dic setObject:@(rule.repeatMode) forKey:@"repeatMode"];
    [dic setObject:@(rule.customRepeatDays) forKey:@"customRepeatDays"];
    [dic setObject:@(rule.onceEndTimestamp) forKey:@"onceEndTimestamp"];
    [dic setObject:rule.timeZoneID forKey:@"timeZoneID"];
    return dic;
}

+ (nullable ZIMUserOfflinePushDoNotDisturbRule *)oZIMUserOfflinePushDoNotDisturbRule:
    (nullable NSDictionary *)ruleDic {
    if (ruleDic == nil || ruleDic == NULL || [ruleDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMUserOfflinePushDoNotDisturbRule *rule = [[ZIMUserOfflinePushDoNotDisturbRule alloc] init];
    rule.enabled = [[ruleDic objectForKey:@"enabled"] boolValue];
    rule.startHour = [[ruleDic objectForKey:@"startHour"] intValue];
    rule.startMinute = [[ruleDic objectForKey:@"startMinute"] intValue];
    rule.endHour = [[ruleDic objectForKey:@"endHour"] intValue];
    rule.endMinute = [[ruleDic objectForKey:@"endMinute"] intValue];
    rule.repeatMode =
        (ZIMUserOfflinePushDoNotDisturbRepeatMode)[[ruleDic objectForKey:@"repeatMode"] intValue];
    rule.customRepeatDays = [[ruleDic objectForKey:@"customRepeatDays"] unsignedIntValue];
    rule.onceEndTimestamp = [[ruleDic objectForKey:@"onceEndTimestamp"] unsignedLongLongValue];
    rule.timeZoneID = [ruleDic objectForKey:@"timeZoneID"];
    return rule;
}

+ (nullable ZIMUserOfflinePushRule *)oZIMUserOfflinePushRule:(nullable NSDictionary *)ruleDic {
    if (ruleDic == nil || ruleDic == NULL || [ruleDic isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *dic = [[NSMutableDictionary alloc] init];
    ZIMUserOfflinePushRule *offlinePushRule = [[ZIMUserOfflinePushRule alloc] init];
    offlinePushRule.onlinePlatforms = [ruleDic objectForKey:@"onlinePlatforms"];
    offlinePushRule.notToReceiveOfflinePushPlatforms =
        [ruleDic objectForKey:@"notToReceiveOfflinePushPlatforms"];
    offlinePushRule.offlinePushEnabled = [[ruleDic objectForKey:@"offlinePushEnabled"] boolValue];
    offlinePushRule.messageOfflinePushEnabled =
        [[ruleDic objectForKey:@"messageOfflinePushEnabled"] boolValue];
    offlinePushRule.callOfflinePushEnabled =
        [[ruleDic objectForKey:@"callOfflinePushEnabled"] boolValue];
    offlinePushRule.doNotDisturbRule = [ZIMPluginConverter oZIMUserOfflinePushDoNotDisturbRule:
                                                   [ruleDic objectForKey:@"doNotDisturbRule"]];
    return offlinePushRule;
}

+ (nullable NSDictionary *)mZIMUserRule:(nullable ZIMUserRule *)userRule {
    if (userRule == nil || userRule == NULL || [userRule isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *dic = [[NSMutableDictionary alloc] init];
    [dic setObject:[ZIMPluginConverter mZIMUserOfflinePushRule:userRule.offlinePushRule]
            forKey:@"offlinePushRule"];
    return dic;
}

+ (nullable NSDictionary *)mZIMSelfUserInfo:(nullable ZIMSelfUserInfo *)selfUserInfo {
    if (selfUserInfo == nil || selfUserInfo == NULL || [selfUserInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *dic = [[NSMutableDictionary alloc] init];
    [dic setObject:[ZIMPluginConverter mZIMUserRule:selfUserInfo.userRule] forKey:@"userRule"];
    [dic setObject:[ZIMPluginConverter mZIMUserFullInfo:selfUserInfo.userFullInfo]
            forKey:@"userFullInfo"];
    [dic setObject:[ZIMPluginConverter mZIMUserStatus:selfUserInfo.userStatus]
            forKey:@"userStatus"];
    return dic;
}

+ (nullable ZIMConversation *)oZIMConversation:(nullable NSDictionary *)conversationDic {
    if (conversationDic == nil || conversationDic == NULL ||
        [conversationDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMConversation *conversation;
    ZIMConversationType type = ((NSNumber *)[conversationDic objectForKey:@"type"]).intValue;
    if (type == ZIMConversationTypeGroup) {
        conversation = [[ZIMGroupConversation alloc] init];
        ((ZIMGroupConversation *)conversation).mutedExpiredTime =
            [[conversationDic objectForKey:@"mutedExpiredTime"] longLongValue];
        ((ZIMGroupConversation *)conversation).isDisabled =
            [[conversationDic objectForKey:@"isDisabled"] boolValue];
    } else {
        conversation = [[ZIMConversation alloc] init];
    }
    conversation.conversationID = (NSString *)[conversationDic objectForKey:@"conversationID"];
    conversation.conversationName = (NSString *)[conversationDic objectForKey:@"conversationName"];
    conversation.conversationAlias =
        (NSString *)[conversationDic objectForKey:@"conversationAlias"];
    conversation.conversationAvatarUrl =
        (NSString *)[conversationDic objectForKey:@"conversationAvatarUrl"];
    conversation.type = ((NSNumber *)[conversationDic objectForKey:@"type"]).intValue;
    conversation.notificationStatus =
        ((NSNumber *)[conversationDic objectForKey:@"notificationStatus"]).intValue;
    conversation.unreadMessageCount =
        ((NSNumber *)[conversationDic objectForKey:@"unreadMessageCount"]).intValue;
    conversation.orderKey = ((NSNumber *)[conversationDic objectForKey:@"orderKey"]).longLongValue;
    conversation.lastMessage = [ZIMPluginConverter
        oZIMMessage:(NSDictionary *)[conversationDic objectForKey:@"lastMessage"]];
    conversation.isPinned = ((NSNumber *)[conversationDic objectForKey:@"isPinned"]).boolValue;
    conversation.pinnedTime = [[conversationDic objectForKey:@"pinnedTime"] longLongValue];
    conversation.draft = (NSString *)[conversationDic objectForKey:@"draft"];
    conversation.marks = [conversationDic objectForKey:@"marks"];
    conversation.readMessageSeq =
        ((NSNumber *)[conversationDic objectForKey:@"readMessageSeq"]).longLongValue;
    conversation.isConversationDisabled =
        ((NSNumber *)[conversationDic objectForKey:@"isConversationDisabled"]).boolValue;
    conversation.selfMutedExpiredTime =
        [[conversationDic objectForKey:@"selfMutedExpiredTime"] longLongValue];
    conversation.messageDestructDuration =
        [[conversationDic objectForKey:@"messageDestructDuration"] intValue];
    conversation.relatedID = (NSString *)[conversationDic objectForKey:@"relatedID"];
    conversation.extendedData = (NSString *)[conversationDic objectForKey:@"extendedData"];
    return conversation;
}

+ (nullable NSDictionary *)mZIMConversation:(nullable ZIMConversation *)conversation {
    if (conversation == nil || conversation == NULL || [conversation isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *conversationDic = [[NSMutableDictionary alloc] init];
    [conversationDic safeSetObject:conversation.conversationID forKey:@"conversationID"];
    [conversationDic safeSetObject:conversation.conversationName forKey:@"conversationName"];
    [conversationDic safeSetObject:conversation.conversationAlias forKey:@"conversationAlias"];
    [conversationDic safeSetObject:conversation.conversationAvatarUrl
                            forKey:@"conversationAvatarUrl"];
    [conversationDic safeSetObject:[NSNumber numberWithInt:(int)conversation.type] forKey:@"type"];
    [conversationDic safeSetObject:[NSNumber numberWithInt:(int)conversation.notificationStatus]
                            forKey:@"notificationStatus"];
    [conversationDic safeSetObject:[NSNumber numberWithUnsignedInt:conversation.unreadMessageCount]
                            forKey:@"unreadMessageCount"];
    [conversationDic safeSetObject:[NSNumber numberWithLongLong:conversation.orderKey]
                            forKey:@"orderKey"];
    [conversationDic safeSetObject:[ZIMPluginConverter mZIMMessage:conversation.lastMessage]
                            forKey:@"lastMessage"];
    [conversationDic safeSetObject:[NSNumber numberWithBool:conversation.isPinned]
                            forKey:@"isPinned"];
    [conversationDic safeSetObject:[NSNumber numberWithLongLong:conversation.pinnedTime]
                            forKey:@"pinnedTime"];
    [conversationDic
        safeSetObject:[ZIMPluginConverter mZIMMentionedInfoList:conversation.mentionedInfoList]
               forKey:@"mentionedInfoList"];
    [conversationDic safeSetObject:conversation.draft forKey:@"draft"];
    [conversationDic safeSetObject:conversation.marks forKey:@"marks"];
    [conversationDic safeSetObject:[NSNumber numberWithLongLong:conversation.readMessageSeq]
                            forKey:@"readMessageSeq"];
    [conversationDic safeSetObject:[NSNumber numberWithBool:conversation.isConversationDisabled]
                            forKey:@"isConversationDisabled"];
    [conversationDic safeSetObject:[NSNumber numberWithLongLong:conversation.selfMutedExpiredTime]
                            forKey:@"selfMutedExpiredTime"];
    [conversationDic safeSetObject:[NSNumber numberWithInt:conversation.messageDestructDuration]
                            forKey:@"messageDestructDuration"];
    [conversationDic safeSetObject:conversation.relatedID forKey:@"relatedID"];
    [conversationDic safeSetObject:conversation.extendedData forKey:@"extendedData"];
    if (conversation.type == ZIMConversationTypeGroup) {
        if ([conversation isKindOfClass:[ZIMGroupConversation class]]) {
            [conversationDic
                safeSetObject:@(((ZIMGroupConversation *)conversation).mutedExpiredTime)
                       forKey:@"mutedExpiredTime"];
            [conversationDic safeSetObject:@(((ZIMGroupConversation *)conversation).isDisabled)
                                    forKey:@"isDisabled"];
        }
    }
    return conversationDic;
}

+ (nullable NSArray *)mZIMConversationList:(nullable NSArray<ZIMConversation *> *)conversationList {
    if (conversationList == nil || conversationList == NULL ||
        [conversationList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *conversationBasicList = [[NSMutableArray alloc] init];
    for (ZIMConversation *conversation in conversationList) {
        [conversationBasicList safeAddObject:[ZIMPluginConverter mZIMConversation:conversation]];
    }
    return conversationBasicList;
}

+ (nullable NSArray *)mConversationChangeInfoList:
    (nullable NSArray<ZIMConversationChangeInfo *> *)conversationChangeInfoList {
    if (conversationChangeInfoList == nil || conversationChangeInfoList == NULL ||
        [conversationChangeInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicChangeInfoList = [[NSMutableArray alloc] init];
    for (ZIMConversationChangeInfo *changeInfo in conversationChangeInfoList) {
        NSDictionary *changeInfoDic = [ZIMPluginConverter mConversationChangeInfo:changeInfo];
        [basicChangeInfoList safeAddObject:changeInfoDic];
    }
    return basicChangeInfoList;
}

+ (nullable NSArray *)mMessageSentStatusChangeInfoList:
    (nullable NSArray<ZIMMessageSentStatusChangeInfo *> *)messageSentStatusChangeInfoList {
    if (messageSentStatusChangeInfoList == nil || messageSentStatusChangeInfoList == NULL ||
        [messageSentStatusChangeInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicChangeInfoList = [[NSMutableArray alloc] init];
    for (ZIMMessageSentStatusChangeInfo *changeInfo in messageSentStatusChangeInfoList) {
        NSDictionary *changeInfoDic = [ZIMPluginConverter mMessageSentStatusChangeInfo:changeInfo];
        [basicChangeInfoList safeAddObject:changeInfoDic];
    }
    return basicChangeInfoList;
}

+ (nullable NSDictionary *)mConversationChangeInfo:
    (nullable ZIMConversationChangeInfo *)changeInfo {
    if (changeInfo == nil || changeInfo == NULL || [changeInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *changeInfoDic = [[NSMutableDictionary alloc] init];
    [changeInfoDic safeSetObject:[NSNumber numberWithInt:(int)changeInfo.event] forKey:@"event"];
    [changeInfoDic safeSetObject:[NSNumber numberWithInt:(int)changeInfo.action] forKey:@"action"];
    NSDictionary *conversationDic = [ZIMPluginConverter mZIMConversation:changeInfo.conversation];
    [changeInfoDic safeSetObject:conversationDic forKey:@"conversation"];
    return changeInfoDic;
}

+ (nullable NSDictionary *)mMessageSentStatusChangeInfo:
    (nullable ZIMMessageSentStatusChangeInfo *)changeInfo {
    if (changeInfo == nil || changeInfo == NULL || [changeInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *changeInfoDic = [[NSMutableDictionary alloc] init];
    [changeInfoDic safeSetObject:[NSNumber numberWithInt:(int)changeInfo.status] forKey:@"status"];
    NSDictionary *messageDic = [ZIMPluginConverter mZIMMessage:changeInfo.message];
    [changeInfoDic safeSetObject:messageDic forKey:@"message"];
    [changeInfoDic safeSetObject:changeInfo.reason forKey:@"reason"];
    return changeInfoDic;
}

+ (nullable ZIMMessage *)oZIMMessage:(nullable NSDictionary *)messageDic {
    if (messageDic == nil || messageDic == NULL || [messageDic isEqual:[NSNull null]]) {
        return nil;
    }
    id msg;
    ZIMMessageType msgType = ((NSNumber *)[messageDic safeObjectForKey:@"type"]).intValue;
    switch (msgType) {
    case ZIMMessageTypeUnknown: {
        msg = [[ZIMMessage alloc] init];
        break;
    }
    case ZIMMessageTypeText: {
        msg = [[ZIMTextMessage alloc] init];
        ((ZIMTextMessage *)msg).message = (NSString *)[messageDic safeObjectForKey:@"message"];
        break;
    }
    case ZIMMessageTypeCommand: {
        msg = [[ZIMCommandMessage alloc] init];
        ((ZIMCommandMessage *)msg).message =
            ((FlutterStandardTypedData *)[messageDic safeObjectForKey:@"message"]).data;
        break;
    }
    case ZIMMessageTypeBarrage: {
        msg = [[ZIMBarrageMessage alloc] init];
        ((ZIMBarrageMessage *)msg).message = (NSString *)[messageDic safeObjectForKey:@"message"];
        break;
    }
    case ZIMMessageTypeFile: {
        msg = [[ZIMFileMessage alloc] init];
        break;
    }
    case ZIMMessageTypeAudio: {
        msg = [[ZIMAudioMessage alloc] init];

        ((ZIMAudioMessage *)msg).audioDuration =
            ((NSNumber *)[messageDic safeObjectForKey:@"audioDuration"]).unsignedIntValue;
        break;
    }
    case ZIMMessageTypeVideo: {
        msg = [[ZIMVideoMessage alloc] init];
        ((ZIMVideoMessage *)msg).videoDuration =
            ((NSNumber *)[messageDic safeObjectForKey:@"videoDuration"]).unsignedIntValue;
        [((ZIMVideoMessage *)msg) safeSetValue:(NSString *)[messageDic
                                                   safeObjectForKey:@"videoFirstFrameDownloadUrl"]
                                        forKey:@"videoFirstFrameDownloadUrl"];
        [((ZIMVideoMessage *)msg) safeSetValue:(NSString *)[messageDic
                                                   safeObjectForKey:@"videoFirstFrameLocalPath"]
                                        forKey:@"videoFirstFrameLocalPath"];
        [((ZIMVideoMessage *)msg)
            safeSetValue:@(CGSizeMake(
                             [[messageDic safeObjectForKey:@"videoFirstFrameWidth"] doubleValue],
                             [[messageDic safeObjectForKey:@"videoFirstFrameHeight"] doubleValue]))
                  forKey:@"videoFirstFrameSize"];
        break;
    }
    case ZIMMessageTypeImage: {
        msg = [[ZIMImageMessage alloc] init];
        ((ZIMImageMessage *)msg).thumbnailDownloadUrl =
            [messageDic safeObjectForKey:@"thumbnailDownloadUrl"];
        [((ZIMImageMessage *)msg) safeSetValue:[messageDic safeObjectForKey:@"thumbnailLocalPath"]
                                        forKey:@"thumbnailLocalPath"];
        [((ZIMImageMessage *)msg) safeSetValue:[messageDic
                                                   safeObjectForKey:@"largeImageDownloadUrl"]
                                        forKey:@"largeImageDownloadUrl"];
        [((ZIMImageMessage *)msg) safeSetValue:[messageDic safeObjectForKey:@"largeImageLocalPath"]
                                        forKey:@"largeImageLocalPath"];
        [((ZIMImageMessage *)msg)
            safeSetValue:@(CGSizeMake(
                             [[messageDic safeObjectForKey:@"originalImageWidth"] doubleValue],
                             [[messageDic safeObjectForKey:@"originalImageHeight"] doubleValue]))
                  forKey:@"originalImageSize"];
        [((ZIMImageMessage *)msg)
            safeSetValue:@(CGSizeMake(
                             [[messageDic safeObjectForKey:@"largeImageWidth"] doubleValue],
                             [[messageDic safeObjectForKey:@"largeImageHeight"] doubleValue]))
                  forKey:@"largeImageSize"];
        [((ZIMImageMessage *)msg)
            safeSetValue:@(CGSizeMake(
                             [[messageDic safeObjectForKey:@"thumbnailWidth"] doubleValue],
                             [[messageDic safeObjectForKey:@"thumbnailHeight"] doubleValue]))
                  forKey:@"thumbnailSize"];
        break;
    }
    case ZIMMessageTypeCustom: {
        msg = [[ZIMCustomMessage alloc] init];
        ((ZIMCustomMessage *)msg).message = [messageDic safeObjectForKey:@"message"];
        ((ZIMCustomMessage *)msg).searchedContent =
            [messageDic safeObjectForKey:@"searchedContent"];
        ((ZIMCustomMessage *)msg).subType =
            ((NSNumber *)[messageDic safeObjectForKey:@"subType"]).unsignedIntValue;
        break;
    }
    case ZIMMessageTypeRevoke: {
        msg = [[ZIMRevokeMessage alloc] init];
        [((ZIMRevokeMessage *)msg) safeSetValue:(NSNumber *)[messageDic
                                                    safeObjectForKey:@"revokeType"]
                                         forKey:@"revokeType"];
        [((ZIMRevokeMessage *)msg) safeSetValue:(NSNumber *)[messageDic
                                                    safeObjectForKey:@"revokeTimestamp"]
                                         forKey:@"revokeTimestamp"];
        [((ZIMRevokeMessage *)msg) safeSetValue:(NSNumber *)[messageDic
                                                    safeObjectForKey:@"originalMessageType"]
                                         forKey:@"originalMessageType"];
        [((ZIMRevokeMessage *)msg) safeSetValue:(NSNumber *)[messageDic
                                                    safeObjectForKey:@"revokeStatus"]
                                         forKey:@"revokeStatus"];
        [((ZIMRevokeMessage *)msg) safeSetValue:(NSString *)[messageDic
                                                    safeObjectForKey:@"operatedUserID"]
                                         forKey:@"operatedUserID"];
        [((ZIMRevokeMessage *)msg) safeSetValue:(NSString *)[messageDic
                                                    safeObjectForKey:@"originalTextMessageContent"]
                                         forKey:@"originalTextMessageContent"];
        [((ZIMRevokeMessage *)msg) safeSetValue:(NSString *)[messageDic
                                                    safeObjectForKey:@"revokeExtendedData"]
                                         forKey:@"revokeExtendedData"];
        break;
    }
    case ZIMMessageTypeCombine: {
        msg = [[ZIMCombineMessage alloc] init];
        [((ZIMCombineMessage *)msg) safeSetValue:(NSString *)[messageDic
                                                     safeObjectForKey:@"combineID"]
                                          forKey:@"combineID"];
        ((ZIMCombineMessage *)msg).title = [messageDic safeObjectForKey:@"title"];
        ((ZIMCombineMessage *)msg).summary = [messageDic safeObjectForKey:@"summary"];
        NSArray *messageList =
            [ZIMPluginConverter oZIMMessageList:[messageDic safeObjectForKey:@"messageList"]];
        ((ZIMCombineMessage *)msg).messageList = messageList;
        break;
    }
    case ZIMMessageTypeMultiple: {
        msg = [[ZIMMultipleMessage alloc] init];
        NSArray *messageInfoList = [ZIMPluginConverter
            oZIMMessageLiteInfoList:[messageDic safeObjectForKey:@"messageInfoList"]];
        NSArray *failedIndexList = [messageDic objectForKey:@"failedIndexList"];
        ((ZIMMultipleMessage *)msg).messageInfoList = messageInfoList;
        ((ZIMMultipleMessage *)msg).failedIndexList = failedIndexList;
        break;
    }
    case ZIMMessageTypeTips: {
        msg = [[ZIMTipsMessage alloc] init];
        break;
    }
    default:
        break;
    }
    [msg safeSetValue:[messageDic safeObjectForKey:@"mentionedUserIDs"] forKey:@"mentionedUserIDs"];
    [msg safeSetValue:[messageDic safeObjectForKey:@"isMentionAll"] forKey:@"isMentionAll"];
    [msg safeSetValue:[messageDic safeObjectForKey:@"isServerMessage"] forKey:@"isServerMessage"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"type"] forKey:@"type"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"messageID"] forKey:@"messageID"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"localMessageID"]
               forKey:@"localMessageID"];
    [msg safeSetValue:(NSString *)[messageDic safeObjectForKey:@"senderUserID"]
               forKey:@"senderUserID"];
    [msg safeSetValue:(NSString *)[messageDic safeObjectForKey:@"conversationID"]
               forKey:@"conversationID"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"direction"] forKey:@"direction"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"sentStatus"] forKey:@"sentStatus"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"conversationType"]
               forKey:@"conversationType"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"timestamp"] forKey:@"timestamp"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"messageSeq"] forKey:@"messageSeq"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"orderKey"] forKey:@"orderKey"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"isUserInserted"]
               forKey:@"isUserInserted"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"receiptStatus"]
               forKey:@"receiptStatus"];
    [msg safeSetValue:(NSString *)[messageDic safeObjectForKey:@"extendedData"]
               forKey:@"extendedData"];
    [msg safeSetValue:(NSString *)[messageDic safeObjectForKey:@"localExtendedData"]
               forKey:@"localExtendedData"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"isBroadcastMessage"]
               forKey:@"isBroadcastMessage"];
    [msg safeSetValue:(NSString *)[messageDic safeObjectForKey:@"cbInnerID"] forKey:@"cbInnerID"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"rootRepliedCount"]
               forKey:@"rootRepliedCount"];
    [msg safeSetValue:[ZIMPluginConverter
                          oZIMMessageRepliedInfo:[messageDic safeObjectForKey:@"repliedInfo"]]
               forKey:@"repliedInfo"];
    [msg safeSetValue:(NSString *)[messageDic safeObjectForKey:@"editorUserID"]
               forKey:@"editorUserID"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"editedTime"] forKey:@"editedTime"];

    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"isGroupTargetedMessage"]
               forKey:@"isGroupTargetedMessage"];
    [msg safeSetValue:(NSString *)[messageDic safeObjectForKey:@"pinnedUserID"]
               forKey:@"pinnedUserID"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"pinnedTime"] forKey:@"pinnedTime"];
    [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"destructTime"]
               forKey:@"destructTime"];

    if ([msg isKindOfClass:[ZIMMediaMessage class]]) {
        [msg safeSetValue:(NSString *)[messageDic safeObjectForKey:@"fileLocalPath"]
                   forKey:@"fileLocalPath"];
        [msg safeSetValue:(NSString *)[messageDic safeObjectForKey:@"fileDownloadUrl"]
                   forKey:@"fileDownloadUrl"];
        [msg safeSetValue:(NSString *)[messageDic safeObjectForKey:@"fileUID"] forKey:@"fileUID"];
        [msg safeSetValue:(NSString *)[messageDic safeObjectForKey:@"fileName"] forKey:@"fileName"];
        [msg safeSetValue:(NSNumber *)[messageDic safeObjectForKey:@"fileSize"] forKey:@"fileSize"];
    }

    return msg;
}

+ (nullable NSDictionary *)mZIMMessage:(nullable ZIMMessage *)message {
    if (message == nil || message == NULL || [message isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *messageDic = [[NSMutableDictionary alloc] init];

    [messageDic safeSetObject:[NSNumber numberWithInt:(int)message.type] forKey:@"type"];
    [messageDic safeSetObject:[NSNumber numberWithLongLong:message.messageID] forKey:@"messageID"];
    [messageDic safeSetObject:[NSNumber numberWithLongLong:message.localMessageID]
                       forKey:@"localMessageID"];

    [messageDic safeSetObject:message.senderUserID forKey:@"senderUserID"];
    [messageDic safeSetObject:message.conversationID forKey:@"conversationID"];
    [messageDic safeSetObject:[NSNumber numberWithInt:(int)message.direction] forKey:@"direction"];
    [messageDic safeSetObject:[NSNumber numberWithInt:(int)message.sentStatus]
                       forKey:@"sentStatus"];
    [messageDic safeSetObject:[NSNumber numberWithBool:message.isUserInserted]
                       forKey:@"isUserInserted"];
    [messageDic safeSetObject:[NSNumber numberWithInt:(int)message.conversationType]
                       forKey:@"conversationType"];

    [messageDic safeSetObject:[NSNumber numberWithUnsignedLongLong:message.timestamp]
                       forKey:@"timestamp"];
    [messageDic safeSetObject:[NSNumber numberWithLongLong:message.messageSeq]
                       forKey:@"messageSeq"];
    [messageDic safeSetObject:[NSNumber numberWithLongLong:message.orderKey] forKey:@"orderKey"];
    [messageDic safeSetObject:[NSNumber numberWithUnsignedInteger:message.receiptStatus]
                       forKey:@"receiptStatus"];
    [messageDic safeSetObject:message.extendedData forKey:@"extendedData"];
    [messageDic safeSetObject:message.localExtendedData forKey:@"localExtendedData"];
    [messageDic safeSetObject:[NSNumber numberWithBool:message.isBroadcastMessage]
                       forKey:@"isBroadcastMessage"];
    [messageDic safeSetObject:[ZIMPluginConverter mZIMMessageReactionList:message.reactions]
                       forKey:@"reactions"];
    [messageDic safeSetObject:[NSNumber numberWithBool:message.isMentionAll]
                       forKey:@"isMentionAll"];
    [messageDic safeSetObject:[NSNumber numberWithBool:message.isServerMessage]
                       forKey:@"isServerMessage"];
    [messageDic safeSetObject:message.mentionedUserIDs forKey:@"mentionedUserIDs"];
    [messageDic safeSetObject:message.cbInnerID forKey:@"cbInnerID"];
    [messageDic safeSetObject:[NSNumber numberWithUnsignedInteger:message.rootRepliedCount]
                       forKey:@"rootRepliedCount"];
    [messageDic safeSetObject:[NSNumber numberWithBool:message.isGroupTargetedMessage]
                       forKey:@"isGroupTargetedMessage"];
    if (message.repliedInfo) {
        [messageDic safeSetObject:[ZIMPluginConverter mZIMMessageRepliedInfo:message.repliedInfo]
                           forKey:@"repliedInfo"];
    }

    [messageDic safeSetObject:message.editorUserID forKey:@"editorUserID"];
    [messageDic safeSetObject:[NSNumber numberWithLongLong:message.editedTime]
                       forKey:@"editedTime"];

    [messageDic safeSetObject:[NSNumber numberWithBool:message.isGroupTargetedMessage]
                       forKey:@"isGroupTargetedMessage"];

    [messageDic safeSetObject:message.pinnedUserID forKey:@"pinnedUserID"];
    [messageDic safeSetObject:[NSNumber numberWithLongLong:message.pinnedTime]
                       forKey:@"pinnedTime"];
    [messageDic safeSetObject:[NSNumber numberWithLongLong:message.destructTime]
                       forKey:@"destructTime"];

    if ([message isKindOfClass:[ZIMMediaMessage class]]) {
        ZIMMediaMessage *mediaMsg = (ZIMMediaMessage *)message;
        [messageDic safeSetObject:mediaMsg.fileLocalPath forKey:@"fileLocalPath"];
        [messageDic safeSetObject:mediaMsg.fileDownloadUrl forKey:@"fileDownloadUrl"];
        [messageDic safeSetObject:mediaMsg.fileUID forKey:@"fileUID"];
        [messageDic safeSetObject:mediaMsg.fileName forKey:@"fileName"];
        [messageDic safeSetObject:[NSNumber numberWithLongLong:mediaMsg.fileSize]
                           forKey:@"fileSize"];
    }

    switch (message.type) {
    case ZIMMessageTypeUnknown: {
        break;
    }
    case ZIMMessageTypeText: {
        ZIMTextMessage *txtMsg = (ZIMTextMessage *)message;
        [messageDic safeSetObject:txtMsg.message forKey:@"message"];
        break;
    }
    case ZIMMessageTypeCommand: {
        ZIMCommandMessage *cmdMsg = (ZIMCommandMessage *)message;
        [messageDic safeSetObject:[FlutterStandardTypedData typedDataWithBytes:cmdMsg.message]
                           forKey:@"message"];
        break;
    }
    case ZIMMessageTypeBarrage: {
        ZIMBarrageMessage *brgMsg = (ZIMBarrageMessage *)message;
        [messageDic safeSetObject:brgMsg.message forKey:@"message"];
        break;
    }
    case ZIMMessageTypeFile: {
        break;
    }
    case ZIMMessageTypeImage: {
        ZIMImageMessage *imgMsg = (ZIMImageMessage *)message;
        [messageDic safeSetObject:imgMsg.thumbnailDownloadUrl forKey:@"thumbnailDownloadUrl"];
        [messageDic safeSetObject:imgMsg.thumbnailLocalPath forKey:@"thumbnailLocalPath"];
        [messageDic safeSetObject:imgMsg.largeImageDownloadUrl forKey:@"largeImageDownloadUrl"];
        [messageDic safeSetObject:imgMsg.largeImageLocalPath forKey:@"largeImageLocalPath"];
        [messageDic safeSetObject:[NSNumber numberWithInt:imgMsg.originalImageSize.height]
                           forKey:@"originalImageHeight"];
        [messageDic safeSetObject:[NSNumber numberWithInt:imgMsg.originalImageSize.width]
                           forKey:@"originalImageWidth"];
        [messageDic safeSetObject:[NSNumber numberWithInt:imgMsg.largeImageSize.height]
                           forKey:@"largeImageHeight"];
        [messageDic safeSetObject:[NSNumber numberWithInt:imgMsg.largeImageSize.width]
                           forKey:@"largeImageWidth"];
        [messageDic safeSetObject:[NSNumber numberWithInt:imgMsg.thumbnailSize.height]
                           forKey:@"thumbnailHeight"];
        [messageDic safeSetObject:[NSNumber numberWithInt:imgMsg.thumbnailSize.width]
                           forKey:@"thumbnailWidth"];
        break;
    }
    case ZIMMessageTypeVideo: {
        ZIMVideoMessage *videoMsg = (ZIMVideoMessage *)message;
        [messageDic safeSetObject:[NSNumber numberWithUnsignedInt:videoMsg.videoDuration]
                           forKey:@"videoDuration"];
        [messageDic safeSetObject:videoMsg.videoFirstFrameDownloadUrl
                           forKey:@"videoFirstFrameDownloadUrl"];
        [messageDic safeSetObject:videoMsg.videoFirstFrameLocalPath
                           forKey:@"videoFirstFrameLocalPath"];
        [messageDic safeSetObject:[NSNumber numberWithInt:videoMsg.videoFirstFrameSize.height]
                           forKey:@"videoFirstFrameHeight"];
        [messageDic safeSetObject:[NSNumber numberWithInt:videoMsg.videoFirstFrameSize.width]
                           forKey:@"videoFirstFrameWidth"];
        break;
    }
    case ZIMMessageTypeAudio: {
        ZIMAudioMessage *audioMsg = (ZIMAudioMessage *)message;
        [messageDic safeSetObject:[NSNumber numberWithUnsignedInt:audioMsg.audioDuration]
                           forKey:@"audioDuration"];
        break;
    }
    case ZIMMessageTypeCustom: {
        ZIMCustomMessage *customMsg = (ZIMCustomMessage *)message;
        [messageDic safeSetObject:customMsg.message forKey:@"message"];
        [messageDic safeSetObject:customMsg.searchedContent forKey:@"searchedContent"];
        [messageDic safeSetObject:[NSNumber numberWithUnsignedInt:customMsg.subType]
                           forKey:@"subType"];
        break;
    }
    case ZIMMessageTypeRevoke: {
        ZIMRevokeMessage *revokeMsg = (ZIMRevokeMessage *)message;
        [messageDic safeSetObject:[NSNumber numberWithUnsignedInteger:revokeMsg.revokeType]
                           forKey:@"revokeType"];
        [messageDic safeSetObject:[NSNumber numberWithUnsignedInteger:revokeMsg.revokeStatus]
                           forKey:@"revokeStatus"];
        [messageDic safeSetObject:[NSNumber numberWithUnsignedLongLong:revokeMsg.revokeTimestamp]
                           forKey:@"revokeTimestamp"];
        [messageDic safeSetObject:revokeMsg.operatedUserID forKey:@"operatedUserID"];
        [messageDic safeSetObject:revokeMsg.revokeExtendedData forKey:@"revokeExtendedData"];
        [messageDic safeSetObject:[NSNumber numberWithUnsignedInteger:revokeMsg.originalMessageType]
                           forKey:@"originalMessageType"];
        [messageDic safeSetObject:revokeMsg.originalTextMessageContent
                           forKey:@"originalTextMessageContent"];
        break;
    }
    case ZIMMessageTypeCombine: {
        ZIMCombineMessage *combineMessage = (ZIMCombineMessage *)message;
        [messageDic safeSetObject:combineMessage.title forKey:@"title"];
        [messageDic safeSetObject:combineMessage.summary forKey:@"summary"];
        [messageDic safeSetObject:combineMessage.combineID forKey:@"combineID"];
        [messageDic safeSetObject:[ZIMPluginConverter mZIMMessageList:combineMessage.messageList]
                           forKey:@"messageList"];
        break;
    }
    case ZIMMessageTypeMultiple: {
        ZIMMultipleMessage *multipleMessage = (ZIMMultipleMessage *)message;
        [messageDic safeSetObject:[ZIMPluginConverter
                                      mZIMMessageLiteInfoList:multipleMessage.messageInfoList]
                           forKey:@"messageInfoList"];
        [messageDic safeSetObject:multipleMessage.failedIndexList forKey:@"failedIndexList"];
        break;
    }
    case ZIMMessageTypeTips: {
        ZIMTipsMessage *tipsMessage = (ZIMTipsMessage *)message;
        [messageDic setObject:@(tipsMessage.event) forKey:@"event"];
        if (tipsMessage.operatedUser != nil) {
            [messageDic setObject:[ZIMPluginConverter mZIMUserInfo:tipsMessage.operatedUser]
                           forKey:@"operatedUser"];
        }
        if (tipsMessage.changeInfo != nil) {
            [messageDic
                setObject:[ZIMPluginConverter mZIMTipsMessageChangeInfo:tipsMessage.changeInfo]
                   forKey:@"changeInfo"];
        }
        [messageDic setObject:[ZIMPluginConverter mZIMUserInfoList:tipsMessage.targetUserList]
                       forKey:@"targetUserList"];
        break;
    }
    default:
        break;
    }
    return messageDic;
}

+ (nullable NSArray *)mZIMMessageList:(nullable NSArray<ZIMMessage *> *)messageList {
    if (messageList == nil || messageList == NULL || [messageList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *DicArr = [[NSMutableArray alloc] init];
    for (ZIMMessage *msg in messageList) {
        [DicArr addObject:[ZIMPluginConverter mZIMMessage:msg]];
    }
    return DicArr;
}

+ (nullable NSArray *)mZIMMentionedInfoList:
    (nullable NSArray<ZIMMessageMentionedInfo *> *)mentionedInfoList {
    if (mentionedInfoList == nil || mentionedInfoList == NULL ||
        [mentionedInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *DicArr = [[NSMutableArray alloc] init];
    for (ZIMMessageMentionedInfo *info in mentionedInfoList) {
        NSMutableDictionary *dic = [[NSMutableDictionary alloc] init];
        [dic safeSetObject:[NSNumber numberWithInt:(int)info.type] forKey:@"type"];
        [dic safeSetObject:info.fromUserID forKey:@"fromUserID"];
        [dic safeSetObject:[NSNumber numberWithLongLong:info.messageID] forKey:@"messageID"];
        [dic safeSetObject:[NSNumber numberWithLongLong:info.messageSeq] forKey:@"messageSeq"];
        [DicArr addObject:dic];
    }
    return DicArr;
}

+ (nullable NSArray<ZIMMessage *> *)oZIMMessageList:(nullable NSArray *)basicList {
    if (basicList == nil || basicList == NULL || [basicList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray<ZIMMessage *> *messageList = [[NSMutableArray alloc] init];
    for (NSDictionary *msgDic in basicList) {
        [messageList addObject:[ZIMPluginConverter oZIMMessage:msgDic]];
    }
    return messageList;
}

+ (nullable ZIMMessageRevokeConfig *)oZIMMessageRevokeConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMMessageRevokeConfig *config = [[ZIMMessageRevokeConfig alloc] init];
    config.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configDic safeObjectForKey:@"pushConfig"]];
    config.revokeExtendedData = [configDic safeObjectForKey:@"revokeExtendedData"];
    return config;
}

+ (nullable NSDictionary *)mZIMMessageReceiptInfo:(nullable ZIMMessageReceiptInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoModel = [[NSMutableDictionary alloc] init];
    [infoModel safeSetObject:info.conversationID forKey:@"conversationID"];
    [infoModel safeSetObject:[NSNumber numberWithUnsignedInteger:info.conversationType]
                      forKey:@"conversationType"];
    [infoModel safeSetObject:[NSNumber numberWithLongLong:info.messageID] forKey:@"messageID"];
    [infoModel safeSetObject:[NSNumber numberWithUnsignedInteger:info.status] forKey:@"status"];
    [infoModel safeSetObject:[NSNumber numberWithUnsignedInt:info.readMemberCount]
                      forKey:@"readMemberCount"];
    [infoModel safeSetObject:[NSNumber numberWithUnsignedInt:info.unreadMemberCount]
                      forKey:@"unreadMemberCount"];
    [infoModel safeSetObject:[NSNumber numberWithUnsignedInt:info.deliveredMemberCount]
                      forKey:@"deliveredMemberCount"];
    [infoModel safeSetObject:[NSNumber numberWithBool:info.isSelfOperated]
                      forKey:@"isSelfOperated"];
    [infoModel safeSetObject:[NSNumber numberWithUnsignedLongLong:info.readTime]
                      forKey:@"readTime"];
    return infoModel;
}

+ (nullable ZIMGroupMessageReceiptMemberQueryConfig *)oZIMGroupMessageReceiptMemberQueryConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupMessageReceiptMemberQueryConfig *queryConfig =
        [[ZIMGroupMessageReceiptMemberQueryConfig alloc] init];
    queryConfig.nextFlag = [[configDic safeObjectForKey:@"nextFlag"] unsignedIntValue];
    queryConfig.count = [[configDic safeObjectForKey:@"count"] unsignedIntValue];
    return queryConfig;
}

+ (nullable ZIMGroupMessageReceiptMemberListQueryConfig *)
    oZIMGroupMessageReceiptMemberListQueryConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupMessageReceiptMemberListQueryConfig *queryConfig =
        [[ZIMGroupMessageReceiptMemberListQueryConfig alloc] init];
    queryConfig.nextFlag = [[configDic safeObjectForKey:@"nextFlag"] unsignedIntValue];
    queryConfig.filterType =
        (ZIMMessageReceiptFilterType)[[configDic objectForKey:@"filterType"] intValue];

    return queryConfig;
}

+ (nullable ZIMMessageDeleteConfig *)oZIMMessageDeleteConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMMessageDeleteConfig *deleteConfig = [[ZIMMessageDeleteConfig alloc] init];
    deleteConfig.isAlsoDeleteServerMessage =
        ((NSNumber *)[configDic objectForKey:@"isAlsoDeleteServerMessage"]).boolValue;
    deleteConfig.isAlsoDeleteForEveryone =
        ((NSNumber *)[configDic objectForKey:@"isAlsoDeleteForEveryone"]).boolValue;
    return deleteConfig;
}

+ (nullable NSDictionary *)mZIMMessageDeleteConfig:(nullable ZIMMessageDeleteConfig *)config {
    if (config == nil || config == NULL || [config isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *configDic = [[NSMutableDictionary alloc] init];
    [configDic safeSetObject:[NSNumber numberWithBool:config.isAlsoDeleteServerMessage]
                      forKey:@"isAlsoDeleteServerMessage"];
    [configDic safeSetObject:[NSNumber numberWithBool:config.isAlsoDeleteForEveryone]
                      forKey:@"isAlsoDeleteForEveryone"];
    return configDic;
}

+ (nullable ZIMMessageSearchConfig *)oZIMMessageSearchConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }

    ZIMMessageSearchConfig *config = [[ZIMMessageSearchConfig alloc] init];
    config.nextMessage = [ZIMPluginConverter oZIMMessage:[configDic objectForKey:@"nextMessage"]];
    config.count = [[configDic safeObjectForKey:@"count"] unsignedIntValue];
    config.order = (ZIMMessageOrder)[[configDic safeObjectForKey:@"order"] integerValue];
    config.keywords = [configDic safeObjectForKey:@"keywords"];
    config.messageTypes = [configDic safeObjectForKey:@"messageTypes"];
    config.subMessageTypes = [configDic safeObjectForKey:@"subMessageTypes"];
    config.senderUserIDs = [configDic safeObjectForKey:@"senderUserIDs"];
    config.startTime = [[configDic safeObjectForKey:@"startTime"] longLongValue];
    config.endTime = [[configDic safeObjectForKey:@"endTime"] longLongValue];

    return config;
}

+ (nullable ZIMConversationSearchConfig *)oZIMConversationMessageGlobalSearchConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }

    ZIMConversationSearchConfig *config = [[ZIMConversationSearchConfig alloc] init];
    config.mode = [[configDic safeObjectForKey:@"mode"] unsignedIntegerValue];
    config.nextFlag = [[configDic safeObjectForKey:@"nextFlag"] unsignedIntValue];
    config.totalConversationCount =
        [[configDic safeObjectForKey:@"totalConversationCount"] unsignedIntValue];
    config.conversationMessageCount =
        [[configDic safeObjectForKey:@"conversationMessageCount"] unsignedIntValue];
    config.keywords = [configDic safeObjectForKey:@"keywords"];
    config.messageTypes = [configDic safeObjectForKey:@"messageTypes"];
    config.subMessageTypes = [configDic safeObjectForKey:@"subMessageTypes"];
    config.senderUserIDs = [configDic safeObjectForKey:@"senderUserIDs"];
    config.startTime = [[configDic safeObjectForKey:@"startTime"] longLongValue];
    config.endTime = [[configDic safeObjectForKey:@"endTime"] longLongValue];

    return config;
}

+ (nullable NSDictionary *)mZIMConversationMessageSearchInfo:
    (nullable ZIMConversationSearchInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableDictionary *configDic = [[NSMutableDictionary alloc] init];
    [configDic safeSetObject:info.conversationID forKey:@"conversationID"];
    [configDic safeSetObject:@(info.conversationType) forKey:@"conversationType"];
    [configDic safeSetObject:[ZIMPluginConverter mZIMConversation:info.conversation]
                      forKey:@"conversation"];
    [configDic safeSetObject:@(info.totalMessageCount) forKey:@"totalMessageCount"];
    [configDic safeSetObject:[ZIMPluginConverter mZIMMessageList:info.messageList]
                      forKey:@"messageList"];

    return configDic;
}

+ (nullable NSArray *)mZIMConversationMessageSearchInfoList:
    (nullable NSArray<ZIMConversationSearchInfo *> *)infoList {
    if (infoList == nil || infoList == NULL || [infoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *DicArr = [[NSMutableArray alloc] init];
    for (ZIMConversationSearchInfo *info in infoList) {
        [DicArr addObject:[ZIMPluginConverter mZIMConversationMessageSearchInfo:info]];
    }
    return DicArr;
}

+ (nullable ZIMConversationDeleteConfig *)oZIMConversationDeleteConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMConversationDeleteConfig *deleteConfig = [[ZIMConversationDeleteConfig alloc] init];
    deleteConfig.isAlsoDeleteServerConversation =
        ((NSNumber *)[configDic objectForKey:@"isAlsoDeleteServerConversation"]).boolValue;
    return deleteConfig;
}

+ (nullable ZIMMessageSendConfig *)oZIMMessageSendConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMMessageSendConfig *sendConfig = [[ZIMMessageSendConfig alloc] init];
    sendConfig.priority = [[configDic objectForKey:@"priority"] unsignedIntegerValue];
    sendConfig.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configDic objectForKey:@"pushConfig"]];
    sendConfig.hasReceipt = [[configDic safeObjectForKey:@"hasReceipt"] boolValue];
    sendConfig.isNotifyMentionedUsers =
        [[configDic safeObjectForKey:@"isNotifyMentionedUsers"] boolValue];
    sendConfig.isRetrySend = [[configDic safeObjectForKey:@"isRetrySend"] boolValue];
    sendConfig.disableUnreadMessageCount =
        [[configDic objectForKey:@"disableUnreadMessageCount"] boolValue];
    sendConfig.isAllowMultipleMessagePartialFailed =
        [[configDic objectForKey:@"isAllowMultipleMessagePartialFailed"] boolValue];
    sendConfig.toPeerUserID = [configDic objectForKey:@"toPeerUserID"];
    return sendConfig;
}

+ (nullable ZIMPushConfig *)oZIMPushConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMPushConfig *pushConfig = [[ZIMPushConfig alloc] init];
    pushConfig.title = (NSString *)[configDic objectForKey:@"title"];
    pushConfig.content = (NSString *)[configDic objectForKey:@"content"];
    pushConfig.payload = (NSString *)[configDic objectForKey:@"payload"];
    pushConfig.resourcesID = (NSString *)[configDic objectForKey:@"resourcesID"];
    pushConfig.threadID = (NSString *)[configDic objectForKey:@"threadID"];
    pushConfig.enableBadge = [[configDic objectForKey:@"enableBadge"] boolValue];
    pushConfig.badgeIncrement = [[configDic objectForKey:@"badgeIncrement"] intValue];
    pushConfig.voIPConfig =
        [ZIMPluginConverter oZIMVoIPConfig:[configDic objectForKey:@"voIPConfig"]];
    pushConfig.privateMessageTemplate = [ZIMPluginConverter
        oZIMOfflinePushPrivateMessageTemplate:[configDic objectForKey:@"privateMessageTemplate"]];
    return pushConfig;
}

+ (nullable ZIMVoIPConfig *)oZIMVoIPConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMVoIPConfig *voIPConfig = [[ZIMVoIPConfig alloc] init];
    voIPConfig.iOSVoIPHandleType = [[configDic safeObjectForKey:@"iOSVoIPHandleType"] integerValue];
    voIPConfig.iOSVoIPHandleValue = [configDic safeObjectForKey:@"iOSVoIPHandleValue"];
    voIPConfig.iOSVoIPHasVideo = [[configDic safeObjectForKey:@"iOSVoIPHasVideo"] boolValue];
    return voIPConfig;
}

+ (nullable ZIMMessageQueryConfig *)oZIMMessageQueryConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMMessageQueryConfig *config = [[ZIMMessageQueryConfig alloc] init];
    config.nextMessage = [ZIMPluginConverter oZIMMessage:[configDic objectForKey:@"nextMessage"]];
    config.count = ((NSNumber *)[configDic objectForKey:@"count"]).intValue;
    config.reverse = ((NSNumber *)[configDic objectForKey:@"reverse"]).boolValue;
    config.mode =
        (ZIMMessageQueryMode)(((NSNumber *)[configDic objectForKey:@"mode"]).integerValue);
    return config;
}

+ (nullable ZIMMessageRepliedListQueryConfig *)oZIMMessageRepliedListQueryConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }

    ZIMMessageRepliedListQueryConfig *config = [[ZIMMessageRepliedListQueryConfig alloc] init];
    config.count = ((NSNumber *)[configDic objectForKey:@"count"]).unsignedIntValue;
    config.nextFlag = ((NSNumber *)[configDic objectForKey:@"nextFlag"]).longLongValue;

    return config;
}

+ (nullable ZIMMessageRepliedInfo *)oZIMMessageRepliedInfo:(nullable NSDictionary *)infoDic {
    if (infoDic == nil || infoDic == NULL || [infoDic isEqual:[NSNull null]]) {
        return nil;
    }

    ZIMMessageRepliedInfo *info = [[ZIMMessageRepliedInfo alloc] init];
    info.state = (ZIMMessageRepliedInfoState)((NSNumber *)[infoDic objectForKey:@"state"]).intValue;
    info.senderUserID = (NSString *)[infoDic objectForKey:@"senderUserID"];
    info.sentTime = ((NSNumber *)[infoDic objectForKey:@"sentTime"]).longLongValue;
    info.messageID = ((NSNumber *)[infoDic objectForKey:@"messageID"]).longLongValue;
    info.messageSeq = ((NSNumber *)[infoDic objectForKey:@"messageSeq"]).longLongValue;
    info.messageInfo =
        [ZIMPluginConverter oZIMMessageLiteInfo:[infoDic objectForKey:@"messageInfo"]];

    return info;
}

+ (nullable NSDictionary *)mZIMMessageRepliedInfo:(nullable ZIMMessageRepliedInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:@(info.state) forKey:@"state"];
    [infoDic safeSetObject:info.senderUserID forKey:@"senderUserID"];
    [infoDic safeSetObject:@(info.sentTime) forKey:@"sentTime"];
    [infoDic safeSetObject:@(info.messageID) forKey:@"messageID"];
    [infoDic safeSetObject:@(info.messageSeq) forKey:@"messageSeq"];
    [infoDic safeSetObject:[ZIMPluginConverter mZIMMessageLiteInfo:info.messageInfo]
                    forKey:@"messageInfo"];

    return infoDic;
}

+ (nullable ZIMMessageLiteInfo *)oZIMMessageLiteInfo:(nullable NSDictionary *)infoDic {
    if (infoDic == nil || infoDic == NULL || [infoDic isEqual:[NSNull null]]) {
        return nil;
    }

    ZIMMessageType type = (ZIMMessageType)((NSNumber *)[infoDic objectForKey:@"type"]).intValue;
    ZIMMessageLiteInfo *info;
    if (type == ZIMMessageTypeText) {
        info = [[ZIMTextMessageLiteInfo alloc] init];
        ZIMTextMessageLiteInfo *textLiteInfo = (ZIMTextMessageLiteInfo *)info;
        textLiteInfo.message = [infoDic objectForKey:@"message"];

    } else if (type == ZIMMessageTypeCustom) {
        info = [[ZIMCustomMessageLiteInfo alloc] init];
        ZIMCustomMessageLiteInfo *customLiteInfo = (ZIMCustomMessageLiteInfo *)info;
        customLiteInfo.message = [infoDic objectForKey:@"message"];
        customLiteInfo.subType = ((NSNumber *)[infoDic objectForKey:@"subType"]).unsignedIntValue;
        customLiteInfo.searchedContent = [infoDic safeObjectForKey:@"searchedContent"];

    } else if (type == ZIMMessageTypeCombine) {
        info = [[ZIMCombineMessageLiteInfo alloc] init];
        ZIMCombineMessageLiteInfo *cbLiteInfo = (ZIMCombineMessageLiteInfo *)info;
        cbLiteInfo.title = [infoDic objectForKey:@"title"];
        cbLiteInfo.summary = [infoDic objectForKey:@"summary"];

    } else if (type == ZIMMessageTypeRevoke) {
        info = [[ZIMRevokeMessageLiteInfo alloc] init];

    } else if (type == ZIMMessageTypeImage) {
        info = [[ZIMImageMessageLiteInfo alloc] init];
        ZIMImageMessageLiteInfo *imageLiteInfo = (ZIMImageMessageLiteInfo *)info;
        imageLiteInfo.originalImageSize =
            CGSizeMake([[infoDic objectForKey:@"originalImageWidth"] doubleValue],
                       [[infoDic objectForKey:@"originalImageHeight"] doubleValue]);
        imageLiteInfo.largeImageDownloadUrl = [infoDic objectForKey:@"largeImageDownloadUrl"];
        imageLiteInfo.largeImageLocalPath = [infoDic objectForKey:@"largeImageLocalPath"];
        imageLiteInfo.largeImageSize =
            CGSizeMake([[infoDic objectForKey:@"largeImageWidth"] doubleValue],
                       [[infoDic objectForKey:@"largeImageHeight"] doubleValue]);
        imageLiteInfo.thumbnailDownloadUrl = [infoDic objectForKey:@"thumbnailDownloadUrl"];
        imageLiteInfo.thumbnailLocalPath = [infoDic objectForKey:@"thumbnailLocalPath"];
        imageLiteInfo.thumbnailSize =
            CGSizeMake([[infoDic objectForKey:@"thumbnailWidth"] doubleValue],
                       [[infoDic objectForKey:@"thumbnailHeight"] doubleValue]);

    } else if (type == ZIMMessageTypeFile) {
        info = [[ZIMFileMessageLiteInfo alloc] init];

    } else if (type == ZIMMessageTypeAudio) {
        info = [[ZIMAudioMessageLiteInfo alloc] init];
        ZIMAudioMessageLiteInfo *audioLiteInfo = (ZIMAudioMessageLiteInfo *)info;
        audioLiteInfo.audioDuration = [[infoDic objectForKey:@"audioDuration"] unsignedIntValue];

    } else if (type == ZIMMessageTypeVideo) {
        info = [[ZIMVideoMessageLiteInfo alloc] init];
        ZIMVideoMessageLiteInfo *videoLiteInfo = (ZIMVideoMessageLiteInfo *)info;
        videoLiteInfo.videoDuration = [[infoDic objectForKey:@"videoDuration"] unsignedIntValue];
        videoLiteInfo.videoFirstFrameDownloadUrl =
            [infoDic objectForKey:@"videoFirstFrameDownloadUrl"];
        videoLiteInfo.videoFirstFrameLocalPath = [infoDic objectForKey:@"videoFirstFrameLocalPath"];
        videoLiteInfo.videoFirstFrameSize =
            CGSizeMake([[infoDic objectForKey:@"videoFirstFrameWidth"] doubleValue],
                       [[infoDic objectForKey:@"videoFirstFrameHeight"] doubleValue]);

    } else if (type == ZIMMessageTypeMultiple) {
        info = [[ZIMMultipleMessageLiteInfo alloc] init];
        ZIMMultipleMessageLiteInfo *multipleLiteInfo = (ZIMMultipleMessageLiteInfo *)info;
        multipleLiteInfo.messageInfoList = [ZIMPluginConverter
            oZIMMessageLiteInfoList:[infoDic safeObjectForKey:@"messageInfoList"]];
    } else {
        info = [[ZIMMessageLiteInfo alloc] init];
    }

    if ([info isKindOfClass:[ZIMMediaMessageLiteInfo class]]) {
        ZIMMediaMessageLiteInfo *mediaLiteInfo = (ZIMMediaMessageLiteInfo *)info;
        mediaLiteInfo.fileName = [infoDic objectForKey:@"fileName"];
        mediaLiteInfo.fileDownloadUrl = [infoDic objectForKey:@"fileDownloadUrl"];
        mediaLiteInfo.fileLocalPath = [infoDic objectForKey:@"fileLocalPath"];
        mediaLiteInfo.fileSize = [[infoDic objectForKey:@"fileSize"] longLongValue];
    }

    return info;
}

+ (nullable NSArray<ZIMMessageLiteInfo *> *)oZIMMessageLiteInfoList:
    (nullable NSArray *)infoDicList {
    if (infoDicList == nil || infoDicList == NULL || [infoDicList isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableArray *messageInfoList = [[NSMutableArray alloc] init];
    for (NSDictionary *dic in infoDicList) {
        [messageInfoList addObject:[ZIMPluginConverter oZIMMessageLiteInfo:dic]];
    }

    return messageInfoList;
}

+ (nullable NSDictionary *)mZIMMessageLiteInfo:(nullable ZIMMessageLiteInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:@(info.type) forKey:@"type"];
    if (info.type == ZIMMessageTypeText) {
        ZIMTextMessageLiteInfo *textLiteInfo = (ZIMTextMessageLiteInfo *)info;
        [infoDic safeSetObject:textLiteInfo.message forKey:@"message"];

    } else if (info.type == ZIMMessageTypeCustom) {
        ZIMCustomMessageLiteInfo *customLiteInfo = (ZIMCustomMessageLiteInfo *)info;
        [infoDic safeSetObject:customLiteInfo.message forKey:@"message"];
        [infoDic safeSetObject:@(customLiteInfo.subType) forKey:@"subType"];
        [infoDic safeSetObject:customLiteInfo.searchedContent forKey:@"searchedContent"];

    } else if (info.type == ZIMMessageTypeCombine) {
        ZIMCombineMessageLiteInfo *cbLiteInfo = (ZIMCombineMessageLiteInfo *)info;
        [infoDic safeSetObject:cbLiteInfo.title forKey:@"title"];
        [infoDic safeSetObject:cbLiteInfo.summary forKey:@"summary"];

    } else if (info.type == ZIMMessageTypeImage) {
        ZIMImageMessageLiteInfo *imageLiteInfo = (ZIMImageMessageLiteInfo *)info;
        [infoDic safeSetObject:imageLiteInfo.fileName forKey:@"fileName"];
        [infoDic safeSetObject:imageLiteInfo.fileDownloadUrl forKey:@"fileDownloadUrl"];
        [infoDic safeSetObject:imageLiteInfo.fileLocalPath forKey:@"fileLocalPath"];
        [infoDic safeSetObject:@(imageLiteInfo.fileSize) forKey:@"fileSize"];

        [infoDic safeSetObject:[NSNumber numberWithInt:imageLiteInfo.originalImageSize.width]
                        forKey:@"originalImageWidth"];
        [infoDic safeSetObject:[NSNumber numberWithInt:imageLiteInfo.originalImageSize.height]
                        forKey:@"originalImageHeight"];

        [infoDic safeSetObject:imageLiteInfo.largeImageDownloadUrl forKey:@"largeImageDownloadUrl"];
        [infoDic safeSetObject:imageLiteInfo.largeImageLocalPath forKey:@"largeImageLocalPath"];
        [infoDic safeSetObject:[NSNumber numberWithInt:imageLiteInfo.largeImageSize.width]
                        forKey:@"largeImageWidth"];
        [infoDic safeSetObject:[NSNumber numberWithInt:imageLiteInfo.largeImageSize.height]
                        forKey:@"largeImageHeight"];

        [infoDic safeSetObject:imageLiteInfo.thumbnailDownloadUrl forKey:@"thumbnailDownloadUrl"];
        [infoDic safeSetObject:imageLiteInfo.thumbnailLocalPath forKey:@"thumbnailLocalPath"];
        [infoDic safeSetObject:[NSNumber numberWithInt:imageLiteInfo.thumbnailSize.width]
                        forKey:@"thumbnailWidth"];
        [infoDic safeSetObject:[NSNumber numberWithInt:imageLiteInfo.thumbnailSize.height]
                        forKey:@"thumbnailHeight"];

    } else if (info.type == ZIMMessageTypeFile) {
        ZIMFileMessageLiteInfo *fileLiteInfo = (ZIMFileMessageLiteInfo *)info;
        [infoDic safeSetObject:fileLiteInfo.fileName forKey:@"fileName"];
        [infoDic safeSetObject:fileLiteInfo.fileDownloadUrl forKey:@"fileDownloadUrl"];
        [infoDic safeSetObject:fileLiteInfo.fileLocalPath forKey:@"fileLocalPath"];
        [infoDic safeSetObject:@(fileLiteInfo.fileSize) forKey:@"fileSize"];

    } else if (info.type == ZIMMessageTypeAudio) {
        ZIMAudioMessageLiteInfo *audioLiteInfo = (ZIMAudioMessageLiteInfo *)info;
        [infoDic safeSetObject:audioLiteInfo.fileName forKey:@"fileName"];
        [infoDic safeSetObject:audioLiteInfo.fileDownloadUrl forKey:@"fileDownloadUrl"];
        [infoDic safeSetObject:audioLiteInfo.fileLocalPath forKey:@"fileLocalPath"];
        [infoDic safeSetObject:@(audioLiteInfo.fileSize) forKey:@"fileSize"];

        [infoDic safeSetObject:@(audioLiteInfo.audioDuration) forKey:@"audioDuration"];

    } else if (info.type == ZIMMessageTypeVideo) {
        ZIMVideoMessageLiteInfo *videoLiteInfo = (ZIMVideoMessageLiteInfo *)info;
        [infoDic safeSetObject:videoLiteInfo.fileName forKey:@"fileName"];
        [infoDic safeSetObject:videoLiteInfo.fileDownloadUrl forKey:@"fileDownloadUrl"];
        [infoDic safeSetObject:videoLiteInfo.fileLocalPath forKey:@"fileLocalPath"];
        [infoDic safeSetObject:@(videoLiteInfo.fileSize) forKey:@"fileSize"];

        [infoDic safeSetObject:@(videoLiteInfo.videoDuration) forKey:@"videoDuration"];
        [infoDic safeSetObject:videoLiteInfo.videoFirstFrameDownloadUrl
                        forKey:@"videoFirstFrameDownloadUrl"];
        [infoDic safeSetObject:videoLiteInfo.videoFirstFrameLocalPath
                        forKey:@"videoFirstFrameLocalPath"];
        [infoDic safeSetObject:[NSNumber numberWithInt:videoLiteInfo.videoFirstFrameSize.width]
                        forKey:@"videoFirstFrameWidth"];
        [infoDic safeSetObject:[NSNumber numberWithInt:videoLiteInfo.videoFirstFrameSize.height]
                        forKey:@"videoFirstFrameHeight"];
    } else if (info.type == ZIMMessageTypeMultiple) {
        ZIMMultipleMessageLiteInfo *multipleLiteInfo = (ZIMMultipleMessageLiteInfo *)info;
        [infoDic safeSetObject:[ZIMPluginConverter
                                   mZIMMessageLiteInfoList:multipleLiteInfo.messageInfoList]
                        forKey:@"messageInfoList"];
    }

    return infoDic;
}

+ (nullable NSArray *)mZIMMessageLiteInfoList:(nullable NSArray<ZIMMessageLiteInfo *> *)infoList {
    if (infoList == nil || infoList == NULL || [infoList isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableArray *DicArr = [[NSMutableArray alloc] init];
    for (ZIMMessageLiteInfo *info in infoList) {
        [DicArr addObject:[ZIMPluginConverter mZIMMessageLiteInfo:info]];
    }

    return DicArr;
}

+ (nullable NSDictionary *)mZIMMessageRootRepliedInfo:(nullable ZIMMessageRootRepliedInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:@((int)info.state) forKey:@"state"];
    [infoDic safeSetObject:info.senderUserID forKey:@"senderUserID"];
    [infoDic safeSetObject:@(info.sentTime) forKey:@"sentTime"];
    [infoDic safeSetObject:@(info.repliedCount) forKey:@"repliedCount"];
    if (info.message) {
        [infoDic safeSetObject:[ZIMPluginConverter mZIMMessage:info.message] forKey:@"message"];
    }

    return infoDic;
}

+ (nullable NSDictionary *)mZIMMessageRootRepliedCountInfo:
    (nullable ZIMMessageRootRepliedCountInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:info.conversationID forKey:@"conversationID"];
    [infoDic safeSetObject:@(info.conversationType) forKey:@"conversationType"];
    [infoDic safeSetObject:@(info.count) forKey:@"count"];
    [infoDic safeSetObject:@(info.messageID) forKey:@"messageID"];

    return infoDic;
}

+ (nullable NSArray *)mZIMMessageRootRepliedCountInfoList:
    (nullable NSArray<ZIMMessageRootRepliedCountInfo *> *)infoList {
    if (infoList == nil || infoList == NULL || [infoList isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableArray *DicArr = [[NSMutableArray alloc] init];
    for (ZIMMessageRootRepliedCountInfo *info in infoList) {
        [DicArr addObject:[ZIMPluginConverter mZIMMessageRootRepliedCountInfo:info]];
    }

    return DicArr;
}

+ (nullable ZIMRoomInfo *)oZIMRoomInfo:(nullable NSDictionary *)roomInfoDic {
    if (roomInfoDic == nil || roomInfoDic == NULL || [roomInfoDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMRoomInfo *roomInfo = [[ZIMRoomInfo alloc] init];
    roomInfo.roomID = [roomInfoDic objectForKey:@"roomID"];
    roomInfo.roomName = [roomInfoDic objectForKey:@"roomName"];
    return roomInfo;
}

+ (nullable NSDictionary *)mZIMRoomInfo:(nullable ZIMRoomInfo *)roomInfo {
    if (roomInfo == nil || roomInfo == NULL || [roomInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *roomInfoDic = [[NSMutableDictionary alloc] init];
    [roomInfoDic safeSetObject:roomInfo.roomID forKey:@"roomID"];
    [roomInfoDic safeSetObject:roomInfo.roomName forKey:@"roomName"];
    return roomInfoDic;
}

+ (nullable NSDictionary *)mZIMRoomFullInfo:(nullable ZIMRoomFullInfo *)roomFullInfo {
    if (roomFullInfo == nil || roomFullInfo == NULL || [roomFullInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *roomFullInfoDic = [[NSMutableDictionary alloc] init];
    NSDictionary *baseInfoDic = [ZIMPluginConverter mZIMRoomInfo:roomFullInfo.baseInfo];
    [roomFullInfoDic safeSetObject:baseInfoDic forKey:@"baseInfo"];
    return roomFullInfoDic;
}

+ (nullable ZIMRoomAdvancedConfig *)oZIMRoomAdvancedConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMRoomAdvancedConfig *config = [[ZIMRoomAdvancedConfig alloc] init];
    config.roomAttributes = [configDic safeObjectForKey:@"roomAttributes"];
    config.roomDestroyDelayTime =
        ((NSNumber *)[configDic objectForKey:@"roomDestroyDelayTime"]).unsignedIntValue;
    return config;
}

+ (nullable ZIMRoomMemberQueryConfig *)oZIMRoomMemberQueryConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMRoomMemberQueryConfig *config = [[ZIMRoomMemberQueryConfig alloc] init];
    config.count = ((NSNumber *)[configDic objectForKey:@"count"]).unsignedIntValue;
    config.nextFlag = (NSString *)[configDic objectForKey:@"nextFlag"];
    return config;
}

+ (nullable ZIMRoomAttributesSetConfig *)oZIMRoomAttributesSetConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMRoomAttributesSetConfig *config = [[ZIMRoomAttributesSetConfig alloc] init];
    config.isForce = ((NSNumber *)[configDic objectForKey:@"isForce"]).boolValue;
    config.isDeleteAfterOwnerLeft =
        ((NSNumber *)[configDic objectForKey:@"isDeleteAfterOwnerLeft"]).boolValue;
    config.isUpdateOwner = ((NSNumber *)[configDic objectForKey:@"isUpdateOwner"]).boolValue;
    return config;
}

+ (nullable ZIMRoomAttributesDeleteConfig *)oZIMRoomAttributesDeleteConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMRoomAttributesDeleteConfig *config = [[ZIMRoomAttributesDeleteConfig alloc] init];
    config.isForce = ((NSNumber *)[configDic objectForKey:@"isForce"]).boolValue;
    return config;
}

+ (nullable ZIMRoomAttributesBatchOperationConfig *)oZIMRoomAttributesBatchOperationConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMRoomAttributesBatchOperationConfig *config =
        [[ZIMRoomAttributesBatchOperationConfig alloc] init];
    config.isForce = ((NSNumber *)[configDic objectForKey:@"isForce"]).boolValue;
    config.isDeleteAfterOwnerLeft =
        ((NSNumber *)[configDic objectForKey:@"isDeleteAfterOwnerLeft"]).boolValue;
    config.isUpdateOwner = ((NSNumber *)[configDic objectForKey:@"isUpdateOwner"]).boolValue;

    return config;
}

+ (nullable NSDictionary *)mZIMRoomAttributesUpdateInfo:
    (nullable ZIMRoomAttributesUpdateInfo *)updateInfo {
    if (updateInfo == nil || updateInfo == NULL || [updateInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *basicUpdateInfo = [[NSMutableDictionary alloc] init];
    [basicUpdateInfo safeSetObject:[NSNumber numberWithInt:(int)updateInfo.action]
                            forKey:@"action"];
    [basicUpdateInfo safeSetObject:updateInfo.roomAttributes forKey:@"roomAttributes"];
    return basicUpdateInfo;
}

+ (nullable NSArray *)mZIMRoomAttributesUpdateInfoList:
    (nullable NSArray<ZIMRoomAttributesUpdateInfo *> *)updateInfoList {
    if (updateInfoList == nil || updateInfoList == NULL || [updateInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicUpadteInfoList = [[NSMutableArray alloc] init];
    for (ZIMRoomAttributesUpdateInfo *updateInfo in updateInfoList) {
        NSDictionary *updateInfoDic = [ZIMPluginConverter mZIMRoomAttributesUpdateInfo:updateInfo];
        [basicUpadteInfoList safeAddObject:updateInfoDic];
    }
    return basicUpadteInfoList;
}

+ (nullable ZIMGroupInfo *)oZIMGroupInfo:(nullable NSDictionary *)groupInfoDic {
    if (groupInfoDic == nil || groupInfoDic == NULL || [groupInfoDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupInfo *info = [[ZIMGroupInfo alloc] init];
    info.groupID = [groupInfoDic objectForKey:@"groupID"];
    info.groupName = [groupInfoDic objectForKey:@"groupName"];
    info.groupAvatarUrl = [groupInfoDic objectForKey:@"groupAvatarUrl"];
    return info;
}

+ (nullable NSDictionary *)mZIMGroupInfo:(nullable ZIMGroupInfo *)groupInfo {
    if (groupInfo == nil || groupInfo == NULL || [groupInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *groupInfoDic = [[NSMutableDictionary alloc] init];
    [groupInfoDic safeSetObject:groupInfo.groupID forKey:@"groupID"];
    [groupInfoDic safeSetObject:groupInfo.groupName forKey:@"groupName"];
    [groupInfoDic safeSetObject:groupInfo.groupAvatarUrl forKey:@"groupAvatarUrl"];
    return groupInfoDic;
}

+ (nullable NSDictionary *)mZIMGroupVerifyInfo:(nullable ZIMGroupVerifyInfo *)verifyInfo {
    if (verifyInfo == nil || verifyInfo == NULL || [verifyInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *verifyInfoDic = [[NSMutableDictionary alloc] init];
    [verifyInfoDic safeSetObject:@(verifyInfo.joinMode) forKey:@"joinMode"];
    [verifyInfoDic safeSetObject:@(verifyInfo.inviteMode) forKey:@"inviteMode"];
    [verifyInfoDic safeSetObject:@(verifyInfo.beInviteMode) forKey:@"beInviteMode"];
    return verifyInfoDic;
}

+ (nullable NSDictionary *)mZIMGroupMuteInfo:(nullable ZIMGroupMuteInfo *)muteInfo {
    if (muteInfo == nil || muteInfo == NULL || [muteInfo isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableDictionary *muteInfoMap = [[NSMutableDictionary alloc] init];
    [muteInfoMap safeSetObject:[NSNumber numberWithInt:(int)muteInfo.mode] forKey:@"mode"];
    [muteInfoMap safeSetObject:[NSNumber numberWithLongLong:muteInfo.expiredTime]
                        forKey:@"expiredTime"];
    [muteInfoMap safeSetObject:muteInfo.roles forKey:@"roles"];

    return muteInfoMap;
}

+ (nullable ZIMGroupMuteInfo *)oZIMGroupMuteInfo:(nullable NSDictionary *)muteInfoDic {
    if (muteInfoDic == nil || muteInfoDic == NULL || [muteInfoDic isEqual:[NSNull null]]) {
        return nil;
    }

    ZIMGroupMuteInfo *muteInfo = [[ZIMGroupMuteInfo alloc] init];

    muteInfo.mode = ((NSNumber *)[muteInfoDic objectForKey:@"mode"]).intValue;
    muteInfo.expiredTime = [muteInfoDic[@"expiredTime"] longValue];
    NSMutableArray *roles = [[NSMutableArray alloc] init];
    for (NSNumber *role in muteInfoDic[@"roles"]) {
        [roles addObject:role];
    }
    muteInfo.roles = roles;

    return muteInfo;
}

+ (nullable NSDictionary *)mZIMGroupEnterInfo:(nullable ZIMGroupEnterInfo *)enterInfo {
    if (enterInfo == nil || enterInfo == NULL || [enterInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *enterInfoMap = [[NSMutableDictionary alloc] init];
    [enterInfoMap safeSetObject:[NSNumber numberWithLongLong:enterInfo.enterTime]
                         forKey:@"enterTime"];
    [enterInfoMap safeSetObject:[NSNumber numberWithInt:(int)enterInfo.enterType]
                         forKey:@"enterType"];
    [enterInfoMap
        safeSetObject:[ZIMPluginConverter mZIMGroupMemberSimpleInfo:enterInfo.operatedUser]
               forKey:@"operatedUser"];
    return enterInfoMap;
}

+ (nullable NSDictionary *)mZIMGroupMemberInfo:(nullable ZIMGroupMemberInfo *)memberInfo {
    if (memberInfo == nil || memberInfo == NULL || [memberInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *memberInfoDic =
        (NSMutableDictionary *)[ZIMPluginConverter mZIMUserInfo:memberInfo];
    [memberInfoDic safeSetObject:memberInfo.memberNickname forKey:@"memberNickname"];
    [memberInfoDic safeSetObject:[NSNumber numberWithInt:memberInfo.memberRole]
                          forKey:@"memberRole"];
    [memberInfoDic safeSetObject:memberInfo.userID forKey:@"userID"];
    [memberInfoDic safeSetObject:memberInfo.userName forKey:@"userName"];
    [memberInfoDic safeSetObject:memberInfo.userAvatarUrl ? memberInfo.userAvatarUrl : @""
                          forKey:@"userAvatarUrl"];
    [memberInfoDic safeSetObject:memberInfo.userExtendedData ? memberInfo.userExtendedData : @""
                          forKey:@"userExtendedData"];
    [memberInfoDic safeSetObject:[NSNumber numberWithLongLong:memberInfo.muteExpiredTime]
                          forKey:@"muteExpiredTime"];
    [memberInfoDic
        safeSetObject:memberInfo.groupEnterInfo
                          ? [ZIMPluginConverter mZIMGroupEnterInfo:memberInfo.groupEnterInfo]
                          : [NSNull null]
               forKey:@"groupEnterInfo"];
    return memberInfoDic;
}

+ (nullable NSArray *)mZIMGroupMemberInfoList:
    (nullable NSArray<ZIMGroupMemberInfo *> *)memberInfoList {
    if (memberInfoList == nil || memberInfoList == NULL || [memberInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicList = [[NSMutableArray alloc] init];
    for (ZIMGroupMemberInfo *info in memberInfoList) {
        NSDictionary *infoDic = [ZIMPluginConverter mZIMGroupMemberInfo:info];
        [basicList safeAddObject:infoDic];
    }
    return basicList;
}

+ (nullable ZIMGroupSearchConfig *)oZIMGroupSearchConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }

    ZIMGroupSearchConfig *config = [[ZIMGroupSearchConfig alloc] init];
    config.nextFlag = [[configDic safeObjectForKey:@"nextFlag"] unsignedIntValue];
    config.count = [[configDic safeObjectForKey:@"count"] unsignedIntValue];
    config.keywords = [configDic safeObjectForKey:@"keywords"];
    config.isAlsoMatchGroupMemberUserName =
        [[configDic safeObjectForKey:@"isAlsoMatchGroupMemberUserName"] boolValue];
    config.isAlsoMatchGroupMemberNickname =
        [[configDic safeObjectForKey:@"isAlsoMatchGroupMemberNickname"] boolValue];

    return config;
}

+ (nullable ZIMGroupMemberSearchConfig *)oZIMGroupMemberSearchConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }

    ZIMGroupMemberSearchConfig *config = [[ZIMGroupMemberSearchConfig alloc] init];
    config.nextFlag = [[configDic safeObjectForKey:@"nextFlag"] unsignedIntValue];
    config.count = [[configDic safeObjectForKey:@"count"] unsignedIntValue];
    config.keywords = [configDic safeObjectForKey:@"keywords"];
    config.isAlsoMatchGroupMemberNickname =
        [[configDic safeObjectForKey:@"isAlsoMatchGroupMemberNickname"] boolValue];

    return config;
}

+ (nullable NSDictionary *)mZIMGroupSearchInfo:(nullable ZIMGroupSearchInfo *)groupSearchInfo {
    if (groupSearchInfo == nil || groupSearchInfo == NULL ||
        [groupSearchInfo isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableDictionary *searchInfoDic = [[NSMutableDictionary alloc] init];
    [searchInfoDic safeSetObject:[ZIMPluginConverter mZIMGroupInfo:groupSearchInfo.groupInfo]
                          forKey:@"groupInfo"];
    [searchInfoDic
        safeSetObject:[ZIMPluginConverter mZIMGroupMemberInfoList:groupSearchInfo.userList]
               forKey:@"userList"];

    return searchInfoDic;
}

+ (nullable NSArray *)mZIMGroupSearchInfoList:
    (nullable NSArray<ZIMGroupSearchInfo *> *)groupSearchInfoList {
    if (groupSearchInfoList == nil || groupSearchInfoList == NULL ||
        [groupSearchInfoList isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableArray *basicList = [[NSMutableArray alloc] init];
    for (ZIMGroupSearchInfo *searchInfo in groupSearchInfoList) {
        NSDictionary *searchInfoDic = [ZIMPluginConverter mZIMGroupSearchInfo:searchInfo];
        [basicList safeAddObject:searchInfoDic];
    }

    return basicList;
}

+ (nullable NSDictionary *)mZIMErrorUserInfo:(nullable ZIMErrorUserInfo *)errorUserInfo {
    if (errorUserInfo == nil || errorUserInfo == NULL || [errorUserInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *errorUserInfoDic = [[NSMutableDictionary alloc] init];
    [errorUserInfoDic safeSetObject:errorUserInfo.userID forKey:@"userID"];
    [errorUserInfoDic safeSetObject:[NSNumber numberWithUnsignedInt:errorUserInfo.reason]
                             forKey:@"reason"];
    return errorUserInfoDic;
}

+ (nullable NSArray *)mZIMErrorUserInfoList:
    (nullable NSArray<ZIMErrorUserInfo *> *)errorUserInfoList {
    if (errorUserInfoList == nil || errorUserInfoList == NULL ||
        [errorUserInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicList = [[NSMutableArray alloc] init];
    for (ZIMErrorUserInfo *errorUserInfo in errorUserInfoList) {
        NSDictionary *errorUserInfoDic = [ZIMPluginConverter mZIMErrorUserInfo:errorUserInfo];
        [basicList safeAddObject:errorUserInfoDic];
    }
    return basicList;
}

+ (nullable NSDictionary *)mZIMGroupApplicationInfo:
    (nullable ZIMGroupApplicationInfo *)groupApplicationInfo {
    if (groupApplicationInfo == nil || groupApplicationInfo == NULL ||
        [groupApplicationInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *errorUserInfoDic = [[NSMutableDictionary alloc] init];
    [errorUserInfoDic
        safeSetObject:[NSNumber numberWithUnsignedLongLong:groupApplicationInfo.updateTime]
               forKey:@"updateTime"];
    [errorUserInfoDic safeSetObject:groupApplicationInfo.wording forKey:@"wording"];
    [errorUserInfoDic
        safeSetObject:[ZIMPluginConverter mZIMGroupInfo:groupApplicationInfo.groupInfo]
               forKey:@"groupInfo"];
    [errorUserInfoDic safeSetObject:[ZIMPluginConverter mZIMUserInfo:groupApplicationInfo.applyUser]
                             forKey:@"applyUser"];
    if (groupApplicationInfo.operatedUser != nil && groupApplicationInfo.operatedUser != NULL) {
        [errorUserInfoDic
            safeSetObject:[ZIMPluginConverter
                              mZIMGroupMemberSimpleInfo:groupApplicationInfo.operatedUser]
                   forKey:@"operatedUser"];
    }
    [errorUserInfoDic
        safeSetObject:[NSNumber numberWithUnsignedLongLong:groupApplicationInfo.createTime]
               forKey:@"createTime"];
    [errorUserInfoDic safeSetObject:[NSNumber numberWithUnsignedInt:(int)groupApplicationInfo.type]
                             forKey:@"type"];
    [errorUserInfoDic safeSetObject:[NSNumber numberWithUnsignedInt:(int)groupApplicationInfo.state]
                             forKey:@"state"];
    return errorUserInfoDic;
}

+ (nullable NSArray *)mZIMGroupApplicationInfoList:
    (nullable NSArray<ZIMGroupApplicationInfo *> *)groupApplicationInfoList {
    if (groupApplicationInfoList == nil || groupApplicationInfoList == NULL ||
        [groupApplicationInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicList = [[NSMutableArray alloc] init];
    for (ZIMGroupApplicationInfo *applicationInfo in groupApplicationInfoList) {
        NSDictionary *applicationInfoDic =
            [ZIMPluginConverter mZIMGroupApplicationInfo:applicationInfo];
        [basicList safeAddObject:applicationInfoDic];
    }
    return basicList;
}

+ (nullable NSDictionary *)mZIMGroupFullInfo:(nullable ZIMGroupFullInfo *)groupFullInfo {
    if (groupFullInfo == nil || groupFullInfo == NULL || [groupFullInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *groupFullInfoDic = [[NSMutableDictionary alloc] init];
    NSDictionary *groupInfoDic = [ZIMPluginConverter mZIMGroupInfo:groupFullInfo.baseInfo];
    NSDictionary *groupMuteInfoDic = [ZIMPluginConverter mZIMGroupMuteInfo:groupFullInfo.mutedInfo];
    [groupFullInfoDic safeSetObject:groupInfoDic forKey:@"baseInfo"];
    [groupFullInfoDic safeSetObject:groupFullInfo.groupAlias forKey:@"groupAlias"];
    [groupFullInfoDic safeSetObject:groupFullInfo.groupNotice forKey:@"groupNotice"];
    [groupFullInfoDic safeSetObject:groupFullInfo.groupAttributes forKey:@"groupAttributes"];
    [groupFullInfoDic safeSetObject:@(groupFullInfo.notificationStatus)
                             forKey:@"notificationStatus"];
    [groupFullInfoDic safeSetObject:groupMuteInfoDic forKey:@"mutedInfo"];
    [groupFullInfoDic safeSetObject:[NSNumber numberWithUnsignedInt:groupFullInfo.maxMemberCount]
                             forKey:@"maxMemberCount"];
    [groupFullInfoDic safeSetObject:[NSNumber numberWithLongLong:groupFullInfo.createTime]
                             forKey:@"createTime"];
    [groupFullInfoDic
        safeSetObject:[ZIMPluginConverter mZIMGroupVerifyInfo:groupFullInfo.verifyInfo]
               forKey:@"verifyInfo"];
    return groupFullInfoDic;
}

+ (nullable NSDictionary *)mZIMGroupAdvancedConfig:(nullable ZIMGroupAdvancedConfig *)config {
    if (config == nil || config == NULL || [config isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *configDic = [[NSMutableDictionary alloc] init];
    [configDic safeSetObject:config.groupNotice forKey:@"groupNotice"];
    [configDic safeSetObject:config.groupAttributes forKey:@"groupAttributes"];
    return configDic;
}

+ (nullable ZIMGroupAdvancedConfig *)oZIMGroupAdvancedConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupAdvancedConfig *config = [[ZIMGroupAdvancedConfig alloc] init];
    config.groupAttributes = [configDic safeObjectForKey:@"groupAttributes"];
    config.groupNotice = [configDic safeObjectForKey:@"groupNotice"];
    config.maxMemberCount = ((NSNumber *)[configDic objectForKey:@"maxMemberCount"]).intValue;
    config.joinMode = ((NSNumber *)[configDic objectForKey:@"joinMode"]).unsignedIntValue;
    config.inviteMode = ((NSNumber *)[configDic objectForKey:@"inviteMode"]).unsignedIntValue;
    config.beInviteMode = ((NSNumber *)[configDic objectForKey:@"beInviteMode"]).unsignedIntValue;
    return config;
}

+ (nullable NSDictionary *)mZIMGroupMuteConfig:(nullable ZIMGroupMuteConfig *)config {
    if (config == nil || config == NULL || [config isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *configDic = [[NSMutableDictionary alloc] init];
    [configDic safeSetObject:[NSNumber numberWithInt:(int)config.mode] forKey:@"mode"];
    [configDic safeSetObject:[NSNumber numberWithInt:config.duration] forKey:@"duration"];
    [configDic safeSetObject:config.roles forKey:@"roles"];
    return configDic;
}

+ (nullable ZIMGroupMuteConfig *)oZIMGroupMuteConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupMuteConfig *config = [[ZIMGroupMuteConfig alloc] init];
    config.mode = ((NSNumber *)[configDic objectForKey:@"mode"]).intValue;
    config.duration = ((NSNumber *)[configDic objectForKey:@"duration"]).intValue;
    config.roles = [configDic safeObjectForKey:@"roles"];
    return config;
}

+ (nullable NSDictionary *)mZIMGroupMemberMuteConfig:(nullable ZIMGroupMemberMuteConfig *)config {
    if (config == nil || config == NULL || [config isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *configDic = [[NSMutableDictionary alloc] init];
    [configDic safeSetObject:[NSNumber numberWithInt:config.duration] forKey:@"duration"];
    return configDic;
}

+ (nullable ZIMGroupMemberMuteConfig *)oZIMGroupMemberMuteConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupMemberMuteConfig *config = [[ZIMGroupMemberMuteConfig alloc] init];
    config.duration = ((NSNumber *)[configDic objectForKey:@"duration"]).intValue;
    return config;
}

+ (nullable NSDictionary *)mZIMGroupMemberMutedListQueryConfig:
    (nullable ZIMGroupMemberMutedListQueryConfig *)config {
    if (config == nil || config == NULL || [config isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *configDic = [[NSMutableDictionary alloc] init];
    [configDic safeSetObject:[NSNumber numberWithUnsignedLongLong:config.nextFlag]
                      forKey:@"nextFlag"];
    [configDic safeSetObject:[NSNumber numberWithUnsignedInt:config.count] forKey:@"count"];
    return configDic;
}

+ (nullable ZIMGroupMemberMutedListQueryConfig *)oZIMGroupMemberMutedListQueryConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupMemberMutedListQueryConfig *config = [[ZIMGroupMemberMutedListQueryConfig alloc] init];
    config.nextFlag = ((NSNumber *)[configDic safeObjectForKey:@"nextFlag"]).unsignedLongLongValue;
    config.count = ((NSNumber *)[configDic safeObjectForKey:@"count"]).unsignedIntValue;
    return config;
}

+ (nullable NSDictionary *)mZIMGroup:(nullable ZIMGroup *)group {
    if (group == nil || group == NULL || [group isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *groupDic = [[NSMutableDictionary alloc] init];

    [groupDic safeSetObject:group.groupAlias forKey:@"groupAlias"];
    [groupDic safeSetObject:[NSNumber numberWithInt:(int)group.notificationStatus]
                     forKey:@"notificationStatus"];
    NSDictionary *baseInfoDic = [ZIMPluginConverter mZIMGroupInfo:group.baseInfo];
    [groupDic safeSetObject:baseInfoDic forKey:@"baseInfo"];
    return groupDic;
}

+ (nullable NSArray *)mZIMGroupList:(nullable NSArray<ZIMGroup *> *)groupList {
    if (groupList == nil || groupList == NULL || [groupList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicGroupList = [[NSMutableArray alloc] init];
    for (ZIMGroup *group in groupList) {
        NSDictionary *groupDic = [ZIMPluginConverter mZIMGroup:group];
        [basicGroupList safeAddObject:groupDic];
    }
    return basicGroupList;
}

+ (nullable NSDictionary *)mZIMGroupMemberQueryConfig:(nullable ZIMGroupMemberQueryConfig *)config {
    if (config == nil || config == NULL || [config isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *configDic = [[NSMutableDictionary alloc] init];
    [configDic safeSetObject:[NSNumber numberWithUnsignedInt:config.count] forKey:@"count"];
    [configDic safeSetObject:[NSNumber numberWithUnsignedInt:config.nextFlag] forKey:@"nextFlag"];
    return configDic;
}

+ (nullable ZIMGroupMemberQueryConfig *)oZIMGroupMemberQueryConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupMemberQueryConfig *config = [[ZIMGroupMemberQueryConfig alloc] init];
    config.count = ((NSNumber *)[configDic safeObjectForKey:@"count"]).unsignedIntValue;
    config.nextFlag = ((NSNumber *)[configDic safeObjectForKey:@"nextFlag"]).unsignedIntValue;
    return config;
}

//+(nullable NSDictionary *)cnv

+ (nullable NSDictionary *)mZIMGroupOperatedInfo:(nullable ZIMGroupOperatedInfo *)operatedInfo {
    if (operatedInfo == nil || operatedInfo == NULL || [operatedInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *operatedInfoDic = [[NSMutableDictionary alloc] init];

    [operatedInfoDic safeSetObject:operatedInfo.userID forKey:@"userID"];
    [operatedInfoDic safeSetObject:operatedInfo.userName forKey:@"userName"];
    [operatedInfoDic safeSetObject:operatedInfo.memberNickname forKey:@"memberNickname"];
    [operatedInfoDic safeSetObject:@(operatedInfo.memberRole) forKey:@"memberRole"];
    return operatedInfoDic;
}

+ (nullable NSDictionary *)mZIMGroupAttributesUpdateInfo:
    (nullable ZIMGroupAttributesUpdateInfo *)updateInfo {
    if (updateInfo == nil || updateInfo == NULL || [updateInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *updateInfoDic = [[NSMutableDictionary alloc] init];
    [updateInfoDic safeSetObject:[NSNumber numberWithInt:(int)updateInfo.action] forKey:@"action"];
    [updateInfoDic safeSetObject:updateInfo.groupAttributes forKey:@"groupAttributes"];
    return updateInfoDic;
}

+ (nullable NSArray *)mZIMGroupAttributesUpdateInfoList:
    (nullable NSArray<ZIMGroupAttributesUpdateInfo *> *)updateInfoList {
    if (updateInfoList == nil || updateInfoList == NULL || [updateInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicList = [[NSMutableArray alloc] init];
    for (ZIMGroupAttributesUpdateInfo *info in updateInfoList) {
        NSDictionary *infoDic = [ZIMPluginConverter mZIMGroupAttributesUpdateInfo:info];
        [basicList safeAddObject:infoDic];
    }
    return basicList;
}

+ (nullable NSDictionary *)mZIMCallUserInfo:(ZIMCallUserInfo *)callUserInfo {
    if (callUserInfo == nil || callUserInfo == NULL || [callUserInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *callUserInfoDic = [[NSMutableDictionary alloc] init];
    [callUserInfoDic safeSetObject:callUserInfo.userID forKey:@"userID"];
    [callUserInfoDic safeSetObject:[NSNumber numberWithInt:(int)callUserInfo.state]
                            forKey:@"state"];
    [callUserInfoDic safeSetObject:callUserInfo.extendedData forKey:@"extendedData"];
    return callUserInfoDic;
}

+ (nullable NSArray *)mZIMCallUserInfoList:(nullable NSArray<ZIMCallUserInfo *> *)callUserInfoList {
    if (callUserInfoList == nil || callUserInfoList == NULL ||
        [callUserInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicList = [[NSMutableArray alloc] init];
    for (ZIMCallUserInfo *userInfo in callUserInfoList) {
        NSDictionary *userInfoDic = [ZIMPluginConverter mZIMCallUserInfo:userInfo];
        [basicList safeAddObject:userInfoDic];
    }
    return basicList;
}

+ (nullable ZIMCallInviteConfig *)oZIMCallInviteConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCallInviteConfig *config = [[ZIMCallInviteConfig alloc] init];
    config.timeout = ((NSNumber *)[configDic safeObjectForKey:@"timeout"]).unsignedIntValue;
    config.extendedData = [configDic safeObjectForKey:@"extendedData"];
    config.mode = ((NSNumber *)[configDic objectForKey:@"mode"]).intValue;
    config.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configDic safeObjectForKey:@"pushConfig"]];
    config.enableNotReceivedCheck = [[configDic objectForKey:@"enableNotReceivedCheck"] boolValue];
    return config;
}

+ (nullable ZIMCallingInviteConfig *)oZIMCallingInviteConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCallingInviteConfig *config = [[ZIMCallingInviteConfig alloc] init];

    config.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configDic safeObjectForKey:@"pushConfig"]];

    return config;
}

+ (nullable ZIMCallQuitConfig *)oZIMCallQuitConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCallQuitConfig *config = [[ZIMCallQuitConfig alloc] init];
    config.extendedData = [configDic safeObjectForKey:@"extendedData"];
    config.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configDic safeObjectForKey:@"pushConfig"]];
    return config;
}

+ (nullable ZIMCallEndConfig *)oZIMCallEndConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCallEndConfig *config = [[ZIMCallEndConfig alloc] init];
    config.extendedData = [configDic safeObjectForKey:@"extendedData"];
    config.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configDic safeObjectForKey:@"pushConfig"]];
    return config;
}

+ (nullable ZIMCallInvitationQueryConfig *)oZIMQueryCallListConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCallInvitationQueryConfig *queryConfig = [[ZIMCallInvitationQueryConfig alloc] init];
    queryConfig.count = [[configDic safeObjectForKey:@"count"] unsignedIntValue];
    queryConfig.nextFlag = [[configDic safeObjectForKey:@"nextFlag"] longLongValue];
    return queryConfig;
}

+ (nullable NSDictionary *)mZIMCallInvitationSentInfo:(nullable ZIMCallInvitationSentInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:[NSNumber numberWithUnsignedInt:info.timeout] forKey:@"timeout"];
    [infoDic safeSetObject:[ZIMPluginConverter mZIMErrorUserInfoList:info.errorUserList]
                    forKey:@"errorUserList"];
    return infoDic;
}

+ (nullable NSDictionary *)mZIMCallingInvitationSentInfo:
    (nullable ZIMCallingInvitationSentInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:[ZIMPluginConverter mZIMErrorUserInfoList:info.errorUserList]
                    forKey:@"errorUserList"];
    return infoDic;
}

+ (nullable NSDictionary *)mZIMCallQuitSentInfo:(nullable ZIMCallQuitSentInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:[NSNumber numberWithLongLong:info.createTime] forKey:@"createTime"];
    [infoDic safeSetObject:[NSNumber numberWithLongLong:info.acceptTime] forKey:@"acceptTime"];
    [infoDic safeSetObject:[NSNumber numberWithLongLong:info.quitTime] forKey:@"quitTime"];
    return infoDic;
}

+ (nullable NSDictionary *)mZIMCallEndSentInfo:(nullable ZIMCallEndedSentInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:[NSNumber numberWithLongLong:info.createTime] forKey:@"createTime"];
    [infoDic safeSetObject:[NSNumber numberWithLongLong:info.endTime] forKey:@"endTime"];
    [infoDic safeSetObject:[NSNumber numberWithLongLong:info.acceptTime] forKey:@"acceptTime"];
    return infoDic;
}

+ (nullable NSDictionary *)mZIMCallInvitationCreatedInfo:
    (nullable ZIMCallInvitationCreatedInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:[NSNumber numberWithInt:(int)info.mode] forKey:@"mode"];
    [infoDic safeSetObject:info.caller forKey:@"caller"];
    [infoDic safeSetObject:info.extendedData forKey:@"extendedData"];
    [infoDic safeSetObject:[NSNumber numberWithUnsignedInt:info.timeout] forKey:@"timeout"];
    [infoDic safeSetObject:[NSNumber numberWithLongLong:info.createTime] forKey:@"createTime"];
    [infoDic safeSetObject:[ZIMPluginConverter mZIMCallUserInfoList:info.callUserList]
                    forKey:@"callUserList"];
    return infoDic;
}

+ (nullable NSDictionary *)mZIMCallInfo:(ZIMCallInfo *)callInfo {
    if (callInfo == nil || callInfo == NULL || [callInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *callInfoDic = [[NSMutableDictionary alloc] init];
    [callInfoDic safeSetObject:callInfo.callID forKey:@"callID"];
    [callInfoDic safeSetObject:callInfo.caller forKey:@"caller"];
    [callInfoDic safeSetObject:callInfo.inviter forKey:@"inviter"];
    [callInfoDic safeSetObject:[NSNumber numberWithLongLong:callInfo.createTime]
                        forKey:@"createTime"];
    [callInfoDic safeSetObject:[NSNumber numberWithLongLong:callInfo.endTime] forKey:@"endTime"];
    [callInfoDic safeSetObject:[NSNumber numberWithInt:(int)callInfo.state] forKey:@"state"];
    [callInfoDic safeSetObject:[NSNumber numberWithInt:(int)callInfo.mode] forKey:@"mode"];
    [callInfoDic safeSetObject:[ZIMPluginConverter mZIMCallUserInfoList:callInfo.callUserList]
                        forKey:@"callUserList"];
    [callInfoDic safeSetObject:callInfo.extendedData forKey:@"extendedData"];
    return callInfoDic;
}

+ (nullable NSArray *)mZIMCallInfoList:(nullable NSArray<ZIMCallInfo *> *)callInfoList {
    if (callInfoList == nil || callInfoList == NULL || [callInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicList = [[NSMutableArray alloc] init];
    for (ZIMCallInfo *info in callInfoList) {
        NSDictionary *infoDic = [ZIMPluginConverter mZIMCallInfo:info];
        [basicList safeAddObject:infoDic];
    }
    return basicList;
}

+ (nullable ZIMCallCancelConfig *)oZIMCallCancelConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCallCancelConfig *config = [[ZIMCallCancelConfig alloc] init];
    config.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configDic safeObjectForKey:@"pushConfig"]];
    config.extendedData = [configDic safeObjectForKey:@"extendedData"];
    return config;
}

+ (nullable ZIMGroupInviteApplicationSendConfig *)oZIMGroupInviteApplicationSendConfig:
    (nullable NSDictionary *)configMap;
{
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupInviteApplicationSendConfig *groupInviteApplicationSendConfig =
        [[ZIMGroupInviteApplicationSendConfig alloc] init];
    groupInviteApplicationSendConfig.wording = [configMap safeObjectForKey:@"wording"];
    groupInviteApplicationSendConfig.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configMap safeObjectForKey:@"pushConfig"]];
    return groupInviteApplicationSendConfig;
}

+ (nullable ZIMGroupJoinApplicationSendConfig *)oZIMGroupJoinApplicationSendConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupJoinApplicationSendConfig *joinApplicationSendConfig =
        [[ZIMGroupJoinApplicationSendConfig alloc] init];
    joinApplicationSendConfig.wording = [configMap safeObjectForKey:@"wording"];
    joinApplicationSendConfig.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configMap safeObjectForKey:@"pushConfig"]];
    return joinApplicationSendConfig;
}

+ (nullable ZIMGroupInviteApplicationAcceptConfig *)oZIMGroupInviteApplicationAcceptConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupInviteApplicationAcceptConfig *inviteApplicationAcceptConfig =
        [[ZIMGroupInviteApplicationAcceptConfig alloc] init];
    inviteApplicationAcceptConfig.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configMap safeObjectForKey:@"pushConfig"]];
    return inviteApplicationAcceptConfig;
}

+ (nullable ZIMGroupJoinApplicationAcceptConfig *)oZIMGroupJoinApplicationAcceptConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupJoinApplicationAcceptConfig *joinApplicationAcceptConfig =
        [[ZIMGroupJoinApplicationAcceptConfig alloc] init];
    joinApplicationAcceptConfig.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configMap safeObjectForKey:@"pushConfig"]];
    return joinApplicationAcceptConfig;
}

+ (nullable ZIMGroupJoinApplicationRejectConfig *)oZIMGroupJoinApplicationRejectConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupJoinApplicationRejectConfig *joinApplicationRejectConfig =
        [[ZIMGroupJoinApplicationRejectConfig alloc] init];
    joinApplicationRejectConfig.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configMap safeObjectForKey:@"pushConfig"]];
    return joinApplicationRejectConfig;
}

+ (nullable ZIMGroupInviteApplicationRejectConfig *)oZIMGroupInviteApplicationRejectConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupInviteApplicationRejectConfig *inviteApplicationRejectConfig =
        [[ZIMGroupInviteApplicationRejectConfig alloc] init];
    inviteApplicationRejectConfig.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configMap safeObjectForKey:@"pushConfig"]];
    return inviteApplicationRejectConfig;
}

+ (nullable ZIMGroupApplicationListQueryConfig *)oZIMGroupApplicationListQueryConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupApplicationListQueryConfig *queryConfig =
        [[ZIMGroupApplicationListQueryConfig alloc] init];
    queryConfig.count = [[configMap safeObjectForKey:@"count"] unsignedIntValue];
    queryConfig.nextFlag = [[configMap safeObjectForKey:@"nextFlag"] unsignedIntValue];
    return queryConfig;
}

// 个人申请列表的配置类只含 nextFlag；count 走顶层独立参数，不在本转换内处理
+ (nullable ZIMGroupSelfApplicationListQueryConfig *)oZIMGroupSelfApplicationListQueryConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMGroupSelfApplicationListQueryConfig *queryConfig =
        [[ZIMGroupSelfApplicationListQueryConfig alloc] init];
    // nextFlag 为 64 位（与回调输出 unsigned long long 对齐），按 longLong 读取
    queryConfig.nextFlag = [[configMap safeObjectForKey:@"nextFlag"] longLongValue];
    return queryConfig;
}

+ (nullable ZIMCallAcceptConfig *)oZIMCallAcceptConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCallAcceptConfig *config = [[ZIMCallAcceptConfig alloc] init];
    config.extendedData = [configDic safeObjectForKey:@"extendedData"];
    return config;
}

+ (nullable ZIMCallRejectConfig *)oZIMCallRejectConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCallRejectConfig *config = [[ZIMCallRejectConfig alloc] init];
    config.extendedData = [configDic safeObjectForKey:@"extendedData"];
    return config;
}
+ (nullable ZIMRoomMemberAttributesSetConfig *)oZIMRoomMemberAttributesSetConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMRoomMemberAttributesSetConfig *setConfig = [[ZIMRoomMemberAttributesSetConfig alloc] init];
    setConfig.isDeleteAfterOwnerLeft =
        [[configDic safeObjectForKey:@"isDeleteAfterOwnerLeft"] boolValue];
    return setConfig;
}

+ (nullable NSDictionary *)mZIMRoomMemberAttributesInfo:
    (nullable ZIMRoomMemberAttributesInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:info.attributes forKey:@"attributes"];
    [infoDic safeSetObject:info.userID forKey:@"userID"];
    return infoDic;
}

+ (nullable NSDictionary *)mZIMRoomMemberAttributesOperatedInfo:
    (nullable ZIMRoomMemberAttributesOperatedInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:info.errorKeys forKey:@"errorKeys"];
    NSDictionary *attributesInfoDic =
        [ZIMPluginConverter mZIMRoomMemberAttributesInfo:info.attributesInfo];
    [infoDic safeSetObject:attributesInfoDic forKey:@"attributesInfo"];
    return infoDic;
}

+ (nullable ZIMRoomMemberAttributesQueryConfig *)oZIMRoomMemberAttributesQueryConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMRoomMemberAttributesQueryConfig *queryConfig =
        [[ZIMRoomMemberAttributesQueryConfig alloc] init];
    queryConfig.count = [[configDic safeObjectForKey:@"count"] unsignedIntValue];
    queryConfig.nextFlag = [configDic safeObjectForKey:@"nextFlag"];
    return queryConfig;
}

+ (nullable NSDictionary *)mZIMRoomMemberAttributesUpdateInfo:
    (nullable ZIMRoomMemberAttributesUpdateInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:[ZIMPluginConverter mZIMRoomMemberAttributesInfo:info.attributesInfo]
                    forKey:@"attributesInfo"];
    return infoDic;
}

+ (nullable NSDictionary *)mZIMRoomOperatedInfo:(nullable ZIMRoomOperatedInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:info.userID forKey:@"userID"];
    return infoDic;
}

+ (nullable NSDictionary *)mZIMCallInvitationTimeoutInfo:
    (nullable ZIMCallInvitationTimeoutInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:[NSNumber numberWithInt:(int)info.mode] forKey:@"mode"];
    return infoDic;
}

+ (nullable NSDictionary *)mZIMMessageReaction:(nullable ZIMMessageReaction *)reaction {
    if (reaction == nil || reaction == NULL || [reaction isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:reaction.conversationID forKey:@"conversationID"];
    [infoDic safeSetObject:[NSNumber numberWithLongLong:reaction.messageID] forKey:@"messageID"];
    [infoDic safeSetObject:[NSNumber numberWithLongLong:reaction.messageSeq] forKey:@"messageSeq"];
    [infoDic safeSetObject:reaction.reactionType forKey:@"reactionType"];
    [infoDic safeSetObject:[NSNumber numberWithUnsignedInteger:reaction.conversationType]
                    forKey:@"conversationType"];
    [infoDic safeSetObject:[NSNumber numberWithUnsignedInteger:reaction.totalCount]
                    forKey:@"totalCount"];
    [infoDic safeSetObject:[NSNumber numberWithBool:reaction.isSelfIncluded]
                    forKey:@"isSelfIncluded"];
    [infoDic safeSetObject:[ZIMPluginConverter mZIMMessageReactionUserInfoList:reaction.userList]
                    forKey:@"userList"];
    [infoDic safeSetObject:@(reaction.sumCount) forKey:@"sumCount"];

    return infoDic;
}

+ (nullable NSDictionary *)mZIMMessageReactionUserInfo:
    (nullable ZIMMessageReactionUserInfo *)userInfo {
    if (userInfo == nil || userInfo == NULL || [userInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:userInfo.userID forKey:@"userID"];
    return infoDic;
}

+ (nullable NSDictionary *)mZIMMessageReactionSimpleInfo:
    (nullable ZIMMessageReactionSimpleInfo *)userInfo {
    if (userInfo == nil || userInfo == NULL || [userInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:userInfo.reactionType forKey:@"reactionType"];
    [infoDic safeSetObject:@(userInfo.sumCount) forKey:@"sumCount"];
    return infoDic;
}

+ (nullable NSArray *)mZIMMessageReactionSimpleInfoList:
    (nullable NSArray<ZIMMessageReactionSimpleInfo *> *)reactions {
    if (reactions == nil || reactions == NULL || [reactions isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *infoDic = [[NSMutableArray alloc] init];
    for (ZIMMessageReactionSimpleInfo *reaction in reactions) {
        NSDictionary *reactionInfoDic = [ZIMPluginConverter mZIMMessageReactionSimpleInfo:reaction];
        [infoDic safeAddObject:reactionInfoDic];
    }
    return infoDic;
}

+ (nullable NSArray *)mZIMMessageReactionList:(nullable NSArray<ZIMMessageReaction *> *)reactions {
    if (reactions == nil || reactions == NULL || [reactions isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *infoDic = [[NSMutableArray alloc] init];
    for (ZIMMessageReaction *reaction in reactions) {
        NSDictionary *reactionInfoDic = [ZIMPluginConverter mZIMMessageReaction:reaction];
        [infoDic safeAddObject:reactionInfoDic];
    }
    return infoDic;
}

+ (nullable NSArray *)mZIMMessageReactionUserInfoList:
    (nullable NSArray<ZIMMessageReactionUserInfo *> *)userInfoList {
    if (userInfoList == nil || userInfoList == NULL || [userInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *infoDic = [[NSMutableArray alloc] init];
    for (ZIMMessageReactionUserInfo *userInfo in userInfoList) {
        NSDictionary *userInfoDic = [ZIMPluginConverter mZIMMessageReactionUserInfo:userInfo];
        [infoDic safeAddObject:userInfoDic];
    }
    return infoDic;
}

+ (nullable NSDictionary *)mZIMMessageReactionUserFullInfo:
    (nullable ZIMMessageReactionUserFullInfo *)userInfo {
    if (userInfo == nil || userInfo == NULL || [userInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:userInfo.userID forKey:@"userID"];
    [infoDic safeSetObject:[ZIMPluginConverter mZIMMessageReactionSimpleInfoList:userInfo.reactions]
                    forKey:@"reactions"];
    return infoDic;
}

+ (nullable NSArray *)mZIMMessageReactionUserFullInfoList:
    (nullable NSArray<ZIMMessageReactionUserFullInfo *> *)userInfoList {
    if (userInfoList == nil || userInfoList == NULL || [userInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *infoDic = [[NSMutableArray alloc] init];
    for (ZIMMessageReactionUserFullInfo *userInfo in userInfoList) {
        NSDictionary *userInfoDic = [ZIMPluginConverter mZIMMessageReactionUserFullInfo:userInfo];
        [infoDic safeAddObject:userInfoDic];
    }
    return infoDic;
}

// 用于兼容返回旧的 userInfoList
+ (nullable NSArray *)mZIMMessageReactionUserInfoListByFullInfoList:
    (nullable NSArray<ZIMMessageReactionUserFullInfo *> *)userInfoList {
    if (userInfoList == nil || userInfoList == NULL || [userInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *infoDicArray = [[NSMutableArray alloc] init];
    for (ZIMMessageReactionUserFullInfo *userInfo in userInfoList) {
        NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
        [infoDic safeSetObject:userInfo.userID forKey:@"userID"];
        [infoDicArray safeAddObject:infoDic];
    }
    return infoDicArray;
}

+ (nullable NSDictionary *)mZIMMessageReactionUserChangeInfo:
    (nullable ZIMMessageReactionUserChangeInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableDictionary *infoDic = [NSMutableDictionary dictionary];
    [infoDic safeSetObject:info.userID forKey:@"userID"];
    [infoDic safeSetObject:info.reactionType forKey:@"reactionType"];
    [infoDic safeSetObject:@(info.sumCount) forKey:@"sumCount"];
    [infoDic safeSetObject:@(info.action) forKey:@"action"];

    return infoDic;
}

+ (nullable NSArray *)mZIMMessageReactionUserChangeInfoList:
    (nullable NSArray<ZIMMessageReactionUserChangeInfo *> *)changeInfoList {
    if (changeInfoList == nil || changeInfoList == NULL || [changeInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *infoDicArray = [[NSMutableArray alloc] init];
    for (ZIMMessageReactionUserChangeInfo *changeInfo in changeInfoList) {
        NSDictionary *infoDic = [ZIMPluginConverter mZIMMessageReactionUserChangeInfo:changeInfo];
        [infoDicArray safeAddObject:infoDic];
    }

    return infoDicArray;
}

+ (nullable NSDictionary *)mZIMMessageReactionChangeInfo:
    (nullable ZIMMessageReactionChangeInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableDictionary *infoDic = [NSMutableDictionary dictionary];
    [infoDic safeSetObject:[ZIMPluginConverter mZIMMessage:info.message] forKey:@"message"];
    [infoDic safeSetObject:[ZIMPluginConverter
                               mZIMMessageReactionUserChangeInfoList:info.userChangeInfoList]
                    forKey:@"userChangeInfoList"];

    return infoDic;
}

+ (nullable NSArray *)mZIMMessageReactionChangeInfoList:
    (nullable NSArray<ZIMMessageReactionChangeInfo *> *)changeInfoList {
    if (changeInfoList == nil || changeInfoList == NULL || [changeInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *infoDicArray = [[NSMutableArray alloc] init];
    for (ZIMMessageReactionChangeInfo *changeInfo in changeInfoList) {
        NSDictionary *infoDic = [ZIMPluginConverter mZIMMessageReactionChangeInfo:changeInfo];
        [infoDicArray safeAddObject:infoDic];
    }

    return infoDicArray;
}

+ (nullable ZIMMessageReactionAddConfig *)oZIMMessageReactionAddConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMMessageReactionAddConfig *config = [[ZIMMessageReactionAddConfig alloc] init];
    config.increaseCount = ((NSNumber *)[configDic objectForKey:@"increaseCount"]).intValue;
    return config;
}

+ (nullable ZIMMessageReactionUserQueryConfig *)oZIMMessageReactionUsersQueryConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMMessageReactionUserQueryConfig *config = [[ZIMMessageReactionUserQueryConfig alloc] init];
    config.nextFlag = ((NSNumber *)[configDic safeObjectForKey:@"nextFlag"]).unsignedLongLongValue;
    config.reactionType = [configDic safeObjectForKey:@"reactionType"];
    config.count = ((NSNumber *)[configDic objectForKey:@"count"]).unsignedIntValue;
    return config;
}

+ (nullable NSDictionary *)mZIMMessageDeletedInfo:(nullable ZIMMessageDeletedInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic setObject:info.conversationID forKey:@"conversationID"];
    [infoDic setObject:[NSNumber numberWithInteger:info.conversationType]
                forKey:@"conversationType"];
    [infoDic setObject:[NSNumber numberWithInteger:info.messageDeleteType]
                forKey:@"messageDeleteType"];
    [infoDic setObject:[ZIMPluginConverter mZIMMessageList:info.messageList] forKey:@"messageList"];
    return infoDic;
}

+ (nullable ZIMMediaDownloadConfig *)oZIMMediaDownloadConfig:(nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMMediaDownloadConfig *config = [[ZIMMediaDownloadConfig alloc] init];
    config.messageInfoIndex = [[configMap safeObjectForKey:@"messageInfoIndex"] unsignedIntValue];
    return config;
}

+ (nullable ZIMCallJoinConfig *)oZIMCallJoinConfig:(nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCallJoinConfig *config = [[ZIMCallJoinConfig alloc] init];
    config.extendedData = [configMap objectForKey:@"extendedData"];
    return config;
}

+ (nullable ZIMBlacklistQueryConfig *)oZIMBlacklistQueryConfig:(nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMBlacklistQueryConfig *queryConfig = [[ZIMBlacklistQueryConfig alloc] init];
    queryConfig.nextFlag = [[configMap objectForKey:@"nextFlag"] unsignedIntValue];
    queryConfig.count = [[configMap objectForKey:@"count"] unsignedIntValue];
    return queryConfig;
}

+ (nullable ZIMFriendAddConfig *)oZIMFriendAddConfig:(nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFriendAddConfig *config = [[ZIMFriendAddConfig alloc] init];
    config.wording = [configMap objectForKey:@"wording"];
    config.friendAlias = [configMap objectForKey:@"friendAlias"];
    config.friendAttributes = [configMap safeObjectForKey:@"friendAttributes"];
    return config;
}

+ (nullable ZIMFriendApplicationAcceptConfig *)oZIMFriendApplicationAcceptConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFriendApplicationAcceptConfig *config = [[ZIMFriendApplicationAcceptConfig alloc] init];
    config.friendAlias = [configMap objectForKey:@"friendAlias"];
    config.friendAttributes = [configMap safeObjectForKey:@"friendAttributes"];
    config.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configMap safeObjectForKey:@"pushConfig"]];
    return config;
}

+ (nullable ZIMFriendApplicationInfo *)oZIMFriendApplicationInfo:(nullable NSDictionary *)infoDic {
    if (infoDic == nil || infoDic == NULL || [infoDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFriendApplicationInfo *info = [[ZIMFriendApplicationInfo alloc] init];
    info.applyUser = [ZIMPluginConverter oZIMUserInfo:[infoDic objectForKey:@"applyUser"]];
    info.wording = (NSString *)[infoDic objectForKey:@"wording"];
    info.createTime = ((NSNumber *)[infoDic safeObjectForKey:@"createTime"]).unsignedLongLongValue;
    info.updateTime = ((NSNumber *)[infoDic safeObjectForKey:@"updateTime"]).unsignedLongLongValue;
    info.type = ((NSNumber *)[infoDic objectForKey:@"type"]).intValue;
    info.state = ((NSNumber *)[infoDic objectForKey:@"state"]).intValue;

    return info;
}

+ (nullable ZIMUserInfo *)oZIMUserInfo:(nullable NSDictionary *)infoDic {
    if (infoDic == nil || infoDic == NULL || [infoDic isEqual:[NSNull null]]) {
        return nil;
    }

    ZIMUserInfoType type = ((NSNumber *)[infoDic safeObjectForKey:@"type"]).intValue;
    ;
    ZIMUserInfo *info;

    switch (type) {
    case ZIMUserInfoTypeBasicUser: {
        info = [[ZIMUserInfo alloc] init];
        break;
    }
    case ZIMUserInfoTypeRoomMember: {
        info = [[ZIMRoomMemberInfo alloc] init];
        break;
    }
    case ZIMUserInfoTypeGroupMember: {
        info = [[ZIMGroupMemberInfo alloc] init];
        ZIMGroupMemberInfo *subInfo = (ZIMGroupMemberInfo *)info;
        subInfo.memberNickname = [infoDic objectForKey:@"memberNickname"];
        subInfo.memberRole = [[infoDic objectForKey:@"memberRole"] intValue];
        subInfo.muteExpiredTime = [[infoDic objectForKey:@"muteExpiredTime"] longLongValue];
        break;
    }
    case ZIMUserInfoTypeGroupSimpleMember: {
        info = [[ZIMGroupMemberSimpleInfo alloc] init];
        ZIMGroupMemberSimpleInfo *subInfo = (ZIMGroupMemberSimpleInfo *)info;
        subInfo.memberNickname = [infoDic objectForKey:@"memberNickname"];
        subInfo.memberRole = [[infoDic objectForKey:@"memberRole"] intValue];
        break;
    }
    case ZIMUserInfoTypeFriend: {
        info = [[ZIMFriendInfo alloc] init];
        ZIMFriendInfo *subInfo = (ZIMFriendInfo *)info;
        subInfo.friendAlias = [infoDic objectForKey:@"friendAlias"];
        subInfo.createTime = [[infoDic objectForKey:@"createTime"] longLongValue];
        subInfo.wording = [infoDic objectForKey:@"wording"];
        subInfo.friendAttributes = [infoDic objectForKey:@"friendAttributes"];
        break;
    }
    case ZIMUserInfoTypeCommunityMember: {
        info = [[ZIMCommunityMemberInfo alloc] init];
        ZIMCommunityMemberInfo *subInfo = (ZIMCommunityMemberInfo *)info;
        subInfo.memberRole = [[infoDic objectForKey:@"memberRole"] intValue];
        break;
    }
    case ZIMUserInfoTypeCommunitySimpleMember: {
        info = [[ZIMCommunityMemberSimpleInfo alloc] init];
        ZIMCommunityMemberSimpleInfo *subInfo = (ZIMCommunityMemberSimpleInfo *)info;
        subInfo.memberRole = [[infoDic objectForKey:@"memberRole"] intValue];
        break;
    }
    default: {
        info = [[ZIMUserInfo alloc] init];
        break;
    }
    }
    info.userID = (NSString *)[infoDic objectForKey:@"userID"];
    info.userName = (NSString *)[infoDic objectForKey:@"userName"];
    info.userAvatarUrl = (NSString *)[infoDic objectForKey:@"userAvatarUrl"];
    info.userExtendedData = (NSString *)[infoDic objectForKey:@"userExtendedData"];
    return info;
}

+ (nullable NSDictionary *)mZIMFriendApplicationInfo:(nullable ZIMFriendApplicationInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    NSDictionary *baseInfodic = [ZIMPluginConverter mZIMUserInfo:info.applyUser];
    [infoDic safeSetObject:baseInfodic forKey:@"applyUser"];
    [infoDic safeSetObject:info.wording forKey:@"wording"];
    [infoDic safeSetObject:[NSNumber numberWithLongLong:info.createTime] forKey:@"createTime"];
    [infoDic safeSetObject:[NSNumber numberWithLongLong:info.updateTime] forKey:@"updateTime"];
    [infoDic safeSetObject:[NSNumber numberWithInteger:info.type] forKey:@"type"];
    [infoDic safeSetObject:[NSNumber numberWithInteger:info.state] forKey:@"state"];
    return infoDic;
}

+ (nullable NSArray *)mZIMFriendApplicationInfoList:
    (nullable NSArray<ZIMFriendApplicationInfo *> *)infoList {
    if (infoList == nil || infoList == NULL || [infoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *infoDic = [[NSMutableArray alloc] init];
    for (ZIMFriendApplicationInfo *userInfo in infoList) {
        NSDictionary *userInfoDic = [ZIMPluginConverter mZIMFriendApplicationInfo:userInfo];
        [infoDic safeAddObject:userInfoDic];
    }
    return infoDic;
}

+ (nullable ZIMFriendApplicationListQueryConfig *)oZIMFriendApplicationListQueryConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFriendApplicationListQueryConfig *config =
        [[ZIMFriendApplicationListQueryConfig alloc] init];
    config.nextFlag = [[configMap safeObjectForKey:@"nextFlag"] unsignedIntValue];
    config.count = [[configMap safeObjectForKey:@"count"] unsignedIntValue];

    return config;
}

+ (nullable ZIMFriendApplicationRejectConfig *)oZIMFriendApplicationRejectConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFriendApplicationRejectConfig *config = [[ZIMFriendApplicationRejectConfig alloc] init];
    config.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configMap safeObjectForKey:@"pushConfig"]];
    return config;
}

+ (nullable ZIMFriendDeleteConfig *)oZIMFriendDeleteConfig:(nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFriendDeleteConfig *config = [[ZIMFriendDeleteConfig alloc] init];
    config.type = [[configMap safeObjectForKey:@"type"] unsignedIntValue];

    return config;
}

+ (nullable NSDictionary *)mZIMFriendInfo:(nullable ZIMFriendInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:info.userID forKey:@"userID"];
    [infoDic safeSetObject:info.userName forKey:@"userName"];
    [infoDic safeSetObject:info.userAvatarUrl forKey:@"userAvatarUrl"];
    [infoDic safeSetObject:info.userExtendedData forKey:@"userExtendedData"];
    [infoDic safeSetObject:info.friendAlias forKey:@"friendAlias"];
    [infoDic safeSetObject:[NSNumber numberWithLongLong:info.createTime] forKey:@"createTime"];
    [infoDic safeSetObject:info.wording forKey:@"wording"];
    [infoDic safeSetObject:info.friendAttributes forKey:@"friendAttributes"];
    return infoDic;
}

+ (nullable NSArray *)mZIMFriendInfoList:(nullable NSArray<ZIMFriendInfo *> *)infoList {
    if (infoList == nil || infoList == NULL || [infoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicInfoList = [[NSMutableArray alloc] init];
    for (ZIMFriendInfo *info in infoList) {
        NSDictionary *infoDic = [ZIMPluginConverter mZIMFriendInfo:info];
        [basicInfoList safeAddObject:infoDic];
    }
    return basicInfoList;
}

+ (nullable ZIMFriendInfo *)oZIMFriendInfo:(nullable NSDictionary *)infoDic {
    if (infoDic == nil || infoDic == NULL || [infoDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFriendInfo *info = [[ZIMFriendInfo alloc] init];
    info.userID = (NSString *)[infoDic objectForKey:@"userID"];
    info.userName = (NSString *)[infoDic objectForKey:@"userName"];
    info.userAvatarUrl = (NSString *)[infoDic objectForKey:@"userAvatarUrl"];
    info.userExtendedData = (NSString *)[infoDic objectForKey:@"userExtendedData"];

    info.wording = (NSString *)[infoDic objectForKey:@"wording"];
    info.friendAlias = (NSString *)[infoDic objectForKey:@"friendAlias"];
    info.createTime = ((NSNumber *)[infoDic safeObjectForKey:@"createTime"]).unsignedLongLongValue;
    info.friendAttributes = [infoDic safeObjectForKey:@"friendAttributes"];
    return info;
}

+ (nullable ZIMFriendListQueryConfig *)oZIMFriendListQueryConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFriendListQueryConfig *config = [[ZIMFriendListQueryConfig alloc] init];
    config.nextFlag = [[configMap safeObjectForKey:@"nextFlag"] unsignedIntValue];
    config.count = [[configMap safeObjectForKey:@"count"] unsignedIntValue];

    return config;
}

+ (nullable ZIMFriendRelationCheckConfig *)oZIMFriendRelationCheckConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFriendRelationCheckConfig *config = [[ZIMFriendRelationCheckConfig alloc] init];
    config.type = [[configMap safeObjectForKey:@"type"] unsignedIntValue];

    return config;
}

+ (nullable NSDictionary *)mZIMFriendRelationInfo:(nullable ZIMFriendRelationInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:info.userID forKey:@"userID"];
    [infoDic safeSetObject:[NSNumber numberWithInteger:info.type] forKey:@"type"];
    return infoDic;
}

+ (nullable NSArray *)mZIMFriendRelationInfoList:
    (nullable NSArray<ZIMFriendRelationInfo *> *)infoList {
    if (infoList == nil || infoList == NULL || [infoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicInfoList = [[NSMutableArray alloc] init];
    for (ZIMFriendRelationInfo *info in infoList) {
        NSDictionary *infoDic = [ZIMPluginConverter mZIMFriendRelationInfo:info];
        [basicInfoList safeAddObject:infoDic];
    }
    return basicInfoList;
}

+ (nullable ZIMFriendRelationInfo *)oZIMFriendRelationInfo:(nullable NSDictionary *)infoDic {
    if (infoDic == nil || infoDic == NULL || [infoDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFriendRelationInfo *info = [[ZIMFriendRelationInfo alloc] init];
    info.userID = (NSString *)[infoDic objectForKey:@"userID"];
    info.type = [[infoDic safeObjectForKey:@"type"] unsignedIntValue];
    return info;
}

+ (nullable ZIMFriendApplicationSendConfig *)oZIMFriendApplicationSendConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFriendApplicationSendConfig *config = [[ZIMFriendApplicationSendConfig alloc] init];
    config.wording = [configMap objectForKey:@"wording"];
    config.friendAlias = [configMap safeObjectForKey:@"friendAlias"];
    config.friendAttributes = [configMap safeObjectForKey:@"friendAttributes"];
    config.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configMap safeObjectForKey:@"pushConfig"]];
    return config;
}

+ (nullable ZIMFileCacheClearConfig *)oZIMFileCacheClearConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFileCacheClearConfig *config = [[ZIMFileCacheClearConfig alloc] init];
    config.endTime = [[configDic safeObjectForKey:@"endTime"] longLongValue];
    return config;
}

+ (nullable ZIMFileCacheQueryConfig *)oZIMFileCacheQueryConfig:(nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFileCacheQueryConfig *config = [[ZIMFileCacheQueryConfig alloc] init];
    config.endTime = [[configDic safeObjectForKey:@"endTime"] longLongValue];
    return config;
}

+ (nullable NSDictionary *)mZIMFileCacheInfo:(nullable ZIMFileCacheInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    [infoDic safeSetObject:[NSNumber numberWithLongLong:info.totalFileSize]
                    forKey:@"totalFileSize"];

    return infoDic;
}

+ (nullable ZIMFriendSearchConfig *)oZIMFriendSearchConfig:(nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMFriendSearchConfig *config = [[ZIMFriendSearchConfig alloc] init];
    config.nextFlag = [[configMap safeObjectForKey:@"nextFlag"] unsignedIntValue];
    config.count = [[configMap safeObjectForKey:@"count"] unsignedIntValue];
    config.keywords = [configMap safeObjectForKey:@"keywords"];
    config.isAlsoMatchFriendAlias = [[configMap objectForKey:@"isAlsoMatchFriendAlias"] boolValue];
    return config;
}

+ (nullable NSDictionary *)mZIMTipsMessageChangeInfo:(nullable ZIMTipsMessageChangeInfo *)info {
    if (info == nil || info == NULL || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *dic = [[NSMutableDictionary alloc] init];
    [dic setObject:@(info.type) forKey:@"type"];
    if ([info isKindOfClass:[ZIMTipsMessageGroupChangeInfo class]]) {
        ZIMTipsMessageGroupChangeInfo *subInfo = (ZIMTipsMessageGroupChangeInfo *)info;
        [dic setObject:@"ZIMTipsMessageGroupChangeInfo" forKey:@"classType"];
        [dic setObject:@(subInfo.groupDataFlag) forKey:@"groupDataFlag"];
        [dic setObject:subInfo.groupName forKey:@"groupName"];
        [dic setObject:subInfo.groupNotice forKey:@"groupNotice"];
        [dic setObject:subInfo.groupAvatarUrl forKey:@"groupAvatarUrl"];
        if (subInfo.groupMutedInfo != nil) {
            [dic setObject:[ZIMPluginConverter mZIMGroupMuteInfo:subInfo.groupMutedInfo]
                    forKey:@"groupMutedInfo"];
        }
    } else if ([info isKindOfClass:[ZIMTipsMessageGroupMemberChangeInfo class]]) {
        ZIMTipsMessageGroupMemberChangeInfo *subInfo = (ZIMTipsMessageGroupMemberChangeInfo *)info;
        [dic setObject:@(subInfo.memberRole) forKey:@"memberRole"];
        [dic setObject:@(subInfo.muteExpiredTime) forKey:@"muteExpiredTime"];
        if (subInfo.groupNewOwner != nil) {
            [dic setObject:[ZIMPluginConverter mZIMUserInfo:subInfo.groupNewOwner]
                    forKey:@"groupNewOwner"];
        }
    } else if ([info isKindOfClass:[ZIMTipsMessagePinStatusChangeInfo class]]) {
        ZIMTipsMessagePinStatusChangeInfo *subInfo = (ZIMTipsMessagePinStatusChangeInfo *)info;
        [dic setObject:[NSNumber numberWithBool:subInfo.isPinned] forKey:@"isPinned"];
    }
    return dic;
}

+ (nullable ZIMConversationBaseInfo *)oZIMConversationBaseInfo:(nullable NSDictionary *)infoMap {
    if (infoMap == nil || [infoMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMConversationBaseInfo *baseInfo = [[ZIMConversationBaseInfo alloc] init];
    baseInfo.conversationID = [infoMap objectForKey:@"conversationID"];
    baseInfo.conversationType = [[infoMap objectForKey:@"conversationType"] integerValue];
    return baseInfo;
}

+ (nullable NSArray<ZIMConversationBaseInfo *> *)oZIMConversationBaseInfoList:
    (nullable NSArray *)basicList {
    if (basicList == nil || [basicList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray<ZIMConversationBaseInfo *> *infoList = [[NSMutableArray alloc] init];
    for (NSDictionary *basicMap in basicList) {
        [infoList addObject:[ZIMPluginConverter oZIMConversationBaseInfo:basicMap]];
    }
    return infoList;
}

+ (nullable ZIMConversationExtendedData *)oZIMConversationExtendedData:
    (nullable NSDictionary *)extendedDataMap {
    if (extendedDataMap == nil || [extendedDataMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMConversationExtendedData *extendedData = [[ZIMConversationExtendedData alloc] init];
    extendedData.conversationID = [extendedDataMap objectForKey:@"conversationID"];
    extendedData.conversationType = [[extendedDataMap objectForKey:@"conversationType"] integerValue];
    extendedData.extendedData = [extendedDataMap objectForKey:@"extendedData"];
    return extendedData;
}

+ (nullable NSArray<ZIMConversationExtendedData *> *)oZIMConversationExtendedDataList:
    (nullable NSArray *)extendedDataList {
    if (extendedDataList == nil || [extendedDataList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray<ZIMConversationExtendedData *> *infoList = [[NSMutableArray alloc] init];
    for (NSDictionary *extendedDataMap in extendedDataList) {
        [infoList addObject:[ZIMPluginConverter oZIMConversationExtendedData:extendedDataMap]];
    }
    return infoList;
}

+ (nullable NSDictionary *)mZIMConversationBaseInfo:(nullable ZIMConversationBaseInfo *)info {
    if (info == nil || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *basicInfo = [[NSMutableDictionary alloc] init];
    [basicInfo setObject:info.conversationID forKey:@"conversationID"];
    [basicInfo setObject:@(info.conversationType) forKey:@"conversationType"];
    return basicInfo;
}

+ (nullable NSArray *)mZIMConversationBaseInfoList:
    (nullable NSArray<ZIMConversationBaseInfo *> *)infoList {
    if (infoList == nil || [infoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicList = [[NSMutableArray alloc] init];
    for (ZIMConversationBaseInfo *info in infoList) {
        [basicList addObject:[ZIMPluginConverter mZIMConversationBaseInfo:info]];
    }
    return basicList;
}

+ (nullable ZIMConversationFilterOption *)oZIMConversationFilterOption:
    (nullable NSDictionary *)optionMap {
    if (optionMap == nil || [optionMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMConversationFilterOption *option = [[ZIMConversationFilterOption alloc] init];
    option.marks = [optionMap objectForKey:@"marks"];
    option.conversationTypes = [optionMap objectForKey:@"conversationTypes"];
    option.isOnlyUnreadConversation =
        [[optionMap objectForKey:@"isOnlyUnreadConversation"] boolValue];
    option.pinnedFilter =
        (ZIMConversationPinnedFilter)[[optionMap objectForKey:@"pinnedFilter"] intValue];
    return option;
}

+ (nullable ZIMConversationTotalUnreadMessageCountQueryConfig *)
    oZIMConversationTotalUnreadMessageCountQueryConfig:(nullable NSDictionary *)configMap {
    if (configMap == nil || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMConversationTotalUnreadMessageCountQueryConfig *queryConfig =
        [[ZIMConversationTotalUnreadMessageCountQueryConfig alloc] init];
    queryConfig.marks = [configMap objectForKey:@"marks"];
    queryConfig.conversationTypes = [configMap objectForKey:@"conversationTypes"];
    return queryConfig;
}

+ (nullable NSDictionary *)mZIMUserStatus:(nullable ZIMUserStatus *)status {
    if (status == nil || [status isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *dic = [[NSMutableDictionary alloc] init];
    [dic setObject:status.userID forKey:@"userID"];
    [dic setObject:@(status.onlineStatus) forKey:@"onlineStatus"];
    [dic setObject:status.customStatus forKey:@"customStatus"];
    [dic setObject:status.onlinePlatforms forKey:@"onlinePlatforms"];
    [dic setObject:@(status.lastUpdateTime) forKey:@"lastUpdateTime"];
    [dic setObject:@(status.lastOnlineStatusUpdateTime) forKey:@"lastOnlineStatusUpdateTime"];
    [dic setObject:@(status.lastCustomStatusUpdateTime) forKey:@"lastCustomStatusUpdateTime"];
    [dic setObject:@(status.customStatusExpiredTime) forKey:@"customStatusExpiredTime"];
    return dic;
}

+ (nullable NSArray<NSDictionary *> *)mZIMUserStatusList:
    (nullable NSArray<ZIMUserStatus *> *)statusList {
    if (statusList == nil || [statusList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray<NSDictionary *> *basicList = [[NSMutableArray alloc] init];
    for (ZIMUserStatus *userStatus in statusList) {
        NSDictionary *dictionary = [ZIMPluginConverter mZIMUserStatus:userStatus];
        [basicList addObject:dictionary];
    }
    return basicList;
}

+ (nullable NSDictionary *)mZIMUserStatusSubsciption:
    (nullable ZIMUserStatusSubscription *)subscription {
    if (subscription == nil || [subscription isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *dic = [[NSMutableDictionary alloc] init];
    [dic setObject:[ZIMPluginConverter mZIMUserStatus:subscription.userStatus]
            forKey:@"userStatus"];
    [dic setObject:@(subscription.subscribeExpiredTime) forKey:@"subscribeExpiredTime"];
    return dic;
}

+ (nullable NSArray<NSDictionary *> *)mZIMUserStatusSubsciptionList:
    (nullable NSArray<ZIMUserStatusSubscription *> *)subscriptionList {
    if (subscriptionList == nil || [subscriptionList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray<NSDictionary *> *basicList = [[NSMutableArray alloc] init];
    for (ZIMUserStatusSubscription *subscription in subscriptionList) {
        NSDictionary *dictionary = [ZIMPluginConverter mZIMUserStatusSubsciption:subscription];
        [basicList addObject:dictionary];
    }
    return basicList;
}

+ (nullable ZIMUserStatusSubscribeConfig *)oZIMUserStatusSubscribeConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMUserStatusSubscribeConfig *config = [[ZIMUserStatusSubscribeConfig alloc] init];
    config.subscriptionDuration =
        [[configMap objectForKey:@"subscriptionDuration"] unsignedIntValue];
    return config;
}

+ (nullable ZIMSubscribedUserStatusQueryConfig *)oZIMSubscribedUserStatusQueryConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMSubscribedUserStatusQueryConfig *config = [[ZIMSubscribedUserStatusQueryConfig alloc] init];
    config.userIDs = [configMap objectForKey:@"userIDs"];
    return config;
}

+ (nullable ZIMOfflinePushPrivateMessageTemplate *)oZIMOfflinePushPrivateMessageTemplate:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMOfflinePushPrivateMessageTemplate *template =
        [[ZIMOfflinePushPrivateMessageTemplate alloc] init];
    template.templateID = [configMap objectForKey:@"templateID"];
    template.titleParameters = [configMap objectForKey:@"titleParameters"];
    template.contentParameters = [configMap objectForKey:@"contentParameters"];
    return template;
}

+ (nullable NSDictionary *)mZIMMessagePinStatusChangeInfo:
    (nullable ZIMMessagePinStatusChangeInfo *)info {
    if (info == nil || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *basicInfo = [[NSMutableDictionary alloc] init];
    [basicInfo setObject:@(info.pinStatus) forKey:@"pinStatus"];
    [basicInfo setObject:[ZIMPluginConverter mZIMMessage:info.message] forKey:@"message"];
    return basicInfo;
}

+ (nullable NSDictionary *)mZIMMessageReceivedInfo:(nullable ZIMMessageReceivedInfo *)info {
    if (info == nil || [info isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *basicInfo = [[NSMutableDictionary alloc] init];
    [basicInfo safeSetObject:info.conversationID forKey:@"conversationID"];
    [basicInfo safeSetObject:@(info.conversationType) forKey:@"conversationType"];
    [basicInfo safeSetObject:@(info.isOfflineMessage) forKey:@"isOfflineMessage"];
    return basicInfo;
}

// ZIMCommunityInfo 转换函数
+ (nullable ZIMCommunityInfo *)oZIMCommunityInfo:(nullable NSDictionary *)communityInfoDic {
    if (communityInfoDic == nil || communityInfoDic == NULL ||
        [communityInfoDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityInfo *info = [[ZIMCommunityInfo alloc] init];
    info.communityID = [communityInfoDic objectForKey:@"communityID"];
    info.communityName = [communityInfoDic objectForKey:@"communityName"];
    info.communityAvatarUrl = [communityInfoDic objectForKey:@"communityAvatarUrl"];
    return info;
}

+ (nullable NSDictionary *)mZIMCommunityInfo:(nullable ZIMCommunityInfo *)communityInfo {
    if (communityInfo == nil) {
        return nil;
    }
    NSMutableDictionary *communityInfoDic = [NSMutableDictionary dictionary];
    [communityInfoDic setObject:communityInfo.communityID ?: @"" forKey:@"communityID"];
    [communityInfoDic setObject:communityInfo.communityName ?: @"" forKey:@"communityName"];
    [communityInfoDic setObject:communityInfo.communityAvatarUrl ?: @""
                         forKey:@"communityAvatarUrl"];
    return communityInfoDic;
}

// ZIMCommunity 转换函数
+ (nullable ZIMCommunity *)oZIMCommunity:(nullable NSDictionary *)communityDic {
    if (communityDic == nil || communityDic == NULL || [communityDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunity *community = [[ZIMCommunity alloc] init];
    community.baseInfo = [self oZIMCommunityInfo:[communityDic objectForKey:@"baseInfo"]];
    community.totalUnreadMessageCount =
        [[communityDic objectForKey:@"totalUnreadMessageCount"] unsignedIntValue];
    return community;
}

+ (nullable NSDictionary *)mZIMCommunity:(nullable ZIMCommunity *)community {
    if (community == nil) {
        return nil;
    }
    NSMutableDictionary *communityDic = [NSMutableDictionary dictionary];
    [communityDic setObject:[self mZIMCommunityInfo:community.baseInfo] ?: @{} forKey:@"baseInfo"];
    [communityDic setObject:@(community.totalUnreadMessageCount) forKey:@"totalUnreadMessageCount"];
    return communityDic;
}

// ZIMCommunityFullInfo 转换函数
+ (nullable ZIMCommunityFullInfo *)oZIMCommunityFullInfo:(nullable NSDictionary *)fullInfoDic {
    if (fullInfoDic == nil || fullInfoDic == NULL || [fullInfoDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityFullInfo *fullInfo = [[ZIMCommunityFullInfo alloc] init];
    fullInfo.baseInfo = [self oZIMCommunityInfo:[fullInfoDic objectForKey:@"baseInfo"]];
    fullInfo.communityNotice = [fullInfoDic objectForKey:@"communityNotice"];
    fullInfo.communityAttributes = [fullInfoDic objectForKey:@"communityAttributes"];
    fullInfo.createTime = [[fullInfoDic objectForKey:@"createTime"] unsignedLongLongValue];
    fullInfo.creatorUserID = [fullInfoDic objectForKey:@"creatorUserID"];
    fullInfo.currentMemberCount =
        [[fullInfoDic objectForKey:@"currentMemberCount"] unsignedIntValue];
    fullInfo.notificationStatus = [[fullInfoDic objectForKey:@"notificationStatus"] intValue];
    NSDictionary *verifyInfoDic = [fullInfoDic objectForKey:@"verifyInfo"];
    if ([verifyInfoDic isKindOfClass:[NSDictionary class]]) {
        ZIMCommunityVerifyInfo *verifyInfo = [[ZIMCommunityVerifyInfo alloc] init];
        verifyInfo.joinMode = (ZIMCommunityJoinMode)[(NSNumber *)[verifyInfoDic
            objectForKey:@"joinMode"] integerValue];
        fullInfo.verifyInfo = verifyInfo;
    }
    fullInfo.visitorAccessInfo =
        [self oZIMCommunityVisitorAccessInfo:[fullInfoDic objectForKey:@"visitorAccessInfo"]];
    return fullInfo;
}

+ (nullable NSDictionary *)mZIMCommunityVerifyInfo:(nullable ZIMCommunityVerifyInfo *)verifyInfo {
    if (verifyInfo == nil || verifyInfo == NULL || [verifyInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *verifyInfoDic = [[NSMutableDictionary alloc] init];
    [verifyInfoDic safeSetObject:@(verifyInfo.joinMode) forKey:@"joinMode"];
    return verifyInfoDic;
}

+ (nullable NSDictionary *)mZIMCommunityFullInfo:(nullable ZIMCommunityFullInfo *)fullInfo {
    if (fullInfo == nil) {
        return nil;
    }
    NSMutableDictionary *fullInfoDic = [NSMutableDictionary dictionary];
    [fullInfoDic setObject:[self mZIMCommunityInfo:fullInfo.baseInfo] ?: @{} forKey:@"baseInfo"];
    [fullInfoDic setObject:fullInfo.communityNotice ?: @"" forKey:@"communityNotice"];
    [fullInfoDic setObject:fullInfo.communityAttributes ?: @{} forKey:@"communityAttributes"];
    [fullInfoDic setObject:@(fullInfo.createTime) forKey:@"createTime"];
    [fullInfoDic setObject:fullInfo.creatorUserID ?: @"" forKey:@"creatorUserID"];
    [fullInfoDic setObject:@(fullInfo.currentMemberCount) forKey:@"currentMemberCount"];
    [fullInfoDic setObject:@(fullInfo.notificationStatus) forKey:@"notificationStatus"];
    [fullInfoDic safeSetObject:[self mZIMCommunityVerifyInfo:fullInfo.verifyInfo]
                        forKey:@"verifyInfo"];
    [fullInfoDic setObject:[self mZIMCommunityVisitorAccessInfo:fullInfo.visitorAccessInfo]
                    forKey:@"visitorAccessInfo"];
    return fullInfoDic;
}

// ZIMCommunityVisitorAccessInfo 转换函数
+ (nullable ZIMCommunityVisitorAccessInfo *)oZIMCommunityVisitorAccessInfo:
    (nullable NSDictionary *)accessInfoDic {
    if (accessInfoDic == nil || accessInfoDic == NULL || [accessInfoDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityVisitorAccessInfo *accessInfo = [[ZIMCommunityVisitorAccessInfo alloc] init];
    accessInfo.fetchMessageCount =
        [[accessInfoDic objectForKey:@"fetchMessageCount"] unsignedIntValue];
    accessInfo.fetchMessageDuration =
        [[accessInfoDic objectForKey:@"fetchMessageDuration"] unsignedLongLongValue];
    return accessInfo;
}

+ (nullable NSDictionary *)mZIMCommunityVisitorAccessInfo:
    (nullable ZIMCommunityVisitorAccessInfo *)accessInfo {
    NSMutableDictionary *accessInfoDic = [NSMutableDictionary dictionary];
    if (accessInfo) {
        [accessInfoDic setObject:@(accessInfo.fetchMessageCount) forKey:@"fetchMessageCount"];
        [accessInfoDic setObject:@(accessInfo.fetchMessageDuration) forKey:@"fetchMessageDuration"];
    } else {
        [accessInfoDic setObject:@0 forKey:@"fetchMessageCount"];
        [accessInfoDic setObject:@0 forKey:@"fetchMessageDuration"];
    }
    return accessInfoDic;
}

// ZIMCommunityCreateConfig 转换函数
+ (nullable ZIMCommunityCreateConfig *)oZIMCommunityCreateConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityCreateConfig *config = [[ZIMCommunityCreateConfig alloc] init];
    config.communityNotice = [configDic objectForKey:@"communityNotice"];
    config.communityAttributes = [configDic objectForKey:@"communityAttributes"];
    config.joinMode = ((NSNumber *)[configDic objectForKey:@"joinMode"]).unsignedIntValue;
    return config;
}

+ (nullable NSDictionary *)mZIMCommunityCreateConfig:(nullable ZIMCommunityCreateConfig *)config {
    if (config == nil) {
        return nil;
    }
    NSMutableDictionary *configDic = [NSMutableDictionary dictionary];
    [configDic setObject:config.communityNotice ?: @"" forKey:@"communityNotice"];
    [configDic setObject:config.communityAttributes ?: @{} forKey:@"communityAttributes"];
    [configDic setObject:@(config.joinMode) forKey:@"joinMode"];
    return configDic;
}

// ZIMCommunityJoinApplicationSendConfig 转换函数
+ (nullable ZIMCommunityJoinApplicationSendConfig *)oZIMCommunityJoinApplicationSendConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityJoinApplicationSendConfig *joinApplicationSendConfig =
        [[ZIMCommunityJoinApplicationSendConfig alloc] init];
    joinApplicationSendConfig.wording = [configMap safeObjectForKey:@"wording"];
    joinApplicationSendConfig.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configMap safeObjectForKey:@"pushConfig"]];
    return joinApplicationSendConfig;
}

// ZIMCommunityJoinApplicationCancelConfig 转换函数
+ (nullable ZIMCommunityJoinApplicationCancelConfig *)oZIMCommunityJoinApplicationCancelConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityJoinApplicationCancelConfig *joinApplicationCancelConfig =
        [[ZIMCommunityJoinApplicationCancelConfig alloc] init];
    return joinApplicationCancelConfig;
}

+ (nullable ZIMCommunityJoinApplicationAcceptConfig *)oZIMCommunityJoinApplicationAcceptConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityJoinApplicationAcceptConfig *joinApplicationAcceptConfig =
        [[ZIMCommunityJoinApplicationAcceptConfig alloc] init];
    joinApplicationAcceptConfig.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configMap safeObjectForKey:@"pushConfig"]];
    return joinApplicationAcceptConfig;
}

+ (nullable ZIMCommunityJoinApplicationRejectConfig *)oZIMCommunityJoinApplicationRejectConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityJoinApplicationRejectConfig *joinApplicationRejectConfig =
        [[ZIMCommunityJoinApplicationRejectConfig alloc] init];
    joinApplicationRejectConfig.pushConfig =
        [ZIMPluginConverter oZIMPushConfig:[configMap safeObjectForKey:@"pushConfig"]];
    return joinApplicationRejectConfig;
}

+ (nullable ZIMCommunityApplicationListQueryConfig *)oZIMCommunityApplicationListQueryConfig:
    (nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityApplicationListQueryConfig *queryConfig =
        [[ZIMCommunityApplicationListQueryConfig alloc] init];
    queryConfig.nextFlag = [[configMap safeObjectForKey:@"nextFlag"] longLongValue];
    return queryConfig;
}

+ (nullable ZIMCommunityListQueryConfig *)oZIMCommunityListQueryConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityListQueryConfig *config = [[ZIMCommunityListQueryConfig alloc] init];
    config.nextFlag = [[configDic objectForKey:@"nextFlag"] longLongValue];
    return config;
}

+ (nullable ZIMCommunityChannelListQueryConfig *)oZIMCommunityChannelListQueryConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityChannelListQueryConfig *config = [[ZIMCommunityChannelListQueryConfig alloc] init];
    config.nextFlag = [[configDic objectForKey:@"nextFlag"] longLongValue];
    return config;
}

// ZIMCommunityChangeInfo 转换函数
+ (nullable ZIMCommunityChangeInfo *)oZIMCommunityChangeInfo:
    (nullable NSDictionary *)changeInfoDic {
    if (changeInfoDic == nil || changeInfoDic == NULL || [changeInfoDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityChangeInfo *changeInfo = [[ZIMCommunityChangeInfo alloc] init];
    changeInfo.action = [[changeInfoDic objectForKey:@"action"] integerValue];
    changeInfo.community = [self oZIMCommunity:[changeInfoDic objectForKey:@"community"]];
    return changeInfo;
}

+ (nullable NSDictionary *)mZIMCommunityChangeInfo:(nullable ZIMCommunityChangeInfo *)changeInfo {
    if (changeInfo == nil) {
        return nil;
    }
    NSMutableDictionary *changeInfoDic = [NSMutableDictionary dictionary];
    [changeInfoDic setObject:@(changeInfo.action) forKey:@"action"];
    [changeInfoDic setObject:[self mZIMCommunity:changeInfo.community] ?: @{} forKey:@"community"];
    return changeInfoDic;
}

+ (nullable ZIMCommunityChannelInfo *)oZIMCommunityChannelInfo:(nullable NSDictionary *)infoDic {
    if (infoDic == nil || infoDic == NULL || [infoDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityChannelInfo *info = [[ZIMCommunityChannelInfo alloc] init];
    info.channelID = [infoDic objectForKey:@"channelID"];
    info.channelType = (ZIMCommunityChannelType)[[infoDic objectForKey:@"channelType"] intValue];
    info.channelName = [infoDic objectForKey:@"channelName"];
    info.channelAvatarUrl = [infoDic objectForKey:@"channelAvatarUrl"];
    info.communityID = [infoDic objectForKey:@"communityID"];
    return info;
}

+ (nullable NSDictionary *)mZIMCommunityFullInfoUpdateInfo:
    (nullable ZIMCommunityFullInfoUpdateInfo *)updateInfo {
    if (updateInfo == nil) {
        return nil;
    }
    NSMutableDictionary *updateInfoDic = [NSMutableDictionary dictionary];
    [updateInfoDic safeSetObject:[ZIMPluginConverter mZIMCommunityFullInfo:updateInfo.communityInfo]
                          forKey:@"communityInfo"];
    return updateInfoDic;
}

+ (nullable NSDictionary *)mZIMCommunityChannelInfo:
    (nullable ZIMCommunityChannelInfo *)channelInfo {
    if (channelInfo == nil) {
        return nil;
    }
    NSMutableDictionary *infoDic = [NSMutableDictionary dictionary];
    [infoDic safeSetObject:channelInfo.channelID forKey:@"channelID"];
    [infoDic safeSetObject:@(channelInfo.channelType) forKey:@"channelType"];
    [infoDic safeSetObject:channelInfo.channelName forKey:@"channelName"];
    [infoDic safeSetObject:channelInfo.channelAvatarUrl forKey:@"channelAvatarUrl"];
    [infoDic safeSetObject:channelInfo.communityID forKey:@"communityID"];
    return infoDic;
}

+ (nullable ZIMCommunityChannelCreateConfig *)oZIMCommunityChannelCreateConfig:
    (nullable NSDictionary *)configDic {
    if (configDic == nil || configDic == NULL || [configDic isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityChannelCreateConfig *config = [[ZIMCommunityChannelCreateConfig alloc] init];
    config.channelNotice = [configDic objectForKey:@"channelNotice"];
    config.channelAttributes = [configDic objectForKey:@"channelAttributes"];
    return config;
}

+ (nullable NSDictionary *)mZIMCommunityChannel:(nullable ZIMCommunityChannel *)channel {
    if (channel == nil) {
        return nil;
    }
    NSMutableDictionary *channelDic = [NSMutableDictionary dictionary];
    [channelDic safeSetValue:[ZIMPluginConverter mZIMCommunityChannelInfo:channel.baseInfo]
                      forKey:@"baseInfo"];
    [channelDic safeSetObject:channel.channelAttributes forKey:@"channelAttributes"];
    [channelDic safeSetObject:channel.conversationID forKey:@"conversationID"];
    [channelDic safeSetObject:@(channel.notificationStatus) forKey:@"notificationStatus"];
    [channelDic safeSetObject:@(channel.unreadMessageCount) forKey:@"unreadMessageCount"];
    [channelDic safeSetObject:[ZIMPluginConverter mZIMMentionedInfoList:channel.mentionedInfoList]
                       forKey:@"mentionedInfoList"];
    [channelDic safeSetObject:[ZIMPluginConverter mZIMMessage:channel.lastMessage]
                       forKey:@"lastMessage"];
    [channelDic safeSetObject:channel.draft forKey:@"draft"];
    [channelDic safeSetObject:@(channel.selfMutedExpiredTime) forKey:@"selfMutedExpiredTime"];
    return channelDic;
}

+ (nullable NSDictionary *)mZIMCommunityChannelMuteInfo:
    (nullable ZIMCommunityChannelMuteInfo *)muteInfo {
    if (muteInfo == nil) {
        return nil;
    }
    NSMutableDictionary *channelDic = [NSMutableDictionary dictionary];
    [channelDic safeSetValue:[NSNumber numberWithInt:(int)muteInfo.mode] forKey:@"mode"];
    [channelDic safeSetValue:@(muteInfo.expiredTime) forKey:@"expiredTime"];
    [channelDic safeSetObject:muteInfo.roles forKey:@"roles"];
    return channelDic;
}

+ (nullable NSDictionary *)mZIMCommunityChannelFullInfo:
    (nullable ZIMCommunityChannelFullInfo *)channelInfo {
    if (channelInfo == nil) {
        return nil;
    }
    NSMutableDictionary *channelDic = [NSMutableDictionary dictionary];
    [channelDic safeSetValue:[ZIMPluginConverter mZIMCommunityChannelInfo:channelInfo.baseInfo]
                      forKey:@"baseInfo"];
    [channelDic safeSetObject:@(channelInfo.createTime) forKey:@"createTime"];
    [channelDic safeSetObject:channelInfo.creatorUserID forKey:@"creatorUserID"];
    [channelDic safeSetObject:channelInfo.channelNotice forKey:@"channelNotice"];
    [channelDic safeSetObject:channelInfo.channelAttributes forKey:@"channelAttributes"];
    [channelDic safeSetObject:@(channelInfo.currentMemberCount) forKey:@"currentMemberCount"];
    [channelDic safeSetObject:[ZIMPluginConverter mZIMCommunityChannelMuteInfo:channelInfo.muteInfo]
                       forKey:@"muteInfo"];
    return channelDic;
}

+ (nullable NSDictionary *)mZIMCommunityChannelChangeInfo:
    (nullable ZIMCommunityChannelChangeInfo *)info {
    if (info == nil) {
        return nil;
    }
    NSMutableDictionary *channelChangeInfoDic = [NSMutableDictionary dictionary];
    [channelChangeInfoDic safeSetObject:[ZIMPluginConverter mZIMCommunityChannel:info.channel]
                                 forKey:@"channel"];
    [channelChangeInfoDic safeSetObject:@(info.action) forKey:@"action"];
    return channelChangeInfoDic;
}

+ (nullable NSDictionary *)mZIMCommunityChannelFullInfoUpdateInfo:
    (nullable ZIMCommunityChannelFullInfoUpdateInfo *)info {
    if (info == nil) {
        return nil;
    }
    NSMutableDictionary *channelChangeInfoDic = [NSMutableDictionary dictionary];
    [channelChangeInfoDic
        safeSetObject:[ZIMPluginConverter mZIMCommunityChannelFullInfo:info.channelInfo]
               forKey:@"channelInfo"];
    return channelChangeInfoDic;
}

// ZIMCommunity 列表转换
+ (nullable NSArray<NSDictionary *> *)mZIMCommunityList:
    (nullable NSArray<ZIMCommunity *> *)communityList {
    if (communityList == nil || communityList.count == 0) {
        return @[];
    }
    NSMutableArray<NSDictionary *> *basicCommunityList = [NSMutableArray array];
    for (ZIMCommunity *community in communityList) {
        NSDictionary *communityDic = [self mZIMCommunity:community];
        if (communityDic) {
            [basicCommunityList addObject:communityDic];
        }
    }
    return basicCommunityList;
}

// ZIMCommunityFullInfo 列表转换
+ (nullable NSArray<NSDictionary *> *)mZIMCommunityFullInfoList:
    (nullable NSArray<ZIMCommunityFullInfo *> *)communityFullInfoList {
    if (communityFullInfoList == nil || communityFullInfoList.count == 0) {
        return @[];
    }
    NSMutableArray<NSDictionary *> *basicCommunityFullInfoList = [NSMutableArray array];
    for (ZIMCommunityFullInfo *fullInfo in communityFullInfoList) {
        NSDictionary *fullInfoDic = [self mZIMCommunityFullInfo:fullInfo];
        if (fullInfoDic) {
            [basicCommunityFullInfoList addObject:fullInfoDic];
        }
    }
    return basicCommunityFullInfoList;
}

// ZIMCommunityChangeInfo 列表转换
+ (nullable NSArray<NSDictionary *> *)mZIMCommunityChangeInfoList:
    (nullable NSArray<ZIMCommunityChangeInfo *> *)communityChangeInfoList {
    if (communityChangeInfoList == nil || communityChangeInfoList.count == 0) {
        return @[];
    }
    NSMutableArray<NSDictionary *> *basicCommunityChangeInfoList = [NSMutableArray array];
    for (ZIMCommunityChangeInfo *changeInfo in communityChangeInfoList) {
        NSDictionary *changeInfoDic = [self mZIMCommunityChangeInfo:changeInfo];
        if (changeInfoDic) {
            [basicCommunityChangeInfoList addObject:changeInfoDic];
        }
    }
    return basicCommunityChangeInfoList;
}

+ (nullable NSArray<NSDictionary *> *)mZIMCommunityChannelList:
    (nullable NSArray<ZIMCommunityChannel *> *)channelList {
    if (channelList == nil || channelList.count == 0) {
        return @[];
    }
    NSMutableArray<NSDictionary *> *channelDicList = [NSMutableArray array];
    for (ZIMCommunityChannel *channel in channelList) {
        [channelDicList addObject:[ZIMPluginConverter mZIMCommunityChannel:channel]];
    }
    return channelDicList;
}

+ (nullable NSArray<NSDictionary *> *)mZIMCommunityChannelFullInfoList:
    (nullable NSArray<ZIMCommunityChannelFullInfo *> *)channelInfos {
    if (channelInfos == nil || channelInfos.count == 0) {
        return @[];
    }
    NSMutableArray<NSDictionary *> *channelDicList = [NSMutableArray array];
    for (ZIMCommunityChannelFullInfo *channelInfo in channelInfos) {
        [channelDicList addObject:[ZIMPluginConverter mZIMCommunityChannelFullInfo:channelInfo]];
    }
    return channelDicList;
}

+ (nullable NSArray<NSDictionary *> *)mZIMCommunityFullInfoUpdateInfoList:
    (nullable NSArray<ZIMCommunityFullInfoUpdateInfo *> *)updateInfoList {
    if (updateInfoList == nil || updateInfoList.count == 0) {
        return @[];
    }
    NSMutableArray<NSDictionary *> *infoDicList = [NSMutableArray array];
    for (ZIMCommunityFullInfoUpdateInfo *updateInfo in updateInfoList) {
        [infoDicList addObject:[ZIMPluginConverter mZIMCommunityFullInfoUpdateInfo:updateInfo]];
    }
    return infoDicList;
}

+ (nullable NSArray<NSDictionary *> *)mZIMCommunityChannelChangeInfoList:
    (nullable NSArray<ZIMCommunityChannelChangeInfo *> *)changeInfoList {
    if (changeInfoList == nil || changeInfoList.count == 0) {
        return @[];
    }
    NSMutableArray<NSDictionary *> *infoDicList = [NSMutableArray array];
    for (ZIMCommunityChannelChangeInfo *changeInfo in changeInfoList) {
        [infoDicList addObject:[ZIMPluginConverter mZIMCommunityChannelChangeInfo:changeInfo]];
    }
    return infoDicList;
}

+ (nullable NSArray<NSDictionary *> *)mZIMCommunityChannelFullInfoUpdateInfoList:
    (nullable NSArray<ZIMCommunityChannelFullInfoUpdateInfo *> *)updateInfoList {
    if (updateInfoList == nil || updateInfoList.count == 0) {
        return @[];
    }
    NSMutableArray<NSDictionary *> *infoDicList = [NSMutableArray array];
    for (ZIMCommunityChannelFullInfoUpdateInfo *updateInfo in updateInfoList) {
        [infoDicList
            addObject:[ZIMPluginConverter mZIMCommunityChannelFullInfoUpdateInfo:updateInfo]];
    }
    return infoDicList;
}

+ (nullable NSDictionary *)mZIMCommunityMemberMuteInfo:
    (nullable ZIMCommunityMemberMuteInfo *)muteInfo {
    if (muteInfo == nil || [muteInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *muteInfoMap = [[NSMutableDictionary alloc] init];
    [muteInfoMap safeSetObject:[NSNumber numberWithLongLong:muteInfo.muteExpiredTime]
                        forKey:@"muteExpiredTime"];
    [muteInfoMap safeSetObject:@(muteInfo.muteType) forKey:@"muteType"];
    [muteInfoMap safeSetObject:muteInfo.channelID forKey:@"channelID"];
    return muteInfoMap;
}

+ (nullable NSDictionary *)mZIMCommunityMemberEnterInfo:
    (nullable ZIMCommunityMemberEnterInfo *)enterInfo {
    if (enterInfo == nil || [enterInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *enterInfoMap = [[NSMutableDictionary alloc] init];
    [enterInfoMap safeSetObject:[NSNumber numberWithLongLong:enterInfo.enterTime]
                         forKey:@"enterTime"];
    [enterInfoMap safeSetObject:[NSNumber numberWithInt:(int)enterInfo.enterType]
                         forKey:@"enterType"];
    [enterInfoMap safeSetObject:enterInfo.operatedUserID forKey:@"operatedUserID"];
    return enterInfoMap;
}

+ (nullable NSDictionary *)mZIMCommunityMemberInfo:(nullable ZIMCommunityMemberInfo *)memberInfo {
    if (memberInfo == nil || [memberInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *memberInfoDic =
        (NSMutableDictionary *)[ZIMPluginConverter mZIMUserInfo:memberInfo];
    //    [memberInfoDic safeSetObject:memberInfo.memberNickname forKey:@"memberNickname"];
    [memberInfoDic safeSetObject:[NSNumber numberWithInt:memberInfo.memberRole]
                          forKey:@"memberRole"];
    [memberInfoDic safeSetObject:memberInfo.userID forKey:@"userID"];
    [memberInfoDic safeSetObject:memberInfo.userName forKey:@"userName"];
    //    [memberInfoDic safeSetObject:memberInfo.memberAvatarUrl ? memberInfo.memberAvatarUrl : @""
    //                          forKey:@"memberAvatarUrl"];
    [memberInfoDic safeSetObject:memberInfo.userAvatarUrl ? memberInfo.userAvatarUrl : @""
                          forKey:@"userAvatarUrl"];
    [memberInfoDic safeSetObject:memberInfo.userExtendedData ? memberInfo.userExtendedData : @""
                          forKey:@"userExtendedData"];
    [memberInfoDic
        safeSetObject:[ZIMPluginConverter mZIMCommunityMemberMuteInfo:memberInfo.muteInfo]
               forKey:@"muteInfo"];
    [memberInfoDic
        safeSetObject:memberInfo.enterInfo
                          ? [ZIMPluginConverter mZIMCommunityMemberEnterInfo:memberInfo.enterInfo]
                          : [NSNull null]
               forKey:@"enterInfo"];
    return memberInfoDic;
}

+ (nullable NSDictionary *)mZIMCommunityMemberSimpleInfo:
    (nullable ZIMCommunityMemberSimpleInfo *)memberInfo {
    if (memberInfo == nil || [memberInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *memberInfoDic =
        (NSMutableDictionary *)[ZIMPluginConverter mZIMUserInfo:memberInfo];

    [memberInfoDic safeSetObject:[NSNumber numberWithInt:memberInfo.memberRole]
                          forKey:@"memberRole"];
    [memberInfoDic safeSetObject:memberInfo.userID forKey:@"userID"];
    [memberInfoDic safeSetObject:memberInfo.userName forKey:@"userName"];
    [memberInfoDic safeSetObject:memberInfo.userAvatarUrl ? memberInfo.userAvatarUrl : @""
                          forKey:@"userAvatarUrl"];
    [memberInfoDic safeSetObject:memberInfo.userExtendedData ? memberInfo.userExtendedData : @""
                          forKey:@"userExtendedData"];

    return memberInfoDic;
}

+ (nullable NSDictionary *)mZIMCommunityMemberStateChangeInfo:
    (nullable ZIMCommunityMemberStateChangeInfo *)changeInfo {
    if (changeInfo == nil || [changeInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *changeInfoDic = [NSMutableDictionary dictionary];
    [changeInfoDic
        safeSetObject:[ZIMPluginConverter mZIMCommunityMemberSimpleInfo:changeInfo.memberInfo]
               forKey:@"memberInfo"];
    [changeInfoDic safeSetObject:@(changeInfo.state) forKey:@"state"];
    [changeInfoDic safeSetObject:@(changeInfo.action) forKey:@"action"];

    return changeInfoDic;
}

+ (nullable NSArray<NSDictionary *> *)mZIMCommunityMemberStateChangeInfoList:
    (nullable NSArray<ZIMCommunityMemberStateChangeInfo *> *)changeInfoList {
    NSMutableArray *infoDicList = [[NSMutableArray alloc] init];
    for (ZIMCommunityMemberStateChangeInfo *info in changeInfoList) {
        [infoDicList addObject:[ZIMPluginConverter mZIMCommunityMemberStateChangeInfo:info]];
    }

    return infoDicList;
}

+ (nullable NSDictionary *)mZIMCommunityMemberInfoUpdateInfo:
    (nullable ZIMCommunityMemberInfoUpdateInfo *)updateInfo {
    if (updateInfo == nil || [updateInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *updateInfoDic = [NSMutableDictionary dictionary];
    [updateInfoDic safeSetObject:[ZIMPluginConverter mZIMCommunityMemberInfo:updateInfo.memberInfo]
                          forKey:@"memberInfo"];

    return updateInfoDic;
}

+ (nullable NSArray<NSDictionary *> *)mZIMCommunityMemberInfoUpdateInfoList:
    (nullable NSArray<ZIMCommunityMemberInfoUpdateInfo *> *)updateInfoList {
    NSMutableArray *infoDicList = [[NSMutableArray alloc] init];
    for (ZIMCommunityMemberInfoUpdateInfo *info in updateInfoList) {
        [infoDicList addObject:[ZIMPluginConverter mZIMCommunityMemberInfoUpdateInfo:info]];
    }

    return infoDicList;
}

/*+ (nullable NSDictionary *)mZIMCommunityMemberListChangedEventResult:
    (nullable ZIMCommunityMemberListChangedEventResult *)result {
    if (result == nil || [result isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *resultMap = [[NSMutableDictionary alloc] init];
    NSMutableArray *basicList = [[NSMutableArray alloc] init];
    for (ZIMCommunityMemberInfo *info in result.memberList) {
        [basicList addObject:[ZIMPluginConverter mZIMCommunityMemberInfo:info]];
    }
    [resultMap setObject:@(result.action) forKey:@"action"];
    [resultMap setObject:basicList forKey:@"memberList"];
    return resultMap;
}*/

+ (nullable NSDictionary *)mZIMCommunityListChangedEventResult:
    (nullable ZIMCommunityListChangedEventResult *)result {
    if (result == nil || [result isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *resultMap = [[NSMutableDictionary alloc] init];
    [resultMap safeSetObject:[ZIMPluginConverter mZIMCommunityChangeInfoList:result.changeInfoList]
                      forKey:@"changeInfoList"];
    return resultMap;
}

// ZIMCommunityApplicationInfo 转换函数
+ (nullable NSDictionary *)mZIMCommunityApplicationInfo:
    (nullable ZIMCommunityApplicationInfo *)applicationInfo {
    if (applicationInfo == nil || [applicationInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *infoMap = [[NSMutableDictionary alloc] init];
    [infoMap safeSetObject:@(applicationInfo.applyID) forKey:@"applyID"];
    [infoMap safeSetObject:@(applicationInfo.type) forKey:@"type"];
    [infoMap safeSetObject:@(applicationInfo.state) forKey:@"state"];
    [infoMap safeSetObject:[ZIMPluginConverter mZIMCommunityInfo:applicationInfo.communityInfo]
                    forKey:@"communityInfo"];
    [infoMap safeSetObject:[ZIMPluginConverter mZIMUserInfo:applicationInfo.applyUser]
                    forKey:@"applyUser"];
    [infoMap safeSetObject:applicationInfo.operatedUserID forKey:@"operatedUserID"];
    [infoMap safeSetObject:applicationInfo.wording forKey:@"wording"];
    [infoMap safeSetObject:@(applicationInfo.createTime) forKey:@"createTime"];
    [infoMap safeSetObject:@(applicationInfo.updateTime) forKey:@"updateTime"];
    return infoMap;
}

+ (nullable NSArray *)mZIMCommunityApplicationInfoList:
    (nullable NSArray<ZIMCommunityApplicationInfo *> *)applicationInfoList {
    if (applicationInfoList == nil || applicationInfoList == NULL ||
        [applicationInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicList = [[NSMutableArray alloc] init];
    for (ZIMCommunityApplicationInfo *applicationInfo in applicationInfoList) {
        NSDictionary *applicationInfoDic =
            [ZIMPluginConverter mZIMCommunityApplicationInfo:applicationInfo];
        [basicList safeAddObject:applicationInfoDic];
    }
    return basicList;
}

+ (nullable NSDictionary *)mZIMCommunityApplicationChangeInfo:
    (nullable ZIMCommunityApplicationChangeInfo *)changeInfo {
    if (changeInfo == nil || [changeInfo isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *changeInfoMap = [[NSMutableDictionary alloc] init];
    [changeInfoMap safeSetObject:@(changeInfo.action) forKey:@"action"];
    [changeInfoMap
        safeSetObject:[ZIMPluginConverter mZIMCommunityApplicationInfo:changeInfo.applicationInfo]
               forKey:@"applicationInfo"];
    return changeInfoMap;
}

+ (nullable NSArray *)mZIMCommunityApplicationChangeInfoList:
    (nullable NSArray<ZIMCommunityApplicationChangeInfo *> *)changeInfoList {
    if (changeInfoList == nil || changeInfoList == NULL || [changeInfoList isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableArray *basicList = [[NSMutableArray alloc] init];
    for (ZIMCommunityApplicationChangeInfo *changeInfo in changeInfoList) {
        NSDictionary *changeInfoDic =
            [ZIMPluginConverter mZIMCommunityApplicationChangeInfo:changeInfo];
        [basicList safeAddObject:changeInfoDic];
    }
    return basicList;
}

+ (nullable ZIMCommunitySelfApplicationListQueryConfig *)
    oZIMCommunitySelfApplicationListQueryConfig:(nullable NSDictionary *)configMap {
    if (configMap == nil || configMap == NULL || [configMap isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunitySelfApplicationListQueryConfig *queryConfig =
        [[ZIMCommunitySelfApplicationListQueryConfig alloc] init];
    queryConfig.nextFlag = [[configMap safeObjectForKey:@"nextFlag"] longLongValue];
    return queryConfig;
}

+ (nullable NSDictionary *)mZIMCommunitySelfApplicationListChangedEventResult:
    (nullable ZIMCommunitySelfApplicationListChangedEventResult *)result {
    if (result == nil || [result isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *resultMap = [[NSMutableDictionary alloc] init];
    [resultMap safeSetObject:[ZIMPluginConverter
                                 mZIMCommunityApplicationChangeInfoList:result.changeInfoList]
                      forKey:@"changeInfoList"];
    return resultMap;
}

+ (nullable NSDictionary *)mZIMCommunityApplicationListChangedEventResult:
    (nullable ZIMCommunityApplicationListChangedEventResult *)result {
    if (result == nil || [result isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *resultMap = [[NSMutableDictionary alloc] init];
    [resultMap safeSetObject:result.communityID forKey:@"communityID"];
    [resultMap safeSetObject:[ZIMPluginConverter
                                 mZIMCommunityApplicationChangeInfoList:result.changeInfoList]
                      forKey:@"changeInfoList"];
    return resultMap;
}

+ (nullable NSDictionary *)mZIMCommunityInfoUpdatedEventResult:
    (nullable ZIMCommunityInfoUpdatedEventResult *)result {
    if (result == nil || [result isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *resultMap = [[NSMutableDictionary alloc] init];
    [resultMap
        safeSetObject:[ZIMPluginConverter mZIMCommunityFullInfoUpdateInfoList:result.updateInfoList]
               forKey:@"updateInfoList"];
    return resultMap;
}

+ (nullable NSDictionary *)mZIMCommunityMemberStateChangedEventResult:
    (nullable ZIMCommunityMemberStateChangedEventResult *)result {
    if (result == nil || [result isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *resultMap = [[NSMutableDictionary alloc] init];
    [resultMap safeSetObject:[ZIMPluginConverter
                                 mZIMCommunityMemberStateChangeInfoList:result.changeInfoList]
                      forKey:@"changeInfoList"];
    [resultMap safeSetObject:result.communityID forKey:@"communityID"];
    return resultMap;
}

+ (nullable NSDictionary *)mZIMCommunityMemberInfoUpdatedEventResult:
    (nullable ZIMCommunityMemberInfoUpdatedEventResult *)result {
    if (result == nil || [result isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *resultMap = [[NSMutableDictionary alloc] init];
    [resultMap
        setObject:[ZIMPluginConverter mZIMCommunityMemberInfoUpdateInfoList:result.updateInfoList]
           forKey:@"updateInfoList"];
    [resultMap setObject:result.communityID forKey:@"communityID"];
    return resultMap;
}

+ (nullable NSDictionary *)mZIMCommunityChannelListChangedEventResult:
    (nullable ZIMCommunityChannelListChangedEventResult *)result {
    if (result == nil || [result isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableDictionary *resultMap = [[NSMutableDictionary alloc] init];
    [resultMap safeSetObject:result.communityID forKey:@"communityID"];
    [resultMap
        setObject:[ZIMPluginConverter mZIMCommunityChannelChangeInfoList:result.changeInfoList]
           forKey:@"changeInfoList"];
    return resultMap;
}

+ (nullable NSDictionary *)mZIMCommunityChannelInfoUpdatedEventResult:
    (nullable ZIMCommunityChannelInfoUpdatedEventResult *)result {
    if (result == nil || [result isEqual:[NSNull null]]) {
        return nil;
    }

    NSMutableDictionary *resultMap = [[NSMutableDictionary alloc] init];
    [resultMap safeSetObject:result.communityID forKey:@"communityID"];
    [resultMap setObject:[ZIMPluginConverter
                             mZIMCommunityChannelFullInfoUpdateInfoList:result.updateInfoList]
                  forKey:@"updateInfoList"];
    return resultMap;
}

+ (nullable ZIMCommunityMemberListQueryConfig *)oZIMCommunityMemberListQueryConfig:
    (nullable NSDictionary *)map {
    if (map == nil || [map isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityMemberListQueryConfig *config = [[ZIMCommunityMemberListQueryConfig alloc] init];
    config.channelID = [map objectForKey:@"channelID"];
    config.isMutedMember = [[map objectForKey:@"isMutedMember"] boolValue];
    config.nextFlag = [[map safeObjectForKey:@"nextFlag"] longLongValue];
    return config;
}

+ (nullable ZIMCommunityMemberMuteConfig *)oZIMCommunityMemberMuteConfig:
    (nullable NSDictionary *)map {
    if (map == nil || [map isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityMemberMuteConfig *config = [[ZIMCommunityMemberMuteConfig alloc] init];
    config.channelID = [map objectForKey:@"channelID"];
    config.duration = [[map objectForKey:@"duration"] intValue];
    return config;
}

+ (nullable ZIMCommunityChannelMuteConfig *)oZIMCommunityChannelMuteConfig:
    (nullable NSDictionary *)map {
    if (map == nil || [map isEqual:[NSNull null]]) {
        return nil;
    }
    ZIMCommunityChannelMuteConfig *config = [[ZIMCommunityChannelMuteConfig alloc] init];
    config.mode = (ZIMCommunityChannelMuteMode)[[map objectForKey:@"mode"] intValue];
    config.roles = [map objectForKey:@"roles"];
    config.duration = [[map objectForKey:@"duration"] intValue];
    return config;
}

+ (nullable NSDictionary *)mZIMMessageReceivedEventResult:
    (nullable ZIMMessageReceivedEventResult *)result {
    if (result == nil || [result isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *resultMap = [[NSMutableDictionary alloc] init];
    [resultMap safeSetObject:[ZIMPluginConverter mZIMMessageList:result.messageList]
                      forKey:@"messageList"];
    [resultMap safeSetObject:[ZIMPluginConverter mZIMMessageReceivedInfo:result.receivedInfo]
                      forKey:@"receivedInfo"];
    return resultMap;
}

+ (nullable NSDictionary *)mZIMMessageReactionsChangedEventResult:
    (nullable ZIMMessageReactionsChangedEventResult *)result {
    if (result == nil || [result isEqual:[NSNull null]]) {
        return nil;
    }
    NSMutableDictionary *resultDic = [[NSMutableDictionary alloc] init];
    [resultDic safeSetObject:[ZIMPluginConverter mZIMMessageReactionList:result.reactions]
                      forKey:@"reactions"];
    [resultDic
        safeSetObject:[ZIMPluginConverter mZIMMessageReactionChangeInfoList:result.changeInfoList]
               forKey:@"changeInfoList"];

    return resultDic;
}

@end
