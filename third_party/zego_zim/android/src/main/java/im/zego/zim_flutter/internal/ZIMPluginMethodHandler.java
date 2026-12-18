package im.zego.zim_flutter.internal;

import android.app.Application;
import android.util.Log;
//import javax.xml.transform.Result;
import im.zego.zim.ZIM;
import im.zego.zim.callback.*;
import im.zego.zim.entity.*;
import im.zego.zim.enums.*;
import im.zego.zim.event.*;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel.Result;
import java.lang.*;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Objects;
@SuppressWarnings({"unused", "deprecation"})

public class ZIMPluginMethodHandler {
    private static final HashMap<String, ZIM> engineMap = new HashMap<>();
    public static void getVersion(MethodCall call, Result result) {
        result.success(ZIM.getVersion());
    }

    public static void writeLog(MethodCall call, Result result) {
        String log = call.argument("logString");
        LogWriter.writeLog(log);
    }

    public static void create(MethodCall call, Result result,
                              FlutterPlugin.FlutterPluginBinding binding,
                              ZIMPluginEventHandler eventHandler) {

        ZIM oldZIM = ZIM.getInstance();
        if (oldZIM != null) {
            oldZIM.destroy();
        }

        String handle = call.argument("handle");
        Application application = (Application)binding.getApplicationContext();

        ZIM.setAdvancedConfig("zim_cross_platform", "flutter");
        ZIMAppConfig appConfig =
            ZIMPluginConverter.oZIMAppConfig(Objects.requireNonNull(call.argument("config")));
        ZIM zim = ZIM.create(appConfig, application);
        if (zim != null) {
            engineMap.put(handle, zim);
            ZIMPluginEventHandler.engineMapForCallback.put(zim, handle);
            zim.setEventHandler(eventHandler);
        }

        result.success(null);
    }

    public static void destroy(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim != null) {
            zim.destroy();
            engineMap.remove(handle);
            ZIMPluginEventHandler.engineMapForCallback.remove(zim);
        }

        result.success(null);
    }

    public static void setLogConfig(MethodCall call, Result result) {
        ZIMLogConfig zimLogConfig = new ZIMLogConfig();
        zimLogConfig.logPath = call.argument("logPath");
        zimLogConfig.logSize = ZIMPluginCommonTools.safeGetLongValue(call.argument("logSize"));
        ZIM.setLogConfig(zimLogConfig);
        result.success(null);
    }

    public static void setCacheConfig(MethodCall call, Result result) {
        ZIMCacheConfig zimCacheConfig = new ZIMCacheConfig();
        zimCacheConfig.cachePath = call.argument("cachePath");

        ZIM.setCacheConfig(zimCacheConfig);
        result.success(null);
    }

    public static void setAdvancedConfig(MethodCall call, Result result) {
        String key = call.argument("key");
        String value = call.argument("value");

        ZIM.setAdvancedConfig(key, value);
        result.success(null);
    }

    public static void setGeofencingConfig(MethodCall call, Result result) {
        ArrayList<Integer> areaList = call.argument("areaList");
        ZIMGeofencingType type = ZIMGeofencingType.getZIMGeofencingType(call.argument("type"));
        boolean ret = ZIM.setGeofencingConfig(areaList, type);
        result.success(ret);
    }

    public static void login(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        String userID = call.argument("userID");
        ZIMLoginConfig loginConfig = ZIMPluginConverter.oZIMLoginConfig(call.argument("config"));

        zim.login(userID, loginConfig, new ZIMLoggedInCallback() {
            @Override
            public void onLoggedIn(ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    result.success(null);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void uploadLog(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        zim.uploadLog(new ZIMLogUploadedCallback() {
            @Override
            public void onLogUploaded(ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    result.success(null);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void logout(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        zim.logout();
        result.success(null);
    }

    public static void renewToken(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String token = call.argument("token");
        zim.renewToken(token, new ZIMTokenRenewedCallback() {
            @Override
            public void onTokenRenewed(String token, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("token", token);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void callExperimentalAPI(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String params = call.argument("params");
        zim.callExperimentalAPI(params, new ZIMExperimentalAPICalledCallback() {
            @Override
            public void onExperimentalAPICalled(String cb_result, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    result.success(cb_result);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void querySelfUserInfo(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        zim.querySelfUserInfo(new ZIMSelfUserInfoQueriedCallback() {
            @Override
            public void onSelfUserInfoQueried(ZIMSelfUserInfo selfUserInfo, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("selfUserInfo",
                                  ZIMPluginConverter.mZIMSelfUserInfo(selfUserInfo));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryUsersInfo(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> userIDs = call.argument("userIDs");
        ZIMUsersInfoQueryConfig config = ZIMPluginConverter.oZIMUsersInfoQueryConfig(
            Objects.requireNonNull(call.argument("config")));

        zim.queryUsersInfo(userIDs, config, new ZIMUsersInfoQueriedCallback() {
            @Override
            public void onUsersInfoQueried(ArrayList<ZIMUserFullInfo> userList,
                                           ArrayList<ZIMErrorUserInfo> errorUserList,
                                           ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("userList", ZIMPluginConverter.mZIMUserFullInfoList(userList));
                    resultMap.put("errorUserList",
                                  ZIMPluginConverter.mZIMErrorUserInfoList(errorUserList));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateUserName(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String userName = call.argument("userName");
        zim.updateUserName(userName, new ZIMUserNameUpdatedCallback() {
            @Override
            public void onUserNameUpdated(String userName, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("userName", userName);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateUserAvatarUrl(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String userAvatarUrl = call.argument("userAvatarUrl");
        zim.updateUserAvatarUrl(userAvatarUrl, new ZIMUserAvatarUrlUpdatedCallback() {
            @Override
            public void onUserAvatarUrlUpdated(String userAvatarUrl, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("userAvatarUrl", userAvatarUrl);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateUserExtendedData(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String extendedData = call.argument("extendedData");
        zim.updateUserExtendedData(extendedData, new ZIMUserExtendedDataUpdatedCallback() {
            @Override
            public void onUserExtendedDataUpdated(String extendedData, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("extendedData", extendedData);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateUserOfflinePushRule(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ZIMUserOfflinePushRule offlinePushRule = ZIMPluginConverter.oZIMUserOfflinePushRule(
            Objects.requireNonNull(call.argument("offlinePushRule")));
        zim.updateUserOfflinePushRule(offlinePushRule, new ZIMUserOfflinePushRuleUpdatedCallback() {
            @Override
            public void onUserOfflinePushRuleUpdated(ZIMUserOfflinePushRule offlinePushRule,
                                                     ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("offlinePushRule",
                                  ZIMPluginConverter.mZIMUserOfflinePushRule(offlinePushRule));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateUserCustomStatus(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        String customStatus = call.argument("customStatus");
        ZIMUserCustomStatusUpdateConfig config =
            ZIMPluginConverter.oZIMUserCustomStatusUpdateConfig(call.argument("config"));
        zim.updateUserCustomStatus(customStatus, config, new ZIMUserCustomStatusUpdatedCallback() {
            @Override
            public void onUserCustomStatusUpdated(String customStatus, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("customStatus", customStatus);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateUserBadge(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        int badge = (int)call.argument("badge");
        zim.updateUserBadge(badge, new ZIMUserBadgeUpdatedCallback() {
            @Override
            public void onUserBadgeUpdated(ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    result.success(null);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryUsersStatus(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ArrayList<String> userIDs = call.argument("userIDs");
        zim.queryUsersStatus(userIDs, new ZIMUsersStatusQueriedCallback() {
            @Override
            public void onUsersStatusQueried(ArrayList<ZIMUserStatus> userStatusList,
                                             ArrayList<ZIMErrorUserInfo> errorUserList,
                                             ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("userStatusList",
                                  ZIMPluginConverter.mZIMUserStatusList(userStatusList));
                    resultMap.put("errorUserList",
                                  ZIMPluginConverter.mZIMErrorUserInfoList(errorUserList));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void subscribeUsersStatus(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ArrayList<String> userIDs = call.argument("userIDs");
        ZIMUserStatusSubscribeConfig config =
            ZIMPluginConverter.oZIMUserStatusSubscribeConfig(call.argument("config"));
        zim.subscribeUsersStatus(userIDs, config, new ZIMUsersStatusSubscribedCallback() {
            @Override
            public void onUsersStatusSubscribed(ArrayList<ZIMErrorUserInfo> errorUserList,
                                                ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("errorUserList",
                                  ZIMPluginConverter.mZIMErrorUserInfoList(errorUserList));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void unsubscribeUsersStatus(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ArrayList<String> userIDs = call.argument("userIDs");
        zim.unsubscribeUsersStatus(userIDs, new ZIMUsersStatusUnsubscribedCallback() {
            @Override
            public void onUsersStatusUnsubscribed(ArrayList<ZIMErrorUserInfo> errorUserList,
                                                  ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("errorUserList",
                                  ZIMPluginConverter.mZIMErrorUserInfoList(errorUserList));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void querySubscribedUserStatusList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ZIMSubscribedUserStatusQueryConfig config =
            ZIMPluginConverter.oZIMSubscribedUserStatusQueryConfig(call.argument("config"));
        zim.querySubscribedUserStatusList(config, new ZIMSubscribedUserStatusListQueriedCallback() {
            @Override
            public void onSubscribedUserStatusListQueried(
                ArrayList<ZIMUserStatusSubscription> userStatusSubscriptionList,
                ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("userStatusSubscriptionList",
                                  ZIMPluginConverter.mZIMUserStatusSubscriptionList(
                                      userStatusSubscriptionList));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryConversationList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        HashMap<String, Object> configMap = Objects.requireNonNull((call.argument("config")));
        ZIMConversationQueryConfig config =
            ZIMPluginConverter.oZIMConversationQueryConfig(configMap);
        HashMap<String, Object> optionMap =
            ZIMPluginCommonTools.safeGetHashMap(call.argument("option"));
        if (optionMap == null) {
            zim.queryConversationList(config, new ZIMConversationListQueriedCallback() {
                @Override
                public void onConversationListQueried(ArrayList<ZIMConversation> conversationList,
                                                      ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        ArrayList<HashMap<String, Object>> basicConversationList =
                            ZIMPluginConverter.mZIMConversationList(conversationList);
                        resultMap.put("conversationList", basicConversationList);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
        } else {
            ZIMConversationFilterOption option =
                ZIMPluginConverter.oZIMConversationFilterOption(optionMap);
            zim.queryConversationList(config, option, new ZIMConversationListQueriedCallback() {
                @Override
                public void onConversationListQueried(ArrayList<ZIMConversation> conversationList,
                                                      ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        ArrayList<HashMap<String, Object>> basicConversationList =
                            ZIMPluginConverter.mZIMConversationList(conversationList);
                        resultMap.put("conversationList", basicConversationList);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
        }
    }

    public static void queryConversation(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String conversationID = call.argument("conversationID");
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        zim.queryConversation(
            conversationID, conversationType, new ZIMConversationQueriedCallback() {
                @Override
                public void onConversationQueried(ZIMConversation conversation,
                                                  ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("conversation",
                                      ZIMPluginConverter.mZIMConversation(conversation));
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryConversations(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<ZIMConversationBaseInfo> conversationInfos =
            ZIMPluginConverter.oZIMConversationBaseInfoList(
                Objects.requireNonNull(call.argument("conversationInfos")));
        zim.queryConversations(conversationInfos, new ZIMConversationsQueriedCallback() {
            @Override
            public void onConversationsQueried(
                ArrayList<ZIMConversation> conversations,
                ArrayList<ZIMConversationBaseInfo> errorConversationInfos, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("conversations",
                                  ZIMPluginConverter.mZIMConversationList(conversations));
                    resultMap.put(
                        "errorConversationInfos",
                        ZIMPluginConverter.mZIMConversationBaseInfoList(errorConversationInfos));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryConversationPinnedList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        HashMap<String, Object> configMap = Objects.requireNonNull((call.argument("config")));
        ZIMConversationQueryConfig config =
            ZIMPluginConverter.oZIMConversationQueryConfig(configMap);

        zim.queryConversationPinnedList(config, new ZIMConversationPinnedListQueriedCallback() {
            @Override
            public void onConversationPinnedListQueried(ArrayList<ZIMConversation> conversationList,
                                                        ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    ArrayList<HashMap<String, Object>> basicConversationList =
                        ZIMPluginConverter.mZIMConversationList(conversationList);
                    resultMap.put("conversationList", basicConversationList);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryConversationTotalUnreadMessageCount(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        HashMap<String, Object> configMap = Objects.requireNonNull((call.argument("config")));
        ZIMConversationTotalUnreadMessageCountQueryConfig config =
            ZIMPluginConverter.oZIMConversationTotalUnreadMessageCountQueryConfig(configMap);

        zim.queryConversationTotalUnreadMessageCount(
            config, new ZIMConversationTotalUnreadMessageCountQueriedCallback() {
                @Override
                public void onConversationTotalUnreadMessageCountQueried(int unreadCount,
                                                                         ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        Integer itg_unread = unreadCount;
                        resultMap.put("unreadMessageCount", itg_unread);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void updateConversationPinnedState(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        boolean isPinned = call.argument("isPinned");
        String conversationID = call.argument("conversationID");
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));

        zim.updateConversationPinnedState(
            isPinned, conversationID, conversationType,
            new ZIMConversationPinnedStateUpdatedCallback() {
                @Override
                public void onConversationPinnedStateUpdated(String conversationID,
                                                             ZIMConversationType conversationType,
                                                             ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("conversationID", conversationID);
                        resultMap.put("conversationType", conversationType.value());
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void deleteConversation(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String conversationID = call.argument("conversationID");
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        ZIMConversationDeleteConfig config = ZIMPluginConverter.oZIMConversationDeleteConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.deleteConversation(
            conversationID, conversationType, config, new ZIMConversationDeletedCallback() {
                @Override
                public void onConversationDeleted(String conversationID,
                                                  ZIMConversationType conversationType,
                                                  ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("conversationID", conversationID);
                        resultMap.put("conversationType", conversationType.value());
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void deleteAllConversations(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMConversationDeleteConfig config = ZIMPluginConverter.oZIMConversationDeleteConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.deleteAllConversations(config, new ZIMConversationsAllDeletedCallback() {
            @Override
            public void onConversationsAllDeleted(ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    result.success(null);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void clearConversationUnreadMessageCount(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String conversationID = call.argument("conversationID");
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        zim.clearConversationUnreadMessageCount(
            conversationID, conversationType,
            new ZIMConversationUnreadMessageCountClearedCallback() {
                @Override
                public void onConversationUnreadMessageCountCleared(
                    String conversationID, ZIMConversationType conversationType,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("conversationID", conversationID);
                        resultMap.put("conversationType", conversationType.value());
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void clearConversationTotalUnreadMessageCount(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        zim.clearConversationTotalUnreadMessageCount(
            new ZIMConversationTotalUnreadMessageCountClearedCallback() {
                @Override
                public void onConversationTotalUnreadMessageCountCleared(ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        result.success(null);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void setConversationNotificationStatus(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMConversationNotificationStatus status =
            ZIMConversationNotificationStatus.getZIMConversationNotificationStatus(
                ZIMPluginCommonTools.safeGetIntValue(call.argument("status")));
        String conversationID = call.argument("conversationID");
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        zim.setConversationNotificationStatus(
            status, conversationID, conversationType,
            new ZIMConversationNotificationStatusSetCallback() {
                @Override
                public void onConversationNotificationStatusSet(
                    String conversationID, ZIMConversationType conversationType,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("conversationID", conversationID);
                        resultMap.put("conversationType", conversationType.value());
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void sendConversationMessageReceiptRead(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        String conversationID = Objects.requireNonNull(call.argument("conversationID"));
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        zim.sendConversationMessageReceiptRead(
            conversationID, conversationType, new ZIMConversationMessageReceiptReadSentCallback() {
                @Override
                public void onConversationMessageReceiptReadSent(
                    String conversationID, ZIMConversationType conversationType,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("conversationID", conversationID);
                        resultMap.put("conversationType", conversationType.value());
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void setConversationDraft(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        String draft = Objects.requireNonNull(call.argument("draft"));
        String conversationID = Objects.requireNonNull(call.argument("conversationID"));
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        zim.setConversationDraft(
            draft, conversationID, conversationType, new ZIMConversationDraftSetCallback() {
                @Override
                public void onConversationDraftSet(String conversationID,
                                                   ZIMConversationType conversationType,
                                                   ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("conversationID", conversationID);
                        resultMap.put("conversationType", conversationType.value());
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void setConversationMark(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        Integer markType = ZIMPluginCommonTools.safeGetIntValue(call.argument("markType"));
        boolean enable = call.argument("enable");
        ArrayList<ZIMConversationBaseInfo> convList =
            ZIMPluginConverter.oZIMConversationBaseInfoList(
                Objects.requireNonNull(call.argument("infos")));
        zim.setConversationMark(markType, enable, convList, new ZIMConversationMarkSetCallback() {
            @Override
            public void onConversationMarkSet(ArrayList<ZIMConversationBaseInfo> failedInfos,
                                              ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    ArrayList<HashMap<String, Object>> basicConversationList =
                        ZIMPluginConverter.mZIMConversationBaseInfoList(failedInfos);
                    resultMap.put("failedConversationInfos", basicConversationList);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void setConversationExtendedData(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ArrayList<ZIMConversationExtendedData> extendedDataList =
            ZIMPluginConverter.oZIMConversationExtendedDataList(
                Objects.requireNonNull(call.argument("infos")));
        zim.setConversationExtendedData(
            extendedDataList, new ZIMConversationExtendedDataSetCallback() {
                @Override
                public void onConversationExtendedDataSet(
                    ArrayList<ZIMConversationBaseInfo> failedInfos, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("failedConversationInfos",
                                      ZIMPluginConverter.mZIMConversationBaseInfoList(failedInfos));
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void setConversationMessageDestructDuration(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        int duration = ZIMPluginCommonTools.safeGetIntValue(call.argument("duration"));
        String conversationID = Objects.requireNonNull(call.argument("conversationID"));
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        zim.setConversationMessageDestructDuration(
            duration, conversationID, conversationType,
            new ZIMConversationMessageDestructDurationSetCallback() {
                @Override
                public void onConversationMessageDestructDurationSet(
                    String conversationID, ZIMConversationType conversationType,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("conversationID", conversationID);
                        resultMap.put("conversationType", conversationType.value());
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void sendMessageReceiptsRead(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        String conversationID = Objects.requireNonNull(call.argument("conversationID"));
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        ArrayList<ZIMMessage> messageList = ZIMPluginConverter.oZIMMessageList(
            Objects.requireNonNull(call.argument("messageList")));
        zim.sendMessageReceiptsRead(
            messageList, conversationID, conversationType,
            new ZIMMessageReceiptsReadSentCallback() {
                @Override
                public void onMessageReceiptsReadSent(
                    String conversationID, ZIMConversationType conversationType,
                    ArrayList<Long> errorMessageIDs, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("conversationID", conversationID);
                        resultMap.put("conversationType", conversationType.value());
                        resultMap.put("errorMessageIDs", errorMessageIDs);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryMessageReceiptsInfo(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        String conversationID = Objects.requireNonNull(call.argument("conversationID"));
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        ArrayList<ZIMMessage> messageList = ZIMPluginConverter.oZIMMessageList(
            Objects.requireNonNull(call.argument("messageList")));
        zim.queryMessageReceiptsInfo(
            messageList, conversationID, conversationType,
            new ZIMMessageReceiptsInfoQueriedCallback() {
                @Override
                public void onMessageReceiptsInfoQueried(ArrayList<ZIMMessageReceiptInfo> infos,
                                                         ArrayList<Long> errorMessageIDs,
                                                         ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        ArrayList<HashMap<String, Object>> infosModel = new ArrayList<>();
                        for (ZIMMessageReceiptInfo info : infos) {
                            infosModel.add(ZIMPluginConverter.mZIMMessageReceiptInfo(info));
                        }
                        resultMap.put("infos", infosModel);
                        resultMap.put("errorMessageIDs", errorMessageIDs);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryGroupMessageReceiptReadMemberList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ZIMMessage message = ZIMPluginConverter.oZIMMessage(call.argument("message"));
        String groupID = call.argument("groupID");
        ZIMGroupMessageReceiptMemberQueryConfig config =
            ZIMPluginConverter.oZIMGroupMessageReceiptMemberQueryConfig(
                Objects.requireNonNull(call.argument("config")));
        zim.queryGroupMessageReceiptReadMemberList(
            message, groupID, config, new ZIMGroupMessageReceiptMemberListQueriedCallback() {
                @Override
                public void onGroupMessageReceiptMemberListQueried(
                    String groupID, ArrayList<ZIMGroupMemberInfo> userList, int nextFlag,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("userList",
                                      ZIMPluginConverter.mZIMGroupMemberInfoList(userList));
                        resultMap.put("nextFlag", nextFlag);
                        resultMap.put("groupID", groupID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryGroupMessageReceiptUnreadMemberList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ZIMMessage message = ZIMPluginConverter.oZIMMessage(call.argument("message"));
        String groupID = call.argument("groupID");
        ZIMGroupMessageReceiptMemberQueryConfig config =
            ZIMPluginConverter.oZIMGroupMessageReceiptMemberQueryConfig(
                Objects.requireNonNull(call.argument("config")));
        zim.queryGroupMessageReceiptUnreadMemberList(
            message, groupID, config, new ZIMGroupMessageReceiptMemberListQueriedCallback() {
                @Override
                public void onGroupMessageReceiptMemberListQueried(
                    String groupID, ArrayList<ZIMGroupMemberInfo> userList, int nextFlag,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("userList",
                                      ZIMPluginConverter.mZIMGroupMemberInfoList(userList));
                        resultMap.put("nextFlag", nextFlag);
                        resultMap.put("groupID", groupID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryGroupMessageReceiptMemberList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ZIMMessage message = ZIMPluginConverter.oZIMMessage(call.argument("message"));
        String groupID = call.argument("groupID");
        int count = ZIMPluginCommonTools.safeGetIntValue(call.argument("count"));
        ZIMGroupMessageReceiptMemberListQueryConfig config =
            ZIMPluginConverter.oZIMGroupMessageReceiptMemberListQueryConfig(
                Objects.requireNonNull(call.argument("config")));
        zim.queryGroupMessageReceiptMemberList(
            message, groupID, count, config, new ZIMGroupMessageReceiptMemberListQueriedCallback() {
                @Override
                public void onGroupMessageReceiptMemberListQueried(
                    String groupID, ArrayList<ZIMGroupMemberInfo> userList, int nextFlag,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("userList",
                                      ZIMPluginConverter.mZIMGroupMemberInfoList(userList));
                        resultMap.put("nextFlag", nextFlag);
                        resultMap.put("groupID", groupID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void revokeMessage(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ZIMMessage message = ZIMPluginConverter.oZIMMessage(call.argument("message"));
        ZIMMessageRevokeConfig revokeConfig = ZIMPluginConverter.oZIMMessageRevokeConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.revokeMessage(message, revokeConfig, new ZIMMessageRevokedCallback() {
            @Override
            public void onMessageRevoked(ZIMMessage message, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("message", ZIMPluginConverter.mZIMMessage(message));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void downloadMediaFile(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMMessage mediaMessage =
            ZIMPluginConverter.oZIMMessage(Objects.requireNonNull(call.argument("message")));
        ZIMMediaFileType fileType = ZIMMediaFileType.getZIMMediaFileType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("fileType")));
        Integer progressID = call.argument("progressID");
        ZIMMediaDownloadConfig config = ZIMPluginConverter.oZIMMediaDownloadConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.downloadMediaFile(mediaMessage, fileType, config, new ZIMMediaDownloadedCallback() {
            @Override
            public void onMediaDownloaded(ZIMMessage message, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> messageMap = ZIMPluginConverter.mZIMMessage(message);
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("message", messageMap);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }

            @Override
            public void onMediaDownloadingProgress(ZIMMessage message, long currentFileSize,
                                                   long totalFileSize) {
                if (ZIMPluginEventHandler.mysink == null) {
                    return;
                }
                HashMap<String, Object> messageMap = ZIMPluginConverter.mZIMMessage(message);
                HashMap<String, Object> resultMap = new HashMap<>();
                resultMap.put("handle", handle);
                resultMap.put("method", "downloadMediaFileProgress");
                resultMap.put("progressID", progressID);
                resultMap.put("message", messageMap);
                resultMap.put("currentFileSize", currentFileSize);
                resultMap.put("totalFileSize", totalFileSize);
                ZIMPluginEventHandler.mysink.success(resultMap);
            }
        });
    }

    public static void sendMessage(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ZIMMessage message = (ZIMMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("message")));
        String toConversationID = Objects.requireNonNull(call.argument("toConversationID"));
        Integer messageAttachedCallbackID = call.argument("messageAttachedCallbackID");
        Integer mediaUploadingCallbackID = call.argument("mediaUploadingCallbackID");
        Integer multipleMediaUploadingCallbackID =
            call.argument("multipleMediaUploadingCallbackID");
        Integer messageID = Objects.requireNonNull(call.argument("messageID"));
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        ZIMMessageSendConfig config = ZIMPluginConverter.oZIMMessageSendConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.sendMessage(
            message, toConversationID, conversationType, config, new ZIMMessageSentFullCallback() {
                @Override
                public void onMessageAttached(ZIMMessage message) {
                    if (messageAttachedCallbackID == null) {
                        return;
                    }
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> messageModel = ZIMPluginConverter.mZIMMessage(message);
                    resultMap.put("handle", handle);
                    resultMap.put("message", messageModel);
                    resultMap.put("method", "onMessageAttached");
                    resultMap.put("messageID", messageID);
                    resultMap.put("messageAttachedCallbackID", messageAttachedCallbackID);
                    ZIMPluginEventHandler.mysink.success(resultMap);
                }

                @Override
                public void onMediaUploadingProgress(ZIMMediaMessage message, long currentFileSize,
                                                     long totalFileSize) {
                    if (mediaUploadingCallbackID == null) {
                        return;
                    }
                    HashMap<String, Object> messageMap = ZIMPluginConverter.mZIMMessage(message);
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("handle", handle);
                    resultMap.put("method", "uploadMediaProgress");
                    resultMap.put("mediaUploadingCallbackID", mediaUploadingCallbackID);
                    resultMap.put("messageID", messageID);
                    resultMap.put("message", messageMap);
                    resultMap.put("currentFileSize", currentFileSize);
                    resultMap.put("totalFileSize", totalFileSize);
                    ZIMPluginEventHandler.mysink.success(resultMap);
                }

                @Override
                public void onMultipleMediaUploadingProgress(
                    ZIMMultipleMessage message, long currentFileSize, long totalFileSize,
                    int messageInfoIndex, long currentIndexFileSize, long totalIndexFileSize) {
                    if (multipleMediaUploadingCallbackID == null) {
                        return;
                    }
                    HashMap<String, Object> messageMap = ZIMPluginConverter.mZIMMessage(message);
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("handle", handle);
                    resultMap.put("method", "multipleUploadMediaProgress");
                    resultMap.put("multipleMediaUploadingCallbackID",
                                  multipleMediaUploadingCallbackID);
                    resultMap.put("messageID", messageID);
                    resultMap.put("message", messageMap);
                    resultMap.put("currentFileSize", currentFileSize);
                    resultMap.put("totalFileSize", totalFileSize);
                    resultMap.put("messageInfoIndex", messageInfoIndex);
                    resultMap.put("currentIndexFileSize", currentIndexFileSize);
                    resultMap.put("totalIndexFileSize", totalIndexFileSize);
                    ZIMPluginEventHandler.mysink.success(resultMap);
                }

                @Override
                public void onMessageSent(ZIMMessage message, ZIMError errorInfo) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> messageMap = ZIMPluginConverter.mZIMMessage(message);
                    resultMap.put("message", messageMap);
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     resultMap);
                    }
                }
            });
    }

    public static void insertMessageToLocalDB(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ZIMMessage message = (ZIMMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("message")));
        String conversationID = Objects.requireNonNull(call.argument("conversationID"));
        Integer messageID = Objects.requireNonNull(call.argument("messageID"));
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        String senderUserID = Objects.requireNonNull(call.argument("senderUserID"));
        zim.insertMessageToLocalDB(
            message, conversationID, conversationType, senderUserID,
            new ZIMMessageInsertedCallback() {
                @Override
                public void onMessageInserted(ZIMMessage message, ZIMError errorInfo) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> messageModel = ZIMPluginConverter.mZIMMessage(message);
                    resultMap.put("message", messageModel);
                    resultMap.put("messageID", messageID);
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     resultMap);
                    }
                }
            });
    }

    public static void updateMessageLocalExtendedData(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ZIMMessage message = (ZIMMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("message")));
        String localExtendedData = Objects.requireNonNull(call.argument("localExtendedData"));
        zim.updateMessageLocalExtendedData(
            localExtendedData, message, new ZIMMessageLocalExtendedDataUpdatedCallback() {
                @Override
                public void onMessageLocalExtendedDataUpdated(ZIMMessage message,
                                                              ZIMError errorInfo) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> messageModel = ZIMPluginConverter.mZIMMessage(message);
                    resultMap.put("message", messageModel);
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     resultMap);
                    }
                }
            });
    }

    public static void replyMessage(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMMessage message = (ZIMMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("message")));
        ZIMMessage toOriginalMessage = (ZIMMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("toOriginalMessage")));
        ZIMMessageSendConfig config = ZIMPluginConverter.oZIMMessageSendConfig(
            Objects.requireNonNull(call.argument("config")));
        Integer messageID = call.argument("messageID");
        Integer messageAttachedCallbackID = call.argument("messageAttachedCallbackID");
        Integer mediaUploadingCallbackID = call.argument("mediaUploadingCallbackID");
        Integer multipleMediaUploadingCallbackID =
            call.argument("multipleMediaUploadingCallbackID");

        zim.replyMessage(message, toOriginalMessage, config, new ZIMMessageSentFullCallback() {
            @Override
            public void onMessageAttached(ZIMMessage message) {
                if (messageAttachedCallbackID == null) {
                    return;
                }
                HashMap<String, Object> resultMap = new HashMap<>();
                HashMap<String, Object> messageModel = ZIMPluginConverter.mZIMMessage(message);
                resultMap.put("handle", handle);
                resultMap.put("message", messageModel);
                resultMap.put("method", "onMessageAttached");
                resultMap.put("messageID", messageID);
                resultMap.put("messageAttachedCallbackID", messageAttachedCallbackID);
                ZIMPluginEventHandler.mysink.success(resultMap);
            }

            @Override
            public void onMediaUploadingProgress(ZIMMediaMessage message, long currentFileSize,
                                                 long totalFileSize) {
                if (mediaUploadingCallbackID == null) {
                    return;
                }
                HashMap<String, Object> messageMap = ZIMPluginConverter.mZIMMessage(message);
                HashMap<String, Object> resultMap = new HashMap<>();
                resultMap.put("handle", handle);
                resultMap.put("method", "uploadMediaProgress");
                resultMap.put("mediaUploadingCallbackID", mediaUploadingCallbackID);
                resultMap.put("messageID", messageID);
                resultMap.put("message", messageMap);
                resultMap.put("currentFileSize", currentFileSize);
                resultMap.put("totalFileSize", totalFileSize);
                ZIMPluginEventHandler.mysink.success(resultMap);
            }

            @Override
            public void onMultipleMediaUploadingProgress(
                ZIMMultipleMessage message, long currentFileSize, long totalFileSize,
                int messageInfoIndex, long currentIndexFileSize, long totalIndexFileSize) {
                if (multipleMediaUploadingCallbackID == null) {
                    return;
                }
                HashMap<String, Object> messageMap = ZIMPluginConverter.mZIMMessage(message);
                HashMap<String, Object> resultMap = new HashMap<>();
                resultMap.put("handle", handle);
                resultMap.put("method", "multipleUploadMediaProgress");
                resultMap.put("multipleMediaUploadingCallbackID", multipleMediaUploadingCallbackID);
                resultMap.put("messageID", messageID);
                resultMap.put("message", messageMap);
                resultMap.put("currentFileSize", currentFileSize);
                resultMap.put("totalFileSize", totalFileSize);
                resultMap.put("messageInfoIndex", messageInfoIndex);
                resultMap.put("currentIndexFileSize", currentIndexFileSize);
                resultMap.put("totalIndexFileSize", totalIndexFileSize);
                ZIMPluginEventHandler.mysink.success(resultMap);
            }

            @Override
            public void onMessageSent(ZIMMessage message, ZIMError errorInfo) {
                HashMap<String, Object> messageMap = ZIMPluginConverter.mZIMMessage(message);
                HashMap<String, Object> resultMap = new HashMap<>();
                resultMap.put("message", messageMap);
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                 resultMap);
                }
            }
        });
    }

    public static void editMessage(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMMessage message = (ZIMMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("message")));
        Integer messageID = call.argument("messageID");
        Integer messageAttachedCallbackID = call.argument("messageAttachedCallbackID");
        Integer mediaUploadingCallbackID = call.argument("mediaUploadingCallbackID");
        Integer multipleMediaUploadingCallbackID =
            call.argument("multipleMediaUploadingCallbackID");

        zim.editMessage(message, new ZIMMessageEditConfig(), new ZIMMessageSentFullCallback() {
            @Override
            public void onMessageAttached(ZIMMessage message) {
                if (messageAttachedCallbackID == null) {
                    return;
                }
                HashMap<String, Object> resultMap = new HashMap<>();
                HashMap<String, Object> messageModel = ZIMPluginConverter.mZIMMessage(message);
                resultMap.put("handle", handle);
                resultMap.put("message", messageModel);
                resultMap.put("method", "onMessageAttached");
                resultMap.put("messageID", messageID);
                resultMap.put("messageAttachedCallbackID", messageAttachedCallbackID);
                ZIMPluginEventHandler.mysink.success(resultMap);
            }

            @Override
            public void onMessageSent(ZIMMessage message, ZIMError errorInfo) {
                HashMap<String, Object> messageMap = ZIMPluginConverter.mZIMMessage(message);
                HashMap<String, Object> resultMap = new HashMap<>();
                resultMap.put("message", messageMap);
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                 resultMap);
                }
            }

            @Override
            public void onMediaUploadingProgress(ZIMMediaMessage message, long currentFileSize,
                                                 long totalFileSize) {
                if (mediaUploadingCallbackID == null) {
                    return;
                }
                HashMap<String, Object> messageMap = ZIMPluginConverter.mZIMMessage(message);
                HashMap<String, Object> resultMap = new HashMap<>();
                resultMap.put("handle", handle);
                resultMap.put("method", "uploadMediaProgress");
                resultMap.put("mediaUploadingCallbackID", mediaUploadingCallbackID);
                resultMap.put("messageID", messageID);
                resultMap.put("message", messageMap);
                resultMap.put("currentFileSize", currentFileSize);
                resultMap.put("totalFileSize", totalFileSize);
                ZIMPluginEventHandler.mysink.success(resultMap);
            }

            @Override
            public void onMultipleMediaUploadingProgress(
                ZIMMultipleMessage message, long currentFileSize, long totalFileSize,
                int messageInfoIndex, long currentIndexFileSize, long totalIndexFileSize) {
                if (multipleMediaUploadingCallbackID == null) {
                    return;
                }
                HashMap<String, Object> messageMap = ZIMPluginConverter.mZIMMessage(message);
                HashMap<String, Object> resultMap = new HashMap<>();
                resultMap.put("handle", handle);
                resultMap.put("method", "multipleUploadMediaProgress");
                resultMap.put("multipleMediaUploadingCallbackID", multipleMediaUploadingCallbackID);
                resultMap.put("messageID", messageID);
                resultMap.put("message", messageMap);
                resultMap.put("currentFileSize", currentFileSize);
                resultMap.put("totalFileSize", totalFileSize);
                resultMap.put("messageInfoIndex", messageInfoIndex);
                resultMap.put("currentIndexFileSize", currentIndexFileSize);
                resultMap.put("totalIndexFileSize", totalIndexFileSize);
                ZIMPluginEventHandler.mysink.success(resultMap);
            }
        });
    }

    public static void cancelSendingMessage(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMMessage message = (ZIMMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("message")));

        zim.cancelSendingMessage(message, new ZIMSendingMessageCancelConfig(),
                                 new ZIMSendingMessageCancelledCallback() {
                                     @Override
                                     public void onSendingMessageCancelled(ZIMError errorInfo) {
                                         if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                                             result.success(null);
                                         } else {
                                             result.error(String.valueOf(errorInfo.code.value()),
                                                          errorInfo.message, null);
                                         }
                                     }
                                 });
    }

    public static void queryHistoryMessage(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String conversationID = call.argument("conversationID");
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        ZIMMessageQueryConfig config = ZIMPluginConverter.oZIMMessageQueryConfig(
            Objects.requireNonNull(call.argument("config")));

        zim.queryHistoryMessage(
            conversationID, conversationType, config, new ZIMMessageQueriedCallback() {
                @Override
                public void onMessageQueried(
                    String conversationID, ZIMConversationType conversationType,
                    ArrayList<ZIMMessage> messageList, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("conversationID", conversationID);
                        resultMap.put("conversationType", conversationType.value());
                        resultMap.put("messageList",
                                      ZIMPluginConverter.mZIMMessageList(messageList));
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryMessages(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String conversationID = call.argument("conversationID");
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        ArrayList<Object> messageSeqsObj = call.argument("messageSeqs");
        ArrayList<Long> messageSeqs = new ArrayList<>();
        for (Object seqObj : messageSeqsObj) {
            messageSeqs.add(ZIMPluginCommonTools.safeGetLongValue(seqObj));
        }

        zim.queryMessages(
            messageSeqs, conversationID, conversationType, new ZIMMessageQueriedCallback() {
                @Override
                public void onMessageQueried(
                    String conversationID, ZIMConversationType conversationType,
                    ArrayList<ZIMMessage> messageList, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("conversationID", conversationID);
                        resultMap.put("conversationType", conversationType.value());
                        resultMap.put("messageList",
                                      ZIMPluginConverter.mZIMMessageList(messageList));
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryMessageRepliedList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMMessage message = (ZIMMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("message")));
        ZIMMessageRepliedListQueryConfig config =
            ZIMPluginConverter.oZIMMessageRepliedListQueryConfig(
                Objects.requireNonNull(call.argument("config")));

        zim.queryMessageRepliedList(message, config, new ZIMMessageRepliedListQueriedCallback() {
            @Override
            public void onMessageRepliedListQueried(
                ArrayList<ZIMMessage> messageList, long nextFlag,
                ZIMMessageRootRepliedInfo rootRepliedInfo, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("nextFlag", nextFlag);
                    resultMap.put("rootRepliedInfo",
                                  ZIMPluginConverter.mZIMMessageRootRepliedInfo(rootRepliedInfo));
                    resultMap.put("messageList", ZIMPluginConverter.mZIMMessageList(messageList));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void deleteAllMessage(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String conversationID = call.argument("conversationID");
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        ZIMMessageDeleteConfig config = ZIMPluginConverter.oZIMMessageDeleteConfig(
            Objects.requireNonNull(call.argument("config")));

        zim.deleteAllMessage(
            conversationID, conversationType, config, new ZIMMessageDeletedCallback() {
                @Override
                public void onMessageDeleted(String conversationID,
                                             ZIMConversationType conversationType,
                                             ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("conversationID", conversationID);
                        resultMap.put("conversationType", conversationType.value());
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void deleteAllConversationMessages(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMMessageDeleteConfig config = ZIMPluginConverter.oZIMMessageDeleteConfig(
            Objects.requireNonNull(call.argument("config")));

        zim.deleteAllConversationMessages(config, new ZIMConversationMessagesAllDeletedCallback() {
            @Override
            public void onConversationMessagesAllDeleted(ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    result.success(null);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void deleteMessages(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<ZIMMessage> messageList = ZIMPluginConverter.oZIMMessageList(
            Objects.requireNonNull(call.argument("messageList")));
        String conversationID = call.argument("conversationID");
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        ZIMMessageDeleteConfig config = ZIMPluginConverter.oZIMMessageDeleteConfig(
            Objects.requireNonNull(call.argument("config")));

        zim.deleteMessages(messageList, conversationID, conversationType, config,
                           new ZIMMessageDeletedCallback() {
                               @Override
                               public void onMessageDeleted(String conversationID,
                                                            ZIMConversationType conversationType,
                                                            ZIMError errorInfo) {
                                   if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                                       HashMap<String, Object> resultMap = new HashMap<>();
                                       resultMap.put("conversationID", conversationID);
                                       resultMap.put("conversationType", conversationType.value());
                                       result.success(resultMap);
                                   } else {
                                       result.error(String.valueOf(errorInfo.code.value()),
                                                    errorInfo.message, null);
                                   }
                               }
                           });
    }

    public static void pinMessage(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMMessage message = (ZIMMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("message")));
        boolean isPinned = ZIMPluginCommonTools.safeGetBoolValue(call.argument("isPinned"));
        ZIMMessagePinConfig config = new ZIMMessagePinConfig();

        HashMap<String, Object> configMap =
            (HashMap<String, Object>)Objects.requireNonNull(call.argument("config"));
        config.disableAutoReplace = (boolean)configMap.get("disableAutoReplace");
        zim.pinMessage(message, isPinned, config, new ZIMMessagePinnedCallback() {
            @Override
            public void onMessagePinned(ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    result.success(null);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryPinnedMessageList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String conversationID = call.argument("conversationID");
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));

        zim.queryPinnedMessageList(
            conversationID, conversationType, new ZIMPinnedMessageListQueriedCallback() {
                @Override
                public void onPinnedMessageListQueried(ArrayList<ZIMMessage> messageList,
                                                       ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("messageList",
                                      ZIMPluginConverter.mZIMMessageList(messageList));
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void searchLocalMessages(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String conversationID = call.argument("conversationID");
        ZIMConversationType conversationType = ZIMConversationType.getZIMConversationType(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("conversationType")));
        ZIMMessageSearchConfig config = ZIMPluginConverter.oZIMMessageSearchConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.searchLocalMessages(
            conversationID, conversationType, config, new ZIMMessagesSearchedCallback() {
                @Override
                public void onMessagesSearched(
                    String conversationID, ZIMConversationType conversationType,
                    ArrayList<ZIMMessage> messageList, ZIMMessage nextMessage, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();

                        resultMap.put("conversationID", conversationID);
                        resultMap.put("conversationType", conversationType.value());
                        resultMap.put("messageList",
                                      ZIMPluginConverter.mZIMMessageList(messageList));
                        if (nextMessage != null) {
                            resultMap.put("nextMessage",
                                          ZIMPluginConverter.mZIMMessage(nextMessage));
                        } else {
                            resultMap.put("nextMessage", null);
                        }
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void searchGlobalLocalMessages(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMMessageSearchConfig config = ZIMPluginConverter.oZIMMessageSearchConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.searchGlobalLocalMessages(config, new ZIMMessagesGlobalSearchedCallback() {
            @Override
            public void onMessagesGlobalSearched(ArrayList<ZIMMessage> messageList,
                                                 ZIMMessage nextMessage, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("messageList", ZIMPluginConverter.mZIMMessageList(messageList));
                    if (nextMessage != null) {
                        resultMap.put("nextMessage", ZIMPluginConverter.mZIMMessage(nextMessage));
                    } else {
                        resultMap.put("nextMessage", null);
                    }
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void searchLocalConversations(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMConversationSearchConfig config =
            ZIMPluginConverter.oZIMConversationMessageGlobalSearchConfig(
                Objects.requireNonNull(call.argument("config")));
        zim.searchLocalConversations(config, new ZIMConversationsSearchedCallback() {
            @Override
            public void onConversationsSearched(
                ArrayList<ZIMConversationSearchInfo> globalMessageInfoList, int nextFlag,
                ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put(
                        "conversationSearchInfoList",
                        ZIMPluginConverter.mZIMConversationSearchInfoList(globalMessageInfoList));
                    resultMap.put("nextFlag", nextFlag);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void createRoom(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMRoomInfo roomInfo =
            ZIMPluginConverter.oZIMRoomInfo(Objects.requireNonNull(call.argument("roomInfo")));

        zim.createRoom(roomInfo, new ZIMRoomCreatedCallback() {
            @Override
            public void onRoomCreated(ZIMRoomFullInfo roomInfo, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> roomInfoMap =
                        ZIMPluginConverter.mZIMRoomFullInfo(roomInfo);
                    resultMap.put("roomInfo", roomInfoMap);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void createRoomWithConfig(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMRoomInfo roomInfo =
            ZIMPluginConverter.oZIMRoomInfo(Objects.requireNonNull(call.argument("roomInfo")));
        ZIMRoomAdvancedConfig config = ZIMPluginConverter.oZIMRoomAdvancedConfig(
            Objects.requireNonNull(ZIMPluginCommonTools.safeGetHashMap(call.argument("config"))));

        zim.createRoom(roomInfo, config, new ZIMRoomCreatedCallback() {
            @Override
            public void onRoomCreated(ZIMRoomFullInfo roomInfo, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> roomInfoMap =
                        ZIMPluginConverter.mZIMRoomFullInfo(roomInfo);
                    resultMap.put("roomInfo", roomInfoMap);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void enterRoom(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMRoomInfo roomInfo =
            ZIMPluginConverter.oZIMRoomInfo(Objects.requireNonNull(call.argument("roomInfo")));
        ZIMRoomAdvancedConfig config = ZIMPluginConverter.oZIMRoomAdvancedConfig(
            Objects.requireNonNull(ZIMPluginCommonTools.safeGetHashMap(call.argument("config"))));
        zim.enterRoom(roomInfo, config, new ZIMRoomEnteredCallback() {
            @Override
            public void onRoomEntered(ZIMRoomFullInfo roomInfo, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> roomInfoMap =
                        ZIMPluginConverter.mZIMRoomFullInfo(roomInfo);
                    resultMap.put("roomInfo", roomInfoMap);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    };

    public static void joinRoom(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String roomID = call.argument("roomID");
        zim.joinRoom(roomID, new ZIMRoomJoinedCallback() {
            @Override
            public void onRoomJoined(ZIMRoomFullInfo roomInfo, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> roomInfoMap =
                        ZIMPluginConverter.mZIMRoomFullInfo(roomInfo);
                    resultMap.put("roomInfo", roomInfoMap);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void switchRoom(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String fromRoomID = call.argument("fromRoomID");
        boolean isCreateWhenRoomNotExisted =
            ZIMPluginCommonTools.safeGetBoolValue(call.argument("isCreateWhenRoomNotExisted"));
        ZIMRoomInfo toRoomInfo =
            ZIMPluginConverter.oZIMRoomInfo(Objects.requireNonNull(call.argument("toRoomInfo")));
        ZIMRoomAdvancedConfig config = ZIMPluginConverter.oZIMRoomAdvancedConfig(
            Objects.requireNonNull(ZIMPluginCommonTools.safeGetHashMap(call.argument("config"))));
        zim.switchRoom(fromRoomID, toRoomInfo, isCreateWhenRoomNotExisted, config,
                       new ZIMRoomSwitchedCallback() {
                           @Override
                           public void onRoomSwitched(ZIMRoomFullInfo roomInfo,
                                                      ZIMError errorInfo) {
                               if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                                   HashMap<String, Object> resultMap = new HashMap<>();
                                   HashMap<String, Object> roomInfoMap =
                                       ZIMPluginConverter.mZIMRoomFullInfo(roomInfo);
                                   resultMap.put("roomInfo", roomInfoMap);
                                   result.success(resultMap);
                               } else {
                                   result.error(String.valueOf(errorInfo.code.value()),
                                                errorInfo.message, null);
                               }
                           }
                       });
    };

    public static void leaveRoom(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String roomID = call.argument("roomID");
        zim.leaveRoom(roomID, new ZIMRoomLeftCallback() {
            @Override
            public void onRoomLeft(String roomID, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("roomID", roomID);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void leaveAllRoom(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        zim.leaveAllRoom(new ZIMRoomAllLeftCallback() {
            @Override
            public void onRoomAllLeft(ArrayList<String> roomIDList, ZIMError errorInfo) {
                // 这里处理离开所有房间的结果
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("roomIDs", roomIDList);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryRoomMemberList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String roomID = call.argument("roomID");
        ZIMRoomMemberQueryConfig config = ZIMPluginConverter.oZIMRoomMemberQueryConfig(
            Objects.requireNonNull(ZIMPluginCommonTools.safeGetHashMap(call.argument("config"))));

        zim.queryRoomMemberList(roomID, config, new ZIMRoomMemberQueriedCallback() {
            @Override
            public void onRoomMemberQueried(String roomID, ArrayList<ZIMUserInfo> memberList,
                                            String nextFlag, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("roomID", roomID);
                    ArrayList<HashMap<String, Object>> basicMemberList =
                        ZIMPluginConverter.mZIMUserInfoList(memberList);
                    resultMap.put("memberList", basicMemberList);
                    resultMap.put("nextFlag", nextFlag);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryRoomMembers(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String roomID = call.argument("roomID");
        ArrayList<String> userIDs = call.argument("userIDs");
        zim.queryRoomMembers(userIDs, roomID, new ZIMRoomMembersQueriedCallback() {
            @Override
            public void onRoomMembersQueried(String roomID, ArrayList<ZIMRoomMemberInfo> memberList,
                                             ArrayList<ZIMErrorUserInfo> errorUserList,
                                             ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("roomID", roomID);
                    ArrayList<HashMap<String, Object>> basicMemberList =
                        ZIMPluginConverter.mZIMRoomMemberInfoList(memberList);
                    ArrayList<HashMap<String, Object>> basicErrorUserList =
                        ZIMPluginConverter.mZIMErrorUserInfoList(errorUserList);
                    resultMap.put("errorUserList", basicErrorUserList);
                    resultMap.put("memberList", basicMemberList);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryRoomOnlineMemberCount(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String roomID = call.argument("roomID");

        zim.queryRoomOnlineMemberCount(roomID, new ZIMRoomOnlineMemberCountQueriedCallback() {
            @Override
            public void onRoomOnlineMemberCountQueried(String roomID, int count,
                                                       ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("roomID", roomID);
                    resultMap.put("count", count);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void setRoomAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        HashMap<String, String> roomAttributes = call.argument("roomAttributes");
        String roomID = call.argument("roomID");
        ZIMRoomAttributesSetConfig config =
            ZIMPluginConverter.oZIMRoomAttributesSetConfig(call.argument("config"));
        zim.setRoomAttributes(
            roomAttributes, roomID, config, new ZIMRoomAttributesOperatedCallback() {
                @Override
                public void onRoomAttributesOperated(String roomID, ArrayList<String> errorKeys,
                                                     ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("roomID", roomID);
                        resultMap.put("errorKeys", errorKeys);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void deleteRoomAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        List<String> keys = call.argument("keys");
        String roomID = call.argument("roomID");
        ZIMRoomAttributesDeleteConfig config =
            ZIMPluginConverter.oZIMRoomAttributesDeleteConfig(call.argument("config"));

        zim.deleteRoomAttributes(keys, roomID, config, new ZIMRoomAttributesOperatedCallback() {
            @Override
            public void onRoomAttributesOperated(String roomID, ArrayList<String> errorKeys,
                                                 ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("roomID", roomID);
                    resultMap.put("errorKeys", errorKeys);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void beginRoomAttributesBatchOperation(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String roomID = call.argument("roomID");
        ZIMRoomAttributesBatchOperationConfig config =
            ZIMPluginConverter.oZIMRoomAttributesBatchOperationConfig(call.argument("config"));
        zim.beginRoomAttributesBatchOperation(roomID, config);
        result.success(null);
    }

    public static void endRoomAttributesBatchOperation(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String roomID = call.argument("roomID");
        zim.endRoomAttributesBatchOperation(roomID, new ZIMRoomAttributesBatchOperatedCallback() {
            @Override
            public void onRoomAttributesBatchOperated(String roomID, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("roomID", roomID);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryRoomAllAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String roomID = call.argument("roomID");
        zim.queryRoomAllAttributes(roomID, new ZIMRoomAttributesQueriedCallback() {
            @Override
            public void onRoomAttributesQueried(
                String roomID, HashMap<String, String> roomAttributes, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("roomID", roomID);
                    resultMap.put("roomAttributes", roomAttributes);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void setRoomMembersAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        String roomID = call.argument("roomID");
        HashMap<String, String> attributes = call.argument("attributes");
        ZIMRoomMemberAttributesSetConfig setConfig =
            ZIMPluginConverter.oZIMRoomMemberAttributesSetConfig(call.argument("config"));
        ArrayList<String> userIDs = call.argument("userIDs");
        zim.setRoomMembersAttributes(
            attributes, userIDs, roomID, setConfig, new ZIMRoomMembersAttributesOperatedCallback() {
                @Override
                public void onRoomMembersAttributesOperated(
                    String roomID, ArrayList<ZIMRoomMemberAttributesOperatedInfo> infos,
                    ArrayList<String> errorUserList, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("roomID", roomID);
                        ArrayList<HashMap<String, Object>> infosModel = new ArrayList<>();
                        for (ZIMRoomMemberAttributesOperatedInfo info : infos) {
                            infosModel.add(
                                ZIMPluginConverter.mZIMRoomMemberAttributesOperatedInfo(info));
                        }
                        resultMap.put("infos", infosModel);
                        resultMap.put("errorUserList", errorUserList);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryRoomMembersAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        String roomID = call.argument("roomID");
        ArrayList<String> userIDs = call.argument("userIDs");
        zim.queryRoomMembersAttributes(
            userIDs, roomID, new ZIMRoomMembersAttributesQueriedCallback() {
                @Override
                public void onRoomMembersAttributesQueried(
                    String roomID, ArrayList<ZIMRoomMemberAttributesInfo> infos,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        ArrayList<HashMap<String, Object>> infosModel = new ArrayList<>();
                        resultMap.put("roomID", roomID);
                        for (ZIMRoomMemberAttributesInfo info : infos) {
                            infosModel.add(ZIMPluginConverter.mZIMRoomMemberAttributesInfo(info));
                        }
                        resultMap.put("infos", infosModel);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryRoomMemberAttributesList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        String roomID = call.argument("roomID");
        ZIMRoomMemberAttributesQueryConfig queryConfig =
            ZIMPluginConverter.oZIMRoomMemberAttributesQueryConfig(call.argument("config"));
        zim.queryRoomMemberAttributesList(
            roomID, queryConfig, new ZIMRoomMemberAttributesListQueriedCallback() {
                @Override
                public void onRoomMemberAttributesListQueried(
                    String roomID, ArrayList<ZIMRoomMemberAttributesInfo> infos, String nextFlag,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        ArrayList<HashMap<String, Object>> infosModel = new ArrayList<>();
                        resultMap.put("roomID", roomID);
                        for (ZIMRoomMemberAttributesInfo info : infos) {
                            infosModel.add(ZIMPluginConverter.mZIMRoomMemberAttributesInfo(info));
                        }
                        resultMap.put("infos", infosModel);
                        resultMap.put("nextFlag", nextFlag);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void createGroup(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupInfo groupInfo =
            ZIMPluginConverter.oZIMGroupInfo(Objects.requireNonNull(call.argument("groupInfo")));
        ArrayList<String> userIDs = call.argument("userIDs");
        HashMap<String, Object> configMap =
            ZIMPluginCommonTools.safeGetHashMap(call.argument("config"));

        if (configMap == null) {
            zim.createGroup(groupInfo, userIDs, new ZIMGroupCreatedCallback() {
                @Override
                public void onGroupCreated(
                    ZIMGroupFullInfo groupInfo, ArrayList<ZIMGroupMemberInfo> userList,
                    ArrayList<ZIMErrorUserInfo> errorUserList, ZIMError errorInfo) {

                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        HashMap<String, Object> groupInfoMap =
                            ZIMPluginConverter.mZIMGroupFullInfo(groupInfo);
                        ArrayList<HashMap<String, Object>> basicUserList =
                            ZIMPluginConverter.mZIMGroupMemberInfoList(userList);
                        ArrayList<HashMap<String, Object>> basicErrorUserList =
                            ZIMPluginConverter.mZIMErrorUserInfoList(errorUserList);
                        resultMap.put("groupInfo", groupInfoMap);
                        resultMap.put("userList", basicUserList);
                        resultMap.put("errorUserList", basicErrorUserList);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
        } else {
            ZIMGroupAdvancedConfig config = ZIMPluginConverter.oZIMGroupAdvancedConfig(
                Objects.requireNonNull(call.argument("config")));
            zim.createGroup(groupInfo, userIDs, config, new ZIMGroupCreatedCallback() {
                @Override
                public void onGroupCreated(
                    ZIMGroupFullInfo groupInfo, ArrayList<ZIMGroupMemberInfo> userList,
                    ArrayList<ZIMErrorUserInfo> errorUserList, ZIMError errorInfo) {

                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        HashMap<String, Object> groupInfoMap =
                            ZIMPluginConverter.mZIMGroupFullInfo(groupInfo);
                        ArrayList<HashMap<String, Object>> basicUserList =
                            ZIMPluginConverter.mZIMGroupMemberInfoList(userList);
                        ArrayList<HashMap<String, Object>> basicErrorUserList =
                            ZIMPluginConverter.mZIMErrorUserInfoList(errorUserList);
                        resultMap.put("groupInfo", groupInfoMap);
                        resultMap.put("userList", basicUserList);
                        resultMap.put("errorUserList", basicErrorUserList);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
        }
    }

    public static void createGroupWithConfig(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupInfo groupInfo =
            ZIMPluginConverter.oZIMGroupInfo(Objects.requireNonNull(call.argument("groupInfo")));
        ArrayList<String> userIDs = call.argument("userIDs");
        ZIMGroupAdvancedConfig config = ZIMPluginConverter.oZIMGroupAdvancedConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.createGroup(groupInfo, userIDs, config, new ZIMGroupCreatedCallback() {
            @Override
            public void onGroupCreated(
                ZIMGroupFullInfo groupInfo, ArrayList<ZIMGroupMemberInfo> userList,
                ArrayList<ZIMErrorUserInfo> errorUserList, ZIMError errorInfo) {

                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> groupInfoMap =
                        ZIMPluginConverter.mZIMGroupFullInfo(groupInfo);
                    ArrayList<HashMap<String, Object>> basicUserList =
                        ZIMPluginConverter.mZIMGroupMemberInfoList(userList);
                    ArrayList<HashMap<String, Object>> basicErrorUserList =
                        ZIMPluginConverter.mZIMErrorUserInfoList(errorUserList);
                    resultMap.put("groupInfo", groupInfoMap);
                    resultMap.put("userList", basicUserList);
                    resultMap.put("errorUserList", basicErrorUserList);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void dismissGroup(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupID = call.argument("groupID");
        zim.dismissGroup(groupID, new ZIMGroupDismissedCallback() {
            @Override
            public void onGroupDismissed(String groupID, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("groupID", groupID);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void joinGroup(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupID = call.argument("groupID");
        zim.joinGroup(groupID, new ZIMGroupJoinedCallback() {
            @Override
            public void onGroupJoined(ZIMGroupFullInfo groupInfo, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> groupInfoMap =
                        ZIMPluginConverter.mZIMGroupFullInfo(groupInfo);
                    resultMap.put("groupInfo", groupInfoMap);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void leaveGroup(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupID = call.argument("groupID");
        zim.leaveGroup(groupID, new ZIMGroupLeftCallback() {
            @Override
            public void onGroupLeft(String groupID, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("groupID", groupID);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void inviteUsersIntoGroup(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> userIDs = call.argument("userIDs");
        String groupID = call.argument("groupID");
        zim.inviteUsersIntoGroup(userIDs, groupID, new ZIMGroupUsersInvitedCallback() {
            @Override
            public void onGroupUsersInvited(String groupID, ArrayList<ZIMGroupMemberInfo> userList,
                                            ArrayList<ZIMErrorUserInfo> errorUserList,
                                            ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    ArrayList<HashMap<String, Object>> basicUserList =
                        ZIMPluginConverter.mZIMGroupMemberInfoList(userList);
                    ArrayList<HashMap<String, Object>> basicErrorUserList =
                        ZIMPluginConverter.mZIMErrorUserInfoList(errorUserList);
                    resultMap.put("groupID", groupID);
                    resultMap.put("userList", basicUserList);
                    resultMap.put("errorUserList", basicErrorUserList);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void kickGroupMembers(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> userIDs = call.argument("userIDs");
        String groupID = call.argument("groupID");

        zim.kickGroupMembers(userIDs, groupID, new ZIMGroupMemberKickedCallback() {
            @Override
            public void onGroupMemberKicked(String groupID, ArrayList<String> kickedUserIDList,
                                            ArrayList<ZIMErrorUserInfo> errorUserList,
                                            ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    ArrayList<HashMap<String, Object>> basicErrorUserList =
                        ZIMPluginConverter.mZIMErrorUserInfoList(errorUserList);
                    resultMap.put("groupID", groupID);
                    resultMap.put("kickedUserIDList", kickedUserIDList);
                    resultMap.put("errorUserList", basicErrorUserList);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void transferGroupOwner(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String toUserID = call.argument("toUserID");
        String groupID = call.argument("groupID");

        zim.transferGroupOwner(toUserID, groupID, new ZIMGroupOwnerTransferredCallback() {
            @Override
            public void onGroupOwnerTransferred(String groupID, String toUserID,
                                                ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("groupID", groupID);
                    resultMap.put("toUserID", toUserID);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateGroupName(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupName = call.argument("groupName");
        String groupID = call.argument("groupID");

        zim.updateGroupName(groupName, groupID, new ZIMGroupNameUpdatedCallback() {
            @Override
            public void onGroupNameUpdated(String groupID, String groupName, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("groupID", groupID);
                    resultMap.put("groupName", groupName);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateGroupAvatarUrl(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupAvatarUrl = call.argument("groupAvatarUrl");
        String groupID = call.argument("groupID");
        zim.updateGroupAvatarUrl(groupAvatarUrl, groupID, new ZIMGroupAvatarUrlUpdatedCallback() {
            @Override
            public void onGroupAvatarUrlUpdated(String groupID, String groupAvatarUrl,
                                                ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("groupID", groupID);
                    resultMap.put("groupAvatarUrl", groupAvatarUrl);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateGroupAlias(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupAlias = call.argument("groupAlias");
        String groupID = call.argument("groupID");

        zim.updateGroupAlias(groupAlias, groupID, new ZIMGroupAliasUpdatedCallback() {
            @Override
            public void onGroupAliasUpdated(String groupID, String groupAlias, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("groupID", groupID);
                    resultMap.put("groupAlias", groupAlias);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateGroupNotice(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupNotice = call.argument("groupNotice");
        String groupID = call.argument("groupID");

        zim.updateGroupNotice(groupNotice, groupID, new ZIMGroupNoticeUpdatedCallback() {
            @Override
            public void onGroupNoticeUpdated(String groupID, String groupNotice,
                                             ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("groupID", groupID);
                    resultMap.put("groupNotice", groupNotice);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateGroupJoinMode(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupJoinMode mode = ZIMGroupJoinMode.getZIMGroupJoinMode(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("mode")));
        String groupID = call.argument("groupID");
        zim.updateGroupJoinMode(mode, groupID, (groupID1, mode1, errorInfo) -> {
            if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                HashMap<String, Object> resultMap = new HashMap<>();
                resultMap.put("groupID", groupID1);
                resultMap.put("mode", mode1.value());
                result.success(resultMap);
            } else {
                result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
            }
        });
    }

    public static void updateGroupInviteMode(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupInviteMode mode = ZIMGroupInviteMode.getZIMGroupInviteMode(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("mode")));
        String groupID = call.argument("groupID");
        zim.updateGroupInviteMode(mode, groupID, (groupID1, mode1, errorInfo) -> {
            if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                HashMap<String, Object> resultMap = new HashMap<>();
                resultMap.put("groupID", groupID1);
                resultMap.put("mode", mode1.value());
                result.success(resultMap);
            } else {
                result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
            }
        });
    }

    public static void updateGroupBeInviteMode(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupBeInviteMode mode = ZIMGroupBeInviteMode.getZIMGroupBeInviteMode(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("mode")));
        String groupID = call.argument("groupID");
        zim.updateGroupBeInviteMode(mode, groupID, (groupID1, mode1, errorInfo) -> {
            if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                HashMap<String, Object> resultMap = new HashMap<>();
                resultMap.put("groupID", groupID1);
                resultMap.put("mode", mode1.value());
                result.success(resultMap);
            } else {
                result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
            }
        });
    }

    public static void sendGroupJoinApplication(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupJoinApplicationSendConfig config =
            ZIMPluginConverter.oZIMGroupJoinApplicationSendConfig(
                Objects.requireNonNull(call.argument("config")));
        String groupID = call.argument("groupID");
        zim.sendGroupJoinApplication(groupID, config, (groupID1, errorInfo) -> {
            if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                HashMap<String, Object> resultMap = new HashMap<>();
                resultMap.put("groupID", groupID1);
                result.success(resultMap);
            } else {
                result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
            }
        });
    }

    public static void acceptGroupJoinApplication(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupJoinApplicationAcceptConfig config =
            ZIMPluginConverter.oZIMGroupJoinApplicationAcceptConfig(
                Objects.requireNonNull(call.argument("config")));
        String groupID = call.argument("groupID");
        String userID = call.argument("userID");
        zim.acceptGroupJoinApplication(userID, groupID, config, (groupID1, userID1, errorInfo) -> {
            if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                HashMap<String, Object> resultMap = new HashMap<>();
                resultMap.put("groupID", groupID1);
                resultMap.put("userID", userID1);
                result.success(resultMap);
            } else {
                result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
            }
        });
    }

    public static void rejectGroupJoinApplication(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupJoinApplicationRejectConfig config =
            ZIMPluginConverter.oZIMGroupJoinApplicationRejectConfig(
                Objects.requireNonNull(call.argument("config")));
        String groupID = call.argument("groupID");
        String userID = call.argument("userID");
        zim.rejectGroupJoinApplication(userID, groupID, config, (groupID1, userID1, errorInfo) -> {
            if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                HashMap<String, Object> resultMap = new HashMap<>();
                resultMap.put("groupID", groupID1);
                resultMap.put("userID", userID1);
                result.success(resultMap);
            } else {
                result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
            }
        });
    }

    public static void sendGroupInviteApplications(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupInviteApplicationSendConfig config =
            ZIMPluginConverter.oZIMGroupInviteApplicationSendConfig(
                Objects.requireNonNull(call.argument("config")));
        String groupID = call.argument("groupID");
        ArrayList<String> userIDs = call.argument("userIDs");
        zim.sendGroupInviteApplications(
            userIDs, groupID, config, (groupID1, errorUserList, errorInfo) -> {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("groupID", groupID1);
                    ArrayList<HashMap<String, Object>> basicErrorUserList =
                        ZIMPluginConverter.mZIMErrorUserInfoList(errorUserList);
                    resultMap.put("errorUserList", basicErrorUserList);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            });
    }

    public static void acceptGroupInviteApplication(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupInviteApplicationAcceptConfig config =
            ZIMPluginConverter.oZIMGroupInviteApplicationAcceptConfig(
                Objects.requireNonNull(call.argument("config")));
        String groupID = call.argument("groupID");
        String inviterUserID = call.argument("inviterUserID");
        zim.acceptGroupInviteApplication(
            inviterUserID, groupID, config, (groupInfo, inviterUserID1, errorInfo) -> {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> groupInfoMap =
                        ZIMPluginConverter.mZIMGroupFullInfo(groupInfo);
                    resultMap.put("groupInfo", groupInfoMap);
                    resultMap.put("inviterUserID", inviterUserID1);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            });
    }

    public static void rejectGroupInviteApplication(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupInviteApplicationRejectConfig config =
            ZIMPluginConverter.oZIMGroupInviteApplicationRejectConfig(
                Objects.requireNonNull(call.argument("config")));
        String groupID = call.argument("groupID");
        String inviterUserID = call.argument("inviterUserID");
        zim.rejectGroupInviteApplication(
            inviterUserID, groupID, config, (groupID1, inviterUserID1, errorInfo) -> {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("groupID", groupID1);
                    resultMap.put("inviterUserID", inviterUserID1);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            });
    }

    public static void queryGroupApplicationList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupApplicationListQueryConfig config =
            ZIMPluginConverter.oZIMGroupApplicationListQueryConfig(
                Objects.requireNonNull(call.argument("config")));
        zim.queryGroupApplicationList(config, (applicationList, nextFlag, errorInfo) -> {
            if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                HashMap<String, Object> resultMap = new HashMap<>();
                ArrayList<HashMap<String, Object>> applicationInfoMapList = new ArrayList<>();
                for (ZIMGroupApplicationInfo applicationInfo : applicationList) {
                    HashMap<String, Object> applicationInfoMap =
                        ZIMPluginConverter.mZIMGroupApplicationInfo(
                            applicationInfo); // 假设存在 mZIMFriendApplicationInfo 转换函数
                    applicationInfoMapList.add(applicationInfoMap);
                }
                resultMap.put("nextFlag", nextFlag);
                resultMap.put("applicationList", applicationInfoMapList);

                result.success(resultMap);
            } else {
                result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
            }
        });
    }

    public static void queryGroupApplicationListByGroupID(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupApplicationListQueryConfig config =
            ZIMPluginConverter.oZIMGroupApplicationListQueryConfig(
                Objects.requireNonNull(call.argument("config")));
        String groupID = call.argument("groupID");
        // dart 层合并 API 后按群路由仍走本 channel；count 由 dart 侧注入 config map，
        // 优先于 config.count，回调不回传 groupID
        zim.queryGroupApplicationList(groupID, config.count, config,
            (applicationList, nextFlag, errorInfo) -> {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    ArrayList<HashMap<String, Object>> applicationInfoMapList = new ArrayList<>();
                    for (ZIMGroupApplicationInfo applicationInfo : applicationList) {
                        applicationInfoMapList.add(
                            ZIMPluginConverter.mZIMGroupApplicationInfo(applicationInfo));
                    }
                    resultMap.put("nextFlag", nextFlag);
                    resultMap.put("applicationList", applicationInfoMapList);

                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            });
    }

    public static void queryGroupSelfApplicationList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        // 新配置类只含 nextFlag；count 由 dart 侧注入 config map（顶层独立参数）
        HashMap<String, Object> configMap =
            Objects.requireNonNull(call.argument("config"));
        ZIMGroupSelfApplicationListQueryConfig config =
            ZIMPluginConverter.oZIMGroupSelfApplicationListQueryConfig(configMap);
        int count = ZIMPluginCommonTools.safeGetIntValue(configMap.get("count"));
        zim.queryGroupSelfApplicationList(count, config, (applicationList, nextFlag, errorInfo) -> {
            if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                HashMap<String, Object> resultMap = new HashMap<>();
                ArrayList<HashMap<String, Object>> applicationInfoMapList = new ArrayList<>();
                for (ZIMGroupApplicationInfo applicationInfo : applicationList) {
                    applicationInfoMapList.add(
                        ZIMPluginConverter.mZIMGroupApplicationInfo(applicationInfo));
                }
                resultMap.put("nextFlag", nextFlag);
                resultMap.put("applicationList", applicationInfoMapList);

                result.success(resultMap);
            } else {
                result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
            }
        });
    }

    public static void muteGroup(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        boolean isMute = call.argument("isMute");
        String groupID = call.argument("groupID");
        ZIMGroupMuteConfig config =
            ZIMPluginConverter.oZIMGroupMuteConfig(Objects.requireNonNull(call.argument("config")));

        zim.muteGroup(isMute, groupID, config, new ZIMGroupMutedCallback() {
            @Override
            public void onGroupMuted(String groupID, boolean isMute, ZIMGroupMuteInfo info,
                                     ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> groupMuteInfoMap =
                        ZIMPluginConverter.mZIMGroupMuteInfo(info);
                    resultMap.put("isMute", isMute);
                    resultMap.put("groupID", groupID);
                    resultMap.put("mutedInfo", groupMuteInfoMap);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void muteGroupMembers(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        boolean isMute = call.argument("isMute");
        String groupID = call.argument("groupID");
        ArrayList<String> userIDs = call.argument("userIDs");
        ZIMGroupMemberMuteConfig config = ZIMPluginConverter.oZIMGroupMemberMuteConfig(
            Objects.requireNonNull(call.argument("config")));

        zim.muteGroupMembers(isMute, userIDs, groupID, config, new ZIMGroupMembersMutedCallback() {
            @Override
            public void onGroupMembersMuted(
                String groupID, boolean isMute, int duration, ArrayList<String> mutedMemberIDs,
                ArrayList<ZIMErrorUserInfo> errorUserList, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    ArrayList<HashMap<String, Object>> basicErrorUserList =
                        ZIMPluginConverter.mZIMErrorUserInfoList(errorUserList);

                    resultMap.put("groupID", groupID);
                    resultMap.put("isMute", isMute);
                    resultMap.put("duration", duration);
                    resultMap.put("mutedMemberIDs", mutedMemberIDs);
                    resultMap.put("errorUserList", basicErrorUserList);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryGroupMemberMutedList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupID = call.argument("groupID");
        ZIMGroupMemberMutedListQueryConfig config =
            ZIMPluginConverter.oZIMGroupMemberMutedListQueryConfig(
                Objects.requireNonNull(call.argument("config")));
        zim.queryGroupMemberMutedList(
            groupID, config, new ZIMGroupMemberMutedListQueriedCallback() {
                @Override
                public void onGroupMemberMutedListQueried(String groupID, long nextFlag,
                                                          ArrayList<ZIMGroupMemberInfo> userList,
                                                          ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        ArrayList<HashMap<String, Object>> basicUserList =
                            ZIMPluginConverter.mZIMGroupMemberInfoList(userList);
                        resultMap.put("groupID", groupID);
                        resultMap.put("nextFlag", nextFlag);
                        resultMap.put("userList", basicUserList);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryGroupInfo(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupID = call.argument("groupID");

        zim.queryGroupInfo(groupID, new ZIMGroupInfoQueriedCallback() {
            @Override
            public void onGroupInfoQueried(ZIMGroupFullInfo groupInfo, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> groupInfoMap =
                        ZIMPluginConverter.mZIMGroupFullInfo(groupInfo);
                    resultMap.put("groupInfo", groupInfoMap);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void setGroupAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupID = call.argument("groupID");
        HashMap<String, String> groupAttributes = call.argument("groupAttributes");

        zim.setGroupAttributes(groupAttributes, groupID, new ZIMGroupAttributesOperatedCallback() {
            @Override
            public void onGroupAttributesOperated(String groupID, ArrayList<String> errorKeys,
                                                  ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("groupID", groupID);
                    resultMap.put("errorKeys", errorKeys);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void deleteGroupAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> keys = call.argument("keys");
        String groupID = call.argument("groupID");

        zim.deleteGroupAttributes(keys, groupID, new ZIMGroupAttributesOperatedCallback() {
            @Override
            public void onGroupAttributesOperated(String groupID, ArrayList<String> errorKeys,
                                                  ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("groupID", groupID);
                    resultMap.put("errorKeys", errorKeys);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryGroupAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> keys = call.argument("keys");
        String groupID = call.argument("groupID");

        zim.queryGroupAttributes(keys, groupID, new ZIMGroupAttributesQueriedCallback() {
            @Override
            public void onGroupAttributesQueried(
                String groupID, HashMap<String, String> groupAttributes, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("groupID", groupID);
                    resultMap.put("groupAttributes", groupAttributes);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryGroupAllAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupID = call.argument("groupID");

        zim.queryGroupAllAttributes(groupID, new ZIMGroupAttributesQueriedCallback() {
            @Override
            public void onGroupAttributesQueried(
                String groupID, HashMap<String, String> groupAttributes, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("groupID", groupID);
                    resultMap.put("groupAttributes", groupAttributes);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void setGroupMemberRole(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        int role = ZIMPluginCommonTools.safeGetIntValue(call.argument("role"));
        String forUserID = call.argument("forUserID");
        String groupID = call.argument("groupID");

        zim.setGroupMemberRole(role, forUserID, groupID, new ZIMGroupMemberRoleUpdatedCallback() {
            @Override
            public void onGroupMemberRoleUpdated(String groupID, String forUserID, int role,
                                                 ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("groupID", groupID);
                    resultMap.put("forUserID", forUserID);
                    resultMap.put("role", role);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void setGroupMemberNickname(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String nickname = call.argument("nickname");
        String forUserID = call.argument("forUserID");
        String groupID = call.argument("groupID");

        zim.setGroupMemberNickname(
            nickname, forUserID, groupID, new ZIMGroupMemberNicknameUpdatedCallback() {
                @Override
                public void onGroupMemberNicknameUpdated(String groupID, String forUserID,
                                                         String nickname, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("groupID", groupID);
                        resultMap.put("forUserID", forUserID);
                        resultMap.put("nickname", nickname);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryGroupMemberInfo(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String userID = call.argument("userID");
        String groupID = call.argument("groupID");

        zim.queryGroupMemberInfo(userID, groupID, new ZIMGroupMemberInfoQueriedCallback() {
            @Override
            public void onGroupMemberInfoQueried(String groupID, ZIMGroupMemberInfo userInfo,
                                                 ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> userInfoMap =
                        ZIMPluginConverter.mZIMGroupMemberInfo(userInfo);
                    resultMap.put("groupID", groupID);
                    resultMap.put("userInfo", userInfoMap);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryGroupList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        if (call.argument("count") != null) {
            int count = ZIMPluginCommonTools.safeGetIntValue(call.argument("count"));
            if (count < 0) {
                count = 0;
            }
            ZIMGroupListQueryConfig config = new ZIMGroupListQueryConfig();
            if (call.argument("config") != null) {
                HashMap<String, Object> configMap = call.argument("config");
                config.userIDs = (ArrayList<String>)configMap.get("userIDs");
                config.nextFlag = ZIMPluginCommonTools.safeGetLongValue(configMap.get("nextFlag"));
            }

            zim.queryGroupList(count, config, new ZIMGroupListQueriedCallback() {
                @Override
                public void onGroupListQueried(ArrayList<ZIMGroup> groupList, long nextFlag,
                                               ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        ArrayList<HashMap<String, Object>> basicGroupList =
                            ZIMPluginConverter.mZIMGroupList(groupList);
                        resultMap.put("groupList", basicGroupList);
                        resultMap.put("nextFlag", nextFlag);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });

        } else {
            zim.queryGroupList(new ZIMGroupListQueriedCallback() {
                @Override
                public void onGroupListQueried(ArrayList<ZIMGroup> groupList, long nextFlag,
                                               ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        ArrayList<HashMap<String, Object>> basicGroupList =
                            ZIMPluginConverter.mZIMGroupList(groupList);
                        resultMap.put("groupList", basicGroupList);
                        resultMap.put("nextFlag", nextFlag);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
        }
    }

    public static void queryGroupMemberList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupID = call.argument("groupID");
        ZIMGroupMemberQueryConfig config = ZIMPluginConverter.oZIMGroupMemberQueryConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.queryGroupMemberList(groupID, config, new ZIMGroupMemberListQueriedCallback() {
            @Override
            public void onGroupMemberListQueried(String groupID,
                                                 ArrayList<ZIMGroupMemberInfo> userList,
                                                 int nextFlag, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    ArrayList<HashMap<String, Object>> basicUserList =
                        ZIMPluginConverter.mZIMGroupMemberInfoList(userList);
                    resultMap.put("groupID", groupID);
                    resultMap.put("userList", basicUserList);
                    resultMap.put("nextFlag", nextFlag);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryGroupMemberCount(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupID = call.argument("groupID");
        zim.queryGroupMemberCount(groupID, new ZIMGroupMemberCountQueriedCallback() {
            @Override
            public void onGroupMemberCountQueried(String groupID, int count, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("groupID", groupID);
                    resultMap.put("count", count);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void searchLocalGroups(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMGroupSearchConfig config = ZIMPluginConverter.oZIMGroupSearchConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.searchLocalGroups(config, new ZIMGroupsSearchedCallback() {
            @Override
            public void onGroupsSearched(ArrayList<ZIMGroupSearchInfo> groupSearchInfoList,
                                         int nextFlag, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("groupSearchInfoList",
                                  ZIMPluginConverter.mZIMGroupSearchInfoList(groupSearchInfoList));
                    resultMap.put("nextFlag", nextFlag);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void searchLocalGroupMembers(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String groupID = call.argument("groupID");
        ZIMGroupMemberSearchConfig config = ZIMPluginConverter.oZIMGroupMemberSearchConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.searchLocalGroupMembers(groupID, config, new ZIMGroupMembersSearchedCallback() {
            @Override
            public void onGroupMembersSearched(String groupID,
                                               ArrayList<ZIMGroupMemberInfo> userList, int nextFlag,
                                               ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("groupID", groupID);
                    resultMap.put("userList", ZIMPluginConverter.mZIMGroupMemberInfoList(userList));
                    resultMap.put("nextFlag", nextFlag);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void callInvite(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> invitees = call.argument("invitees");
        ZIMCallInviteConfig config = ZIMPluginConverter.oZIMCallInviteConfig(
            Objects.requireNonNull(call.argument("config")));

        zim.callInvite(invitees, config, new ZIMCallInvitationSentCallback() {
            @Override
            public void onCallInvitationSent(String callID, ZIMCallInvitationSentInfo info,
                                             ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("callID", callID);
                    resultMap.put("info", ZIMPluginConverter.mZIMCallInvitationSentInfo(info));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void callingInvite(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> invitees = call.argument("invitees");
        ZIMCallingInviteConfig config = ZIMPluginConverter.oZIMCallingInviteConfig(
            Objects.requireNonNull(call.argument("config")));
        String callID = call.argument("callID");

        zim.callingInvite(invitees, callID, config, new ZIMCallingInvitationSentCallback() {
            @Override
            public void onCallingInvitationSent(String callID, ZIMCallingInvitationSentInfo info,
                                                ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("callID", callID);
                    resultMap.put("info", ZIMPluginConverter.mZIMCallingInvitationSentInfo(info));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void callJoin(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String callID = call.argument("callID");
        ZIMCallJoinConfig joinConfig =
            ZIMPluginConverter.oZIMCallJoinConfig(call.argument("config"));
        zim.callJoin(callID, joinConfig, new ZIMCallJoinSentCallback() {
            @Override
            public void onCallJoinSent(String callID, ZIMCallJoinSentInfo info,
                                       ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("callID", callID);
                    resultMap.put("info", ZIMPluginConverter.mZIMCallJoinSentInfo(info));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void callQuit(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String callID = call.argument("callID");
        ZIMCallQuitConfig config =
            ZIMPluginConverter.oZIMCallQuitConfig(Objects.requireNonNull(call.argument("config")));
        zim.callQuit(callID, config, new ZIMCallQuitSentCallback() {
            @Override
            public void onCallQuitSent(String callID, ZIMCallQuitSentInfo info,
                                       ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("callID", callID);
                    resultMap.put("info", ZIMPluginConverter.mZIMCallQuitSentInfo(info));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void callEnd(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String callID = call.argument("callID");

        ZIMCallEndConfig config =
            ZIMPluginConverter.oZIMCallEndConfig(Objects.requireNonNull(call.argument("config")));

        zim.callEnd(callID, config, new ZIMCallEndSentCallback() {
            @Override
            public void onCallEndSent(String callID, ZIMCallEndedSentInfo info,
                                      ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("callID", callID);
                    resultMap.put("info", ZIMPluginConverter.mZIMCallEndSentInfo(info));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void callCancel(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> invitees = call.argument("invitees");
        ZIMCallCancelConfig config = ZIMPluginConverter.oZIMCallCancelConfig(
            Objects.requireNonNull(call.argument("config")));
        String callID = call.argument("callID");
        zim.callCancel(invitees, callID, config, new ZIMCallCancelSentCallback() {
            @Override
            public void onCallCancelSent(String callID, ArrayList<String> errorInvitees,
                                         ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("callID", callID);
                    resultMap.put("errorInvitees", errorInvitees);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void callAccept(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String callID = call.argument("callID");
        ZIMCallAcceptConfig config = ZIMPluginConverter.oZIMCallAcceptConfig(
            Objects.requireNonNull(call.argument("config")));

        zim.callAccept(callID, config, new ZIMCallAcceptanceSentCallback() {
            @Override
            public void onCallAcceptanceSent(String callID, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("callID", callID);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void callReject(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String callID = call.argument("callID");
        ZIMCallRejectConfig config = ZIMPluginConverter.oZIMCallRejectConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.callReject(callID, config, new ZIMCallRejectionSentCallback() {
            @Override
            public void onCallRejectionSent(String callID, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("callID", callID);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }
    public static void addMessageReaction(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMMessage message = (ZIMMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("message")));
        String reactionType = Objects.requireNonNull(call.argument("reactionType"));
        ZIMMessageReactionAddConfig config = ZIMPluginConverter.oZIMMessageReactionAddConfig(
            Objects.requireNonNull(call.argument("config")));

        zim.addMessageReaction(
            reactionType, message, config, new ZIMMessageReactionAddedCallback() {
                @Override
                public void onMessageReactionAdded(ZIMMessageReaction reaction, ZIMError error) {
                    if (error.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("reaction", ZIMPluginConverter.mZIMMessageReaction(reaction));
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(error.code.value()), error.message, null);
                    }
                }
            });
    }

    public static void deleteMessageReaction(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMMessage message = (ZIMMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("message")));
        String reactionType = Objects.requireNonNull(call.argument("reactionType"));
        zim.deleteMessageReaction(reactionType, message, new ZIMMessageReactionDeletedCallback() {
            @Override
            public void onMessageReactionDeleted(ZIMMessageReaction reaction, ZIMError error) {
                if (error.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("reaction", ZIMPluginConverter.mZIMMessageReaction(reaction));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(error.code.value()), error.message, null);
                }
            }
        });
    }

    public static void deleteMessageAllReactions(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMMessage message = (ZIMMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("message")));

        zim.deleteMessageAllReactions(message, new ZIMMessageReactionsAllDeletedCallback() {
            @Override
            public void onMessageReactionsAllDeleted(ZIMError error) {
                if (error.code == ZIMErrorCode.SUCCESS) {

                    result.success(null);
                } else {
                    result.error(String.valueOf(error.code.value()), error.message, null);
                }
            }
        });
    }

    public static void queryMessageReactionUserList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ZIMMessage message = (ZIMMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("message")));
        ZIMMessageReactionUserQueryConfig config =
            ZIMPluginConverter.oZIMMessageReactionUsersQueryConfig(
                Objects.requireNonNull(call.argument("config")));

        zim.queryMessageReactionUserList(
            message, config, new ZIMMessageReactionUserListQueriedCallback() {
                @Override
                public void onMessageReactionUserListQueried(
                    ZIMMessage message, ArrayList<ZIMMessageReactionUserFullInfo> userList,
                    String reactionType, long nextFlag, int totalCount, ZIMError error) {
                    if (error.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("message", ZIMPluginConverter.mZIMMessage(message));
                        resultMap.put(
                            "userList",
                            ZIMPluginConverter.mZIMMessageReactionUserInfoListByFullInfoList(
                                userList));
                        resultMap.put(
                            "userInfoList",
                            ZIMPluginConverter.mZIMMessageReactionUserFullInfoList(userList));
                        resultMap.put("reactionType", reactionType);
                        resultMap.put("nextFlag", nextFlag);
                        resultMap.put("totalCount", totalCount);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(error.code.value()), error.message, null);
                    }
                }
            });
    }

    public static void queryCallInvitationList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMCallInvitationQueryConfig config = ZIMPluginConverter.oZIMQueryCallListConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.queryCallInvitationList(config, new ZIMCallInvitationListQueriedCallback() {
            @Override
            public void onCallInvitationListQueried(ArrayList<ZIMCallInfo> callList, long nextFlag,
                                                    ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("callList", ZIMPluginConverter.mZIMCallInfoList(callList));
                    resultMap.put("nextFlag", nextFlag);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    // addFriend
    public static void addFriend(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String userID = call.argument("userID");
        HashMap<String, Object> configMap = call.argument("config");
        ZIMFriendAddConfig config = ZIMPluginConverter.oZIMFriendAddConfig(configMap);

        LogWriter.writeLog("Flutter Android invoke add Friend. attributes:" +
                           config.friendAttributes.toString());
        zim.addFriend(userID, config, new ZIMFriendAddedCallback() {
            @Override
            public void onFriendAdded(ZIMFriendInfo friendInfo, ZIMError zimError) {
                LogWriter.writeLog(
                    "Flutter Android add Friend Callback receive.friendInfo attributes:" +
                    friendInfo.friendAttributes.toString());
                if (zimError.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("friendInfo", ZIMPluginConverter.mZIMFriendInfo(
                                                    friendInfo)); // Assuming mZIMFriendInfo exists
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(zimError.code.value()), zimError.message, null);
                }
            }
        });
    }

    // sendFriendApplication
    public static void sendFriendApplication(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String userID = call.argument("userID");
        HashMap<String, Object> configMap = call.argument("config");
        ZIMFriendApplicationSendConfig config =
            ZIMPluginConverter.oZIMFriendApplicationSendConfig(configMap);
        LogWriter.writeLog("Flutter Native Android invoke sendFriendApplication,attributes:" +
                           config.friendAttributes.toString());
        zim.sendFriendApplication(userID, config, new ZIMFriendApplicationSentCallback() {
            @Override
            public void onFriendApplicationSent(ZIMFriendApplicationInfo applicationInfo,
                                                ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put(
                        "applicationInfo",
                        ZIMPluginConverter.mZIMFriendApplicationInfo(
                            applicationInfo)); // Assuming mZIMFriendApplicationInfo exists
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    // deleteFriend
    public static void deleteFriends(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> userIDs = call.argument("userIDs");
        HashMap<String, Object> configMap = call.argument("config");
        ZIMFriendDeleteConfig config = ZIMPluginConverter.oZIMFriendDeleteConfig(configMap);

        zim.deleteFriends(userIDs, config, new ZIMFriendsDeletedCallback() {
            @Override
            public void onFriendsDeleted(ArrayList<ZIMErrorUserInfo> errorUserList,
                                         ZIMError zimError) {
                if (zimError.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    ArrayList<HashMap<String, Object>> errorUsersMapList = new ArrayList<>();
                    for (ZIMErrorUserInfo userInfo : errorUserList) {
                        HashMap<String, Object> userInfoMap = ZIMPluginConverter.mZIMErrorUserInfo(
                            userInfo); // 假设存在 mZIMErrorUserInfo 转换函数
                        errorUsersMapList.add(userInfoMap);
                    }
                    resultMap.put("errorUserList", errorUsersMapList);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(zimError.code.value()), zimError.message, null);
                }
            }
        });
    }

    // checkFriendRelation
    public static void checkFriendsRelation(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> userIDs = call.argument("userIDs");
        HashMap<String, Object> configMap = call.argument("config");
        ZIMFriendRelationCheckConfig config =
            ZIMPluginConverter.oZIMFriendRelationCheckConfig(configMap);

        zim.checkFriendsRelation(userIDs, config, new ZIMFriendsRelationCheckedCallback() {
            @Override
            public void onFriendsRelationChecked(ArrayList<ZIMFriendRelationInfo> relationInfos,
                                                 ArrayList<ZIMErrorUserInfo> errorUserList,
                                                 ZIMError zimError) {
                if (zimError.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    // 转换关系信息列表
                    ArrayList<HashMap<String, Object>> relationInfoMapList = new ArrayList<>();
                    for (ZIMFriendRelationInfo info : relationInfos) {
                        HashMap<String, Object> infoMap = ZIMPluginConverter.mZIMFriendRelationInfo(
                            info); // 假设存在 mZIMFriendRelationInfo 转换函数
                        relationInfoMapList.add(infoMap);
                    }
                    resultMap.put("relationInfos", relationInfoMapList);

                    // 转换错误用户信息
                    ArrayList<HashMap<String, Object>> errorUsersMapList = new ArrayList<>();
                    for (ZIMErrorUserInfo errorInfo : errorUserList) {
                        HashMap<String, Object> errorInfoMap = ZIMPluginConverter.mZIMErrorUserInfo(
                            errorInfo); // 假设存在 mZIMErrorUserInfo 转换函数
                        errorUsersMapList.add(errorInfoMap);
                    }
                    resultMap.put("errorUserList", errorUsersMapList);

                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(zimError.code.value()), zimError.message, null);
                }
            }
        });
    }

    // updateFriendAlias
    public static void updateFriendAlias(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String friendAlias = call.argument("friendAlias");
        String userID = call.argument("userID");

        zim.updateFriendAlias(friendAlias, userID, new ZIMFriendAliasUpdatedCallback() {
            @Override
            public void onFriendAliasUpdated(ZIMFriendInfo friendInfo, ZIMError zimError) {
                if (zimError.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("friendInfo",
                                  ZIMPluginConverter.mZIMFriendInfo(
                                      friendInfo)); // 假设存在 mZIMFriendInfo 转换函数
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(zimError.code.value()), zimError.message, null);
                }
            }
        });
    }

    // updateFriendAttributes
    public static void updateFriendAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        HashMap<String, String> friendAttributes = call.argument("friendAttributes");
        String userID = call.argument("userID");

        zim.updateFriendAttributes(
            friendAttributes, userID, new ZIMFriendAttributesUpdatedCallback() {
                @Override
                public void onFriendAttributesUpdated(ZIMFriendInfo friendInfo, ZIMError zimError) {
                    if (zimError.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("friendInfo",
                                      ZIMPluginConverter.mZIMFriendInfo(
                                          friendInfo)); // 假设存在 mZIMFriendInfo 转换函数
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(zimError.code.value()), zimError.message, null);
                    }
                }
            });
    }

    // queryFriendsInfo
    public static void queryFriendsInfo(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> userIDs = call.argument("userIDs");

        zim.queryFriendsInfo(userIDs, new ZIMFriendsInfoQueriedCallback() {
            @Override
            public void onFriendsInfoQueried(ArrayList<ZIMFriendInfo> friendInfos,
                                             ArrayList<ZIMErrorUserInfo> errorUserList,
                                             ZIMError zimError) {
                if (zimError.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    // 转换朋友信息列表
                    ArrayList<HashMap<String, Object>> friendInfoMapList = new ArrayList<>();
                    for (ZIMFriendInfo friendInfo : friendInfos) {
                        HashMap<String, Object> friendInfoMap = ZIMPluginConverter.mZIMFriendInfo(
                            friendInfo); // 假设存在 mZIMFriendInfo 转换函数
                        friendInfoMapList.add(friendInfoMap);
                    }
                    LogWriter.writeLog(
                        "flutter native android onFriendsInfoQueried,friendsInfos size:" +
                        friendInfos.size() + "friendsMapList size:" + friendInfoMapList.size());
                    resultMap.put("friendInfos", friendInfoMapList);

                    // 转换错误用户信息
                    ArrayList<HashMap<String, Object>> errorUsersMapList = new ArrayList<>();
                    for (ZIMErrorUserInfo errorInfo : errorUserList) {
                        HashMap<String, Object> errorInfoMap = ZIMPluginConverter.mZIMErrorUserInfo(
                            errorInfo); // 假设存在 mZIMErrorUserInfo 转换函数
                        errorUsersMapList.add(errorInfoMap);
                    }
                    resultMap.put("errorUserList", errorUsersMapList);

                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(zimError.code.value()), zimError.message, null);
                }
            }
        });
    }

    // acceptFriendApplication
    public static void acceptFriendApplication(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String userID = call.argument("userID");
        HashMap<String, Object> configMap = call.argument("config");
        ZIMFriendApplicationAcceptConfig config =
            ZIMPluginConverter.oZIMFriendApplicationAcceptConfig(configMap);
        LogWriter.writeLog("flutter native android acceptFriendApplication,attributes:" +
                           config.friendAttributes.toString() + "alias:" + config.friendAlias);
        zim.acceptFriendApplication(userID, config, new ZIMFriendApplicationAcceptedCallback() {
            @Override
            public void onFriendApplicationAccepted(ZIMFriendInfo friendInfo, ZIMError errorInfo) {
                LogWriter.writeLog(
                    "flutter native android onFriendApplicationAccepted,attributes:" +
                    friendInfo.friendAttributes.toString() + "alias:" + friendInfo.friendAlias);
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("friendInfo",
                                  ZIMPluginConverter.mZIMFriendInfo(
                                      friendInfo)); // 假设存在 mZIMFriendApplicationInfo 转换函数
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    // rejectFriendApplication
    public static void rejectFriendApplication(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String userID = call.argument("userID");
        HashMap<String, Object> configMap = call.argument("config");
        ZIMFriendApplicationRejectConfig config =
            ZIMPluginConverter.oZIMFriendApplicationRejectConfig(configMap);

        zim.rejectFriendApplication(userID, config, new ZIMFriendApplicationRejectedCallback() {
            @Override
            public void onFriendApplicationRejected(ZIMUserInfo userInfo, ZIMError zimError) {
                LogWriter.writeLog("Flutter Android Native onFriendApplicationRejected,userInfo:" +
                                   userInfo.toString());
                if (zimError.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("userInfo", ZIMPluginConverter.mZIMUserInfo(
                                                  userInfo)); // 假设存在 mZIMUserInfo 转换函数
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(zimError.code.value()), zimError.message, null);
                }
            }
        });
    }

    // queryFriendList
    public static void queryFriendList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        HashMap<String, Object> configMap = call.argument("config");
        ZIMFriendListQueryConfig config = ZIMPluginConverter.oZIMFriendListQueryConfig(configMap);

        zim.queryFriendList(config, new ZIMFriendListQueriedCallback() {
            @Override
            public void onFriendListQueried(ArrayList<ZIMFriendInfo> friendList, int nextFlag,
                                            ZIMError zimError) {
                if (zimError.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    // 转换朋友信息列表
                    ArrayList<HashMap<String, Object>> friendInfoMapList = new ArrayList<>();
                    for (ZIMFriendInfo friendInfo : friendList) {
                        HashMap<String, Object> friendInfoMap = ZIMPluginConverter.mZIMFriendInfo(
                            friendInfo); // 假设存在 mZIMFriendInfo 转换函数
                        friendInfoMapList.add(friendInfoMap);
                    }
                    resultMap.put("friendList", friendInfoMapList);
                    resultMap.put("nextFlag", nextFlag);

                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(zimError.code.value()), zimError.message, null);
                }
            }
        });
    }

    // queryFriendApplicationList
    public static void queryFriendApplicationList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        HashMap<String, Object> configMap = call.argument("config");
        ZIMFriendApplicationListQueryConfig config =
            ZIMPluginConverter.oZIMFriendApplicationListQueryConfig(configMap);

        zim.queryFriendApplicationList(config, new ZIMFriendApplicationListQueriedCallback() {
            @Override
            public void onFriendApplicationListQueried(
                ArrayList<ZIMFriendApplicationInfo> applicationList, int nextFlag,
                ZIMError zimError) {
                if (zimError.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    // 转换申请信息列表
                    ArrayList<HashMap<String, Object>> applicationInfoMapList = new ArrayList<>();
                    for (ZIMFriendApplicationInfo applicationInfo : applicationList) {
                        HashMap<String, Object> applicationInfoMap =
                            ZIMPluginConverter.mZIMFriendApplicationInfo(
                                applicationInfo); // 假设存在 mZIMFriendApplicationInfo 转换函数
                        applicationInfoMapList.add(applicationInfoMap);
                    }
                    resultMap.put("applicationList", applicationInfoMapList);
                    resultMap.put("nextFlag", nextFlag);

                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(zimError.code.value()), zimError.message, null);
                }
            }
        });
    }

    public static void searchLocalFriends(MethodCall call, Result result) {

        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        HashMap<String, Object> configMap = call.argument("config");
        ZIMFriendSearchConfig config = ZIMPluginConverter.oZIMFriendSearchConfig(configMap);
        zim.searchLocalFriends(config, new ZIMFriendsSearchedCallback() {
            @Override
            public void onFriendsSearched(ArrayList<ZIMFriendInfo> friendInfos, int nextFlag,
                                          ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    ArrayList<HashMap<String, Object>> friendInfosMapList = new ArrayList<>();
                    for (ZIMFriendInfo friendInfo : friendInfos) {
                        HashMap<String, Object> friendHashMap =
                            ZIMPluginConverter.mZIMFriendInfo(friendInfo);
                        friendInfosMapList.add(friendHashMap);
                    }
                    resultMap.put("friendInfos", friendInfosMapList);
                    resultMap.put("nextFlag", nextFlag);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    // addUsersToBlacklist
    public static void addUsersToBlacklist(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> userIDs = call.argument("userIDs");

        zim.addUsersToBlacklist(userIDs, new ZIMBlacklistUsersAddedCallback() {
            @Override
            public void onBlacklistUsersAdded(ArrayList<ZIMErrorUserInfo> errorUserList,
                                              ZIMError error) {
                if (error.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    // 转换错误用户信息
                    ArrayList<HashMap<String, Object>> errorUsersMapList = new ArrayList<>();
                    for (ZIMErrorUserInfo errorUserInfo : errorUserList) {
                        HashMap<String, Object> errorUserInfoMap =
                            ZIMPluginConverter.mZIMErrorUserInfo(
                                errorUserInfo); // 假设存在 mZIMErrorUserInfo 转换函数
                        errorUsersMapList.add(errorUserInfoMap);
                    }
                    resultMap.put("errorUserList", errorUsersMapList);

                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(error.code.value()), error.message, null);
                }
            }
        });
    }

    public static void removeUsersFromBlacklist(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> userIDs = call.argument("userIDs");

        zim.removeUsersFromBlacklist(userIDs, new ZIMBlacklistUsersRemovedCallback() {
            @Override
            public void onBlacklistUsersRemoved(ArrayList<ZIMErrorUserInfo> errorUserInfoArrayList,
                                                ZIMError zimError) {
                if (zimError.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    // 转换错误用户信息
                    ArrayList<HashMap<String, Object>> errorUsersMapList = new ArrayList<>();
                    for (ZIMErrorUserInfo errorUserInfo : errorUserInfoArrayList) {
                        HashMap<String, Object> errorUserInfoMap =
                            ZIMPluginConverter.mZIMErrorUserInfo(
                                errorUserInfo); // 假设存在 mZIMErrorUserInfo 转换函数
                        errorUsersMapList.add(errorUserInfoMap);
                    }
                    resultMap.put("errorUserList", errorUsersMapList);

                    result.success(resultMap);
                } else {
                    // 在出现错误的情况下，返回错误信息
                    result.error(String.valueOf(zimError.code.value()), zimError.message, null);
                }
            }
        });
    }

    public static void queryBlacklist(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMBlacklistQueryConfig config = ZIMPluginConverter.oZIMBlacklistQueryConfig(
            Objects.requireNonNull(call.argument("config"))); // 从 call 中提取并转换配置
        zim.queryBlacklist(config, new ZIMBlacklistQueriedCallback() {
            @Override
            public void onBlacklistQueried(ArrayList<ZIMUserInfo> blacklist, int nextFlag,
                                           ZIMError zimError) {
                LogWriter.writeLog("Flutter Android onBlacklistQueried,size:%d " +
                                   blacklist.size());
                if (zimError.code == ZIMErrorCode.SUCCESS) {
                    // 在成功的情况下，处理并返回黑名单用户信息列表
                    ArrayList<HashMap<String, Object>> blacklistMapList = new ArrayList<>();
                    for (ZIMUserInfo userInfo : blacklist) {
                        HashMap<String, Object> userInfoMap = ZIMPluginConverter.mZIMUserInfo(
                            userInfo); // 假设存在 mZIMUserInfo 转换函数
                        blacklistMapList.add(userInfoMap);
                    }
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("blacklist", blacklistMapList);
                    resultMap.put("nextFlag", nextFlag);

                    result.success(resultMap);
                } else {
                    // 在出现错误的情况下，返回错误信息
                    result.error(String.valueOf(zimError.code.value()), zimError.message, null);
                }
            }
        });
    }

    public static void checkUserIsInBlacklist(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        String userID = call.argument("userID");
        zim.checkUserIsInBlacklist(userID, new ZIMBlacklistCheckedCallback() {
            @Override
            public void onBlacklistChecked(boolean isUserInBlacklist, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    // 在成功的情况下，返回用户是否在黑名单中的信息
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("isUserInBlacklist", isUserInBlacklist);
                    result.success(resultMap);
                } else {
                    // 在出现错误的情况下，返回错误信息
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryCombineMessageDetail(MethodCall call, Result result) {

        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ZIMCombineMessage message = (ZIMCombineMessage)ZIMPluginConverter.oZIMMessage(
            Objects.requireNonNull(call.argument("message")));

        zim.queryCombineMessageDetail(message, new ZIMCombineMessageDetailQueriedCallback() {
            @Override
            public void onCombineMessageDetailQueried(ZIMCombineMessage message, ZIMError error) {
                if (error.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("message", ZIMPluginConverter.mZIMMessage(message));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(error.code.value()), error.message, null);
                }
            }
        });
    }

    public static void clearLocalFileCache(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMFileCacheClearConfig config =
            ZIMPluginConverter.oZIMFileCacheClearConfig(call.argument("config"));
        zim.clearLocalFileCache(config, new ZIMFileCacheClearedCallback() {
            @Override
            public void onFileCacheCleared(ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    result.success(null);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryLocalFileCache(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMFileCacheQueryConfig config =
            ZIMPluginConverter.oZIMFileCacheQueryConfig(call.argument("config"));
        zim.queryLocalFileCache(config, new ZIMFileCacheQueriedCallback() {
            @Override
            public void onFileCacheQueried(ZIMFileCacheInfo fileCacheInfo, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("fileCacheInfo",
                                  ZIMPluginConverter.mZIMFileCacheInfo(fileCacheInfo));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void createCommunity(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMCommunityInfo communityInfo = ZIMPluginConverter.oZIMCommunityInfo(
            Objects.requireNonNull(call.argument("communityInfo")));
        ZIMCommunityCreateConfig config = ZIMPluginConverter.oZIMCommunityCreateConfig(
            Objects.requireNonNull(call.argument("config")));
        zim.createCommunity(communityInfo, config, new ZIMCommunityCreatedCallback() {
            @Override
            public void onCommunityCreated(ZIMCommunityFullInfo communityFullInfo,
                                           ZIMError errorInfo) {

                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> communityInfoMap =
                        ZIMPluginConverter.mZIMCommunityFullInfo(communityFullInfo);
                    resultMap.put("communityInfo", communityInfoMap);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void dismissCommunity(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityID = call.argument("communityID");
        zim.dismissCommunity(communityID, new ZIMCommunityDismissedCallback() {
            @Override
            public void onCommunityDismissed(String communityID, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("communityID", communityID);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void joinCommunity(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityID = call.argument("communityID");
        zim.joinCommunity(communityID, new ZIMCommunityJoinedCallback() {
            @Override
            public void onCommunityJoined(ZIMCommunityFullInfo communityFullInfo,
                                          ZIMError errorInfo) {

                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> communityInfoMap =
                        ZIMPluginConverter.mZIMCommunityFullInfo(communityFullInfo);
                    resultMap.put("communityInfo", communityInfoMap);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void leaveCommunity(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityID = call.argument("communityID");
        zim.leaveCommunity(communityID, new ZIMCommunityLeftCallback() {
            @Override
            public void onCommunityLeft(String communityID, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("communityID", communityID);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void enterCommunityAsVisitor(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityID = call.argument("communityID");
        zim.enterCommunityAsVisitor(communityID, new ZIMCommunityAsVisitorEnteredCallback() {
            @Override
            public void onCommunityAsVisitorEntered(ZIMCommunityFullInfo communityInfo,
                                                    ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> communityInfoMap =
                        ZIMPluginConverter.mZIMCommunityFullInfo(communityInfo);
                    resultMap.put("communityInfo", communityInfoMap);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void quitCommunityAsVisitor(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityID = call.argument("communityID");
        zim.quitCommunityAsVisitor(communityID, new ZIMCommunityAsVisitorQuitCallback() {
            @Override
            public void onCommunityAsVisitorQuit(String communityID, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("communityID", communityID);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateCommunityVisitorFetchMessageCount(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        int count = ZIMPluginCommonTools.safeGetIntValue(call.argument("count"));
        String communityID = call.argument("communityID");
        zim.updateCommunityVisitorFetchMessageCount(
            count, communityID, new ZIMCommunityVisitorFetchMessageCountUpdatedCallback() {
                @Override
                public void onCommunityVisitorFetchMessageCountUpdated(String communityID,
                                                                       ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void updateCommunityVisitorFetchMessageDuration(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        int duration = ZIMPluginCommonTools.safeGetIntValue(call.argument("duration"));
        String communityID = call.argument("communityID");
        zim.updateCommunityVisitorFetchMessageDuration(
            duration, communityID, new ZIMCommunityVisitorFetchMessageDurationUpdatedCallback() {
                @Override
                public void onCommunityVisitorFetchMessageDurationUpdated(String communityID,
                                                                          ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryCommunityInfo(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityID = call.argument("communityID");
        zim.queryCommunityInfo(communityID, new ZIMCommunityInfoQueriedCallback() {
            @Override
            public void onCommunityInfoQueried(ZIMCommunityFullInfo communityFullInfo,
                                               ZIMError errorInfo) {

                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    HashMap<String, Object> communityInfoMap =
                        ZIMPluginConverter.mZIMCommunityFullInfo(communityFullInfo);
                    resultMap.put("communityInfo", communityInfoMap);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void queryCommunityList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        int count = ZIMPluginCommonTools.safeGetIntValue(call.argument("count"));
        long nextFlag = ZIMPluginCommonTools.safeGetLongValue(call.argument("nextFlag"));
        ZIMCommunityListQueryConfig config =
            ZIMPluginConverter.oZIMCommunityListQueryConfig(call.argument("config"));

        zim.queryCommunityList(count, config, new ZIMCommunityListQueriedCallback() {
            @Override
            public void onCommunityListQueried(ArrayList<ZIMCommunity> communityList,
                                               long newNextFlag, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    ArrayList<HashMap<String, Object>> basicCommunityList =
                        ZIMPluginConverter.mZIMCommunityList(communityList);
                    resultMap.put("communityList", basicCommunityList);
                    resultMap.put("nextFlag", newNextFlag);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateCommunityName(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityName = call.argument("communityName");
        String communityID = call.argument("communityID");

        zim.updateCommunityName(communityName, communityID, new ZIMCommunityNameUpdatedCallback() {
            @Override
            public void onCommunityNameUpdated(String communityID, String communityName,
                                               ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();

                    resultMap.put("communityID", communityID);
                    resultMap.put("communityName", communityName);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateCommunityAvatarUrl(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityAvatarUrl = call.argument("communityAvatarUrl");
        String communityID = call.argument("communityID");

        zim.updateCommunityAvatarUrl(
            communityAvatarUrl, communityID, new ZIMCommunityAvatarUrlUpdatedCallback() {
                @Override
                public void onCommunityAvatarUrlUpdated(
                    String communityID, String communityAvatarUrl, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();

                        resultMap.put("communityID", communityID);
                        resultMap.put("communityAvatarUrl", communityAvatarUrl);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void updateCommunityNotice(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityNotice = call.argument("communityNotice");
        String communityID = call.argument("communityID");

        zim.updateCommunityNotice(
            communityNotice, communityID, new ZIMCommunityNoticeUpdatedCallback() {
                @Override
                public void onCommunityNoticeUpdated(String communityID, String communityNotice,
                                                     ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();

                        resultMap.put("communityID", communityID);
                        resultMap.put("communityNotice", communityNotice);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void updateCommunityJoinMode(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMCommunityJoinMode joinMode = ZIMCommunityJoinMode.getZIMCommunityJoinMode(
            ZIMPluginCommonTools.safeGetIntValue(call.argument("joinMode")));
        String communityID = call.argument("communityID");

        zim.updateCommunityJoinMode(
            joinMode, communityID, new ZIMCommunityJoinModeUpdatedCallback() {
                @Override
                public void onCommunityJoinModeUpdated(
                    String communityID, ZIMCommunityJoinMode joinMode, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();

                        resultMap.put("communityID", communityID);
                        resultMap.put("joinMode", joinMode.value());
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void sendCommunityJoinApplication(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMCommunityJoinApplicationSendConfig config =
            ZIMPluginConverter.oZIMCommunityJoinApplicationSendConfig(
                Objects.requireNonNull(call.argument("config")));
        String communityID = call.argument("communityID");
        zim.sendCommunityJoinApplication(
            communityID, config, new ZIMCommunityJoinApplicationSentCallback() {
                @Override
                public void onCommunityJoinApplicationSent(String communityID, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryCommunitySelfApplicationList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        int count = ZIMPluginCommonTools.safeGetIntValue(call.argument("count"));
        ZIMCommunitySelfApplicationListQueryConfig config =
            ZIMPluginConverter.oZIMCommunitySelfApplicationListQueryConfig(
                Objects.requireNonNull(call.argument("config")));
        zim.queryCommunitySelfApplicationList(
            count, config, new ZIMCommunitySelfApplicationListQueriedCallback() {
                @Override
                public void onCommunitySelfApplicationListQueried(
                    ArrayList<ZIMCommunityApplicationInfo> applicationList, long nextFlag,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        ArrayList<HashMap<String, Object>> applicationInfoMapList =
                            new ArrayList<>();
                        for (ZIMCommunityApplicationInfo applicationInfo : applicationList) {
                            applicationInfoMapList.add(
                                ZIMPluginConverter.mZIMCommunityApplicationInfo(applicationInfo));
                        }
                        resultMap.put("applicationList", applicationInfoMapList);
                        resultMap.put("nextFlag", nextFlag);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void cancelCommunityJoinApplication(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityID = call.argument("communityID");
        long applyID = ZIMPluginCommonTools.safeGetLongValue(call.argument("applyID"));
        ZIMCommunityJoinApplicationCancelConfig config =
            ZIMPluginConverter.oZIMCommunityJoinApplicationCancelConfig(
                Objects.requireNonNull(call.argument("config")));
        zim.cancelCommunityJoinApplication(
            applyID, communityID, config, new ZIMCommunityJoinApplicationCancelledCallback() {
                @Override
                public void onCommunityJoinApplicationCancelled(ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        result.success(null);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void acceptCommunityJoinApplication(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String userID = call.argument("userID");
        String communityID = call.argument("communityID");
        long applyID = ZIMPluginCommonTools.safeGetLongValue(call.argument("applyID"));
        ZIMCommunityJoinApplicationAcceptConfig config =
            ZIMPluginConverter.oZIMCommunityJoinApplicationAcceptConfig(
                Objects.requireNonNull(call.argument("config")));
        zim.acceptCommunityJoinApplication(
            userID, communityID, applyID, config,
            new ZIMCommunityJoinApplicationAcceptedCallback() {
                @Override
                public void onCommunityJoinApplicationAccepted(String communityID, String userID,
                                                               ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        resultMap.put("userID", userID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void rejectCommunityJoinApplication(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String userID = call.argument("userID");
        String communityID = call.argument("communityID");
        long applyID = ZIMPluginCommonTools.safeGetLongValue(call.argument("applyID"));
        ZIMCommunityJoinApplicationRejectConfig config =
            ZIMPluginConverter.oZIMCommunityJoinApplicationRejectConfig(
                Objects.requireNonNull(call.argument("config")));
        zim.rejectCommunityJoinApplication(
            userID, communityID, applyID, config,
            new ZIMCommunityJoinApplicationRejectedCallback() {
                @Override
                public void onCommunityJoinApplicationRejected(String communityID, String userID,
                                                               ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        resultMap.put("userID", userID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryCommunityApplicationList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityID = call.argument("communityID");
        int count = ZIMPluginCommonTools.safeGetIntValue(call.argument("count"));
        ZIMCommunityApplicationListQueryConfig config =
            ZIMPluginConverter.oZIMCommunityApplicationListQueryConfig(
                Objects.requireNonNull(call.argument("config")));
        zim.queryCommunityApplicationList(
            communityID, count, config, new ZIMCommunityApplicationListQueriedCallback() {
                @Override
                public void onCommunityApplicationListQueried(
                    ArrayList<ZIMCommunityApplicationInfo> applicationList, long nextFlag,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        ArrayList<HashMap<String, Object>> applicationInfoMapList =
                            new ArrayList<>();
                        for (ZIMCommunityApplicationInfo applicationInfo : applicationList) {
                            applicationInfoMapList.add(
                                ZIMPluginConverter.mZIMCommunityApplicationInfo(applicationInfo));
                        }
                        resultMap.put("applicationList", applicationInfoMapList);
                        resultMap.put("nextFlag", nextFlag);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void setCommunityAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityID = call.argument("communityID");
        HashMap<String, String> communityAttributes = call.argument("communityAttributes");

        zim.setCommunityAttributes(
            communityAttributes, communityID, new ZIMCommunityAttributesOperatedCallback() {
                @Override
                public void onCommunityAttributesOperated(
                    String communityID, ArrayList<String> errorKeys, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        resultMap.put("errorKeys", errorKeys);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void deleteCommunityAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> keys = call.argument("keys");
        String communityID = call.argument("communityID");

        zim.deleteCommunityAttributes(
            keys, communityID, new ZIMCommunityAttributesOperatedCallback() {
                @Override
                public void onCommunityAttributesOperated(
                    String communityID, ArrayList<String> errorKeys, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        resultMap.put("errorKeys", errorKeys);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void setCommunityNotificationStatus(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMCommunityMessageNotificationStatus status =
            ZIMCommunityMessageNotificationStatus.getZIMCommunityMessageNotificationStatus(
                ZIMPluginCommonTools.safeGetIntValue(call.argument("status")));
        String communityID = call.argument("communityID");

        zim.setCommunityNotificationStatus(
            status, communityID, new ZIMCommunityNotificationStatusSetCallback() {
                @Override
                public void onCommunityNotificationStatusSet(String communityID,
                                                             ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void inviteUsersIntoCommunity(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> userIDs = call.argument("userIDs");
        String communityID = call.argument("communityID");

        zim.inviteUsersIntoCommunity(userIDs, communityID, new ZIMCommunityUsersInvitedCallback() {
            @Override
            public void onCommunityUsersInvited(
                String communityID, ArrayList<ZIMErrorUserInfo> errorUserList, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("communityID", communityID);
                    // 转换错误用户信息
                    ArrayList<HashMap<String, Object>> errorUsersMapList = new ArrayList<>();
                    for (ZIMErrorUserInfo errorUserInfo : errorUserList) {
                        HashMap<String, Object> errorUserInfoMap =
                            ZIMPluginConverter.mZIMErrorUserInfo(
                                errorUserInfo); // 假设存在 mZIMErrorUserInfo 转换函数
                        errorUsersMapList.add(errorUserInfoMap);
                    }
                    resultMap.put("errorUserList", errorUsersMapList);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void kickCommunityMembers(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> userIDs = call.argument("userIDs");
        String communityID = call.argument("communityID");

        zim.kickCommunityMembers(userIDs, communityID, new ZIMCommunityMembersKickedCallback() {
            @Override
            public void onCommunityMembersKicked(
                String communityID, ArrayList<ZIMErrorUserInfo> errorUserList, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("communityID", communityID);
                    // 转换错误用户信息
                    ArrayList<HashMap<String, Object>> errorUsersMapList = new ArrayList<>();
                    for (ZIMErrorUserInfo errorUserInfo : errorUserList) {
                        HashMap<String, Object> errorUserInfoMap =
                            ZIMPluginConverter.mZIMErrorUserInfo(
                                errorUserInfo); // 假设存在 mZIMErrorUserInfo 转换函数
                        errorUsersMapList.add(errorUserInfoMap);
                    }
                    resultMap.put("errorUserList", errorUsersMapList);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void updateCommunityMemberRole(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        int memberRole = ZIMPluginCommonTools.safeGetIntValue(call.argument("memberRole"));
        String forUserID = call.argument("forUserID");
        String communityID = call.argument("communityID");

        zim.updateCommunityMemberRole(
            memberRole, forUserID, communityID, new ZIMCommunityMemberRoleUpdatedCallback() {
                @Override
                public void onCommunityMemberRoleUpdated(String communityID, String forUserID,
                                                         int memberRole, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        resultMap.put("forUserID", forUserID);
                        resultMap.put("memberRole", memberRole);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void transferCommunityOwner(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        String toUserID = call.argument("toUserID");
        String communityID = call.argument("communityID");

        zim.transferCommunityOwner(
            toUserID, communityID, new ZIMCommunityOwnerTransferredCallback() {
                @Override
                public void onCommunityOwnerTransferred(String communityID, String toUserID,
                                                        ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        resultMap.put("toUserID", toUserID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryCommunityMemberList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        int count = ZIMPluginCommonTools.safeGetIntValue(call.argument("count"));
        long nextFlag = ZIMPluginCommonTools.safeGetLongValue(call.argument("nextFlag"));
        String communityID = call.argument("communityID");
        ZIMCommunityMemberListQueryConfig config =
            ZIMPluginConverter.oZIMCommunityMemberListQueryConfig(call.argument("config"));

        zim.queryCommunityMemberList(
            communityID, count, config, new ZIMCommunityMemberListQueriedCallback() {
                @Override
                public void onCommunityMemberListQueried(
                    String communityID, ArrayList<ZIMCommunityMemberInfo> memberList, long nextFlag,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("memberList",
                                      ZIMPluginConverter.mZIMCommunityMemberInfoList(memberList));
                        resultMap.put("nextFlag", nextFlag);
                        resultMap.put("communityID", communityID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryCommunityMembers(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ArrayList<String> userIDs = call.argument("userIDs");
        String communityID = call.argument("communityID");
        zim.queryCommunityMembers(userIDs, communityID, new ZIMCommunityMembersQueriedCallback() {
            @Override
            public void onCommunityMembersQueried(
                String communityID, ArrayList<ZIMCommunityMemberInfo> memberList,
                ArrayList<ZIMErrorUserInfo> errorUserList, ZIMError errorInfo) {
                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("memberList",
                                  ZIMPluginConverter.mZIMCommunityMemberInfoList(memberList));
                    // 转换错误用户信息
                    ArrayList<HashMap<String, Object>> errorUsersMapList = new ArrayList<>();
                    for (ZIMErrorUserInfo errorUserInfo : errorUserList) {
                        HashMap<String, Object> errorUserInfoMap =
                            ZIMPluginConverter.mZIMErrorUserInfo(
                                errorUserInfo); // 假设存在 mZIMErrorUserInfo 转换函数
                        errorUsersMapList.add(errorUserInfoMap);
                    }
                    resultMap.put("errorUserList", errorUsersMapList);
                    resultMap.put("communityID", communityID);
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void createCommunityChannel(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ZIMCommunityChannelInfo channelInfo = ZIMPluginConverter.oZIMCommunityChannelInfo(
            Objects.requireNonNull(call.argument("channelInfo")));
        ZIMCommunityChannelCreateConfig config =
            ZIMPluginConverter.oZIMCommunityChannelCreateConfig(
                Objects.requireNonNull(call.argument("config")));
        zim.createCommunityChannel(channelInfo, config, new ZIMCommunityChannelCreatedCallback() {
            @Override
            public void onCommunityChannelCreated(ZIMCommunityChannelFullInfo channelInfo,
                                                  ZIMError errorInfo) {

                if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                    HashMap<String, Object> resultMap = new HashMap<>();
                    resultMap.put("channelInfo",
                                  ZIMPluginConverter.mZIMCommunityChannelFullInfo(channelInfo));
                    result.success(resultMap);
                } else {
                    result.error(String.valueOf(errorInfo.code.value()), errorInfo.message, null);
                }
            }
        });
    }

    public static void dismissCommunityChannel(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityID = call.argument("communityID");
        String channelID = call.argument("channelID");

        zim.dismissCommunityChannel(
            channelID, communityID, new ZIMCommunityChannelDismissedCallback() {
                @Override
                public void onCommunityChannelDismissed(String communityID, String channelID,
                                                        ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        resultMap.put("channelID", channelID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void updateCommunityChannelName(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String channelName = call.argument("channelName");
        String communityID = call.argument("communityID");
        String channelID = call.argument("channelID");

        zim.updateCommunityChannelName(
            channelName, channelID, communityID, new ZIMCommunityChannelNameUpdatedCallback() {
                @Override
                public void onCommunityChannelNameUpdated(String communityID, String channelID,
                                                          String channelName, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();

                        resultMap.put("communityID", communityID);
                        resultMap.put("channelID", channelID);
                        resultMap.put("channelName", channelName);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void updateCommunityChannelAvatarUrl(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String channelAvatarUrl = call.argument("channelAvatarUrl");
        String communityID = call.argument("communityID");
        String channelID = call.argument("channelID");

        zim.updateCommunityChannelAvatarUrl(
            channelAvatarUrl, channelID, communityID,
            new ZIMCommunityChannelAvatarUrlUpdatedCallback() {
                @Override
                public void onCommunityChannelAvatarUrlUpdated(String communityID, String channelID,
                                                               String channelAvatarUrl,
                                                               ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();

                        resultMap.put("communityID", communityID);
                        resultMap.put("channelID", channelID);
                        resultMap.put("channelAvatarUrl", channelAvatarUrl);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void updateCommunityChannelNotice(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String channelNotice = call.argument("channelNotice");
        String communityID = call.argument("communityID");
        String channelID = call.argument("channelID");

        zim.updateCommunityChannelNotice(
            channelNotice, channelID, communityID, new ZIMCommunityChannelNoticeUpdatedCallback() {
                @Override
                public void onCommunityChannelNoticeUpdated(String communityID, String channelID,
                                                            String channelNotice,
                                                            ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();

                        resultMap.put("communityID", communityID);
                        resultMap.put("channelID", channelID);
                        resultMap.put("channelNotice", channelNotice);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void setCommunityChannelAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityID = call.argument("communityID");
        String channelID = call.argument("channelID");
        HashMap<String, String> channelAttributes = call.argument("channelAttributes");

        zim.setCommunityChannelAttributes(
            channelAttributes, channelID, communityID,
            new ZIMCommunityChannelAttributesOperatedCallback() {
                @Override
                public void onCommunityChannelAttributesOperated(
                    String communityID, String channelID, ArrayList<String> errorKeys,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        resultMap.put("channelID", channelID);
                        resultMap.put("errorKeys", errorKeys);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void deleteCommunityChannelAttributes(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        ArrayList<String> keys = call.argument("keys");
        String communityID = call.argument("communityID");
        String channelID = call.argument("channelID");

        zim.deleteCommunityChannelAttributes(
            keys, channelID, communityID, new ZIMCommunityChannelAttributesOperatedCallback() {
                @Override
                public void onCommunityChannelAttributesOperated(
                    String communityID, String channelID, ArrayList<String> errorKeys,
                    ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        resultMap.put("channelID", channelID);
                        resultMap.put("errorKeys", errorKeys);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryCommunityChannelsInfo(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityID = call.argument("communityID");
        ArrayList<String> channelIDs = call.argument("channelIDs");

        zim.queryCommunityChannelsInfo(
            channelIDs, communityID, new ZIMCommunityChannelsInfoQueriedCallback() {
                @Override
                public void onCommunityChannelsInfoQueried(
                    String communityID, ArrayList<ZIMCommunityChannelFullInfo> channelInfos,
                    ArrayList<String> errorChannelIDs, ZIMError errorInfo) {

                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        resultMap.put(
                            "channelInfos",
                            ZIMPluginConverter.mZIMCommunityChannelFullInfoList(channelInfos));
                        resultMap.put("errorChannelIDs", errorChannelIDs);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void queryCommunityChannelList(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }

        String communityID = call.argument("communityID");
        int count = ZIMPluginCommonTools.safeGetIntValue(call.argument("count"));
        ZIMCommunityChannelListQueryConfig config =
            ZIMPluginConverter.oZIMCommunityChannelListQueryConfig(call.argument("config"));

        zim.queryCommunityChannelList(
            communityID, count, config, new ZIMCommunityChannelListQueriedCallback() {
                @Override
                public void onCommunityChannelListQueried(
                    String communityID, ArrayList<ZIMCommunityChannel> channelList,
                    long newNextFlag, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("communityID", communityID);
                        resultMap.put("channelList",
                                      ZIMPluginConverter.mZIMCommunityChannelList(channelList));
                        resultMap.put("nextFlag", newNextFlag);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void muteCommunityMembers(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ArrayList<String> userIDs = call.argument("userIDs");
        String communityID = call.argument("communityID");
        ZIMCommunityMemberMuteConfig config =
            ZIMPluginConverter.oZIMCommunityMemberMuteConfig(call.argument("config"));
        boolean isMute = call.argument("isMute");
        zim.muteCommunityMembers(
            isMute, userIDs, communityID, config, new ZIMCommunityMembersMutedCallback() {
                @Override
                public void onCommunityMembersMuted(
                    String communityID, String channelID, boolean isMute,
                    ArrayList<ZIMErrorUserInfo> errorUserList, ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        // 转换错误用户信息
                        ArrayList<HashMap<String, Object>> errorUsersMapList = new ArrayList<>();
                        for (ZIMErrorUserInfo errorUserInfo : errorUserList) {
                            HashMap<String, Object> errorUserInfoMap =
                                ZIMPluginConverter.mZIMErrorUserInfo(
                                    errorUserInfo); // 假设存在 mZIMErrorUserInfo 转换函数
                            errorUsersMapList.add(errorUserInfoMap);
                        }
                        resultMap.put("isMute", isMute);
                        resultMap.put("errorUserList", errorUsersMapList);
                        resultMap.put("communityID", communityID);
                        resultMap.put("channelID", channelID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }

    public static void muteCommunityChannels(MethodCall call, Result result) {
        String handle = call.argument("handle");
        ZIM zim = engineMap.get(handle);
        if (zim == null) {
            result.error("-1", "no native instance", null);
            return;
        }
        ArrayList<String> channelIDs = call.argument("channelIDs");
        String communityID = call.argument("communityID");
        ZIMCommunityChannelMuteConfig config =
            ZIMPluginConverter.oZIMCommunityChannelMuteConfig(call.argument("config"));
        boolean isMute = call.argument("isMute");
        zim.muteCommunityChannels(
            isMute, channelIDs, communityID, config, new ZIMCommunityChannelsMutedCallback() {
                @Override
                public void onCommunityChannelsMuted(String communityID, boolean isMute,
                                                     ArrayList<String> errorChannelIDs,
                                                     ZIMError errorInfo) {
                    if (errorInfo.code == ZIMErrorCode.SUCCESS) {
                        HashMap<String, Object> resultMap = new HashMap<>();
                        resultMap.put("isMute", isMute);
                        resultMap.put("errorChannelIDs", errorChannelIDs);
                        resultMap.put("communityID", communityID);
                        result.success(resultMap);
                    } else {
                        result.error(String.valueOf(errorInfo.code.value()), errorInfo.message,
                                     null);
                    }
                }
            });
    }
}
