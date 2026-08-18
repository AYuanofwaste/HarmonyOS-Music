import { Find } from "./Find";
import { Mine } from "./Mine";
import { Moment } from "./Moment";
import { Recommend } from "./Recommend";

//设置一个对象
interface TabClass {
  text: string
  icon: ResourceStr
}



// 跳转页面入口函数
@Builder
export function LayoutBuilder() {
  Layout();
}

@ComponentV2
struct Layout {
  //设置状态
  @Local curIndex:number = 0

  //跳转对象
  pathStack: NavPathStack = new NavPathStack();

  //菜单对象数组
  tabData:TabClass[] = [
    {text :'推荐',icon:$r('app.media.ic_recommend')},
    {text:'发现',icon:$r('app.media.ic_find')},
    {text:'动态',icon:$r('app.media.ic_moment')},
    {text:'我的',icon:$r('app.media.ic_mine')}
  ]

  //自定义菜单栏构建函数
  @Builder tabBuilder(item:TabClass,index:number){
    Column({space:5}){  //space参数 设置组件间间距
      Image(item.icon)
        .width(24)
        .fillColor(this.curIndex ===  index ? '#E85A88' : '#63AAAA')
      Text(item.text)
        .fontSize(14)
        .fontColor(this.curIndex ===  index ? '#E85A88' : '#63AAAA')
    }
  }

  //主构建函数
  build() {
    NavDestination() {
      Tabs({barPosition: BarPosition.End}){  //调整菜单位置
        ForEach(this.tabData,(item:TabClass,index:number)=>{
          TabContent(){
            if(this.curIndex === 0){
              Recommend()
            }else if(this.curIndex === 1){
              Find()
            }else if(this.curIndex === 2){
              Moment()
            }else{
              Mine()
            }

          }
          .tabBar(this.tabBuilder(item,index))  //参数需要自定义函数（自定义导航栏）
          .backgroundColor('#131215')
          .expandSafeArea([SafeAreaType.SYSTEM],[SafeAreaEdge.TOP,SafeAreaEdge.BOTTOM])  //扩展安全区

        })
      }

      .backgroundColor('#3B3F42')
      //绑定事件
      .onChange((index:number)=>{
        this.curIndex = index
      })
      .expandSafeArea([SafeAreaType.SYSTEM],[SafeAreaEdge.TOP,SafeAreaEdge.BOTTOM])  //扩展安全区

    }
    // .title('布局页')

    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}