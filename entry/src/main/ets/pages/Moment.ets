import http from '@ohos.net.http';
import util from '@ohos.util';
import {songItemType,momentListType,SongResponse,CommentResult,CommentResponse} from '../models/moment'

@Component
export struct Moment {
  @State songs: songItemType[] = [];
  @State momentList: momentListType[] = [];

  // 你提供的16首真实歌曲ID
  songIds = ['2750976348','2750093263','3375730419','2720157860','2114438400','1840915975','2621540481','474932728','424995301','1942784976','2101701627','2026565329','399367387','26142249','1859652717','1487344240','1971144922','1479995768','1928472069','1918926820'];

  // 页面打开时：先加载歌曲 → 再加载评论
  async aboutToAppear() {
    await this.loadAllSongs();
    await this.loadAllMomentsWithComments();
  }

  // 批量加载所有歌曲
  async loadAllSongs() {
    for (let id of this.songIds) {
      const song = await this.getSongFromApi(id);
      this.songs.push(song);
    }
  }

  // 调用 /song/detail?ids=xxx 获取真实歌曲信息
  async getSongFromApi(songId: string): Promise<songItemType> {
    const httpRequest = http.createHttp();
    try {
      const url = `http://10.0.2.2:3000/song/detail?ids=${songId}`;
      const res = await httpRequest.request(url, { method: http.RequestMethod.GET });

      let resStr = "";
      if (typeof res.result === 'string') {
        resStr = res.result;
      } else if (res.result instanceof ArrayBuffer) {
        resStr = new util.TextDecoder().decode(new Uint8Array(res.result));
      }

      const data = JSON.parse(resStr) as SongResponse;
      const s = data.songs[0];

      return {
        id: songId,
        name: s.name,
        author: s.ar.map(a => a.name).join(' / '),
        img: s.al?.picUrl ?? '',
        url: ""
      };
    } catch (e) {
      return {
        id: songId,
        name: "未知歌曲",
        author: "未知歌手",
        img: "",
        url: ""
      };
    } finally {
      httpRequest.destroy();
    }
  }

  // 给每首歌加载第二条评论并生成动态列表
  async loadAllMomentsWithComments() {
    this.momentList = [];
    for (let song of this.songs) {
      const comment = await this.getSongSecondComment(song.id);
      this.momentList.push({
        author: comment.nickname,
        avatar: comment.avatarUrl,
        content: comment.content,
        comment: comment.likedCount,
        like: comment.likedCount,
        song: song
      });
    }
  }

  // 获取每首歌的第二条热门评论
  async getSongSecondComment(songId: string): Promise<CommentResult> {
    const httpRequest = http.createHttp();
    try {
      const url = `http://10.0.2.2:3000/comment/music?id=${songId}&limit=1`;
      const res = await httpRequest.request(url, { method: http.RequestMethod.GET });

      let resStr = "";
      if (typeof res.result === 'string') {
        resStr = res.result;
      } else if (res.result instanceof ArrayBuffer) {
        resStr = new util.TextDecoder().decode(new Uint8Array(res.result));
      }

      const data = JSON.parse(resStr) as CommentResponse;
      const hotComments = data.hotComments ?? [];

      if (hotComments.length >= 2) {
        const c = hotComments[1];
        return {
          nickname: c.user.nickname,
          avatarUrl: c.user.avatarUrl,
          content: c.content,
          likedCount: c.likedCount
        };
      } else {
        return {
          nickname: '暂无评论',
          avatarUrl: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/h0.jpg',
          content: '暂无热门评论',
          likedCount: 0
        };
      }
    } catch (e) {
      return {
        nickname: '匿名用户',
        avatarUrl: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/h0.jpg',
        content: '加载评论失败',
        likedCount: 0
      };
    } finally {
      httpRequest.destroy();
    }
  }

  build() {
    Column() {
      Text('互动广场')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .width('100%')
        .padding({ top: 10, bottom: 10 });

      List() {
        ForEach(this.momentList, (item: momentListType) => {
          ListItem() {
            Column() {
              Row() {
                Image(item.avatar)
                  .width(40)
                  .height(40)
                  .borderRadius(20)
                  .margin({ right: 10 })
                  .alignSelf(ItemAlign.Start);

                Column() {
                  Text(item.author)
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(Color.White)
                    .margin({ bottom: 5 });

                  Text(item.content)
                    .fontSize(14)
                    .fontColor(Color.White)
                    .margin({ bottom: 10 });

                  Row() {
                    Image(item.song.img)
                      .width(40)
                      .height(40)
                      .borderRadius(4)
                      .margin({ right: 10 });

                    Column() {
                      Text(item.song.name)
                        .fontSize(14)
                        .fontColor(Color.White);
                      Text(item.song.author)
                        .fontSize(12)
                        .fontColor('#999999');
                    }
                    .alignItems(HorizontalAlign.Start)
                    .justifyContent(FlexAlign.Center);

                    Image($r('app.media.ic_play'))
                      .width(24)
                      .height(24)
                      .margin({ left: 'auto' });
                  }
                  .width('100%')
                  .height(60)
                  .backgroundColor('#333333')
                  .borderRadius(4)
                  .padding(10);

                  Row() {
                    Row() {
                      Image($r('app.media.ic_share'))
                        .width(16)
                        .height(16)
                      Text('分享')
                        .fontSize(12)
                        .fontColor('#999999');
                    }

                    Row() {
                      Image($r('app.media.ic_comment'))
                        .width(16)
                        .height(16)
                        .margin({ left: 20 })
                      Text(item.comment.toString())
                        .fontSize(12)
                        .fontColor('#999999');
                    }

                    Row() {
                      Image($r('app.media.ic_like'))
                        .width(16)
                        .height(16)
                        .margin({ left: 20 })
                      Text(item.like.toString())
                        .fontSize(12)
                        .fontColor('#999999');
                    }
                  }
                  .width('100%')
                  .margin({ top: 10 });
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start);
              }
              .width('100%')
              .alignItems(VerticalAlign.Top);

              Divider()
                .color('#333333')
                .margin({ top: 15, bottom: 15 });
            }
            .width('100%')
            .padding({ left: 15, right: 15 });
          }
        });
      }
      .width('100%')
      .layoutWeight(1);
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#222222');
  }
}