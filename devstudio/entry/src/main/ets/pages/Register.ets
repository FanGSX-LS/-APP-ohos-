import { promptAction, router } from "@kit.ArkUI";
import { http } from '@kit.NetworkKit';
import { common } from '@kit.AbilityKit';

// 定义注册响应接口
interface GeneratedTypeLiteralInterface_1 {
  msg?: string;
  username?: string;
}

interface RegisterResponse {
  code: number;
  message: string;
  data?: GeneratedTypeLiteralInterface_1;
}

interface RegisterError {
  code?: number;
  message?: string;
}

@Entry
@Component
export struct Register {
  @State message: string = 'Hello World';
  @State phone: string = '';
  @State password: string = '';
  @State realname: string = '';
  @State address: string = ''; // 地址输入
  @State avater: string = 'https://free.picui.cn/free/2026/01/11/69638c00c9ed7.png'; // 头像URL（可输入）
  @State check: boolean = false;
  @State borderColorValue: string = '#00ffffff';
  @State borderColorValuePassword: string = '#00ffffff';
  @State borderColorValueRealname: string = '#00ffffff';
  @State borderColorValueAddress: string = '#00ffffff';
  @State borderColorValueAvater: string = '#00ffffff';
  @State isLoading: boolean = false;
  @State apiurl:string=''
  private context = getContext(this) as common.UIAbilityContext;

  onPageShow(): void {
    this.apiurl=(router.getParams() as Record<string,string>)?.regapiurl
  }

  // 注册请求方法 - 完整API格式
  private async registerRequest(
    username: string,
    password: string,
    realname: string,
    address: string,
    avater: string
  ): Promise<RegisterResponse> {
    return new Promise((resolve, reject) => {
      // 使用完整的API格式
      const url = `http://${this.apiurl}/user/add?username=${encodeURIComponent(username)}&realname=${encodeURIComponent(realname)}&status=1&address=${encodeURIComponent(address)}&avater=${encodeURIComponent(avater)}&password=${encodeURIComponent(password)}`;

      http.createHttp().request(url, (err, data) => {
        if (err) {
          const networkError: RegisterError = { code: 500, message: '网络请求失败' };
          reject(networkError);
          return;
        }

        try {
          const resultString = data.result as string;
          const result = JSON.parse(resultString) as RegisterResponse;
          resolve(result);
        } catch (e) {
          const parseError: RegisterError = { code: 502, message: '数据解析错误' };
          reject(parseError);
        }
      });
    });
  }

  build() {
    Column() {
      /*LOGO*/

      Column() {
        // 头像预览（在输入框顶部）
        if (this.avater.trim()) {
          Image(this.avater)
            .height(200)
            .width(200)
            .borderRadius(100)
            .objectFit(ImageFit.Cover)
            .margin({ bottom: 10 })
            .onError(() => {
              promptAction.showToast({ message: '头像URL无效，将使用默认头像' });
              this.avater = 'https://free.picui.cn/free/2026/01/11/69638c00c9ed7.png';
            })
        } else {
          // 占位提示
          Text('头像预览')
            .fontSize(12)
            .fontColor('#999999')
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ bottom: 10 })
        }

        // 手机号输入框
        TextInput({ placeholder: '请输入手机号' })
          .borderWidth(1)
          .borderColor(this.borderColorValue)
          .borderStyle(BorderStyle.Solid)
          .inputFilter('[0-9]')
          .width('75%')
          .height('7%')
          .borderRadius(10)
          .margin({ bottom: 10 })
          .onFocus(() => {
            this.borderColorValue = '#ff007ed6'
          })
          .onBlur(() => {
            this.borderColorValue = '#00FFFFFF'
          })
          .onChange((value: string) => {
            this.phone = value
          })
          .enabled(!this.isLoading)

        // 姓名输入框
        TextInput({ placeholder: '请输入姓名' })
          .borderWidth(1)
          .borderColor(this.borderColorValueRealname)
          .borderStyle(BorderStyle.Solid)
          .width('75%')
          .height('7%')
          .borderRadius(10)
          .margin({ bottom: 10 })
          .onFocus(() => {
            this.borderColorValueRealname = '#ff007ed6'
          })
          .onBlur(() => {
            this.borderColorValueRealname = '#00FFFFFF'
          })
          .onChange((value: string) => {
            this.realname = value
          })
          .enabled(!this.isLoading)

        // 地址输入框
        TextInput({ placeholder: '请输入地址（如：幸福小区）' })
          .borderWidth(1)
          .borderColor(this.borderColorValueAddress)
          .borderStyle(BorderStyle.Solid)
          .width('75%')
          .height('7%')
          .borderRadius(10)
          .margin({ bottom: 10 })
          .onFocus(() => {
            this.borderColorValueAddress = '#ff007ed6'
          })
          .onBlur(() => {
            this.borderColorValueAddress = '#00FFFFFF'
          })
          .onChange((value: string) => {
            this.address = value
          })
          .enabled(!this.isLoading)

        // 头像URL输入框
        TextInput({ placeholder: '请输入头像URL（可选）' })
          .borderWidth(1)
          .borderColor(this.borderColorValueAvater)
          .borderStyle(BorderStyle.Solid)
          .width('75%')
          .height('7%')
          .borderRadius(10)
          .margin({ bottom: 10 })
          .onFocus(() => {
            this.borderColorValueAvater = '#ff007ed6'
          })
          .onBlur(() => {
            this.borderColorValueAvater = '#00FFFFFF'
          })
          .onChange((value: string) => {
            this.avater = value || 'https://free.picui.cn/free/2026/01/11/69638c00c9ed7.png';
          })
          .enabled(!this.isLoading)

        // 密码输入框
        TextInput({ placeholder: '请输入密码' })
          .type(InputType.Password)
          .borderWidth(1)
          .borderColor(this.borderColorValuePassword)
          .borderStyle(BorderStyle.Solid)
          .width('75%')
          .height('7%')
          .borderRadius(10)
          .margin({ bottom: 30 })
          .onFocus(() => {
            this.borderColorValuePassword = '#ff007ed6'
          })
          .onBlur(() => {
            this.borderColorValuePassword = '#00FFFFFF'
          })
          .onChange((value: string) => {
            this.password = value
          })
          .enabled(!this.isLoading)

        // 注册按钮
        Button(this.isLoading ? '注册中...' : '注册')
          .width('75%')
          .height('6%')
          .borderRadius(10)
          .margin({ bottom: 10 })
          .backgroundColor(this.isLoading ? '#CCCCCC' : '#007DFF')
          .enabled(!this.isLoading)
          .onClick(async () => {
            // 检查协议勾选
            if (!this.check) {
              promptAction.showToast({ message: '请先同意服务协议和隐私指引' });
              return;
            }

            // 检查输入是否为空
            if (!this.phone || !this.password || !this.realname || !this.address) {
              promptAction.showToast({ message: '手机号、姓名、地址和密码不能为空' });
              return;
            }

            // 检查手机号格式（简单验证）
            if (this.phone.length < 11) {
              promptAction.showToast({ message: '请输入有效的手机号' });
              return;
            }

            // 检查密码长度
            if (this.password.length < 6) {
              promptAction.showToast({ message: '密码至少6位' });
              return;
            }

            // 发起注册请求
            try {
              this.isLoading = true;
              promptAction.showToast({ message: '注册中...' });

              const response = await this.registerRequest(
                this.phone,
                this.password,
                this.realname,
                this.address,
                this.avater
              );

              if (response.code === 200) {
                // 注册成功
                promptAction.showToast({ message: '注册成功！' });

                // 延迟1秒后返回上一页（登录页）
                setTimeout(() => {
                  router.back();
                }, 1000);
              } else {
                // 注册失败
                promptAction.showToast({ message: response.message || '注册失败' });
              }
            } catch (error) {
              // 处理网络或解析错误
              const err = error as RegisterError;
              promptAction.showToast({ message: err.message || '请求失败，请检查网络' });
            } finally {
              this.isLoading = false;
            }
          })

        Row() {
          Checkbox()
            .onChange((isChecked: boolean) => {
              this.check = isChecked;
            })
            .enabled(!this.isLoading);

          Text('您已阅读并同意')
            .fontSize(12)

          Text('服务协议')
            .fontSize(12)
            .fontColor(Color.Blue)
            .onClick(() => { /* 跳转协议页面 */ })

          Text('和')
            .fontSize(12)

          Text('隐私保护指引')
            .fontSize(12)
            .fontColor(Color.Blue)
            .onClick(() => { /* 跳转隐私页面 */ })
        }
      }.margin({top:50})
    }.width('100%')
  }
}
