// HMS Push Kit token bridge: gets the Push Token at startup and reports it over `dsh/push`.
// The token is also logged so it can be registered on a Host before the Dart side uses it.
import {
  AbilityAware, AbilityPluginBinding, Any, FlutterPlugin,
  FlutterPluginBinding, MethodCall, MethodChannel, MethodResult
} from '@ohos/flutter_ohos';
import UIAbility from '@ohos.app.ability.UIAbility';
import { BusinessError } from '@ohos.base';
import hilog from '@ohos.hilog';
import type { pushCommon } from '@kit.PushKit';
import { PushKit, loadPushKit } from './HmsKits';

const TAG = 'dsh-go-push';
const DOMAIN = 0x0000;

export default class HmsPushPlugin implements FlutterPlugin, AbilityAware {
  private engine?: FlutterPluginBinding;
  private ability?: AbilityPluginBinding;
  private channel?: MethodChannel;
  private token: string = '';
  private diag: string = 'IDLE';

  getUniqueClassName(): string { return 'DshHmsPushPlugin'; }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    if (this.engine) this.onDetachedFromEngine(this.engine);
    this.engine = binding;
    this.channel = new MethodChannel(binding.getBinaryMessenger(), 'dsh/push');
    this.channel.setMethodCallHandler({ onMethodCall: (call: MethodCall, result: MethodResult): void => {
      if (this.engine !== binding) { result.success(''); return; }
      if (call.method === 'getToken') { result.success(this.token); return; }
      if (call.method === 'status') {
        result.success(new Map<string, Any>([['token', this.token], ['diag', this.diag]]));
        return;
      }
      result.notImplemented();
    } });
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    if (this.engine !== binding) return;
    this.channel?.setMethodCallHandler(null);
    this.channel = undefined;
    this.engine = undefined;
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    if (this.ability === binding) return;
    this.ability = binding;
    this.start(binding);
  }

  onDetachedFromAbility(): void { this.ability = undefined; }

  private start(binding: AbilityPluginBinding): void {
    const ability: UIAbility = binding.getAbility();
    hilog.warn(DOMAIN, TAG, 'push plugin starting');
    loadPushKit().then((kit: PushKit): void => {
      hilog.warn(DOMAIN, TAG, 'Push Kit loaded');
      if (this.ability !== binding) return;
      this.fetchToken(kit);
      this.registerTokenUpdate(kit, ability, binding);
      this.registerMessage(kit, ability, binding);
    }).catch((error: Error): void => {
      this.diag = 'KIT_UNAVAILABLE';
      hilog.warn(DOMAIN, TAG, 'Push Kit unavailable: %{public}s', error.message);
    });
  }

  private fetchToken(kit: PushKit): void {
    this.diag = 'CALLING';
    try {
      kit.getToken().then((token: string): void => {
        this.token = token;
        this.diag = 'OK_LEN_' + token.length;
        hilog.warn(DOMAIN, TAG, 'push token acquired len=%{public}d', token.length);
        hilog.warn(DOMAIN, TAG, 'push token %{public}s', token);
      }).catch((error: BusinessError): void => {
        this.diag = 'ERR_' + error.code;
        hilog.warn(DOMAIN, TAG, 'getToken failed: %{public}d %{public}s', error.code, error.message);
      });
    } catch (error) {
      const err = error as BusinessError;
      this.diag = 'THROW_' + err.code;
      hilog.warn(DOMAIN, TAG, 'getToken threw: %{public}d %{public}s', err.code, err.message);
    }
  }

  private registerTokenUpdate(kit: PushKit, ability: UIAbility, binding: AbilityPluginBinding): void {
    try {
      kit.onTokenUpdate(ability, (token: string): void => {
        if (this.ability !== binding) return;
        this.token = token;
        this.diag = 'UPDATED_LEN_' + token.length;
        hilog.warn(DOMAIN, TAG, 'push token updated len=%{public}d', token.length);
        hilog.warn(DOMAIN, TAG, 'push token %{public}s', token);
      });
    } catch (error) {
      const err = error as BusinessError;
      hilog.warn(DOMAIN, TAG, 'on tokenUpdate failed: %{public}d %{public}s', err.code, err.message);
    }
  }

  private registerMessage(kit: PushKit, ability: UIAbility, binding: AbilityPluginBinding): void {
    try {
      kit.receiveMessage(ability, (payload: pushCommon.PushPayload): void => {
        if (this.ability !== binding) return;
        hilog.warn(DOMAIN, TAG, 'foreground push received: %{public}s', JSON.stringify(payload));
      });
    } catch (error) {
      const err = error as BusinessError;
      hilog.warn(DOMAIN, TAG, 'receiveMessage failed: %{public}d %{public}s', err.code, err.message);
    }
  }
}
