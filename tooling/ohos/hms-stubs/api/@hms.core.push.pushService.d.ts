// Non-official HMS PushKit stubs for caller type-checking only; final compatibility is governed by the real HMS SDK.
// Source: Huawei Push Kit ArkTS API reference (pushService).
import { Ability } from '@ohos.app.ability.Ability';
import { AsyncCallback, BusinessError, Callback } from '@ohos.base';
import pushCommon from '@hms.core.push.pushCommon';

declare namespace pushService {
  function getToken(callback: AsyncCallback<string>): void;
  function getToken(): Promise<string>;

  function deleteToken(callback: AsyncCallback<void>): void;
  function deleteToken(): Promise<void>;

  function bindAppProfileId(
    appProfileType: pushCommon.AppProfileType,
    appProfileId: string,
    callback: AsyncCallback<void>,
  ): void;
  function bindAppProfileId(
    appProfileType: pushCommon.AppProfileType,
    appProfileId: string,
  ): Promise<void>;

  function unbindAppProfileId(appProfileId: string, callback: AsyncCallback<void>): void;
  function unbindAppProfileId(appProfileId: string): Promise<void>;

  // One registration per pushType: a second one throws 1000900005.
  function receiveMessage(
    pushType: PushType,
    ability: Ability,
    onMessage: Callback<pushCommon.PushPayload>,
  ): void;

  function on(type: 'tokenUpdate', ability: Ability, callback: Callback<string>): void;
  function off(type: 'tokenUpdate', callback?: Callback<string>): void;
}

export type PushType = 'DEFAULT' | 'IM' | 'VoIP' | 'BACKGROUND' | 'EMERGENCY';

export default pushService;
