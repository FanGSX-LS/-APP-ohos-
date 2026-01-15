import { router } from '@kit.ArkUI';

@Entry
@Component
struct ParcelPickupService {
  @State message: string = 'Hello World';
  build() {
    Column() {
      Column() {
        Row() {
          Image($r('app.media.back'))
            .width('8%')
            .margin({ left: 16, right: 8 })
            .onClick(() => router.back())
            .backgroundColor('transparent');

          Text('快递代取')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#23262F');
        }
        .backgroundColor('#FFFFFF')
        .justifyContent(FlexAlign.Start)
        .width('100%')
        .height(56)
        .shadow({
          color: 'rgba(0, 0, 0, 0.04)',
          radius: 16,
          offsetX: 0,
          offsetY: 2
        });

        RelativeContainer() {
          Stack(){
            Image($r('app.media.kuaidi'))
              .width('100%')
              .height('60%')
            Image($r('app.media.backgroundfilter'))
              .width('100%')
              .height('60%')
          }
          Column() {
            Column() {
              Text('请描述帮取快递要求：').width('100%').fontSize(15).fontWeight(FontWeight.Bold)
              TextArea({ placeholder: "请填写取快递需求，我们为您解决" })
                .width("100%")
                .height('80%')
                .padding(0)
                .fontColor(Color.Black)
                .borderRadius(0)
                .backgroundColor(Color.White)
                .maxLines(3)
                .maxLength(50)
                .fontSize(20)
            }

            .padding(20)
            .width('100%')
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
          .width('95%')
          .height('60%')
          .alignRules({
            bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
            middle: { anchor: '__container__', align: HorizontalAlign.Center }
          })
        }.height('35%')

        Column() {
          Row() {
            Row() {
              Text('取').fontColor(Color.White)
                .width('100%')
                .textAlign(TextAlign.Center)
                .borderRadius(100)
            }
            .margin({ right: 10 })
            .width(30)
            .height(30)
            .borderRadius(100)
            .backgroundColor('#2a79ff')

            Column() {
              Text('从哪里取货？').width('100%')
              Text('请填写取货地址信息').width('100%').fontColor(Color.Gray).fontSize(13)
            }.width('80%')

            Row() {
             Image($r('app.media.zhouzipai'))
               .width(30)
            }.width('10%')
          }.width('100%').justifyContent(FlexAlign.SpaceBetween)

          Divider().width('100%').backgroundColor(Color.Gray)
            .margin({ top: 10, bottom: 10 })
          Row() {
            Row() {
              Text('收').fontColor(Color.White)
                .width('100%')
                .textAlign(TextAlign.Center)
                .borderRadius(100)
            }
            .margin({ right: 10 })
            .width(30)
            .height(30)
            .borderRadius(100)
            .backgroundColor('#f8a559')

            Column() {
              Text('从哪里收货？').width('100%')
              Text('请填写收货地址信息').width('100%').fontColor(Color.Gray).fontSize(13)
            }.width('80%')

            Row() {
              Image($r('app.media.zhouzipai'))
                .width(30)
            }.width('10%')
          }.width('100%').justifyContent(FlexAlign.SpaceBetween)

        }
        .width('95%')
        .margin({ top: 30 })
        .borderRadius(30)
        .shadow({
          color: 'rgba(0, 0, 0, 0.12)',
          radius: 30,
          offsetX: 1,
          offsetY: 1,
        })
        .padding(20)
        .backgroundColor(Color.White)
        Column() {
          Row() {
            Row() {
              Image($r('app.media.time'))
            }
            .margin({ right: 10 })
            .width(30)
            .height(30)
            .borderRadius(100)

            Column() {
              Text('帮取时间').width('100%')
            }.width('50%')

            Row() {
              Text('今天 立即派送').fontSize(15)
                .maxLines(1)
              Image($r('app.media.zhouzipai'))
                .width(30)
            }.width('40%')
          }.width('100%').justifyContent(FlexAlign.SpaceBetween)

        }
        .backgroundColor(Color.White)
        .width('95%')
        .padding(20)
        .margin({ top: 10 })
        .borderRadius(30)
        .shadow({
          color: 'rgba(0, 0, 0, 0.12)',
          radius: 30,
          offsetX: 1,
          offsetY: 1,
        })
      }
      .backgroundColor('#EDEEF0')
      .height('90%')
      .width('100%')
      Row(){
        Row(){
          Row(){
            Text('预计费用：').fontSize(20).fontWeight(FontWeight.Bold)
            Text('--').fontSize(20).fontWeight(FontWeight.Bold).fontColor(Color.Red)
          }.width('100%')
        }.width('50%')
        Row(){
          Button('立即下单').borderRadius(5).height('100%')
        }.width('50%').height('100%')
      }
      .backgroundColor(Color.White)
      .padding(20)
      .width('100%')
      .height('10%')
      .shadow({
        color: 'rgba(0, 0, 0, 0.12)',
        radius: 30,
        offsetX: 1,
        offsetY: -20,
      })
    }.height('100%')
    .width('100%')

  }
}
