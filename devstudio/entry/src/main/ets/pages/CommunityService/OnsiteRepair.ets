import { PromptAction, promptAction, router } from '@kit.ArkUI';
interface Housekeeper {
  id: number;
  name: string;          // 服务项目/师傅姓名
  experience: string;    // 经验年限
  serviceType: string;   // 服务特色
  avatar: string;        // 头像资源
}
@Entry
@Component
struct OnsiteRepair {
  @State housekeepers: Housekeeper[] = [
    {
      id: 1,
      name: '空调维修',
      experience: '5年经验',
      serviceType: '快速响应 · 就近安排 · 服务标准价',
      avatar: 'app.media.kongtiao'
    },
    {
      id: 2,
      name: '电视维修',
      experience: '3年经验',
      serviceType: '专业检测 · 原厂配件 · 价格透明',
      avatar: 'app.media.tv'
    },
    {
      id: 3,
      name: '洗衣机维修',
      experience: '7年经验',
      serviceType: '快速上门 · 专业技术 · 质保半年',
      avatar: 'app.media.xiyiji'
    },
    {
      id: 4,
      name: '煤气灶维修',
      experience: '4年经验',
      serviceType: '安全检测 · 配件更换 · 服务保障',
      avatar: 'app.media.meiqizao'
    },
    {
      id: 5,
      name: '冰箱维修',
      experience: '6年经验',
      serviceType: '24小时服务 · 技术精湛 · 收费合理',
      avatar: 'app.media.icebox'
    },
    {
      id: 6,
      name: '热水器维修',
      experience: '5年经验',
      serviceType: '快速响应 · 专业维修 · 安全保障',
      avatar: 'app.media.reshuiqi'
    },
    {
      id: 7,
      name: '油烟机维修',
      experience: '8年经验',
      serviceType: '深度清洗 · 维修保养 · 服务周到',
      avatar: 'app.media.youyanji'
    },
    {
      id: 8,
      name: '燃气灶安装',
      experience: '2年经验',
      serviceType: '专业安装 · 安全检查 · 服务优质',
      avatar: 'app.media.meiqizao'
    },
    {
      id: 9,
      name: '微波炉维修',
      experience: '4年经验',
      serviceType: '电路检修 · 配件更换 · 快速修复',
      avatar: 'app.media.weibolu'
    },
    {
      id: 10,
      name: '热水器安装',
      experience: '3年经验',
      serviceType: '专业安装 · 水电改造 · 保修两年',
      avatar: 'app.media.reshuqi'
    },
    {
      id: 11,
      name: '净水器维护',
      experience: '5年经验',
      serviceType: '滤芯更换 · 水质检测 · 定期保养',
      avatar: 'app.media.jingshuiqi'
    },
    {
      id: 12,
      name: '智能家居维修',
      experience: '6年经验',
      serviceType: '系统调试 · 设备联控 · 远程支持',
      avatar: 'app.media.'
    }
  ];
  stack: NavPathStack = new NavPathStack()
  private promptAction: PromptAction = this.getUIContext().getPromptAction();
  @State isFirstShow: boolean = true;
  onPageShow() {
    if (this.isFirstShow) {
      this.showStartupToast();
      this.isFirstShow = false;
    }
  }
  showStartupToast() {
    this.promptAction.showToast({
      message: 'Ciallo～(∠・ω< )⌒★',
      duration: 1500,
    });
  }
  build() {
          Column(){
            Row() {
              Image($r('app.media.back'))
                .width('8%')
                .margin({ left: 16, right: 8 })
                .onClick(() => router.back())
                .backgroundColor('transparent');

              Text('维修上门')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#23262F');
            }
            .backgroundColor('#FFFFFF')
            .justifyContent(FlexAlign.Start)
            .width('100%')
            .height(56)
            .shadow({ color: 'rgba(0, 0, 0, 0.04)', radius: 16, offsetX: 0, offsetY: 2 });

            List(){
              ListItem(){
                Column(){
                  ForEach(this.housekeepers,(item: Housekeeper)=>{
                    ListItem(){
                      Flex(){
                        Image($r(item.avatar))
                          .width(120)
                          .height(90)
                          .borderRadius(10)
                          .margin({top:5,bottom:5,right:5})
                        Column(){
                          Text(item.name)
                            .width('100%')
                            .fontSize(18)
                            .fontWeight(600)
                            .maxLines(1)
                            .textOverflow({overflow: TextOverflow.Ellipsis})
                            .margin({bottom: 5})
                          Text(item.serviceType)
                            .width('100%')
                            .fontSize(16)
                            .maxLines(2)
                            .textOverflow({overflow: TextOverflow.Ellipsis})
                          Row(){
                            Button('立即预约').borderRadius(10)
                              .onClick(()=>{
                                AlertDialog.show({
                                  title: '功能开发中',
                                  message: '功能开发中，请等待后续通知',
                                  alignment: DialogAlignment.Center,
                                  confirm: {
                                    value: "确定",
                                    fontColor: Color.White,
                                    backgroundColor: "#ff3098fd",
                                    action: () => {

                                    }
                                  }
                                })
                              })
                          }.width('100%').justifyContent(FlexAlign.End)
                        }
                        .padding(5)
                      }.padding(10)
                    }
                    .width('90%')
                    .margin({top:10})
                    .borderRadius(10)
                    .backgroundColor('#ffffff')
                  })
                  Column().height(100).width(100)
                }.width('100%')
              }
            }
            .width('100%').expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
          }.height('100%').background('#ffe5e4e4')
  }
}