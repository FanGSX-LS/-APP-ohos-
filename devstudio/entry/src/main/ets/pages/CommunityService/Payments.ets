import { promptAction, router } from '@kit.ArkUI';

// 定义缴费类型接口
interface PaymentType {
  icon: string;
  name: string;
  key: string;
}

@Entry
@Component
struct Shjf {
  // ==================== 配色体系（蓝色主题 + 黑灰色文字） ====================
  private readonly COLOR_PAGE_BG: string = '#f8fafc';
  private readonly COLOR_CARD_BG: string = '#ffffff';
  private readonly COLOR_PRIMARY: string = '#007DFF';           // 主色：蓝色
  private readonly COLOR_PRIMARY_LIGHT: string = '#3399FF';     // 浅蓝
  private readonly COLOR_PRIMARY_DARK: string = '#0059D2';      // 深蓝

  // 修改：黑灰色文字体系
  private readonly COLOR_TEXT_PRIMARY: string = '#333333';      // 主要文字：黑灰
  private readonly COLOR_TEXT_SECONDARY: string = '#666666';    // 次要文字：中灰
  private readonly COLOR_TEXT_PLACEHOLDER: string = '#999999';  // 占位文字：浅灰

  private readonly COLOR_ERROR: string = '#ef4444';
  private readonly COLOR_SUCCESS: string = '#10b981';
  private readonly COLOR_BORDER: string = '#e2e8f0';
  private readonly COLOR_BORDER_FOCUS: string = '#007DFF';      // 聚焦蓝

  // ==================== 尺寸常量 ====================
  private readonly SPACING_XS: number = 6;
  private readonly SPACING_SM: number = 12;
  private readonly SPACING_MD: number = 16;
  private readonly SPACING_LG: number = 24;
  private readonly SPACING_XL: number = 32;

  private readonly RADIUS_CARD: number = 16;
  private readonly RADIUS_BUTTON: number = 12;
  private readonly RADIUS_INPUT: number = 8;

  private readonly FONT_SIZE_TITLE: number = 20;
  private readonly FONT_SIZE_SUBTITLE: number = 16;
  private readonly FONT_SIZE_CONTENT: number = 15;
  private readonly FONT_SIZE_LABEL: number = 14;
  private readonly FONT_SIZE_BUTTON: number = 16;

  private readonly HEIGHT_NAV: number = 64;
  private readonly HEIGHT_GRID_ITEM: number = 110;
  private readonly SIZE_ICON: number = 56;
  private readonly HEIGHT_BUTTON: number = 52;

  // ==================== 状态管理 ====================
  @State paymentTypes: Array<PaymentType> = [
    { icon: 'water', name: '水费', key: 'water' },
    { icon: 'electric', name: '电费', key: 'electric' },
    { icon: 'gas', name: '燃气费', key: 'gas' },
    { icon: 'property', name: '物业费', key: 'property' },
    { icon: 'broadband', name: '宽带费', key: 'broadband' },
    { icon: 'other', name: '其他费用', key: 'other' }
  ];

  @State selectedType: string = '';
  @State accountNumber: string = '';
  @State amount: string = '';
  @State errorMessage: string = '';
  @State isAccountFocused: boolean = false;
  @State isAmountFocused: boolean = false;

  build() {
    Column() {
      // ==================== 顶部导航 ====================
      Row() {
        Row() {
          Image($r('app.media.back'))
            .width(20)
            .height(20)
            .fillColor('#ff000000')
            .margin({ left: 8 });
        }
        .width(40)
        .height(40)
        .borderRadius(20)
        .justifyContent(FlexAlign.Center)
        .onClick(() => router.back())
        .shadow({ radius: 8, color: '#007DFF33', offsetX: 0, offsetY: 2 });

        Text('生活缴费')
          .fontSize(this.FONT_SIZE_TITLE)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.COLOR_TEXT_PRIMARY)  // 使用黑灰色
          .margin({ left: this.SPACING_SM });
      }
      .width('100%')
      .height(this.HEIGHT_NAV)
      .padding({ left: this.SPACING_MD, right: this.SPACING_MD })
      .backgroundColor('#ffffff')
      .shadow({ radius: 12, color: '#00000008', offsetX: 0, offsetY: 4 });

      // ==================== 主内容区 ====================
      Scroll() {
        Column({ space: this.SPACING_LG }) {

          // 1. 状态提示区
          if (!this.selectedType) {
            this.buildEmptyState();
          } else {
            this.buildSelectedHeader();
          }

          // 2. 缴费类型网格
          this.buildPaymentGrid();

          // 3. 表单输入区
          if (this.selectedType) {
            this.buildInputForm();
          }

          // 4. 空状态占位
          if (!this.selectedType) {
            this.buildPlaceholder();
          }
        }
        .padding(this.SPACING_LG)
      }
      .flexGrow(1)
      .backgroundColor(this.COLOR_PAGE_BG);

      // ==================== 底部按钮 ====================
      if (this.selectedType) {
        this.buildActionButton();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.COLOR_PAGE_BG);
  }

  // ==================== UI组件方法 ====================

  @Builder
  buildEmptyState() {
    Column({ space: this.SPACING_XS }) {
      Text('请选择缴费类型')
        .fontSize(this.FONT_SIZE_SUBTITLE)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLOR_TEXT_PRIMARY);  // 黑灰色

      Text('点击下方卡片开始缴费')
        .fontSize(this.FONT_SIZE_LABEL)
        .fontColor(this.COLOR_TEXT_SECONDARY);  // 中灰
    }
    .padding({ top: this.SPACING_MD, bottom: this.SPACING_SM })
    .alignItems(HorizontalAlign.Center)
    .width('100%');
  }

  @Builder
  buildSelectedHeader() {
    Row() {
      Circle()
        .width(8)
        .height(8)
        .fill(this.COLOR_SUCCESS)
        .margin({ right: this.SPACING_XS });

      Text(`已选择：${this.getSelectedTypeName()}`)
        .fontSize(this.FONT_SIZE_SUBTITLE)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLOR_TEXT_PRIMARY);  // 黑灰色

      Text('切换')
        .fontSize(this.FONT_SIZE_LABEL)
        .fontColor(this.COLOR_PRIMARY)
        .margin({ left: 'auto' })
        .padding({ left: this.SPACING_SM, right: this.SPACING_SM })
        .borderRadius(this.RADIUS_INPUT)
        .backgroundColor('#007DFF11')
        .onClick(() => {
          this.selectedType = '';
          this.accountNumber = '';
          this.amount = '';
          this.errorMessage = '';
        });
    }
    .width('100%')
    .padding({ left: this.SPACING_MD, right: this.SPACING_MD, top: this.SPACING_SM, bottom: this.SPACING_SM })
    .backgroundColor('#ffffff')
    .borderRadius(this.RADIUS_CARD)
    .shadow({ radius: 8, color: '#00000006', offsetX: 0, offsetY: 2 });
  }

  @Builder
  buildPaymentGrid() {
    Column({ space: this.SPACING_SM }) {
      Text("缴费类型")
        .fontSize(this.FONT_SIZE_SUBTITLE)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLOR_TEXT_PRIMARY)  // 黑灰色
        .alignSelf(ItemAlign.Start)
        .padding({ left: this.SPACING_XS });

      Grid() {
        ForEach(this.paymentTypes, (item: PaymentType) => {
          GridItem() {
            Column({ space: this.SPACING_XS }) {
              Stack() {
                Circle()
                  .width(this.SIZE_ICON)
                  .height(this.SIZE_ICON)
                  .fill(this.selectedType === item.key ? this.COLOR_PRIMARY : '#f1f5f9')
                  .shadow({
                    radius: this.selectedType === item.key ? 12 : 8,
                    color: this.selectedType === item.key ? '#007DFF44' : '#0000000a',
                    offsetX: 0,
                    offsetY: this.selectedType === item.key ? 4 : 2
                  });

                Text(item.name.charAt(0))
                  .fontSize(24)
                  .fontColor(this.selectedType === item.key ? '#FFFFFF':'#ff6d6d6d')
                  .fontWeight(FontWeight.Bold)
                  .opacity(this.selectedType === item.key ? 1 : 0.6);
              }
              .width(this.SIZE_ICON)
              .height(this.SIZE_ICON)
              .scale({ x: this.selectedType === item.key ? 1.05 : 1, y: this.selectedType === item.key ? 1.05 : 1 });

              Text(item.name)
                .fontSize(this.FONT_SIZE_CONTENT)
                .fontColor(this.selectedType === item.key ? this.COLOR_PRIMARY : this.COLOR_TEXT_PRIMARY)  // 未选中：黑灰色
                .fontWeight(this.selectedType === item.key ? FontWeight.Bold : FontWeight.Medium);
            }
            .width('100%')
            .height(this.HEIGHT_GRID_ITEM)
            .justifyContent(FlexAlign.Center)
            .borderRadius(this.RADIUS_CARD)
            .backgroundColor('#ffffff')
            .padding(this.SPACING_SM)
            .border({
              width: this.selectedType === item.key ? 2 : 1,
              color: this.selectedType === item.key ? this.COLOR_PRIMARY : this.COLOR_BORDER,
              radius: this.RADIUS_CARD
            })
            .shadow({
              radius: this.selectedType === item.key ? 12 : 8,
              color: this.selectedType === item.key ? '#007DFF22' : '#00000008',
              offsetX: 0,
              offsetY: this.selectedType === item.key ? 6 : 3
            })
            .onClick(() => {
              this.selectedType = item.key;
              this.accountNumber = '';
              this.amount = '';
              this.errorMessage = '';
            });
          }
        });
      }
      .columnsTemplate('1fr 1fr 1fr')
      .columnsGap(this.SPACING_SM)
      .rowsGap(this.SPACING_SM)
      .padding({ left: this.SPACING_XS, right: this.SPACING_XS })
      .width('100%');
    }
    .padding({
      top: this.selectedType ? this.SPACING_SM : 0,
      bottom: this.SPACING_SM
    });
  }

  @Builder
  buildInputForm() {
    Column({ space: this.SPACING_LG }) {
      this.buildInputItem(
        `${this.getSelectedTypeName()}户号`,
        `请输入${this.getSelectedTypeName()}户号`,
        this.accountNumber,
        (value: string) => { this.accountNumber = value; this.validateForm(); },
        false,
        'account'
      );

      this.buildInputItem(
        '缴费金额',
        '请输入金额（元）',
        this.amount,
        (value: string) => { this.amount = value; this.validateForm(); },
        true,
        'amount'
      );

      if (this.errorMessage) {
        Row() {
          Text('!')
            .width(16)
            .height(16)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
            .backgroundColor(this.COLOR_ERROR)
            .borderRadius(8)
            .textAlign(TextAlign.Center)
            .margin({ right: this.SPACING_XS });

          Text(this.errorMessage)
            .fontSize(this.FONT_SIZE_LABEL)
            .fontColor(this.COLOR_ERROR)
            .margin({ left: this.SPACING_XS });
        }
        .padding({ left: this.SPACING_SM, top: this.SPACING_XS, bottom: this.SPACING_XS })
        .backgroundColor('#fee2e2')
        .borderRadius(this.RADIUS_INPUT)
        .width('100%');
      }
    }
    .padding({
      left: this.SPACING_MD,
      right: this.SPACING_MD,
      top: this.SPACING_SM,
      bottom: this.SPACING_SM
    })
    .backgroundColor('#ffffff')
    .borderRadius(this.RADIUS_CARD)
    .shadow({ radius: 10, color: '#00000008', offsetX: 0, offsetY: 3 });
  }

  @Builder
  buildInputItem(
    label: string,
    placeholder: string,
    value: string,
    onChange: (value: string) => void,
    isNumber: boolean,
    field: 'account' | 'amount'
  ) {
    Column({ space: this.SPACING_XS }) {
      Text(label)
        .fontSize(this.FONT_SIZE_LABEL)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLOR_TEXT_PRIMARY)  // 黑灰色
        .alignSelf(ItemAlign.Start);

      TextInput({
        placeholder: placeholder,
        text: value
      })
        .fontSize(this.FONT_SIZE_CONTENT)
        .fontColor(this.COLOR_TEXT_PRIMARY)  // 黑灰色
        .placeholderColor(this.COLOR_TEXT_PLACEHOLDER)
        .backgroundColor('#ffffff')
        .borderWidth(1.5)
        .borderColor(field === 'account' ?
          (this.isAccountFocused ? this.COLOR_BORDER_FOCUS : this.COLOR_BORDER) :
          (this.isAmountFocused ? this.COLOR_BORDER_FOCUS : this.COLOR_BORDER))
        .borderRadius(this.RADIUS_INPUT)
        .padding({ left: this.SPACING_SM, right: this.SPACING_SM, top: 10, bottom: 10 })
        .width('100%')
        .type(isNumber ? InputType.Number : InputType.Normal)
        .onChange(onChange)
        .onFocus(() => {
          if (field === 'account') this.isAccountFocused = true;
          if (field === 'amount') this.isAmountFocused = true;
        })
        .onBlur(() => {
          if (field === 'account') this.isAccountFocused = false;
          if (field === 'amount') this.isAmountFocused = false;
        });
    };
  }

  @Builder
  buildPlaceholder() {
    Column({ space: this.SPACING_SM }) {
      Text('📋')
        .width(80)
        .height(80)
        .fontSize(40)
        .textAlign(TextAlign.Center)
        .fontColor(this.COLOR_TEXT_PLACEHOLDER)
        .opacity(0.3);

      Text('选择缴费类型后，填写信息即可快速缴费')
        .fontSize(this.FONT_SIZE_LABEL)
        .fontColor(this.COLOR_TEXT_SECONDARY)  // 中灰
        .textAlign(TextAlign.Center)
        .padding({ left: this.SPACING_XL, right: this.SPACING_XL });
    }
    .padding({ top: this.SPACING_XL, bottom: this.SPACING_XL })
    .width('100%')
    .alignItems(HorizontalAlign.Center);
  }

  @Builder
  buildActionButton() {
    Column() {
      Divider().color(this.COLOR_BORDER).width('100%').margin({ bottom: this.SPACING_SM });

      Button('确认缴费')
        .fontSize(this.FONT_SIZE_BUTTON)
        .fontWeight(FontWeight.Bold)
        .fontColor('#ffffff')
        .backgroundColor(this.COLOR_PRIMARY)
        .borderRadius(this.RADIUS_BUTTON)
        .width('90%')
        .height(this.HEIGHT_BUTTON)
        .margin({ bottom: this.SPACING_LG })
        .enabled(this.isButtonEnabled())
        .stateEffect(true)
        .onClick(() => {
          // 表单验证
          if (!this.validateForm()) {
            return;
          }

          // 直接执行业务逻辑（无网络请求）
          console.log('缴费提交：', {
            type: this.selectedType,
            typeName: this.getSelectedTypeName(),
            account: this.accountNumber,
            amount: Number(this.amount)
          });

          // 使用 showToast
          promptAction.showToast({
            message: '缴费成功！',
            duration: 2000,
            bottom: 100
          });

          // 重置表单
          this.selectedType = '';
          this.accountNumber = '';
          this.amount = '';
          this.errorMessage = '';
        });
    }
    .width('100%')
    .backgroundColor('#ffffff')
    .shadow({ radius: 20, color: '#00000015', offsetX: 0, offsetY: -4 });
  }

  // ==================== 业务逻辑方法 ====================

  private getSelectedTypeName(): string {
    const type = this.paymentTypes.find(item => item.key === this.selectedType);
    return type ? type.name : '';
  }

  private isButtonEnabled(): boolean {
    return this.accountNumber.trim().length > 0 &&
      this.amount.trim().length > 0 &&
      Number(this.amount) > 0;
  }

  private validateForm(): boolean {
    this.errorMessage = '';

    if (!this.accountNumber.trim()) {
      this.errorMessage = '请输入户号';
      return false;
    }

    const amountNum = Number(this.amount);
    if (!this.amount.trim() || isNaN(amountNum) || amountNum <= 0) {
      this.errorMessage = '请输入有效的缴费金额';
      return false;
    }

    if (amountNum > 100000) {
      this.errorMessage = '单笔金额不能超过10万元';
      return false;
    }

    return true;
  }
}
