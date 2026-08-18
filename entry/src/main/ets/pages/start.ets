//子页面 启动页面/广告页
// 跳转页面入口函数
@Builder
export function StartBuilder() {
  Start();
}

@Component
struct Start {
  //跳转对象
  pathStack: NavPathStack = new NavPathStack();

  // 倒计时秒数
  @State countDown: number = 5;
  // 定时器句柄，用于清除计时
  private timerId: number = -1;

  //广告页面打开就开始计时 三秒后实行跳转
  aboutToAppear(): void {  //生命周期函数
    // 每 1 秒执行一次倒计时
    this.timerId = setInterval(() => {
      this.countDown--;
      // 倒计时结束，清除定时器并跳转
      if (this.countDown <= 0) {
        clearInterval(this.timerId);
        this.toLayoutPage();
      }
    }, 1000)
  }

  // 页面销毁时清除定时器，防止内存泄漏
  aboutToDisappear(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
    }
  }

  // 封装跳转方法
  toLayoutPage(): void {
    this.pathStack.replacePathByName("Layout", null, false);
  }

  build() {
    NavDestination() {
      //层叠组件
      Stack({alignContent:Alignment.TopEnd}){ //参数用来调整层叠布局
        Image($r('app.media.ad'))
          .width('100%')
          .height('100%')
          .expandSafeArea([SafeAreaType.SYSTEM],[SafeAreaEdge.TOP,SafeAreaEdge.BOTTOM])  //扩展安全区

        // 倒计时跳过按钮
        Button(`跳过 ${this.countDown}`)
          .backgroundColor(Color.Gray)
          .margin(15)
          .onClick(()=>{
            // 点击立即清除定时器并跳转
            clearInterval(this.timerId);
            this.toLayoutPage();
          })
      }
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}