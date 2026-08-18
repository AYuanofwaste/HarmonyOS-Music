import http from '@ohos.net.http';
import util from '@ohos.util';
import {SongDetailResponse} from '../models/mine'

@Component
export struct Mine {
  @State bgImages: string[] = [];

  // 你现在的歌曲ID（20首）
  songIds = ['2750976348','2750093263','3375730419','2720157860','2114438400','1840915975','2621540481','474932728','424995301','1942784976','2101701627','2026565329','399367387','26142249','1859652717','1487344240','1971144922','1479995768','1928472069','1918926820'];

  async aboutToAppear() {
    await this.loadSongCovers();
  }

  // 一次性调用 /song/detail?ids=id1,id2,... 获取所有封面
  async loadSongCovers() {
    const httpRequest = http.createHttp();
    try {
      const idsStr = this.songIds.join(',');
      const url = `http://10.0.2.2:3000/song/detail?ids=${idsStr}`;

      const res = await httpRequest.request(url, { method: http.RequestMethod.GET });
      let resStr = '';

      if (typeof res.result === 'string') {
        resStr = res.result;
      } else if (res.result instanceof ArrayBuffer) {
        resStr = new util.TextDecoder().decode(new Uint8Array(res.result));
      }

      const data = JSON.parse(resStr) as SongDetailResponse;
      let covers = data.songs.map(s => s.al.picUrl).filter(Boolean);

      // ============== 核心：循环填满 32 个格子 ==============
      const totalGridItems = 32; // 4列×8行
      while (covers.length < totalGridItems) {
        covers = [...covers, ...covers]; // 循环复制
      }
      covers = covers.slice(0, totalGridItems); // 精确截取32张

      this.bgImages = covers;
    } catch (e) {
      console.error('加载歌曲封面失败', e);
    } finally {
      httpRequest.destroy();
    }
  }

  build() {
    Column() {
      // 上部背景区域（70%）
      Stack({ alignContent: Alignment.Center }) {
        // ========== 4列8行 歌曲封面背景墙 ==========
        Grid() {
          ForEach(this.bgImages, (imgUrl: string) => {
            GridItem() {
              Image(imgUrl)
                .width('100%')
                .height('100%')
                .objectFit(ImageFit.Cover)
                .borderRadius(10)
            }
            .margin(6)
          })
        }
        .columnsTemplate('1fr 1fr 1fr 1fr')
        .rowsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr')
        .width('100%')
        .height('100%')
        .padding(15)

        // 半透明遮罩
        Stack()
          .width('100%')
          .height('100%')
          .backgroundColor('#66000000')

        // 用户信息
        Column() {
          Image($r('app.media.icon'))
            .width(80)
            .height(80)
            .borderRadius(40)

          Text('赵国东')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ top: 10 })
        }
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.End)
        .width('100%')
        .height('100%')
        .padding({ bottom: 30 })
      }
      .width('100%')
      .height('70%')

      // 下部信息区
      Column() {
        Text('赵国东云音乐')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .margin({ top: 20, bottom: 10 })

        Row() {
          Image($r('app.media.ic_logo'))
            .width(16)
            .height(16)
            .margin({ right: 5 })

          Text('00后 双子座 北京 歌龄·18年')
            .fontSize(14)
            .fontColor('#999999')
        }
        .margin({ bottom: 20 })

        Row() {
          // 关注
          Column() {
            Text('1')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text('关注')
              .fontSize(14)
              .fontColor('#999999')
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)

          // 粉丝
          Column() {
            Text('1W')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text('粉丝')
              .fontSize(14)
              .fontColor('#999999')
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)

          // 点赞
          Column() {
            Text('16.7W')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text('赞')
              .fontSize(14)
              .fontColor('#999999')
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .padding({ left: 20, right: 20 })
      }
      .width('100%')
      .height('30%')
      .backgroundColor('#222222')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#222222')
  }
}