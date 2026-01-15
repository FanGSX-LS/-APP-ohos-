import { prompt, router } from '@kit.ArkUI';

interface GeneratedObjectLiteralInterface_1 {
  type: string;
  description: string;
  contact: string;
  images: string[];
  submitTime: string;
}

@Entry
@Component
struct RepairPage {
  // 定义页面状态变量
  @State repairType: string = ''; // 报修类型
  @State description: string = ''; // 问题描述
  @State contact: string = ''; // 联系方式
  @State selectedImages: Array<string> = []; // 上传的图片列表
  @State isSubmitDisabled: boolean = true; // 提交按钮是否禁用

  // 报修类型选项
  private repairTypes: Array<string> = [
    '水电故障',
    '家电维修',
    '家具损坏',
    '墙面地面',
    '门窗问题',
    '其他问题'
  ];

  build() {
    // 页面主容器：设置minHeight确保占满屏幕，通过布局权重分配空间
    Column() {
      // 1. 标题栏
      Row() {
        Image($r('app.media.back'))
          .width('8%')
          .margin({ left: 16, right: 8 })
          .onClick(() => router.back())
          .backgroundColor('transparent');

        Text('报修申请')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#23262F');
      }
      .backgroundColor('#FFFFFF')
      .justifyContent(FlexAlign.Start)
      .width('100%')
      .height(56)
      .shadow({ color: 'rgba(0, 0, 0, 0.04)', radius: 16, offsetX: 0, offsetY: 5 });


      // 2. 表单区域（可滚动）：调整权重，预留按钮空间
      Scroll() {
        Column({ space: 16 }) {
          // 报修类型选择
          this.buildRepairTypeSection()

          // 问题描述输入框
          this.buildDescriptionSection()

          // 联系方式输入框
          this.buildContactSection()

          // 图片上传区域
          this.buildImageUploadSection()
        }
        .width('100%')
        .padding(16)
      }
      .layoutWeight(1) // 改用layoutWeight分配剩余空间，兼容API 5.1.1
      .width('100%')

      // 3. 提交按钮：调整布局，确保显示
      Button('提交报修申请')
        .width('90%')
        .height(48)
        .margin({ top: 16, bottom: 20 }) // 增加top margin，调整bottom margin
        .backgroundColor(this.isSubmitDisabled ? '#CCCCCC' : '#007DFF')
        .fontColor('#FFFFFF')
        .borderRadius(24)
        .zIndex(99) // 提高层级，防止被遮挡
        .onClick(() => {
          // 禁用状态下不执行提交逻辑
          if (!this.isSubmitDisabled) {
            this.submitRepair()
          }
        })
    }
    .width('100%')
    .height('100%') // 确保主容器占满屏幕高度
    .backgroundColor('#F5F5F5')
    .onAppear(() => {
      // 页面加载时检查表单状态
      this.checkFormValidity()
    })
  }

  /**
   * 构建报修类型选择区域（适配API 5.1.1：Flex移除spacing，子组件加margin）
   */
  @Builder
  buildRepairTypeSection() {
    Column({ space: 8 }) {
      Text('报修类型 *')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      // 适配API 5.1.1：Flex仅保留wrap属性，间距通过子组件margin实现
      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.repairTypes, (type: string) => {
          Button(type)
            .width(100)
            .height(36)
            .margin({ right: 12, bottom: 12 }) // 替代spacing的间距效果
            .backgroundColor(this.repairType === type ? '#007DFF' : '#FFFFFF')
            .fontColor(this.repairType === type ? '#FFFFFF' : '#333333')
            .borderRadius(18)
            .border({ width: 1, color: this.repairType === type ? '#007DFF' : '#E5E5E5' })
            .onClick(() => {
              this.repairType = type
              this.checkFormValidity()
            })
        })
      }
    }
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }

  /**
   * 构建问题描述输入区域
   */
  @Builder
  buildDescriptionSection() {
    Column({ space: 8 }) {
      Text('问题描述 *')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      TextArea({ placeholder: '请详细描述需要报修的问题...', text: this.description })
        .width('100%')
        .height(120)
        .padding(12)
        .backgroundColor('#FFFFFF')
        .border({ width: 1, color: '#E5E5E5' })
        .borderRadius(8)
        .onChange((value: string) => {
          this.description = value
          this.checkFormValidity()
        })
    }
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }

  /**
   * 构建联系方式输入区域
   */
  @Builder
  buildContactSection() {
    Column({ space: 8 }) {
      Text('联系方式 *')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      TextInput({ placeholder: '请输入您的手机号码', text: this.contact })
        .width('100%')
        .height(48)
        .padding({ left: 12, right: 12 })
        .backgroundColor('#FFFFFF')
        .border({ width: 1, color: '#E5E5E5' })
        .borderRadius(8)
        .type(InputType.Number)
        .maxLength(11)
        .onChange((value: string) => {
          this.contact = value
          this.checkFormValidity()
        })
    }
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }

  /**
   * 构建图片上传区域（适配API 5.1.1：Flex移除spacing，子组件加margin）
   */
  @Builder
  buildImageUploadSection() {
    Column({ space: 8 }) {
      Text('上传现场照片（可选）')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      // 适配API 5.1.1：Flex仅保留wrap属性，间距通过子组件margin实现
      Flex({ wrap: FlexWrap.Wrap }) {
        // 已选择的图片
        ForEach(this.selectedImages, (image: string) => {
          Stack({ alignContent: Alignment.TopEnd }) {
            Image(image)
              .width(80)
              .height(80)
              .objectFit(ImageFit.Cover)
              .borderRadius(8)

            // 删除按钮
            Button() {
              Image($r('app.media.delete'))
                .width(16)
                .height(16)
                .fillColor('#fffcfcfc')
            }
            .width(24)
            .height(24)
            .backgroundColor('#ffd22719')
            .borderRadius(12)
            .onClick(() => {
              this.selectedImages = this.selectedImages.filter(item => item !== image)
            })
          }
          .margin({ right: 12, bottom: 12 }) // 替代spacing的间距效果
        })

        // 添加上传按钮
        if (this.selectedImages.length < 5) {
          Button() {
            Column({ space: 4 }) {
              Image($r('app.media.carmen'))
                .width(24)
                .height(24)
                .fillColor('#999999')

              Text('添加照片')
                .fontSize(12)
                .fontColor('#999999')
            }
          }
          .width(80)
          .height(80)
          .margin({ right: 12, bottom: 12 }) // 替代spacing的间距效果
          .backgroundColor('#F5F5F5')
          .border({ width: 1, color: '#E5E5E5', style: BorderStyle.Dashed })
          .borderRadius(8)
          .onClick(() => {
            // 调用相册/相机选择图片（模拟）
            this.selectedImages.push('')
          })
        }
      }
    }
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }

  /**
   * 检查表单有效性，控制提交按钮状态
   */
  checkFormValidity() {
    // 验证条件：报修类型不为空、描述不为空、联系方式为11位手机号
    const isPhoneValid = /^1[3-9]\d{9}$/.test(this.contact)
    this.isSubmitDisabled = !(this.repairType && this.description.trim() && isPhoneValid)
  }

  /**
   * 提交报修申请
   */
  submitRepair() {
    // 构建报修数据
    const repairData: GeneratedObjectLiteralInterface_1 = {
      type: this.repairType,
      description: this.description,
      contact: this.contact,
      images: this.selectedImages,
      submitTime: new Date().toLocaleString()
    }

    // 模拟提交请求
    console.log('提交报修数据：', JSON.stringify(repairData))

    // 提交成功提示（API 5.1.1 兼容写法）
    prompt.showToast({
      message: '报修申请提交成功！',
      duration: 2000
    })

    // 重置表单
    this.resetForm()
  }

  /**
   * 重置表单数据
   */
  resetForm() {
    this.repairType = ''
    this.description = ''
    this.contact = ''
    this.selectedImages = []
    this.isSubmitDisabled = true
  }
}