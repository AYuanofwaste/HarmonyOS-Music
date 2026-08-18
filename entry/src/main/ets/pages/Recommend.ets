import http from '@ohos.net.http';
import {recommendDailyType,
  recommendListType,
  BannerResponse,
  RecommendResourceResp,
  HomePageResp} from '../models/recommend'

//每日推荐

@Component
export struct Recommend {
  // 轮播图数据（默认给一张图，永远不会空白）
  @State swiperList: string[] = []

  //标题
  @Builder titleBuilder(title: string) {
    Row() {
      Text(title)
        .fontColor('#fff')
        .fontWeight(700)
        .layoutWeight(1)
      Image($r('app.media.ic_more'))
        .width(22)
        .fillColor('#fff')
    }
    .width('100%')
    .height(40)
  }

  // 页面初始化加载数据
  aboutToAppear() {
    this.getBannerData()
    this.getRecommendList();
    this.getHomeDailyRecommend();
  }

  async getBannerData() {
    let httpRequest = http.createHttp();
    try {
      const res = await httpRequest.request("http://10.0.2.2:3000/banner");
      const data = JSON.parse(res.result.toString()) as BannerResponse;
      const imgs = data.banners.map(item => item.imageUrl);

      // 🔥 强制新建数组 → 绝对触发 ForEach 刷新
      this.swiperList = [...imgs];

      console.log("✅ 最终轮播图地址：", this.swiperList);
    } catch (err) {
      console.error("err", err);
    } finally {
      httpRequest.destroy();
    }
  }

  // 每日推荐数据
  @State dailyRecommend: recommendDailyType[] = []

  async getHomeDailyRecommend() {
    let httpRequest = http.createHttp();
    try {
      const res = await httpRequest.request(
        "http://10.0.2.2:3000/homepage/block/page",
        { method: http.RequestMethod.GET }
      );
      const raw = res.result.toString();
      const data = JSON.parse(raw) as HomePageResp;

      // 找到推荐歌单区块 HOMEPAGE_BLOCK_PLAYLIST_RCMD
      const targetBlock = data.data.blocks
        .find(item => item.blockCode === "HOMEPAGE_BLOCK_PLAYLIST_RCMD");

      if (!targetBlock) return;

      // 取前4个 creative
      const first4 = targetBlock.creatives.slice(0, 4);

      // 固定4个类型和配色，和你原来保持一致
      const typeArr = ["每日推荐", "私人漫游", "华语流行", "私人雷达"];
      const topArr = ["#660000", "#382e2f", "#a37862", "#174847"];
      const bottomArr = ["#382e2f", "#a37862", "#174847", "#174847"];

      // 组装成标准类型，不使用匿名对象字面量，规避报错
      const list: recommendDailyType[] = [];
      for (let i = 0; i < first4.length; i++) {
        const item = first4[i];
        let row: recommendDailyType = {
          img: item.uiElement.image.imageUrl,
          title: item.uiElement.mainTitle.title,
          type: typeArr[i],
          top: topArr[i],
          bottom: bottomArr[i]
        };
        list.push(row);
      }

      // 新数组触发UI刷新
      this.dailyRecommend = [...list];
      console.log("✅ 每日推荐4个卡片加载完成", this.dailyRecommend);

    } catch (err) {
      console.error("❌ 首页卡片请求失败", err);
    } finally {
      httpRequest.destroy();
    }
  }

  // 推荐歌单数据
  // 改成 @State 自动刷新
  @State recommendList: recommendListType[] = []

  // 获取推荐歌单
  async getRecommendList() {
    let httpRequest = http.createHttp();
    try {
      const res = await httpRequest.request(
        "http://10.0.2.2:3000/recommend/resource",
        { method: http.RequestMethod.GET }
      );
      const data = JSON.parse(res.result.toString()) as RecommendResourceResp;

      // 字段映射：picUrl=>img  name=>title  playcount=>count
      const list: recommendListType[] = data.recommend.map((item): recommendListType => {
        // 严格按照接口返回，不使用匿名字面量
        let result: recommendListType = {
          img: item.picUrl,
          title: item.name,
          count: item.playcount.toString()
        };
        return result;
      });

      // 新数组触发UI刷新
      this.recommendList = [...list];
      console.log("✅ 推荐歌单加载完成", this.recommendList);
    } catch (err) {
      console.error("推荐歌单请求失败", err);
    } finally {
      httpRequest.destroy();
    }
  }

  build() {
    Column({space:10}){
      //搜索区域
      Row(){
        Image($r('app.media.ic_search'))
          .width(22)
          .fillColor('#817083')
        TextInput({placeholder:'只因你太美'})
          .placeholderColor('#817083')
          .padding({left:5})
          .fontColor('#999')
          .layoutWeight(1)
        Image($r('app.media.ic_code'))
          .width(20)
          .fillColor('#817083')
      }
      .width('100%')
      .backgroundColor('#202829')
      .border({radius:20})
      .padding({left:8,right:8})

      //轮播图
      Swiper(){
        ForEach(this.swiperList, (item: string) => {
          Image(item)
            .width('100%')
            .height(160)
            .border({radius:10})
        })
      }
      .autoPlay(true)
      .height(160)

      //每日推荐
      this.titleBuilder("每日推荐")
      List(){
        ForEach(this.dailyRecommend,(item: recommendDailyType)=>{
          ListItem(){
            Column(){
              Text(item.type)
                .width("100%")
                .height(40)
                .backgroundColor(item.top)
                .padding({left:5})
                .fontSize(14)
                .fontColor('#fff')
              Image(item.img)
                .width("100%")
              Text(item.title)
                .width("100%")
                .backgroundColor(item.bottom)
                .padding(5)
                .fontSize(14)
                .fontColor("#fff")
                .maxLines(2)
                .textOverflow({overflow: TextOverflow.Ellipsis})
            }
            .width("40%")
            .border({radius:10})
            .margin({right:10})
            .clip(true)
          }
        })
      }
      .height(230)
      .listDirection(Axis.Horizontal)

      //推荐歌单
      this.titleBuilder("推荐歌单")
      List(){
        ForEach(this.recommendList,(item: recommendListType)=>{
          ListItem(){
            Column(){
              Stack({alignContent: Alignment.TopStart}){
                Image(item.img)
                  .width('100%')
                  .height(100)
                  .border({radius:8})
                Text(item.count)
                  .fontColor("#fff")
                  .fontSize(12)
                  .fontWeight(700)
                  .margin(5)
              }
              Text(item.title)
                .fontColor('#fff')
                .fontSize(14)
                .width('100%')
                .padding(5)
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
          }
          .width("30%")
          .margin({right:10})
        })
      }
      .listDirection(Axis.Horizontal)
    }
    .width('100%')
    .height('100%')
    .padding({left:10,right:10,bottom:5,top:5})
  }
}