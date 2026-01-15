import { router } from '@kit.ArkUI';

// 定义家政服务数据结构
interface Housekeeper {
  id: number;
  name: string;
  experience: string;
  serviceType: string;
  avatar: string; // 实际项目中这里应该是图片资源路径
}

@Entry
@Component
export struct HousekeepingAndCleaning {
  @State message: string = 'Hello World';

  @State housekeepers: Housekeeper[] = [
    {
      id: 1,
      name: '张三家政',
      experience: '5年经验',
      serviceType: '家庭保洁 · 厨房油污清理',
      avatar: 'app.media.jz1'
    },
    {
      id: 2,
      name: '李四家政',
      experience: '3年经验',
      serviceType: '深度清洁 · 玻璃擦拭',
      avatar: 'app.media.jz2'
    },
    {
      id: 3,
      name: '王五家政',
      experience: '7年经验',
      serviceType: '日常保洁 · 衣物整理',
      avatar: 'app.media.jz3'
    },
    {
      id: 4,
      name: '赵六家政',
      experience: '4年经验',
      serviceType: '新居开荒 · 家具保养',
      avatar: 'app.media.jz5'
    },
    {
      id: 5,
      name: '赵六家政',
      experience: '4年经验',
      serviceType: '新居开荒 · 家具保养',
      avatar: 'app.media.jz5'
    },
    {
      id: 6,
      name: '赵六家政',
      experience: '4年经验',
      serviceType: '新居开荒 · 家具保养',
      avatar: 'app.media.jz6'
    },
    {
      id: 7,
      name: '赵六家政',
      experience: '4年经验',
      serviceType: '新居开荒 · 家具保养',
      avatar: 'app.media.jz7'
    },
  ];

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Image($r('app.media.back'))
          .width('8%')
          .margin({ left: 16, right: 8 })
          .onClick(() => router.back())
          .backgroundColor('transparent');

        Text('家政清洁')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#23262F');
      }
      .backgroundColor('#FFFFFF')
      .justifyContent(FlexAlign.Start)
      .width('100%')
      .height(56)
      .shadow({ color: 'rgba(0, 0, 0, 0.04)', radius: 16, offsetX: 0, offsetY: 2 });

      // 使用 List 和 ForEach 动态渲染列表
      List() {
        ForEach(this.housekeepers, (item: Housekeeper) => {
          ListItem() {
            Row() {
              // 头像区域
              Image($r(item.avatar)) // 使用动态数据
                .width('22%')
                .height('75%')
                .borderRadius('50%')
                .margin({ left: 4 })
                .backgroundColor('#ECF4FF')
                .objectFit(ImageFit.Cover)
                .border({ width: 1, color: '#E8F3FF' });

              // 信息与操作区域
              Column() {
                // 姓名 - 使用动态数据
                Text(item.name)
                  .fontColor('#ff454545')
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 6 });

                // 服务详情 - 使用动态数据拼接
                Text(`${item.experience} · ${item.serviceType}`)
                  .fontColor('#6B7280')
                  .fontSize(13)
                  .lineHeight(18)
                  .alignSelf(ItemAlign.Start)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis });

                // 预约按钮
                Button('立即预约')
                  .width('100%')
                  .height(32)
                  .margin({ top: 10 })
                  .backgroundColor('#165DFF')
                  .fontColor(Color.White)
                  .fontSize(13)
                  .fontWeight(FontWeight.Medium)
                  .borderRadius(16)
                  .shadow({ color: 'rgba(22, 93, 255, 0.1)', radius: 4, offsetX: 0, offsetY: 2 })
                  .onClick(() => {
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
                  });
              }
              .width('70%')
              .margin({ left: 12, right: 4 })
              .justifyContent(FlexAlign.Center);
            }
            .width('100%')
            .height(140)
            .padding({ top: 12, bottom: 12 })
            .backgroundColor(Color.White)
            .borderRadius(12)
            .justifyContent(FlexAlign.Center)
            .margin({ bottom: 10 });
          }
          .margin({top:10})
          .width('100%')
          .height(140);
        }, (item: Housekeeper) => item.id.toString()) // 使用唯一标识作为key
        ListItem(){

        }.margin({top:'10'}).height('50')
      }
      .width('100%')
      .padding({ left: 10, right: 10 })
      // 添加列表滚动性能优化
      .cachedCount(3); // 缓存3个列表项，提升滚动性能

    }
    .height('100%')
    .width('100%')
    .backgroundColor('#EDEEF0')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM]);
  }
}
