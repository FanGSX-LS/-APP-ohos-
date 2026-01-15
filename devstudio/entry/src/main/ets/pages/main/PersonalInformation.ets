import { router } from "@kit.ArkUI";

// class Help {
//   icon: ResourceStr = ''
//   title: string = ''
//   phone: string = ''
//
//   constructor(title: string, phone: string, icon: ResourceStr) {
//     this.title = title;
//     this.phone = phone;
//     this.icon = icon;
//   }
// }

// class order {
//   icon: ResourceStr = ''
//   name: string = ''
//   url: string = ''
//
//   constructor(icon: ResourceStr, name: string, url: string) {
//     this.icon = icon;
//     this.name = name;
//     this.url = url;
//   }
// }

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
export struct PersonalInformation {
  //配合Page传参
  @Prop realname: string = '田所浩二';
  @Prop avater:string='https://youke3.picui.cn/s2/2026/01/11/69634573d33ec.jpg'
  @Prop phone: string = '114514350234';
  @Prop address :string='未登记地址'
  @Prop username :string='null114514350234'
  @Prop apiurl:string=''

  //功能区域配置，除了设置其他仅供展示
  @State GridItem: Array<GridClass> = [
    new GridClass('1', $r(`app.media.shenghuo`), '生活缴费', 'pages/CommunityService/Payments'),
    new GridClass('2', $r(`app.media.reportrepair`), '报修业务', 'pages/CommunityService/RepairPage'),
    new GridClass('3', $r(`app.media.mengjing`), '门禁记录', ''),
    new GridClass('4', $r(`app.media.mutualhelp`), '邻里互助', ''),
    new GridClass('5', $r(`app.media.call`), '联系物业', ''),
    new GridClass('6', $r(`app.media.setting`), '设置', 'pages/common/setting'),
  ];

  //检测登录状态方法
  onPageShow(): void {
    if (this.username==='null114514350234') {
      AlertDialog.show({
        title:'严重错误',
        message:'没登录账号请登录',
        confirm: {
          value: "确定",
          fontColor: Color.White,
          backgroundColor: "#ff3098fd",
          action: () => {
            router.replaceUrl({
              url:'pages/Login'
            })
          }
        }
      })
    }
  }
  build() {
    Column() {
      List() {
        ListItem() {
          RelativeContainer() {
            //背景图S
            Image($r('app.media.backgroundimage')).width('100%').height('35%')
              .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
              .shadow({
                color: 'rgba(0, 0, 0, 0.12)',
                radius: 30,
                offsetX: 1,
                offsetY: 1,
              })
            //背景图E

            //个人信息S
            Column() {
              Row() {
                Column() {
                  Image(this.avater).width('100%').height('100%').borderRadius(100)//头像
                }
                .backgroundColor(Color.Black)
                .height(100)
                .width(100)
                .borderRadius(100)
                Column() {
                  Column() {
                    Text(this.realname) // 使用Prop传递的realname，姓名
                      .textAlign(TextAlign.Start)
                      .width('100%')
                      .margin({ bottom: 3 })
                      .fontSize(25)
                      .fontWeight(FontWeight.Bold)
                    Text(this.address) // 使用Prop传递的address，地址
                      .textAlign(TextAlign.Start)
                      .width('100%')
                      .fontColor(Color.Gray)
                      .margin({ bottom: 3 })
                      .fontWeight(FontWeight.Bold)
                    Row() {
                      Text('手机号:')
                        .textAlign(TextAlign.Start)
                        .fontColor(Color.Gray)
                        .margin({ bottom: 3 })
                        .fontSize(13)
                        .fontWeight(FontWeight.Bold)
                      Text(this.phone) // 使用Prop传递的phone，手机号
                        .textAlign(TextAlign.Start)
                        .width('100%')
                        .fontColor(Color.Gray)
                        .fontSize(13)
                    }.margin({ bottom: 3 })
                  }.width('60%').height('70').margin({ left: 20 })
                }
              }.width('100%')
              Column() {

                //写死，仅供展示
                Row() {
                  Column() {
                    Text('114').fontSize(28).fontWeight(FontWeight.Bold)
                    Text('动态')
                  }
                  .width('30%')
                  Divider().vertical(true)
                  Column() {
                    Text('51').fontSize(28).fontWeight(FontWeight.Bold)
                    Text('关注')
                  }
                  .width('30%')
                  Divider().vertical(true)
                  Column() {
                    Text('4').fontSize(28).fontWeight(FontWeight.Bold)
                    Text('粉丝')
                  }
                  .width('30%')
                }.width('100%')
                .height('100%')
                .padding(10)
                .justifyContent(FlexAlign.SpaceBetween)
              }
              .backgroundColor(Color.White)
              .borderRadius(30)
              .margin({ top: 25 })
              .height('15%').width('100%')
              .shadow({
                color: 'rgba(0, 0, 0, 0.12)',
                radius: 30,
                offsetX: 1,
                offsetY: 1,
              })

              //功能模块区域S
              Grid() {
                ForEach(this.GridItem, (item: GridClass) => {
                  GridItem() {
                    Column() {
                      Image(item.GridIcon)
                        .width($r('app.float.grid_icon_size'))
                        .height($r('app.float.grid_icon_size'))
                        .objectFit(ImageFit.Contain)
                      Text(item.title)
                        .fontSize($r('app.float.grid_text_size'))
                        .margin({ top: 5 })
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                    }
                    .onClick(()=>{
                      router.push({
                        url:item.onClickText
                      })
                    })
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
              .columnsTemplate('1fr 1fr 1fr')
              .rowsTemplate('1fr 1fr')
              .rowsGap(10)
              .columnsGap(10)
              .width('100%')
              .height('30%')
              .padding(10)
              .backgroundColor(Color.White)

              //功能模块区域E

            }
            .padding(20)
            .backgroundColor('#EDEEF0')
            .width('100%')
            .height('75%')
            .borderRadius({ topLeft: 20, topRight: 20 })
            .alignRules({
              bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
              middle: { anchor: '__container__', align: HorizontalAlign.Center }
            })
          }
          .shadow({
            color: 'rgba(0, 0, 0, 0.12)',
            radius: 30,
            offsetX: 1,
            offsetY: -10,
          })
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
          .backgroundColor('#00FFFFFF')
          .height('105%')
          .width('100%')
        }
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
    }.width('100%').height('100%').expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
  }
}
