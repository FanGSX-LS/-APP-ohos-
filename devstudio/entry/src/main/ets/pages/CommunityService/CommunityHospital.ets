import { router } from '@kit.ArkUI';

class GridClass {
  private id: string = '';
  GridIcon:ResourceStr ='';
  title:string='';
  onClickText:string=''

  constructor(id: string, GridIcon: ResourceStr, title: string, onClickText: string) {
    this.id = id;
    this.GridIcon = GridIcon;
    this.title = title;
    this.onClickText = onClickText;
  }
}
@Entry
@Component
struct CommunityHospital {
  @State message: string = 'Hello World';
  @State GridItem:Array<GridClass>=[
    new GridClass('1',$r(`app.media.yibao`),'电子医保卡',''),
    new GridClass('1',$r(`app.media.appointmentregistration`),'预约挂号',''),
    new GridClass('1',$r(`app.media.doctor`),'挂号记录',''),
    new GridClass('1',$r(`app.media.payment`),'门诊缴费',''),
    new GridClass('1',$r(`app.media.report`),'报告查询',''),
    new GridClass('1',$r(`app.media.customerservice`),'AI客户',''),
    new GridClass('2',$r(`app.media.paymentrecords`),'缴费记录',''),
    new GridClass('3',$r(`app.media.chspay`),'医保支付',''),
    new GridClass('4',$r(`app.media.shangmenhuli`),'上门护理',''),
    new GridClass('4',$r(`app.media.waitingforconsultation`),'候诊查询',''),
    new GridClass('4',$r(`app.media.ksfb`),'科室分布',''),
    new GridClass('5',$r(`app.media.wjcx`),'物价查询',''),
  ]
  build() {
    Column() {
      Row() {
        Image($r('app.media.back'))
          .width('8%')
          .margin({ left: 16, right: 8 })
          .onClick(() => router.back())
          .backgroundColor('transparent');

        Text('社区医院')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#23262F');
      }
      .backgroundColor('#FFFFFF')
      .justifyContent(FlexAlign.Start)
      .width('100%')
      .height(56)
      .shadow({ color: 'rgba(0, 0, 0, 0.04)', radius: 16, offsetX: 0, offsetY: 2 });

      RelativeContainer(){
        Image($r('app.media.hospital'))
          .width('100%')
          .height('90%')
        Row(){
          Column(){
            Text('卢本伟').width('100%').fontSize(25).fontWeight(FontWeight.Bold)
           Row(){
             Text('就诊卡号：').fontSize(15).fontColor(Color.Gray)
             Text('100067365').fontSize(15).fontColor(Color.Gray)
           }.width('100%')
            .margin({top:10})
          }
          .width('60%')
          .height('100%')
          .padding({left:25,top:20})
          Column(){
            Image($r('app.media.code')).width(80).height(80).backgroundColor(Color.Gray)
          }.width('40%')
          .padding(10)
          .height('100%')
        }
        .borderRadius(15)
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
        .height('40%')
        .alignRules({
          bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
          middle: { anchor: '__container__', align: HorizontalAlign.Center }
        })
      }.height('35%')
      Column(){
        Grid(){
          ForEach(this.GridItem,(item: GridClass)=>{
            GridItem(){
              Column(){
                Image(item.GridIcon).width(40)
                  .onClick(()=>{
                    router.pushUrl({
                      url:item.onClickText
                    })
                  })
                Text(item.title).fontSize(13).margin({top:10})
              }
            }
          })

        }
        .columnsTemplate('1fr 1fr 1fr 1fr')
        .rowsTemplate('1fr 1fr 1fr')
        .rowsGap(10)
        .columnsGap(10)
        .width('90%')
        .padding(10)
        .backgroundColor(Color.White)
      }
      .width('100%')
      .height('40%')
      .margin({top:30})
    }
    .height('100%')
    .width('100%')
  }
}

//抄的钦州市第一人民小程序