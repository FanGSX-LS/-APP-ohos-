@Entry
@Component
export struct Apilink {
  @State message: string = 'Hello World';
  @Provide apiurl:string='10.50.254.149:8080'

  build() {
    RelativeContainer() {
      Text(this.message)
        .id('ApilinkHelloWorld')
        .fontSize($r('app.float.page_text_font_size'))
        .fontWeight(FontWeight.Bold)
        .alignRules({
          center: { anchor: '__container__', align: VerticalAlign.Center },
          middle: { anchor: '__container__', align: HorizontalAlign.Center }
        })
        .onClick(() => {
          this.message = 'Welcome';
        })
    }
    .height('100%')
    .width('100%')
  }
}

//废弃,修改api地址请在pages/login界面的@state api:string修改