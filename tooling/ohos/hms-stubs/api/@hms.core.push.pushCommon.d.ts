// Non-official HMS PushKit stubs for caller type-checking only; final compatibility is governed by the real HMS SDK.
// Source: Huawei Push Kit ArkTS API reference (pushCommon).
declare namespace pushCommon {
  enum AppProfileType {
    PROFILE_TYPE_HUAWEI_ACCOUNT = 0,
    PROFILE_TYPE_APPLICATION_ACCOUNT = 1,
  }

  interface NotificationPayload {
    category?: string;
    title?: string;
    body?: string;
  }

  interface PushPayload {
    data?: string;
    notification?: NotificationPayload;
    extraData?: string;
  }
}

export default pushCommon;
