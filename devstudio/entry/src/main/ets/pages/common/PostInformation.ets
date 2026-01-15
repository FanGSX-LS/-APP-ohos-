import { router, promptAction } from '@kit.ArkUI';
import { http } from '@kit.NetworkKit';

interface GeneratedTypeLiteralInterface_1 {
  code: number;
  message: string;
}

@Entry
@Component
struct Fabu {
  @State message: string = 'Hello World';
  @State imageurl: string = '';
  @State zishu: string = '';
  @State username: string = '';
  @State apiurl:string=''
  // 加载状态
  @State isLoading: boolean = false;

  onPageShow(): void {
    // const params = router.getParams() as Record<string, string>;
    // this.username = params?.username || '';
    this.username = (router.getParams() as Record<string,string>)?.username || ''
    this.apiurl = (router.getParams() as Record<string, string>)?.apiurl || '';
  }

  // 发布动态方法
  private async publishNews() {
    // 检查输入
    if (!this.zishu.trim()) {
      promptAction.showToast({ message: '请输入内容' });
      return;
    }

    if (this.zishu.length > 200) {
      promptAction.showToast({ message: '内容不能超过200字' });
      return;
    }

    // 显示加载状态
    this.isLoading = true;
    promptAction.showToast({ message: '发布中...' });

    try {
      const url = `http://${this.apiurl}/news/add?username=${encodeURIComponent(this.username)}&title=&content=${encodeURIComponent(this.zishu)}&image=${encodeURIComponent(this.imageurl)}`;

      // 发送请求
      await new Promise<void>((resolve, reject) => {
        http.createHttp().request(url, (err, data) => {
          if (err) {
            reject(err);
          } else {
            // 检查响应结果
            try {
              const resultString = data.result as string;
              const result = JSON.parse(resultString) as GeneratedTypeLiteralInterface_1;

              if (result.code === 200) {
                resolve();
              } else {
                reject(new Error(result.message || '发布失败'));
              }
            } catch (parseError) {
              reject(new Error('响应解析失败'));
            }
          }
        });
      });

      // 5. 发布成功
      promptAction.showToast({ message: '发布成功！' });

      // 清空输入框
      this.zishu = '';
      this.imageurl = '';

      // 延迟返回上一页
      setTimeout(() => {
        router.back();
      }, 500);

    } catch (error) {
      console.error('发布失败:', error);
      const errorMessage = error instanceof Error ? error.message : '发布失败，请重试';
      promptAction.showToast({ message: errorMessage });
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Image($r('app.media.back'))
          .width('8%')
          .onClick(() => router.back())
          .backgroundColor('transparent');

        // 发布按钮
        Button(this.isLoading ? '发布中...' : '发布')
          .borderRadius(5)
          .width(80)
          .height(40)
          .backgroundColor(this.isLoading ? '#CCCCCC' : '#007DFF')
          .enabled(!this.isLoading)
          .onClick(() => {
            this.publishNews();
          })
      }
      .padding({ left: 18, right: 18 })
      .backgroundColor('#FFFFFF')
      .justifyContent(FlexAlign.SpaceBetween)
      .width('100%')
      .height(56)
      .shadow({ color: 'rgba(0, 0, 0, 0.04)', radius: 16, offsetX: 0, offsetY: 2 });

      // 内容区域
      Column() {
        Stack({ alignContent: Alignment.BottomEnd }) {
          TextArea({
            placeholder: "分享你此刻的想法..."
          })
            .width("100%")
            .height(300)
            .fontColor(Color.Black)
            .fontSize(20)
            .placeholderFont({
              size: 20,
              weight: FontWeight.Bold
            })
            .onChange((value) => {
              this.zishu = value;
            })

          Text(this.zishu.length + "/200")
            .fontSize(14)
            .margin(10)
            .fontColor(this.zishu.length > 200 ? Color.Red : Color.Gray)
        }

        TextInput({ placeholder: '图片链接（可选）' })
          .margin({ top: 10 })
          .onChange((value: string) => {
            this.imageurl = value;
          })

        // 图片预览
        if (this.imageurl.trim()) {
          Image(this.imageurl)
            .height(200)
            .width('100%')
            .objectFit(ImageFit.Cover)
            .borderRadius(5)
            .margin({ top: 10 })
            .onError(() => {
              promptAction.showToast({ message: '图片加载失败，请检查URL' });
              this.imageurl = '';
            })
        } else {
          // 占位提示
          Text('输入图片链接后会显示预览')
            .fontSize(12)
            .fontColor('#999999')
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 10 })
        }
      }
      .padding(20)
    }
    .height('100%')
    .width('100%')
    .backgroundColor('#F5F5F5')
  }
}
