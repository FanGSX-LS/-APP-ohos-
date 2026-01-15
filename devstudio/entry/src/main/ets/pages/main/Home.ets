import { font, PromptAction, promptAction, router } from '@kit.ArkUI';
import { http } from '@kit.NetworkKit';
import { common } from '@kit.AbilityKit';

//  定义接口
interface GGAOData {
  id: number;
  title: string;
  content: string;
  datetime: string;
}

interface GeneratedTypeLiteralInterface_1 {
  gonggaoList: GGAOData[];
}

interface GGAOResponse {
  code: number;
  message: string;
  data: GeneratedTypeLiteralInterface_1;
}

//天气数据接口
interface WeatherData {
  province: string;
  city: string;
  adcode: string;
  weather: string;
  temperature: number;
  wind_direction: string;
  wind_power: string;
  humidity: number;
  report_time: string;
}

//  定义类
class GGAO {
  private id: string = '';
  title: string = '';
  Content: string = '';
  datetime: string = '';

  constructor(id: string, title: string, Content: string, datetime: string) {
    this.id = id;
    this.title = title;
    this.Content = Content;
    this.datetime = datetime;
  }
}

class GridClass {
  private id: string = '';
  GridIcon: ResourceStr = '';
  title: string = '';
  onClickText: string = '';

  constructor(id: string, GridIcon: ResourceStr, title: string, onClickText: string) {
    this.id = id;
    this.GridIcon = GridIcon;
    this.title = title;
    this.onClickText = onClickText;
  }
}

@Entry
@Component
export struct Home {
  //功能区域模块配置
  @State GridItem: Array<GridClass> = [
    new GridClass('1', $r(`app.media.housekeeping`), '家政清洁', 'pages/CommunityService/HousekeepingAndCleaning'),
    new GridClass('2', $r(`app.media.hospitalsvg`), '社区医院', 'pages/CommunityService/CommunityHospital'),
    new GridClass('3', $r(`app.media.deliverytruck`), '快递代收', 'pages/CommunityService/ParcelPickupService'),
    new GridClass('4', $r(`app.media.weixiu`), '维修上门', 'pages/CommunityService/OnsiteRepair'),
    new GridClass('5', $r(`app.media.more`), '更多', ''),
  ];

  @State apiurl:string=''

  @State GGItem: Array<GGAO> = [];
  @State isLoading: boolean = false;

  // 添加天气状态
  @State weatherData: WeatherData | null = null;
  @State weatherLoading: boolean = false;

  stack: NavPathStack = new NavPathStack();
  private promptAction: PromptAction = this.getUIContext().getPromptAction();
  private context = getContext(this) as common.UIAbilityContext;
  @State isFirstShow: boolean = true;

  async aboutToAppear() {
    // 获取路由参数中的API地址
    this.apiurl = (router.getParams() as Record<string, string>)?.apiurl || '';

    // 并行获取公告和天气数据
    await Promise.allSettled([
      this.fetchAnnouncements(),
      this.fetchWeather()
    ]);
  }

  onPageShow(): void {
    if (this.isFirstShow) {
      this.showStartupToast();
      this.isFirstShow = false;
    }
  }

  // 获取天气数据方法
  private async fetchWeather(): Promise<void> {
    this.weatherLoading = true;
    console.log('开始获取天气数据...');
    try {
      // 使用固定的城市名称
      const url = `https://uapis.cn/api/v1/misc/weather?city=南宁市`;

      http.createHttp().request(url, (err, data) => {
        if (err) {
          console.error('获取天气失败:', err);
          this.weatherLoading = false;
          return;
        }

        try {
          const resultString = data.result as string;
          const weatherResult = JSON.parse(resultString) as WeatherData;

          // 验证数据完整性
          if (weatherResult && weatherResult.city && weatherResult.weather !== undefined) {
            this.weatherData = weatherResult;
            console.log('天气数据获取成功:', JSON.stringify(weatherResult));
          } else {
            console.error('天气数据格式错误:', weatherResult);
          }
        } catch (parseError) {
          console.error('解析天气数据失败:', parseError);
        } finally {
          this.weatherLoading = false;
        }
      });
    } catch (error) {
      console.error('请求天气异常:', error);
      this.weatherLoading = false;
    }
  }

  //获取公告方法
  private async fetchAnnouncements(): Promise<void> {
    this.isLoading = true;
    console.log('开始获取公告数据...');
    try {
      const url = `http://${this.apiurl}/gonggao/list`;
      http.createHttp().request(url, (err, data) => {
        if (err) {
          console.error('获取公告失败:', err);
          this.loadDefaultAnnouncements();
          this.isLoading = false;
          return;
        }
        try {
          const resultString = data.result as string;
          const result = JSON.parse(resultString) as GGAOResponse;

          if (result.code === 200 && result.data?.gonggaoList) {
            console.log('API返回公告数量:', result.data.gonggaoList.length);

            const newGGItem = result.data.gonggaoList.map(item =>
            new GGAO(item.id.toString(), item.title, item.content, item.datetime)
            );

            this.GGItem = newGGItem;
          } else {
            this.loadDefaultAnnouncements();
          }
        } catch (parseError) {
          console.error('解析公告数据失败:', parseError);
          this.loadDefaultAnnouncements();
        } finally {
          this.isLoading = false;
        }
      });
    } catch (error) {
      console.error('请求公告异常:', error);
      this.loadDefaultAnnouncements();
      this.isLoading = false;
    }
  }

  //避免后台没任何公告或是无法加载api
  private loadDefaultAnnouncements(): void {
    console.log('加载默认公告数据');
    this.GGItem = [
      new GGAO('1', '1月6日停水通知', '尊敬的业主：因市政管道检修，定于2026年1月6日（周二）上午8:00至下午5:00停水，请提前储备生活用水，避免影响正常生活。', '2026.01.05'),
      new GGAO('2', '1月7日停电检修', '紧急通知：小区变压器升级工程将于2026年1月7日（周三）上午9:00至下午4:00停电，电梯及公共照明暂停使用，请业主提前做好应急准备。', '2026.01.05'),
      new GGAO('3', '拆迁工作预告', '根据政府规划，本小区将于2026年3月启动整体拆迁，具体安置方案将于2月15日前在公告栏及业主群公布，请各位业主及时关注。', '2026.01.05'),
      new GGAO('4', '社区清洁日活动', '定于2026年1月10日（周六）上午9:00-12:00开展“美丽家园”清洁活动，欢迎全体业主参与，共同维护小区环境，现场提供清洁工具。', '2026.01.05'),
      new GGAO('5', '电梯检修通知', '1号楼电梯将于2026年1月8日（周四）全天检修，暂停运行，请业主使用楼梯或临时应急通道，避免出行高峰时段使用。', '2026.01.05'),
      new GGAO('6', '门禁系统升级', '小区门禁系统将于2026年1月12日（周一）进行智能化升级，期间需重新登记人脸信息，请业主于1月11日前到物业服务中心办理。', '2026.01.05'),
      new GGAO('7', '健康讲座通知', '社区卫生站将于2026年1月15日（周四）下午2:00在社区中心举办“老年人冬季保健”讲座，免费提供健康咨询，欢迎60岁以上业主参加。', '2026.01.05'),
      new GGAO('8', '交通安全提示', '近期小区内车辆乱停乱放现象突出，请车主规范停车，严禁占用消防通道及人行道，违者将按规处罚，确保道路畅通安全。', '2026.01.05'),
      new GGAO('9', '垃圾分类新规实施', '根据最新政策，小区自2026年1月1日起全面实施垃圾分类，请业主按可回收物、厨余垃圾、有害垃圾、其他垃圾四类投放，物业将定期检查。', '2026.01.05'),
      new GGAO('10', '消防疏散演练', '为提升应急能力，定于2026年1月20日（周三）上午10:00举行消防疏散演练，请全体业主配合参与，演练期间将短暂关闭部分楼道门禁。', '2026.01.05')
    ];
  }

  showStartupToast(): void {
    this.promptAction.showToast({
      message: 'Ciallo～(∠・ω< )⌒★',
      duration: 1500,
    });
  }

  build() {
    Column() {
      //顶部内容S
      RelativeContainer() {
        //背景图S
        Stack() {
          Image($r('app.media.index'))
            .height('100%')
            .width('100%')
            .expandSafeArea([SafeAreaType.SYSTEM],[SafeAreaEdge.TOP])
          Image($r('app.media.backgroundfilter')).backgroundColor(Color.Transparent).height("100%").width('100%')
            .expandSafeArea([SafeAreaType.SYSTEM],[SafeAreaEdge.TOP])
        }
        .width('100%')
        .height('95%')
        .id('background')
        .expandSafeArea([SafeAreaType.SYSTEM],[SafeAreaEdge.TOP])
        //背景图E

        //标题S
        Column() {
          Text('智慧社区')
            .fontFamily('blue archive')
            .fontSize('40fp')
            .fontWeight(500)
            .fontColor(Color.White)
            .width('100%')
          Text('AI赋能智慧平安生活')
            .fontColor(Color.White)
            .fontFamily('bluearchive')
            .fontSize('20fp')
            .width('100%')
        }
        .margin({ left: 25 ,top:-20})
        .alignRules({
          top: { anchor: 'background', align: VerticalAlign.Center }
        })
        //标题E

        // 天气显示区域（动态数据）
        Column() {
          if (this.weatherLoading) {
            Text('获取天气中...')
              .fontColor(Color.White)
              .fontSize(12)
              .width('100%')
              .textAlign(TextAlign.End)
          } else if (this.weatherData) {
            Text(this.weatherData.city).fontColor(Color.White).width('100%').fontWeight(FontWeight.Bold)
            Row(){
              Text(this.weatherData.temperature.toString()).fontColor(Color.White).fontSize(30).fontWeight(FontWeight.Bold)
              Text('℃').fontColor(Color.White).fontSize(30).fontWeight(FontWeight.Bold)
            }.width('100%')
            // Text(this.weatherData.weather).fontColor(Color.White).width('100%').fontWeight(FontWeight.Bold).fontSize(25)
            // Text(`${this.weatherData.wind_direction} ${this.weatherData.wind_power}级`).fontColor(Color.White).fontSize(20).width('100%')
            Text(`湿度: ${this.weatherData.humidity}%`).fontColor(Color.White).fontSize(20).width('100%')
          } else {
            Text('天气获取失败').fontColor(Color.White).width('100%')
          }
        }.width(100).margin({top:30,right:10})
        .alignRules({
          right: { anchor: 'background', align: HorizontalAlign.End }
        })

        //公告S
        Row() {
          Column() {
            Text('消息').height('50%').fontWeight(FontWeight.Bolder).fontSize('20fp').fontStyle(FontStyle.Italic).fontColor(Color.Black)
            Text('公告').height('50%').fontWeight(FontWeight.Bolder).fontSize('20fp').fontStyle(FontStyle.Italic).fontColor('#1296db')
          }
          .margin({ right: 5 })
          .height('90%').width(50)
          Divider().vertical(true).margin({right:10}).height('90%')

          if (this.isLoading) {
            Text('加载中...')
              .fontSize(14)
              .fontColor(Color.Gray)
              .width('80%')
              .height('100%')
              .textAlign(TextAlign.Center)
          } else if (this.GGItem.length === 0) {
            Text('暂无公告')
              .fontSize(14)
              .fontColor(Color.Gray)
              .width('80%')
              .height('100%')
              .textAlign(TextAlign.Center)
          } else {
            Swiper() {
              ForEach(this.GGItem, (item: GGAO) => {
                Column() {
                  Text(item.title).width('100%').height('45%').fontWeight(600)
                  Text(item.Content).fontSize('13fp').width('98%').maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis }).fontColor(Color.Gray)
                    .height('50%')
                }.height('100%').width('80%')
                .onClick(()=>{
                  AlertDialog.show({
                    title: item.title,
                    message: item.Content,
                    alignment: DialogAlignment.Center,
                    confirm: {
                      value: "确定",
                      fontColor: Color.White,
                      backgroundColor: "#ff3098fd",
                      action: () => {}
                    }
                  })
                })
              })
            }.vertical(true).autoPlay(true).indicator(false)
          }
        }
        .padding({ top: 5, bottom: 5, left: 5 })
        .borderRadius(30)
        .backgroundColor('#ffffff')
        .borderStyle(BorderStyle.Solid)
        .borderWidth(1)
        .borderColor('#70ffffff')
        .backdropBlur(10)
        .shadow({
          color: 'rgba(0, 0, 0, 0.12)',
          radius: 30,
          offsetX: 1,
          offsetY: 1,
        })
        .width('90%')
        .height('20%')
        .alignRules({
          bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
          middle: { anchor: '__container__', align: HorizontalAlign.Center }
        })
      }.height('50%').width('100%').expandSafeArea([SafeAreaType.SYSTEM],[SafeAreaEdge.TOP])
      //公告E

      //功能区域
      Grid() {
        ForEach(this.GridItem, (item: GridClass) => {
          GridItem() {
            Column() {
              Image(item.GridIcon)
                .width($r('app.float.grid_icon_size'))
                .height($r('app.float.grid_icon_size'))
                .objectFit(ImageFit.Contain)
                .onClick(() => {
                  if (item.onClickText) {
                    router.pushUrl({
                      url: item.onClickText
                    })
                  } else {
                    this.promptAction.showToast({ message: '功能开发中' })
                  }
                })
              Text(item.title)
                .fontSize($r('app.float.grid_text_size'))
                .margin({ top: 5 })
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
        })
      }
      .margin({ top: 30 })
      .borderRadius(30)
      .backgroundColor('#ffffff')
      .borderStyle(BorderStyle.Solid)
      .borderWidth(1)
      .borderColor('#70ffffff')
      .backdropBlur(10)
      .shadow({
        color: 'rgba(0, 0, 0, 0.12)',
        radius: 30,
        offsetX: 1,
        offsetY: 1,
      })
      .columnsTemplate('1fr 1fr 1fr 1fr')
      .rowsTemplate('1fr 1fr')
      .rowsGap(10)
      .columnsGap(10)
      .width('90%')
      .height('25%')
      .padding(10)
      .backgroundColor(Color.White)
    }
    .justifyContent(FlexAlign.Start)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
    .height('100%')
    .width('100%')
  }
}
