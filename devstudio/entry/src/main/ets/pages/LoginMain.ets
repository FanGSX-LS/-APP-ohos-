//废弃
import { url } from '@kit.ArkTS';
import { router } from '@kit.ArkUI';

@Entry
@Component
@Preview
struct LoginMain {
  @State phone : string=''
  @State password : string=''
  @State check : string='false'
  onPageShow(): void {
    router.clear()
  }
  build() {
    Column(){
      Column(){
        Image('')//APP LOGO
          .objectFit(ImageFit.Contain)
          .borderStyle(BorderStyle.Solid)
          .borderColor(Color.Grey)
          .height(300)
          .width(300)
          .margin({top:70})
      }.height('80%')
      //LOGO

      /*登录或注册*/
      Flex({justifyContent: FlexAlign.SpaceAround}) {
        Button('新用户')
          .height(50)
          .width('45%')
          .backgroundColor(Color.White)
          .fontColor(Color.Black)
          .borderStyle(BorderStyle.Solid)
          .borderWidth(1)
          .borderColor(Color.Grey)
          .borderRadius(10)
          .onClick(()=>{
            router.pushUrl({url:'pages/Register'})
          })
        Button('登录')
          .height(50)
          .width('45%')
          .backgroundColor('#ff4b6fff')
          .fontColor(Color.White)
          .borderStyle(BorderStyle.Solid)
          .borderWidth(1)
          .borderColor('#ff4b6fff')
          .borderRadius(10)
          .onClick(()=>{
            router.pushUrl({ url:'pages/Login' })
          })
      }
    }.height('100%')
  }
}
//废弃