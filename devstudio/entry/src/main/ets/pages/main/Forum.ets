import { PromptAction, router } from '@kit.ArkUI';
import { http } from '@kit.NetworkKit';

// 接口定义
interface NewsItem {
  newsId: number;
  username: string;
  title: string;
  content: string;
  image: string;
  createTime: string;
}

interface GeneratedTypeLiteralInterface_1 {
  newsList: NewsItem[];
}

interface NewsListResponse {
  code: number;
  message: string;
  data: GeneratedTypeLiteralInterface_1;
}

interface UserInfo {
  username: string;
  password: string;
  realname: string;
  status: number;
  createTime: string;
  lastLogin: string | null;
  avater: string;
  address: string;
}

interface GeneratedTypeLiteralInterface_2 {
  user: UserInfo;
}

interface UserResponse {
  code: number;
  message: string;
  data: GeneratedTypeLiteralInterface_2;
}

// ArticleClass 动态class
class ArticleClass {
  id: string = '';
  imageSrc: string[] = [];
  avatar: string = '';
  Add: string = '';
  title: string = '';
  brief: string = '';
  isLiked: boolean = false;
  date: string = '';
  constructor(
    add: string,
    id: string,
    avatar: string,
    imageSrc: string[],
    title: string,
    brief: string,
    isLiked: boolean = false,
    date: string = ''
  ) {
    this.Add = add;
    this.id = id;
    this.avatar = avatar;
    this.imageSrc = imageSrc.filter(src => !!src);
    this.title = title;
    this.brief = brief;
    this.isLiked = isLiked;
    this.date = date; // 新增：赋值时间
  }

  get imageCount(): number {
    return this.imageSrc.length;
  }

  get validImageSrcs(): string[] {
    return this.imageSrc.filter(src => !!src);
  }
}

@Entry
@Component
export struct Forum {
  @State enablementList: Array<ArticleClass> = [];
  stack: NavPathStack = new NavPathStack();
  private promptAction: PromptAction = this.getUIContext().getPromptAction();
  @State isFirstShow: boolean = true;

  @Prop username: string = 'null114514350234';
  @Prop apiurl:string='';

  private readonly SEARCH_HEIGHT: number = 50;
  private readonly SLIDE_THRESHOLD: number = 10;
  @State lastTouchY: number = 0;
  @State isSearchVisible: boolean = true;
  @State currentSearchHeight: number = 50;
  @State searchOpacity: number = 1;

  @State refreshing: boolean = false;


  async aboutToAppear() {
    await this.fetchNewsListWithUsers();
  }

  onPageShow() {
    if (this.isFirstShow) {
      this.showStartupToast();
      this.isFirstShow = false;
    }
    if (this.username === 'null114514350234') {
      AlertDialog.show({
        title: '严重错误',
        message: '没登录账号请登录',
        confirm: {
          value: "确定",
          fontColor: Color.White,
          backgroundColor: "#ff3098fd",
          action: () => {
            router.replaceUrl({
              url: 'pages/Login'
            })
          }
        }
      })
    }
  }

  showStartupToast() {
    this.promptAction.showToast({
      message: 'Ciallo～(∠・ω< )⌒★',
      duration: 1500,
    });
  }

  private async fetchNewsListWithUsers() {
    try {
      const url = `http://${this.apiurl}/news/list`;

      http.createHttp().request(url, async (err, data) => {
        if (err) {
          console.error('获取新闻列表失败:', err);
          this.enablementList = [];
          return;
        }

        try {
          const resultString = data.result as string;
          const result = JSON.parse(resultString) as NewsListResponse;

          if (result.code === 200 && result.data?.newsList) {
            // 修正：不使用展开运算符，手动实现去重
            const usernameSet = new Set<string>();
            result.data.newsList.forEach(item => {
              usernameSet.add(item.username);
            });
            const usernames: string[] = [];
            usernameSet.forEach(username => usernames.push(username));

            // 获取所有用户信息
            const userPromises: Promise<UserInfo | null>[] = [];
            for (const username of usernames) {
              userPromises.push(this.fetchUserInfo(username));
            }

            const userResults = await Promise.allSettled(userPromises);

            const userMap = new Map<string, UserInfo>();
            userResults.forEach((result, index) => {
              if (result.status === 'fulfilled' && result.value) {
                userMap.set(usernames[index], result.value);
              }
            });

            // 3. 修改映射逻辑，添加时间字段
            this.enablementList = result.data.newsList.map(item => {
              const userInfo = userMap.get(item.username);
              const images = item.image ? [item.image] : [];

              return new ArticleClass(
                userInfo?.address || '未知地址',
                item.newsId.toString(),
                userInfo?.avater || 'app.media.touxiang1',
                images,
                userInfo?.realname || item.username,
                item.content,
                false,
                item.createTime // 添加创建时间
              );
            });

            console.log('成功加载新闻数量:', this.enablementList.length);
          } else {
            this.enablementList = [];
          }
        } catch (parseError) {
          console.error('解析数据失败:', parseError);
          this.enablementList = [];
        }
      });
    } catch (error) {
      console.error('请求异常:', error);
      this.enablementList = [];
    }
  }

  private async fetchUserInfo(username: string): Promise<UserInfo | null> {
    return new Promise((resolve) => {
      const url = `http://${this.apiurl}/user/getByUsername?username=${encodeURIComponent(username)}`;

      http.createHttp().request(url, (err, data) => {
        if (err) {
          console.error(`获取用户${username}信息失败:`, err);
          resolve(null);
          return;
        }

        try {
          const resultString = data.result as string;
          const result = JSON.parse(resultString) as UserResponse;

          if (result.code === 200 && result.data?.user) {
            resolve(result.data.user);
          } else {
            resolve(null);
          }
        } catch (parseError) {
          console.error(`解析用户${username}数据失败:`, parseError);
          resolve(null);
        }
      });
    });
  }

  private handleTouchEvent(event: TouchEvent) {
    switch (event.type) {
      case TouchType.Down:
        this.lastTouchY = event.touches[0].y;
        break;
      case TouchType.Move:
        const currentY = event.touches[0].y;
        const diffY = currentY - this.lastTouchY;
        if (Math.abs(diffY) > this.SLIDE_THRESHOLD) {
          if (diffY > 0) {
            this.showSearch();
          } else {
            this.hideSearch();
          }
          this.lastTouchY = currentY;
        }
        break;
    }
  }

  private showSearch() {
    if (this.isSearchVisible) return;
    this.isSearchVisible = true;
    animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
      this.currentSearchHeight = this.SEARCH_HEIGHT;
      this.searchOpacity = 1;
    });
  }

  private hideSearch() {
    if (!this.isSearchVisible) return;
    this.isSearchVisible = false;
    animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
      this.currentSearchHeight = 0;
      this.searchOpacity = 0;
    });
  }

  private toggleLike(item: ArticleClass) {
    this.enablementList = this.enablementList.map(article => {
      if (article.id === item.id) {
        return new ArticleClass(
          article.Add,
          article.id,
          article.avatar,
          article.imageSrc,
          article.title,
          article.brief,
          !article.isLiked,
          article.date //保持时间不变
        );
      }
      return article;
    });

    this.promptAction.showToast({
      message: item.isLiked ? '取消点赞' : '点赞成功',
      duration: 1000,
    });
  }
  build() {
    Navigation(this.stack) {
      RelativeContainer() {
        Row() {
          TextInput({ placeholder: '搜索' })
            .height('100%')
            .width('70%')
            .borderRadius(30)
            .backgroundColor('#adffffff')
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
          Column() {
            Image($r('app.media.publish')).borderRadius(100)
          }
          .backgroundColor('#adffffff')
          .borderStyle(BorderStyle.Solid)
          .borderWidth(1)
          .borderColor('#70ffffff')
          .backdropBlur(10)
          .padding(10)
          .margin({ left: 10 })
          .width(50).height(50)
          .borderRadius(100)
          .shadow({
            color: 'rgba(0, 0, 0, 0.12)',
            radius: 30,
            offsetX: 1,
            offsetY: 1,
          })
          .onClick(() => {
            router.push({
              url: 'pages/common/PostInformation',
              params: {
                username: this.username,
                apiurl:this.apiurl
              }
            })
          })
        }
        .height(this.currentSearchHeight)
        .opacity(this.searchOpacity)
        .alignRules({
          top: { anchor: '__container__', align: VerticalAlign.Top },
          middle: { anchor: '__container__', align: HorizontalAlign.Center }
        })
        .zIndex(1)
        .animation({ duration: 300, curve: Curve.EaseOut });

        Refresh({ refreshing: this.refreshing }) {
          List() {
            ListItem().margin({ top: 70 })
            ForEach(this.enablementList, (item: ArticleClass) => {
              ListItem() {
                Column() {
                  Row() {
                    // 头像 - 根据URL类型选择显示方式
                    if (item.avatar.startsWith('http')) {
                      Image(item.avatar)
                        .borderRadius(100)
                        .width(40)
                        .height(40)
                        .margin({ right: 5 })
                        .objectFit(ImageFit.Cover)
                    } else {
                      Image($r(item.avatar))
                        .borderRadius(100)
                        .width(40)
                        .height(40)
                        .margin({ right: 5 })
                    }

                    Column() {
                      Text(item.title)
                        .width('100%')
                        .fontSize(16)
                        .fontWeight(600)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ bottom: 5 });
                      Text(item.Add)
                        .fontColor('#ff5a5a5a')
                        .width('100%')
                        .fontSize(10)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ bottom: 5 });
                      Text(item.date)
                        .fontColor('#ff5a5a5a')
                        .width('100%')
                        .fontSize(10)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ bottom: 5 });
                    }
                  }

                  Text(item.brief)
                    .width('100%')
                    .fontSize(18)
                    .maxLines(4)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .padding(5);

                  /**
                   *
                   *因数据库设计问题删除九宫格展示
                   *
                   * 九宫格展示详见local版
                   */

                  //动态图片展示S
                  Row() {
                    ForEach(item.validImageSrcs, (src: string, index: number) => {
                      if (src.startsWith('http')) {
                        Image(src)
                          .width('100%')
                          .height(item.imageCount === 1 ? 180 : 90)
                          .margin({bottom: 2 })
                          .objectFit(item.imageCount === 1 ? ImageFit.Auto : ImageFit.Cover)
                          .borderRadius(8)
                      } else {
                        Image($r(src))
                          .width('100%')
                          .height(item.imageCount === 1 ? 180 : 90)
                          .margin({bottom: 2 })
                          .objectFit(item.imageCount === 1 ? ImageFit.Auto : ImageFit.Cover)
                          .borderRadius(8)
                      }
                    })
                  }
                  .width('100%')
                  .justifyContent(FlexAlign.Center)
                  //动态图片展示E

                  //分割线
                  Divider()
                    .margin({ top: 10, bottom: 10 })
                    .width('95%')
                    .color('#ffe5e4e4')
                    .strokeWidth(1)
                    .vertical(false)

                  //动态功能区，仅展示无功能S
                  Flex({ direction: FlexDirection.Row, justifyContent: FlexAlign.SpaceAround }) {
                    Row() {
                      Image($r('app.media.like'))
                        .height(30)
                        .width(30)
                        .margin({ right: 5 })
                        .fillColor(item.isLiked ? '#ff00a2ff' : '#ff646464')
                      Text(item.isLiked ? '点赞' : '点赞')
                        .fontColor(item.isLiked ? '#ff00a2ff' : '#ff646464')
                        .height('100%')
                    }
                    .height(30)
                    .onClick(() => {
                      this.toggleLike(item);
                    })

                    Row() {
                      Image($r('app.media.pinglun'))
                        .height(30)
                        .width(30)
                        .margin({ right: 5 })
                        .fillColor('#ff646464')
                      Text('评论')
                        .fontColor('#ff646464')
                        .height('100%')
                    }
                    .height(30)

                    Row() {
                      Image($r('app.media.share'))
                        .height(30)
                        .width(30)
                        .margin({ right: 5 })
                        .fillColor('#ff646464')
                      Text('分享')
                        .fontColor('#ff646464')
                        .height('100%')
                    }
                    .height(30)
                  }.width('100%');
                  //动态功能区域E
                }
                .padding(10)
                .onClick(() => {
                  router.pushUrl({
                    url: 'pages/common/ForumContentSubpage',
                    params: {
                      //把当前动态信息传输到dongtaineirong
                      id:item.id,//动态id
                      value: item.brief,//动态内容
                      photo: item.imageSrc.join(','),//动态图片
                      ProfilePicture: item.avatar,//发布人的头像
                      username: item.title,//发布人用户名
                      loginusername:this.username,//当前登录用户的用户名
                      add: item.Add,//发布人地址
                      apiurl:this.apiurl//api
                    }
                  })
                });
              }
              .clickEffect({ level: ClickEffectLevel.HEAVY, scale: 0.9 })
              .margin({ bottom: 10 })
              .borderRadius(30)
              .backgroundColor($r('sys.color.white'))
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
            });
          }
          .padding({ right: 10, left: 10 })
          .width('100%')
          .height('100%')
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]);
        }
        // ========== 刷新回调逻辑 ==========
        .onRefreshing(() => {
          this.refreshing = true; // 标记进入刷新状态
          // 重新请求数据，请求完成后结束刷新
          this.fetchNewsListWithUsers().finally(() => {
            this.refreshing = false; // 结束刷新状态
          });
        })
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
        .width('100%')
        .height('100%')

      }
      .onTouch((event) => this.handleTouchEvent(event))
      .height('100%')
      .width('100%')
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]);
    }
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM]);
  }
}
