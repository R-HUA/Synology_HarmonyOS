import { workbenchUsageLevel } from './WorkbenchPresentation';
import { serviceErrorKind } from './ServicePresentation';
import { LengthMetrics, ComponentAppear, ComponentDisappear } from '@kit.ArkUI';
import { HdsSnackBar, SnackBarOperationType } from '@kit.UIDesignKit';

export class WorkbenchMetrics {
  static readonly pageMargin: number = 16;
  /** 半模态内容与标题栏共用的水平边距，保证标题左边缘与卡片左边缘对齐。 */
  static readonly sheetMargin: number = 24;
  /** 系统为半模态自定义标题栏（title 传 CustomBuilder）预留的左右内衬。实测 16vp。 */
  static readonly sheetTitleInset: number = 16;
  /** HDS 半模态标题栏高度（实测 63.7vp），内容区按它再加常规上边距让位。 */
  static readonly sheetTitleBarHeight: number = 64;
  static readonly sectionGap: number = 12;
  static readonly itemGap: number = 12;
  static readonly cardRadius: number = 16;
  /** 列表入口统一尾部箭头，避免各页面独立调整后产生差异。 */
  static readonly rowArrowSize: number = 18;
  static readonly rowArrowOpacity: number = 0.8;
  static readonly innerRadius: number = 12;
  static readonly touchSize: number = 48;
  static readonly rowMinHeight: number = 64;
  static readonly chipHeight: number = 40;
  /** 信息行行高（左标签 + 右取值），与官方设置列表的单行条目一致。 */
  static readonly infoRowHeight: number = 48;
  /** 信息卡片的上下内边距，避免首末行紧贴卡片边缘。 */
  static readonly infoCardPadding: number = 8;
}

/** 统一图标容器：固定尺寸 + 居中，避免图标在底板中偏移。 */
@ComponentV2
export struct WorkbenchIconTile {
  @Param icon: Resource = $r('sys.symbol.folder');
  @Param iconSize: number = 22;
  @Param tileSize: number = 40;
  @Param iconColor: ResourceColor = $r('sys.color.icon_emphasize');
  @Param tileRadius: number = 12;
  @Param tileColor: ResourceColor = $r('app.color.workbench_subtle');

  build() {
    Stack({ alignContent: Alignment.Center }) {
      SymbolGlyph(this.icon).fontSize(this.iconSize).fontColor([this.iconColor])
    }
    .width(this.tileSize).height(this.tileSize)
    .borderRadius(this.tileRadius).backgroundColor(this.tileColor)
  }
}

@ComponentV2
export struct WorkbenchSectionTitle {
  @Param title: string = '';
  @Param subtitle: string = '';
  @Param trailing: ResourceStr = '';

  build() {
    Column({ space: 2 }) {
      Row() {
        Text(this.title).fontSize(16).fontWeight(FontWeight.Medium).fontColor($r('sys.color.font_primary')).layoutWeight(1)
        if (this.trailing !== '') { Text(this.trailing).fontSize(12).fontColor($r('sys.color.font_secondary')) }
      }.width('100%')
      if (this.subtitle.length > 0) {
        Text(this.subtitle).fontSize(12).fontColor($r('sys.color.font_secondary'))
      }
    }.width('100%').alignItems(HorizontalAlign.Start)
  }
}

/** 统一空状态组件：柔和图标底板 + 居中说明 + 可选主次胶囊操作按钮。 */
@ComponentV2
export struct WorkbenchEmptyState {
  @Param icon: Resource = $r('sys.symbol.folder');
  @Param title: ResourceStr = '';
  @Param description: ResourceStr = '';
  @Param actionLabel: ResourceStr = '';
  @Param actionAvailable: boolean = true;
  @Param secondaryLabel: ResourceStr = '';
  @Param secondaryAvailable: boolean = true;
  @Event onAction: () => void = (): void => {};
  @Event onSecondaryAction: () => void = (): void => {};

  build() {
    Column({ space: 12 }) {
      WorkbenchIconTile({ icon: this.icon, iconSize: 28, tileSize: 60, tileRadius: 18,
        iconColor: $r('sys.color.icon_secondary'), tileColor: $r('app.color.workbench_subtle') })
      Column({ space: 4 }) {
        Text(this.title).fontSize(16).fontWeight(FontWeight.Medium)
          .fontColor($r('sys.color.font_primary')).textAlign(TextAlign.Center)
        if (this.description !== '') {
          Text(this.description).fontSize(14).fontColor($r('sys.color.font_secondary'))
            .textAlign(TextAlign.Center).constraintSize({ maxWidth: 280 })
        }
      }.alignItems(HorizontalAlign.Center)
      if (this.actionLabel !== '' || this.secondaryLabel !== '') {
        Flex({ space: { main: LengthMetrics.vp(12), cross: LengthMetrics.vp(8) }, wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center }) {
          if (this.actionLabel !== '') {
            Button(this.actionLabel).type(ButtonType.Capsule)
              .buttonStyle(ButtonStyleMode.EMPHASIZED)
              .constraintSize({ minHeight: WorkbenchMetrics.touchSize }).fontSize(14)
              .padding({ left: 16, right: 16 })
              .enabled(this.actionAvailable).onClick(this.onAction)
          }
          if (this.secondaryLabel !== '') {
            Button(this.secondaryLabel).type(ButtonType.Capsule).buttonStyle(ButtonStyleMode.NORMAL)
              .constraintSize({ minHeight: WorkbenchMetrics.touchSize }).fontSize(14)
              .padding({ left: 16, right: 16 })
              .enabled(this.secondaryAvailable).onClick(this.onSecondaryAction)
          }
        }.margin({ top: 4 }).width('100%')
      }
    }.width('100%').padding({ top: 40, bottom: 40, left: 24, right: 24 })
      .alignItems(HorizontalAlign.Center)
  }
}

/** 首次读取没有旧内容时使用静态骨架，避免闪动和无意义动画。 */
@Builder
export function WorkbenchSkeleton() {
    Column({ space: 12 }) {
      ForEach([0, 1, 2, 3], (index: number): void => {
        Row({ space: 12 }) {
          Column().width(40).height(40).borderRadius(12).backgroundColor($r('app.color.workbench_subtle'))
          Column({ space: 8 }) {
            Column().width('60%').height(16).borderRadius(4).backgroundColor($r('app.color.workbench_subtle'))
            Column().width('35%').height(12).borderRadius(4).backgroundColor($r('app.color.workbench_subtle'))
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
        }.width('100%').padding(16).backgroundColor($r('app.color.workbench_surface')).borderRadius(16)
      }, (index: number): string => index.toString())
    }.width('100%').accessibilityText($r('app.string.service_loading')).accessibilityLevel('yes')
}

/** 空白页与局部失败共用同一操作槽位，不将协议诊断直接作为产品文案。 */
@ComponentV2
export struct WorkbenchServiceError {
  @Param message: string = '';
  @Param title: ResourceStr = '';
  @Param available: boolean = true;
  @Param retainedContent: boolean = false;
  @Param retryable: boolean = true;
  @Param managementAvailable: boolean = true;
  @Event onRetry: () => void = (): void => {};
  @Event onManagement: () => void = (): void => {};
  private feedback: HdsSnackBar | undefined = undefined;

  @ComponentAppear
  onFeedbackAppear(): void { this.showFeedback(); }

  @ComponentDisappear
  onFeedbackDisappear(): void { this.feedback?.dismiss(); this.feedback = undefined; }

  @Monitor('message')
  private showFeedback(): void {
    if (!this.retainedContent || this.message.length === 0) { return; }
    this.feedback?.dismiss();
    this.feedback = new HdsSnackBar(this.getUIContext());
    this.feedback.show({}, { content: $r('app.string.service_refresh_failed') }, {
      operationType: SnackBarOperationType.TEXT_ONLY, content: $r('app.string.task_retry'), onContentClick: this.onRetry
    });
  }

  private description(): Resource {
    switch (serviceErrorKind(this.message)) {
      case 'permission': return $r('app.string.service_error_permission');
      case 'session': return $r('app.string.service_error_session');
      case 'network': return $r('app.string.service_error_network');
      case 'protocol': return $r('app.string.service_error_protocol');
      default: return $r('app.string.service_error_unavailable');
    }
  }

  build() {
    if (!this.retainedContent) {
    WorkbenchEmptyState({ icon: $r('sys.symbol.exclamationmark_circle'), title: this.title, description: this.description(),
      actionLabel: this.retryable ? $r('app.string.task_retry') : '', actionAvailable: this.available, onAction: this.onRetry,
      secondaryLabel: this.managementAvailable ? $r('app.string.package_open_management') : '', onSecondaryAction: this.onManagement })
    }
  }
}

@ComponentV2
export struct WorkbenchInfoRow {
  @Param label: ResourceStr = '';
  @Param value: ResourceStr = '';
  @Param labelWidth: number | undefined = undefined;
  @Param valueAlign: TextAlign = TextAlign.End;
  @Param minHeight: number = WorkbenchMetrics.infoRowHeight;
  /** 取值默认可长按复制；放进「整卡可点」的卡片时要关掉，否则这份文本会吞掉点击、卡片点不开。 */
  @Param copyable: boolean = true;

  build() {
    // 用 Row + layoutWeight 取代带换行的 Flex：FlexWrap.Wrap 下单行内容会贴行首（顶部），
    // 中文看起来“靠上”且行间留白不均；Row 的 VerticalAlign.Center 才能保证文字垂直居中。
    Row() {
      Text(this.label).fontSize(14).fontColor($r('sys.color.font_secondary'))
        .width(this.labelWidth).margin({ right: 16 }).flexShrink(0)
      Text(this.value).fontSize(16).fontColor($r('sys.color.font_primary')).textAlign(this.valueAlign)
        .wordBreak(this.labelWidth === undefined ? WordBreak.NORMAL : WordBreak.BREAK_ALL)
        .layoutWeight(1).copyOption(this.copyable ? CopyOptions.InApp : CopyOptions.None)
    }.width('100%').constraintSize({ minHeight: this.minHeight })
      .alignItems(VerticalAlign.Center)
  }
}

@ComponentV2
export struct WorkbenchNotice {
  @Param text: string = '';
  @Param warning: boolean = false;
  @Param retryable: boolean = false;
  @Event onRetry: () => void = (): void => {};
  @Local private expanded: boolean = false;
  @Local private dismissed: boolean = false;

  @Monitor('text')
  private resetNotice(): void { this.expanded = false; this.dismissed = false; }

  build() {
    if (this.text.length > 0 && !this.dismissed) {
      Column({ space: 4 }) {
        Row({ space: 8 }) {
          if (this.warning) {
            SymbolGlyph($r('sys.symbol.exclamationmark_circle')).fontSize(20)
              .fontColor([$r('app.color.workbench_danger')]).accessibilityLevel('no')
          }
          Text(this.expanded || !this.warning ? this.text : this.text.split(/[。；\n]/)[0])
            .fontSize(14).fontColor(this.warning ? $r('app.color.workbench_danger') : $r('sys.color.font_secondary'))
            .layoutWeight(1).maxLines(this.expanded ? 30 : 2).textOverflow({ overflow: TextOverflow.Ellipsis })
        }.width('100%')
        if (this.warning) {
          Row() {
            Button(this.expanded ? $r('app.string.notice_collapse') : $r('app.string.notice_details'))
              .buttonStyle(ButtonStyleMode.TEXTUAL).constraintSize({ minHeight: 48 })
              .onClick((): void => { this.expanded = !this.expanded; })
            if (this.retryable) {
              Button($r('app.string.task_retry')).buttonStyle(ButtonStyleMode.TEXTUAL)
                .constraintSize({ minHeight: 48 }).onClick(this.onRetry)
            }
            Blank()
            Button($r('app.string.notice_dismiss')).buttonStyle(ButtonStyleMode.TEXTUAL)
              .constraintSize({ minHeight: 48 }).onClick((): void => { this.dismissed = true; })
          }.width('100%')
        }
      }.width('100%').padding(12).borderRadius(WorkbenchMetrics.innerRadius)
        .backgroundColor(this.warning ? $r('app.color.workbench_warning_surface') : $r('app.color.workbench_subtle'))
    }
  }
}

@ComponentV2
export struct WorkbenchChoice {
  @Param label: string = '';
  @Param selected: boolean = false;
  @Param available: boolean = true;
  @Event onSelect: () => void = (): void => {};

  build() {
    Button(this.label).type(ButtonType.Capsule).constraintSize({ minHeight: WorkbenchMetrics.chipHeight })
      .fontSize(14).fontWeight(this.selected ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(this.selected ? $r('sys.color.font_emphasize') : $r('sys.color.font_secondary'))
      .backgroundColor(this.selected ? $r('app.color.workbench_accent_surface') : $r('app.color.workbench_subtle'))
      .padding({ left: 14, right: 14, top: 6, bottom: 6 }).margin({ right: 8, bottom: 8 }).enabled(this.available).onClick(this.onSelect)
      .accessibilityText(this.label + (this.selected ? '，已选择' : ''))
  }
}

@ComponentV2
export struct WorkbenchActionRow {
  @Param label: string = '';
  @Param description: string = '';
  @Param value: string = '';
  @Param icon: Resource = $r('sys.symbol.folder');
  @Param available: boolean = true;
  @Param destructive: boolean = false;
  @Param showChevron: boolean = true;
  @Param compact: boolean = false;
  @Event onAction: () => void = (): void => {};

  build() {
    Button() {
      Row({ space: 12 }) {
        WorkbenchIconTile({ icon: this.icon, iconSize: this.compact ? 20 : 22, tileSize: this.compact ? 32 : 40,
          iconColor: this.destructive ? $r('app.color.workbench_danger') : $r('sys.color.icon_emphasize'),
          tileColor: $r('app.color.workbench_subtle') })
        Column({ space: 2 }) {
          Text(this.label).fontSize(16)
            .fontColor(this.destructive ? $r('app.color.workbench_danger') : $r('sys.color.font_primary'))
          if (this.description.length > 0) {
            Text(this.description).fontSize(14).fontColor($r('sys.color.font_secondary'))
              .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
          }
        }.layoutWeight(1).alignItems(HorizontalAlign.Start)
        if (this.value.length > 0) {
          Text(this.value).fontSize(14).fontColor($r('sys.color.font_secondary')).maxLines(1)
            .constraintSize({ maxWidth: '40%' }).textOverflow({ overflow: TextOverflow.Ellipsis }).flexShrink(1)
        }
        if (this.showChevron) {
          SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(WorkbenchMetrics.rowArrowSize)
            .fontColor([$r('sys.color.font_secondary')]).opacity(WorkbenchMetrics.rowArrowOpacity)
            .accessibilityLevel('no')
        }
      }.width('100%').padding({ left: 16, right: 16, top: this.compact ? 6 : 10, bottom: this.compact ? 6 : 10 })
    }.type(ButtonType.Normal).width('100%').constraintSize({ minHeight: this.compact ? WorkbenchMetrics.touchSize : WorkbenchMetrics.rowMinHeight })
      .backgroundColor(Color.Transparent).enabled(this.available).onClick(this.onAction)
      .accessibilityText(this.label + (this.description.length > 0 ? '，' + this.description : ''))
  }
}

/**
 * 文件/条目列表行：图标底板 + 主标题 + 副标题。
 * 作为 @ComponentV2 + @Param 实现，数据后到时能正常刷新（@Builder 按值传参不会刷新）。
 */
@ComponentV2
export struct WorkbenchEntryRow {
  @Param grid: boolean = false;
  @Param title: string = '';
  @Param subtitle: string = '';
  @Param gridMetadata: string = '';
  @Param selecting: boolean = false;
  @Param selected: boolean = false;
  @Param selectionAvailable: boolean = true;
  @Param icon: Resource = $r('sys.symbol.doc');
  @Param iconColor: ResourceColor = $r('sys.color.font_secondary');
  @Param available: boolean = true;
  @Param thumbnail: string = '';
  @Param transitionId: string = '';
  @Param menu: MenuElement[] = [];
  @Param menuAvailable: boolean = true;
  @Param actionLabel: string = '';
  @Param actionAvailable: boolean = true;
  /** 多选行让出复选框后缩小内边距，使文字与分隔线保持同一基准。 */
  @Param contentInset: number = 16;
  @Param showDivider: boolean = true;
  @Event onOpen: () => void = (): void => {};
  @Event onAction: () => void = (): void => {};
  @Local private pressed: boolean = false;
  @Local private thumbnailFailed: boolean = false;
  @Event onLongPress: () => void = (): void => {};
  @Event onSelect: () => void = (): void => {};

  @Monitor('thumbnail')
  private thumbnailChanged(): void { this.thumbnailFailed = false; }

  build() {
    if (this.grid) {
      Stack({ alignContent: Alignment.Top }) {
        Button() {
          Column({ space: 4 }) {
            Stack() {
              if (this.thumbnail.length > 0 && !this.thumbnailFailed) {
                Image(this.thumbnail).width('100%').aspectRatio(1).objectFit(ImageFit.Cover).borderRadius(8)
                  .geometryTransition(this.transitionId)
                  .onError((): void => { this.thumbnailFailed = true; })
              } else {
                SymbolGlyph(this.icon).fontSize('48vp').fontColor([this.iconColor]).accessibilityLevel('no')
              }
            }.width('100%').constraintSize({ maxWidth: 64 }).height(64).margin({ bottom: 4 })
            Text(this.title).fontSize(14).fontColor($r('sys.color.font_primary')).maxLines(2)
              .lineHeight('18fp').constraintSize({ minHeight: '36fp' })
              .textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%').textAlign(TextAlign.Center)
            Text(this.gridMetadata).fontSize(12).lineHeight('14fp')
              .fontColor($r('sys.color.font_secondary')).maxLines(2).constraintSize({ minHeight: '14fp' })
              .textAlign(TextAlign.Center).width('100%').textOverflow({ overflow: TextOverflow.Ellipsis })
          }.width('100%').padding({ top: 8, bottom: 8 })
        }.type(ButtonType.Normal).padding(0).backgroundColor(Color.Transparent).width('100%')
          .enabled(this.available).onClick(this.onOpen).gesture(LongPressGesture().onAction(this.onLongPress))
          .accessibilityText(this.title)
        if (this.selecting) {
          Row() {
            // 勾选框放在缩略图右上角并留 4vp 间距，不压住图标主体。
            Stack({ alignContent: Alignment.TopEnd }) {
              Checkbox().select(this.selected).width(24).height(24).margin({ top: 4, right: 4 })
                .unselectedColor($r('sys.color.icon_secondary'))
                .responseRegion({ x: -12, y: -12, width: 48, height: 48 })
                .enabled(this.selectionAvailable).accessibilityText(this.title)
                .onChange((value: boolean): void => { if (value !== this.selected) { this.onSelect(); } })
            }.width('100%').constraintSize({ maxWidth: 64 }).height(64).hitTestBehavior(HitTestMode.Transparent)
          }.width('100%').margin({ top: 8 }).justifyContent(FlexAlign.Center).hitTestBehavior(HitTestMode.Transparent)
        }
      }.width('100%')
    } else {
    Column() {
      Row() {
        if (this.selecting) {
          Checkbox().select(this.selected).width(24).height(24).margin({ left: 16, right: 0 })
            .unselectedColor($r('sys.color.icon_secondary'))
            .responseRegion({ x: -12, y: -12, width: 48, height: 48 })
            .enabled(this.selectionAvailable).accessibilityText(this.title)
            .onChange((value: boolean): void => { if (value !== this.selected) { this.onSelect(); } })
        }
        Button() {
          Row({ space: 12 }) {
            if (this.thumbnail.length > 0 && !this.thumbnailFailed) {
              Image(this.thumbnail).width(40).height(40).objectFit(ImageFit.Cover).borderRadius(8)
                .geometryTransition(this.transitionId)
                .onError((): void => { this.thumbnailFailed = true; })
                .accessibilityLevel('no')
            } else {
              WorkbenchIconTile({ icon: this.icon, iconSize: 22, tileSize: 40, tileRadius: 12,
                iconColor: this.iconColor, tileColor: $r('app.color.workbench_subtle') })
            }
            Column({ space: 2 }) {
              Text(this.title).fontSize(16).fontWeight(FontWeight.Medium).maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis }).fontColor($r('sys.color.font_primary')).width('100%')
              Text(this.subtitle).fontSize(14).fontColor($r('sys.color.font_secondary'))
            }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          }.width('100%').padding({ left: this.contentInset, top: 10, bottom: 10, right: 16 })
        }.layoutWeight(1).constraintSize({ minHeight: WorkbenchMetrics.rowMinHeight })
          .type(ButtonType.Normal).padding(0).backgroundColor(Color.Transparent).stateEffect(false).enabled(this.available)
          .onClick(this.onOpen).accessibilityText(this.title)
          .gesture(LongPressGesture().onAction((): void => { this.onLongPress(); }))
        if (this.menu.length > 0) {
          Button() {
            SymbolGlyph($r('sys.symbol.ellipsis_circle')).fontSize(22)
              .fontColor([$r('sys.color.icon_secondary')]).accessibilityLevel('no')
          }.width(48).constraintSize({ minHeight: WorkbenchMetrics.touchSize }).type(ButtonType.Normal).padding(0)
            .margin({ right: 8 }).backgroundColor(Color.Transparent).stateEffect(false).enabled(this.menuAvailable)
            .bindMenu(this.menu).accessibilityText(this.title + '，操作菜单')
        }
        if (this.actionLabel.length > 0) {
          Button(this.actionLabel).buttonStyle(ButtonStyleMode.TEXTUAL)
            .constraintSize({ minHeight: WorkbenchMetrics.touchSize }).margin({ right: 8 })
            .backgroundColor(Color.Transparent).stateEffect(false).enabled(this.actionAvailable)
            .onClick(this.onAction).accessibilityText(this.actionLabel + '“' + this.title + '”')
        }
      }.width('100%').backgroundColor(this.pressed ? $r('app.color.workbench_pressed') : Color.Transparent)
        // 点击仍由各按钮处理，按压底色由整行共享，避免图标与菜单区域被截断。
        .onTouch((event: TouchEvent): void => { this.pressed = event.type === TouchType.Down; })
      if (this.showDivider) {
        Divider().color($r('app.color.workbench_divider')).margin({ left: this.contentInset + 52, right: 16 })
      }
    }.width('100%')
    }
  }
}

@ComponentV2
export struct WorkbenchMetric {
  @Param label: string = '';
  @Param value: string = '';
  @Param percentage: number | undefined = undefined;

  private barColor(): ResourceColor {
    const level = workbenchUsageLevel(this.percentage);
    if (level === 'danger') { return $r('app.color.workbench_danger'); }
    if (level === 'warning') { return $r('app.color.workbench_warning'); }
    return $r('sys.color.icon_emphasize');
  }

  build() {
    Column({ space: 6 }) {
      Text(this.label).fontSize(14).fontColor($r('sys.color.font_secondary'))
      Stack() {
        Progress({ value: this.percentage ?? 0, total: 100, type: ProgressType.Ring }).width(88).height(88)
          .color(this.barColor()).backgroundColor($r('app.color.workbench_divider'))
          .accessibilityText(this.label + '，' + this.value)
        Text(this.value).fontSize(20).fontWeight(FontWeight.Medium).fontColor($r('sys.color.font_primary'))
      }
    }.width('100%').padding(12).borderRadius(WorkbenchMetrics.innerRadius)
      .backgroundColor($r('app.color.workbench_subtle')).alignItems(HorizontalAlign.Start)
  }
}
