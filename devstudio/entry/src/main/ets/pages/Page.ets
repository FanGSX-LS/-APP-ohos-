import { Home } from './main/Home';
import { Forum } from './main/Forum';
import { PersonalInformation } from './main/PersonalInformation';
import { PromptAction, router, window as windowManager } from '@kit.ArkUI';

// 定义Tab项类型
class TabItem {
  name: string = '';
  iconA: ResourceStr = '';

  constructor(name: string, iconA: ResourceStr) {
    this.name = name;
    this.iconA = iconA;
  }
}

// 定义路由参数接口
interface LoginParams {
  realname: string;
  phone: string;
  avater:string;
  address:string;
  username:string;
  apiurl:string;
}

@Entry
@Component
struct Page {
  private promptAction: PromptAction = this.getUIContext().getPromptAction();
  @State isFirstShow: boolean = true;
  private controller: TabsController = new TabsController();
  @State focusIndex: number = 0;

  // 接收登录参数，如果没获取到前面Login页面传过来的参数就使用默认数据
  @State realname: string = '田所浩二';
  @State phone: string = '114514350234';
  @State avater:string='https://youke3.picui.cn/s1/2026/01/11/69634573d33ec.jpg'
  @State address:string='没有填写地址'
  @State username:string='null114514350234'
  @State apiurl:string=''

  // Tab栏配置
  @State tabConfig: Array<TabItem> = [
    new TabItem('首页', $r(`app.media.home`)),
    new TabItem('生活圈', $r(`app.media.moments`)),
    new TabItem('个人中心', $r(`app.media.personal`)),
  ];

  aboutToAppear() {
    AppStorage.SetOrCreate<number>('lastScrollY', 0);
    AppStorage.SetOrCreate<string>('lastScrollDirection', 'none');

    // 从路由参数获取登录数据
    const params = router.getParams() as LoginParams | null;
    if (params) {
      if (params.realname) {
        this.realname = params.realname;
      }
      if (params.phone) {
        this.phone = params.phone;
      }
      if (params.avater) {
        this.avater=params.avater;
      }
      if (params.address) {
        this.address=params.address;
      }
      if (params.username) {
        this.username=params.username
      }
      if (params.apiurl) {
        this.apiurl=params.apiurl
      }
    }
  }

  onPageShow() {
    if (this.isFirstShow) {
      this.showStartupToast();
      this.isFirstShow = false;
    }
    router.clear();
  }

  showStartupToast() {
    this.promptAction.showToast({
      message: 'Ciallo～(∠・ω< )⌒★',
      duration: 1500,
    });
  }
//构建Tab样式
  @Builder
  tabBuilder(tabItem: TabItem, tabIndex: number) {
    Column() {
      Image(tabItem.iconA)
        .size({ width: 25, height: 25 })
        .fillColor(this.focusIndex === tabIndex ? "#2a58d0" : "#6b6b6b")
      Text(tabItem.name)
        .fontSize(16)
        .fontColor(this.focusIndex === tabIndex ? "#2a58d0" : "#6b6b6b")
    }
    .width('88.76vp')
    .margin(10)
    .borderRadius(100)
    .clickEffect({ level: ClickEffectLevel.HEAVY, scale: 0.5 })
    .padding(10)
    .height('90%')
    .flexGrow(1)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      this.controller.changeIndex(tabIndex);
      this.focusIndex = tabIndex;
    })
  }

  build() {
    Column(){
      RelativeContainer() {
        Tabs({
          barPosition: BarPosition.End,
          controller: this.controller,
        }) {
          //循环tab配置
          ForEach(this.tabConfig, (item: TabItem, index: number) => {
            TabContent() {
              if (index === 0) {
                Home({
                  apiurl:this.apiurl
                })
                  .width('100%')
                  .height('100%')
              } else if (index === 1) {
                Forum({
                  username:this.username,//传参，这里要同对应界面的@prop，不然会爆红
                  apiurl:this.apiurl
                })
                  .width('100%')
                  .height('100%')
              } else if (index === 2) {
                PersonalInformation({
                  realname: this.realname,
                  phone: this.phone,
                  avater:this.avater,
                  address:this.address,
                  username:this.username,
                  apiurl:this.apiurl
                })
                  .width('100%')
                  .height('100%')
              }
            }.expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]);
          })
        }
        .scrollable(false)
        .flexGrow(1)
        .barHeight(0)
        .animationDuration(100)
        .onContentWillChange((currentIndex: number, comingIndex: number) => {
          this.focusIndex = comingIndex;
          //console.info('Tab切换：', this.focusIndex);
          return true;
        })
        .height('100%')
        .backgroundColor('#00e5e4e4')
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      }
      .backgroundColor('#00FFFFFF')
      .width('100%')
      .height('90%')
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      Flex() {
        ForEach(this.tabConfig, (item: TabItem, index: number) => {
          this.tabBuilder(item, index);
        })
      }
      .backgroundColor(Color.White)
      .borderStyle(BorderStyle.Solid)
      .borderWidth(1)
      .borderColor('#70ffffff')
      .backdropBlur(30)
      .shadow({
        color: 'rgba(0, 0, 0, 0.12)',
        radius: 30,
        offsetY: -10,
      })
      .alignRules({
        bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
        middle: { anchor: '__container__', align: HorizontalAlign.Center }
      })
      .height('10%')
      .width('100%')
      .animation({ duration: 300, curve: Curve.EaseOut })
      .visibility(Visibility.Visible)
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    }
    .backgroundColor('#EDEEF0')
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]);
  }
}
