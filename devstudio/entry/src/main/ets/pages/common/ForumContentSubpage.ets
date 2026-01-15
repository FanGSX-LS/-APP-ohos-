import router from '@ohos.router';
import { promptAction, PromptAction } from '@kit.ArkUI';
import { http } from '@kit.NetworkKit';

// 定义评论接口
interface CommentItem {
  commentId: number;
  username: string;
  newsId: number;
  content: string;
  createTime: string;
}

interface GeneratedTypeLiteralInterface_1 {
  commentList: CommentItem[];
}

interface CommentListResponse {
  code: number;
  message: string;
  data: GeneratedTypeLiteralInterface_1;
}

// 定义用户信息接口
interface UserInfo {
  username: string;
  password: string;
  realname: string;
  status: number;
  createTime: string;
  lastLogin: string | null;
  avater: string | null;
  address: string;
}

interface GeneratedTypeLiteralInterface_2 {
  userList: UserInfo[];
}

interface UserListResponse {
  code: number;
  message: string;
  data: GeneratedTypeLiteralInterface_2;
}

// 定义发送评论响应接口
interface SendCommentResponse {
  code: number;
  message: string;
}

// 定义评论数据类
class CommentData {
  commentId: number;
  username: string;
  content: string;
  createTime: string;
  realname: string;
  avatar: string;

  constructor(
    commentId: number,
    username: string,
    content: string,
    createTime: string,
    realname: string,
    avatar: string
  ) {
    this.commentId = commentId;
    this.username = username;
    this.content = content;
    this.createTime = createTime;
    this.realname = realname;
    this.avatar = avatar;
  }
}

@Entry
@Component
export struct ForumContentSubpage {
  // 基础参数
  @State message: string = '';
  @State imgUrls: string[] = [];
  @State username: string = '';
  @State add: string = '';
  @State ProfilePicture: string = '';
  @State newsid: string = '';
  @State pinglunneir: string = '';
  @State loginuser: string = '';

  // 新增评论相关状态
  @State commentList: CommentData[] = [];
  @State commentCount: number = 0;
  @State isLoading: boolean = false; // 发送评论/手动加载的加载状态
  @State apiurl: string = ''; // api

  // 刷新相关状态
  @State refreshing: boolean = false; // 下拉刷新状态
  private promptAction: PromptAction | null = null;
  // 定时器ID，用于管理定时刷新任务
  private refreshTimer: number | null = null;
  // 定时刷新间隔（毫秒）
  /*
   * 定时器默认9999999999，调太低大概率炸数据库
   * 只是娱乐可以把mysql最大链接数拉高有较大概率避免炸数据库
   *
   * */
  private readonly refreshInterval = 9999999999;//调成1000可实时刷新评论区，在弄点样式可以当聊天软件用了


  onPageShow(): void {
    // 初始化promptAction
    this.promptAction = this.getUIContext().getPromptAction();
    // 获取基础参数
    this.message = (router.getParams() as Record<string, string>)?.value || '114514';
    this.ProfilePicture = (router.getParams() as Record<string, string>)?.ProfilePicture || '';
    const rawPhoto = (router.getParams() as Record<string, string>)?.photo || '';
    this.username = (router.getParams() as Record<string, string>)?.username || '';
    this.add = (router.getParams() as Record<string, string>)?.add || '';
    this.newsid = (router.getParams() as Record<string, string>)?.id || '';
    this.loginuser = (router.getParams() as Record<string, string>)?.loginusername || '';
    this.apiurl = (router.getParams() as Record<string, string>)?.apiurl || '';

    // 处理图片URL
    const photoParam = rawPhoto ? rawPhoto : '';
    this.imgUrls = photoParam.split(',')
      .map(url => url.trim())
      .filter(url => url.length > 0);

    // 首次加载评论
    if (this.newsid) {
      this.fetchComments(this.newsid);
    }

    // 启动定时刷新（页面显示时）
    this.startAutoRefresh();
  }

  // 页面隐藏时停止定时刷新（切后台/返回上一页时触发）
  onPageHide(): void {
    this.stopAutoRefresh();
  }

  // 组件销毁时彻底清除定时器（防止内存泄漏）
  onDestroy(): void {
    this.stopAutoRefresh();
  }

  // 新启动定时刷新方法
  private startAutoRefresh(): void {
    // 先清除旧定时器，防止重复创建
    this.stopAutoRefresh();

    if (!this.newsid) {
      console.warn('新闻ID为空，无法启动定时刷新');
      return;
    }

    // 启动定时器，每1秒执行一次刷新
    this.refreshTimer = setInterval(() => {
      this.autoRefreshComments();
    }, this.refreshInterval);
    console.log(`定时刷新已启动，间隔${this.refreshInterval/1000}秒`);
  }

  // 停止定时刷新方法
  private stopAutoRefresh(): void {
    if (this.refreshTimer) {
      clearInterval(this.refreshTimer);
      this.refreshTimer = null;
      console.log('定时刷新已停止');
    }
  }

  // 自动刷新核心逻辑（带冲突判断）
  private async autoRefreshComments(): Promise<void> {
    // 防冲突：如果正在手动下拉刷新/发送评论/加载中，跳过本次自动刷新
    if (this.refreshing || this.isLoading) {
      console.log('当前处于操作状态，跳过本次自动刷新');
      return;
    }

    if (!this.newsid) {
      this.stopAutoRefresh(); // 新闻ID为空，彻底停止定时刷新
      return;
    }

    try {
      // 自动刷新不显示加载状态
      await this.fetchComments(this.newsid, false); // 传入false表示不设置isLoading
    } catch (error) {
      console.error('自动刷新评论失败:', error);
    }
  }

  private async fetchComments(newsid: string, isSetLoading: boolean = true) {
    if (isSetLoading) {
      this.isLoading = true; // 手动操作时显示加载状态，自动刷新不显示
    }

    try {
      // 获取评论列表
      const comments = await this.getCommentList(newsid);

      if (comments.length === 0) {
        this.commentList = [];
        this.commentCount = 0;
        return;
      }

      const usernameSet = new Set<string>();
      comments.forEach(c => usernameSet.add(c.username));
      const usernames: string[] = Array.from(usernameSet);

      // 获取所有用户信息
      const users = await this.getUserList(usernames);

      // 创建用户映射
      const userMap = new Map<string, UserInfo>();
      users.forEach(user => {
        if (user) {
          userMap.set(user.username, user);
        }
      });

      // 合并评论和用户数据
      this.commentList = comments.map(comment => {
        const userInfo = userMap.get(comment.username);
        return new CommentData(
          comment.commentId,
          comment.username,
          comment.content,
          comment.createTime,
          userInfo?.realname || comment.username,
          userInfo?.avater || ''
        );
      });

      this.commentCount = this.commentList.length;
    } catch (error) {
      console.error('获取评论失败:', error);
      this.commentList = [];
      this.commentCount = 0;
      // 手动操作时提示失败，自动刷新静默失败
      if (isSetLoading) {
        this.promptAction?.showToast({ message: '评论加载失败，请重试' });
      }
    } finally {
      // 只有手动操作时才重置isLoading
      if (isSetLoading) {
        this.isLoading = false;
      }
    }
  }

  // 发送评论内容
  private async sendComment() {
    if (!this.promptAction) {
      this.promptAction = this.getUIContext().getPromptAction();
    }

    // 检查输入
    if (!this.pinglunneir.trim()) {
      this.promptAction.showToast({ message: '请输入评论内容' });
      return;
    }

    if (!this.loginuser) {
      this.promptAction.showToast({ message: '请先登录' });
      return;
    }

    if (!this.newsid) {
      this.promptAction.showToast({ message: '新闻ID错误' });
      return;
    }

    // 显示加载状态
    this.isLoading = true;
    this.promptAction.showToast({ message: '发送中...' });

    try {
      const url = `http://${this.apiurl}/comment/add?username=${encodeURIComponent(this.loginuser)}&newsId=${encodeURIComponent(this.newsid)}&content=${encodeURIComponent(this.pinglunneir)}`;
      await new Promise<void>((resolve, reject) => {
        http.createHttp().request(url, (err, data) => {
          if (err) {
            reject(err);
          } else {
            try {
              const resultString = data.result as string;
              const result = JSON.parse(resultString) as SendCommentResponse;

              if (result.code === 200) {
                resolve();
              } else {
                reject(new Error(result.message || '发送失败'));
              }
            } catch (parseError) {
              reject(new Error('响应解析失败'));
            }
          }
        });
      });

      // 发送成功
      this.promptAction.showToast({ message: '评论发送成功！' });
      this.pinglunneir = '';
      await this.fetchComments(this.newsid); // 手动刷新，传默认值true

    } catch (error) {
      console.error('发送评论失败:', error);
      const errorMessage = error instanceof Error ? error.message : '发送失败，请重试';
      this.promptAction.showToast({ message: errorMessage });
    } finally {
      this.isLoading = false;
    }
  }

  private async getCommentList(newsid: string): Promise<CommentItem[]> {
    return new Promise((resolve, reject) => {
      const url = `http://${this.apiurl}/comment/getByNewsId?newsId=${newsid}`;

      http.createHttp().request(url, (err, data) => {
        if (err) {
          console.error('获取评论列表失败:', err);
          reject(err);
          return;
        }

        try {
          const resultString = data.result as string;
          const result = JSON.parse(resultString) as CommentListResponse;

          if (result.code === 200 && result.data?.commentList) {
            resolve(result.data.commentList);
          } else {
            resolve([]);
          }
        } catch (parseError) {
          console.error('解析评论数据失败:', parseError);
          resolve([]);
        }
      });
    });
  }

  private async getUserList(usernames: string[]): Promise<(UserInfo | null)[]> {
    return new Promise((resolve) => {
      const url = `http://${this.apiurl}/user/list`;

      http.createHttp().request(url, (err, data) => {
        if (err) {
          console.error('获取用户列表失败:', err);
          resolve([]);
          return;
        }

        try {
          const resultString = data.result as string;
          const result = JSON.parse(resultString) as UserListResponse;

          if (result.code === 200 && result.data?.userList) {
            const userMap = new Map<string, UserInfo>();
            result.data.userList.forEach(user => {
              userMap.set(user.username, user);
            });

            const users = usernames.map(username => userMap.get(username) || null);
            resolve(users);
          } else {
            resolve([]);
          }
        } catch (parseError) {
          console.error('解析用户数据失败:', parseError);
          resolve([]);
        }
      });
    });
  }

  @Builder
  private buildCommentItem(comment: CommentData) {
    Flex({ direction: FlexDirection.Row, justifyContent: FlexAlign.Start, alignItems: ItemAlign.Auto }) {
      // 头像
      if (comment.avatar && comment.avatar.startsWith('http')) {
        Image(comment.avatar)
          .width(45)
          .height(45)
          .margin({ right: 10 })
          .borderRadius(100)
          .objectFit(ImageFit.Cover)
          .shadow({
            color: 'rgba(0, 0, 0, 0.12)',
            radius: 30,
            offsetX: 1,
            offsetY: 1,
          })
          .onError(() => {

          })
      } else if (comment.avatar && comment.avatar.startsWith('app.media.')) {
        Image($r(comment.avatar))
          .width(45)
          .height(45)
          .margin({ right: 10 })
          .borderRadius(100)
          .objectFit(ImageFit.Cover)
          .shadow({
            color: 'rgba(0, 0, 0, 0.12)',
            radius: 30,
            offsetX: 1,
            offsetY: 1,
          })
      } else {
        Image('')
          .width(45)
          .height(45)
          .margin({ right: 10 })
          .borderRadius(100)
          .objectFit(ImageFit.Cover)
          .shadow({
            color: 'rgba(0, 0, 0, 0.12)',
            radius: 30,
            offsetX: 1,
            offsetY: 1,
          })
      }

      // 评论内容
      Column() {
        Text(comment.realname || comment.username)
          .textAlign(TextAlign.Start)
          .width('100%')
          .fontSize(18)
          .fontWeight(FontWeight.Bold);

        Text(comment.content)
          .fontSize(15)
          .textAlign(TextAlign.Start)
          .width('100%')
          .margin({ top: 5, bottom: 5 })
          .lineHeight(22);

        Text(comment.createTime)
          .fontSize(10)
          .fontColor(Color.Gray)
          .textAlign(TextAlign.Start)
          .width('100%')
      }
      .layoutWeight(1)
    }
    .margin({ top: 20 })
    .padding({ left: 10, right: 10 })
  }

  build() {
    Column() {
      // 顶部导航栏（无修改）
      Row() {
        Row() {
          Image($r('app.media.back'))
            .width(35)
            .margin({ right: 5, left: 10 })
            .onClick(() => router.back())
            .backgroundColor('#00FFFFFF');

          // 头像显示
          if (this.ProfilePicture.startsWith('http')) {
            Image(this.ProfilePicture)
              .width(45)
              .height(45)
              .margin({ right: 10 })
              .borderRadius(100)
              .objectFit(ImageFit.Cover)
              .shadow({
                color: 'rgba(0, 0, 0, 0.12)',
                radius: 30,
                offsetX: 1,
                offsetY: 1,
              })
          } else if (this.ProfilePicture.startsWith('app.media.')) {
            Image($r(this.ProfilePicture))
              .width(45)
              .height(45)
              .margin({ right: 10 })
              .borderRadius(100)
              .objectFit(ImageFit.Cover)
              .shadow({
                color: 'rgba(0, 0, 0, 0.12)',
                radius: 30,
                offsetX: 1,
                offsetY: 1,
              })
          } else {
            Image('')
              .width(45)
              .height(45)
              .margin({ right: 10 })
              .borderRadius(100)
              .objectFit(ImageFit.Cover)
              .shadow({
                color: 'rgba(0, 0, 0, 0.12)',
                radius: 30,
                offsetX: 1,
                offsetY: 1,
              })
          }

          Column() {
            Text(this.username || '未知用户')
              .textAlign(TextAlign.Start)
              .width('100%')
              .fontSize(18)
              .fontWeight(FontWeight.Bold);
            Text(this.add || '未知地址')
              .textAlign(TextAlign.Start)
              .width('100%')
              .fontSize(10)
              .fontColor(Color.Gray)
              .margin({ top: 5 });
          }.height(45).width(200);
        }
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .width('100%')
      .height(60)

      // 内容区域
      Refresh({ refreshing: this.refreshing }) {
        List() {
          ListItem() {
            Column() {
              Swiper() {
                ForEach(
                  this.imgUrls,
                  (url: string, index: number) => {
                    Image(url)
                      .width('100%')
                      .objectFit(ImageFit.Auto)
                      .backgroundColor('#00ffffff')
                      .onError(() => {
                        console.log(`第${index + 1}张图加载失败:`, url);
                      })
                      .onClick(() => {
                        this.promptAction?.showToast({
                          message: `查看第${index + 1}张图片`,
                          duration: 1500
                        });
                      });
                  },
                  (url: string, index: number) => `swiper_${index}`
                )
              }
              .itemSpace(30)
              .width('100%')
              .indicator(this.imgUrls.length > 1)
              .curve(Curve.EaseInOut)
              .margin({ bottom: 10 })

              // 文本内容
              Text(this.message)
                .fontSize(15)
                .margin({ left: 10 })
                .lineHeight(35)
                .textAlign(TextAlign.Start)
                .width('95%')

            }.width('100%')
          }

          // 评论列表标题
          ListItem() {
            Divider().width('100%').height(10).color('#00ffffff')
          }
          .margin({ top: 10 })
          .width('100%')

          ListItem() {
            Row() {
              Text(`共 ${this.commentCount} 条回复`)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .margin({ left: 10 })
            }
            .width('100%')
            .height(50)
            .backgroundColor('#F8F8F8')
            .alignItems(VerticalAlign.Center)
          }

          // 评论内容列表
          ForEach(this.commentList, (comment: CommentData) => {
            ListItem() {
              this.buildCommentItem(comment)
            }
            .width('100%')
            .backgroundColor(Color.White)
            .borderRadius(8)
            .margin({ top: 5, bottom: 5 })
            .padding({ right: 5 })
          })

          // 空状态提示
          if (this.commentList.length === 0) {
            ListItem() {
              Text('暂无评论，快来抢沙发吧~')
                .fontSize(14)
                .fontColor('#999999')
                .width('100%')
                .textAlign(TextAlign.Center)
                .margin({ top: 30, bottom: 30 })
            }
          }

          // 底部占位
          ListItem() { }
          .height(80)
        }
        .height('85%')
        .width('100%')
      }
      .onRefreshing(async () => {
        try {
          this.refreshing = true;
          if (this.newsid) {
            await this.fetchComments(this.newsid);
            this.promptAction?.showToast({ message: '评论刷新成功' });
          } else {
            this.promptAction?.showToast({ message: '新闻ID为空，无法刷新' });
          }
        } catch (error) {
          console.error('刷新评论失败:', error);
          this.promptAction?.showToast({ message: '评论刷新失败，请重试' });
        } finally {
          this.refreshing = false;
        }
      })

      // 底部操作栏
      Row() {
        TextArea({ text: this.pinglunneir, placeholder: '写评论...' })
          .margin({ left: 10, right: 10 })
          .backgroundColor('#F3F3F7')
          .width('70%')
          .borderRadius(5)
          .padding({ left: 15 })
          .onChange((value) => {
            this.pinglunneir = value;
          })
          .enabled(!this.isLoading)

        Button(this.isLoading ? '发送中...' : '发送')
          .height(40)
          .width(80)
          .borderRadius(5)
          .backgroundColor(this.isLoading ? '#CCCCCC' : '#007DFF')
          .enabled(!this.isLoading)
          .onClick(() => {
            this.sendComment();
          })
      }
      .shadow({ color: 'rgba(0, 0, 0, 0.12)', radius: 30, offsetX: 0, offsetY: -20 })
      .height(60)
      .width('100%')
      .alignRules({
        bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
        middle: { anchor: '__container__', align: HorizontalAlign.Center }
      });
    }
    .height('100%')
    .width('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM]);
  }
}