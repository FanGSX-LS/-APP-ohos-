import { promptAction, router } from "@kit.ArkUI";
import { preferences } from "@kit.ArkData";
import { common } from "@kit.AbilityKit";
import { http } from '@kit.NetworkKit';

// 定义接口
interface LoginUser {
  username: string;
  password: string;
  realname: string;
  status: number;
  createTime: string;
  lastLogin: string;
  avater:string;
  address:string;
}

interface LoginData {
  loginUser?: LoginUser;
}

interface LoginResponse {
  code: number;
  message: string;
  data?: LoginData;
}

interface LoginError {
  code?: number;
  message?: string;
}

@Entry
@Component
export struct Login {
  @State message: string = 'Hello World';
  @State phone: string = ''
  @State password: string = ''
  @State check: boolean = false
  @State borderColorValue: string = '#00ffffff'
  @State borderColorValuePassword: string = '#00ffffff'
  /*
   * ip地址修改是使用后端运行的电脑ipv4地址（ipconfig），端口跟随后端
   *
   */
  @State apiurl:string='10.90.60.188:8080'

  private context = getContext(this) as common.UIAbilityContext;
  private pref: preferences.Preferences | null = null;

  async onPageShow() {
    this.pref = await preferences.getPreferences(this.context, 'userData');
    // 页面加载时自动检查并执行自动登录
    await this.checkAutoLogin();
  }

  // 检查自动登录状态并执行自动登录
  async checkAutoLogin() {
    if (!this.pref) return;
    // 读取本地保存的自动登录标识、手机号、密码
    const isAutoLogin = await this.pref.get('isAutoLogin', false) as boolean;
    const savedPhone = await this.pref.get('userPhone', '') as string;
    const savedPwd = await this.pref.get('userPassword', '') as string;
    // 有自动登录标识且账号密码存在，直接自动登录
    if (isAutoLogin && savedPhone && savedPwd) {
      try {
        promptAction.showToast({ message: '自动登录中...' });
        const response = await this.loginRequest(savedPhone, savedPwd);

        if (response.code === 200 && response.data?.loginUser) {
          // 自动登录成功，跳转页面
          router.pushUrl({
            url: 'pages/Page',
            params: {
              //向Page页面发送用户名,姓名,手机号，头像地址，居住地址和api
              username: response.data.loginUser.username,
              realname: response.data.loginUser.realname,
              phone: savedPhone,
              avater: response.data.loginUser.avater,
              address: response.data.loginUser.address,
              apiurl:this.apiurl.toString()
            }
          });
        } else {
          // 自动登录失败，清除无效状态
          await this.clearAutoLoginState();
          promptAction.showToast({ message: '自动登录失败，请重新登录' });
        }
      } catch (error) {
        // 网络或解析错误，清除自动登录状态
        await this.clearAutoLoginState();
        const err = error as LoginError;
        promptAction.showToast({ message: err.message || '自动登录失败' });
      }
    }
  }

  // 清除无效的自动登录状态
  async clearAutoLoginState() {
    if (!this.pref) return;
    await this.pref.put('isAutoLogin', false);
    await this.pref.flush();
  }

  //GET方法
  async loginRequest(username: string, password: string): Promise<LoginResponse> {
    return new Promise((resolve, reject) => {

      const url = `http://${this.apiurl}/user/login?name=${encodeURIComponent(username)}&pass=${encodeURIComponent(password)}`;

      http.createHttp().request(url, (err, data) => {
        if (err) {
          const networkError: LoginError = { code: 500, message: '网络请求失败' };
          reject(networkError);
          return;
        }
        try {
          const resultString = data.result as string;
          const result = JSON.parse(resultString) as LoginResponse;
          resolve(result);
        } catch (e) {
          const parseError: LoginError = { code: 502, message: '数据解析错误' };
          reject(parseError);
        }
      });
    });
  }

  build() {
    Column() {
      Column() {
        Text('智慧社区') // 界面logo
          .height(50)
          .margin({ top: '100' }).fontSize(50).fontWeight(FontWeight.Bold)
      }.height('30%')

      //输入框
      Column() {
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

        Button('登录')
          .width('75%')
          .height('6%')
          .borderRadius(10)
          .margin({ bottom: 10 })
          .onClick(async () => {
            if (!this.check) {
              promptAction.showToast({ message: '请先同意服务协议和隐私指引' });
              return;
            }

            if (!this.phone || !this.password) {
              promptAction.showToast({ message: '手机号和密码不能为空' });
              return;
            }

            try {
              const response = await this.loginRequest(this.phone, this.password);

              if (response.code === 200 && response.data?.loginUser) {
                // 启用自动登录，直接保存isAutoLogin为true
                await this.pref?.put('userPhone', this.phone);
                await this.pref?.put('userPassword', this.password);
                await this.pref?.put('userData', JSON.stringify(response.data.loginUser));
                await this.pref?.put('isAutoLogin', true);
                await this.pref?.flush();

                // 跳转到Page并传递参数，和自动登录传输的数据一致
                router.pushUrl({
                  url: 'pages/Page',
                  params: {
                    username:response.data.loginUser.username,
                    realname: response.data.loginUser.realname,
                    phone: this.phone,
                    avater:response.data.loginUser.avater,
                    address:response.data.loginUser.address,
                    apiurl:this.apiurl.toString()
                  }
                });
              } else {
                promptAction.showToast({ message: '用户名或密码有误' });
              }
            } catch (error) {
              const err = error as LoginError;
              promptAction.showToast({ message: err.message || '请求失败，请检查网络' });
            }
          })

        Row() {
          Text('没有账户？点击注册！').fontSize(13).fontColor('#ff3b7dff')
        }.onClick(()=>{
          router.pushUrl({
            url:'pages/Register',
            params:{
              regapiurl:this.apiurl.toString()//把api传过去
            }
          })
        })

        Row() {
          Checkbox()
            .onChange((isChecked: boolean) => {
              this.check = isChecked;
            });

          Text('您已阅读并同意')
            .fontSize(12)

          Text('服务协议')
            .fontSize(12)
            .fontColor('#ff3b7dff')
            .onClick(() => {
              router.pushUrl({
                url:'pages/fuwuxieyi'
              })
            })

          Text('和')
            .fontSize(12)

          Text('隐私保护指引')
            .fontSize(12)
            .fontColor('#ff3b7dff')
            .onClick(() => {
              router.pushUrl({
                url:'pages/yinsi'
              })
            })
        }
      }
    }.width('100%')
  }
}