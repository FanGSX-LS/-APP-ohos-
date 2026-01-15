import { promptAction, router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';

@Entry
@Component
struct Setting {
  @State message: string = 'Hello World';
  private context = getContext(this) as common.UIAbilityContext;
  private pref: preferences.Preferences | null = null;

  // 页面加载时初始化preferences实例
  async onPageShow() {
    this.pref = await preferences.getPreferences(this.context, 'userData');
  }

  async handleLogout() {
    try {
      if (!this.pref) return;
      // 1. 清除所有本地存储的用户登录数据
      await this.pref.put('isAutoLogin', false); // 关闭自动登录
      await this.pref.put('userPhone', '');      // 清空手机号
      await this.pref.put('userPassword', '');  // 清空密码
      await this.pref.put('userData', '');      // 清空用户信息
      await this.pref.flush();                  // 确保数据写入本地
      // 提示退出成功
      promptAction.showToast({ message: '退出登录成功' });
      // 跳转到登录页（replaceUrl避免返回个人中心）
      router.replaceUrl({
        url: 'pages/Login'
      });
    } catch (error) {
      // 异常处理
      promptAction.showToast({ message: '退出登录失败，请重试' });
      console.error('退出登录失败:', error);
    }
  }

  build() {
    Column() {
      Row() {
        Image($r('app.media.back'))
          .width('8%')
          .margin({ left: 16, right: 8 })
          .onClick(() => router.back())
          .backgroundColor('transparent');

        Text('设置')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#23262F');
      }
      .backgroundColor('#FFFFFF')
      .justifyContent(FlexAlign.Start)
      .width('100%')
      .height(56)
      .shadow({ color: 'rgba(0, 0, 0, 0.04)', radius: 16, offsetX: 0, offsetY: 2 });

      Column(){
        Button('退出登录')
          .onClick(()=>{
            // 修正AlertDialog配置语法
            AlertDialog.show({
              title: '确认退出',
              message: '您确定要退出登录吗？',
              confirm: {
                value: '确定',
                fontColor: Color.White,
                backgroundColor: "#ff3098fd",
                action: () => {
                  this.handleLogout(); // 点击确定执行退出逻辑
                }
              },
              // cancel: {
              //   value: '取消',
              //   action: () => {
              //     console.info('用户取消退出登录');
              //   }
              // }
            });
          })
      }
      .margin({ top: 50 })
    }
    .height('100%')
    .width('100%')
    .backgroundColor('#F5F5F5')
  }
}