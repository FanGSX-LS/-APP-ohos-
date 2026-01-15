import { router } from '@kit.ArkUI';
import { Sensor, AccelerometerResponse } from '@kit.SensorServiceKit';


@Entry
@Component
struct SplashScreen {
  @State message: string = 'Hello World';
  @State showSkipBtn: boolean = true;
  @State countdown: number = 5;
  private timer: number | null = null;
  // @State apiurl:string=''


  onPageShow(): void {
    this.timer = setInterval(() => {
      this.countdown--;
      if (this.countdown == 0) {
        this.jumpToMain();
      }
    }, 1000);

  }

  jumpToMain(){
    clearInterval(this.timer)
    router.pushUrl({url:'pages/Login'})
    router.clear()
  }//cao

  build() {
    Navigation() {
      RelativeContainer() {
        Column() {
          Image($r('app.media.ad'))//AD er
            .height('80%')
            .width('100%')
            .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
            .backgroundColor(Color.White)

          Row() {
            Image($r('app.media.icon'))//APP ICON
              .width(100)
              .height(100)
              .margin({ right: 10 })
            Text('智慧社区')//APP NAME
              .fontSize(35)
              .fontWeight(FontWeight.Bold)
          }
          .margin({ top: 35 })
        }
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM, SafeAreaEdge.TOP])
        .height('100%')
        .width('100%')

        Button(`跳过 ${this.countdown}s`)
          .width(90)
          .height(36)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .backgroundColor('rgba(0,0,0,0.4)')
          .borderRadius(18)
          .onClick(()=>{
            this.jumpToMain()
          })
          .margin({  right: 20 })
          .alignRules({
            right: { anchor: '__container__', align: HorizontalAlign.End },
            top: { anchor: '__container__', align: VerticalAlign.Top }
          })
          .visibility(this.showSkipBtn ? Visibility.Visible : Visibility.Hidden)
      }
      .height('100%')
      .width('100%')
    }
    .hideTitleBar(true)
    .height('100%')
  }
}