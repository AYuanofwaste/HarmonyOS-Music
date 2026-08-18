import { SongItemType,ApiSong,ApiResponse,SongUrlResponse} from "../models/music"
import { AppStorageV2 } from "@kit.ArkUI"
import { playerManager } from "../utils/AvPlayerManager"
import { GlobalMusic } from "../models/globalMusic"
import http from '@ohos.net.http';
import util from '@ohos.util';



@ComponentV2
export struct Find {
  @Local songs: SongItemType[] = [];

  pathStack: NavPathStack = AppStorageV2.connect(
    NavPathStack, 'navStack', () => new NavPathStack()
  )!;

  @Local playState: GlobalMusic = AppStorageV2.connect(
    GlobalMusic, 'SONG_KEY', () => new GlobalMusic()
  )!;

  aboutToAppear() {
    this.fetchSongsFromApi();
  }

  async fetchSongsFromApi() {
    const songIds = ['2750976348','2750093263','3375730419','2720157860','2114438400','1840915975','2621540481','474932728','424995301','1942784976','2101701627','2026565329','399367387','26142249','1859652717','1487344240','1971144922','1479995768','1928472069','1918926820'];
    const url = `http://10.0.2.2:3000/song/detail?ids=${songIds.join(',')}`;
    const httpRequest = http.createHttp();

    try {
      const response: http.HttpResponse = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        connectTimeout: 10000,
        readTimeout: 10000,
      });

      if (response.responseCode === 200) {
        let resultStr: string;
        if (typeof response.result === 'string') {
          resultStr = response.result;
        } else if (response.result instanceof ArrayBuffer) {
          const decoder = new util.TextDecoder('utf-8');
          resultStr = decoder.decode(new Uint8Array(response.result));
        } else {
          console.error('响应result不是字符串或ArrayBuffer');
          return;
        }

        const jsonData = JSON.parse(resultStr) as ApiResponse;
        if (jsonData.code === 200 && Array.isArray(jsonData.songs)) {
          const baseSongList: SongItemType[] = jsonData.songs.map((apiSong: ApiSong): SongItemType => ({
            id: String(apiSong.id),
            name: apiSong.name,
            author: apiSong.ar?.[0]?.name ?? '未知歌手',
            img: apiSong.al?.picUrl ?? '',
            url: ''
          }));
          this.songs = baseSongList;
        }
      }
    } catch (err) {
      console.error('请求歌曲详情失败：', JSON.stringify(err));
    } finally {
      httpRequest.destroy();
    }
  }

  async playWithRealUrl(item: SongItemType) {
    try {
      const realUrl = await this.getSongPlayUrl(item.id);
      if (realUrl) {
        // 更新列表里的歌曲URL
        const updatedSongs: SongItemType[] = [];
        for (const song of this.songs) {
          if (song.id === item.id) {
            const newSong: SongItemType = {
              id: song.id,
              name: song.name,
              author: song.author,
              img: song.img,
              url: realUrl
            };
            updatedSongs.push(newSong);
          } else {
            updatedSongs.push(song);
          }
        }
        this.songs = updatedSongs;

        // 构建播放项
        const playItem: SongItemType = {
          id: item.id,
          name: item.name,
          author: item.author,
          img: item.img,
          url: realUrl
        };

        // ====================== 核心修复：同步播放状态 ======================
        this.playState.id = playItem.id;
        this.playState.isPlay = true;
        this.playState.name = playItem.name;
        this.playState.author = playItem.author;
        this.playState.img = playItem.img;
        this.playState.url = playItem.url;
        // ==================================================================

        this.pathStack.pushPathByName('Play', null, false);
        playerManager.singPlay(playItem);
      }
    } catch (e) {
      console.error("播放失败：获取歌曲地址出错");
    }
  }

  async getSongPlayUrl(songId: string): Promise<string | null> {
    const url = `http://10.0.2.2:3000/song/url/v1?id=${songId}&level=exhigh`;
    const httpRequest = http.createHttp();

    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        connectTimeout: 10000,
        readTimeout: 10000
      });

      if (response.responseCode !== 200) return null;

      let resultStr = '';
      if (typeof response.result === 'string') {
        resultStr = response.result;
      } else if (response.result instanceof ArrayBuffer) {
        const decoder = new util.TextDecoder('utf-8');
        resultStr = decoder.decode(new Uint8Array(response.result));
      }

      const json = JSON.parse(resultStr) as SongUrlResponse;
      if (json.code === 200 && json.data?.length) {
        return json.data[0].url || null;
      }
      return null;
    } catch (err) {
      console.error('获取播放地址失败', JSON.stringify(err));
      return null;
    } finally {
      httpRequest.destroy();
    }
  }

  build() {
    Column() {
      Text('猜你喜欢')
        .fontColor('#fff')
        .width('100%')
        .margin({ bottom: 10 })

      List() {
        ForEach(
          this.songs,
          (item: SongItemType) => {
            ListItem() {
              Row() {
                Stack() {
                  Image(item.img)
                    .width(80)
                    .height(80)
                    .border({ radius: 8 })
                    .margin({ right: 10 })

                  // 播放动图 —— 现在 100% 生效
                  if (this.playState.id === item.id && this.playState.isPlay) {
                    Image($r('app.media.wave'))
                      .width(24)
                      .height(24)
                      .position({ left: 28, bottom: 28 })
                  }
                }
                .width(80)
                .height(80)

                Column() {
                  Text(item.name)
                    .fontColor('#F3F3F3')
                    .width('100%')
                    .fontWeight(700)
                    .margin({ bottom: 15 })
                  Row() {
                    Text('VIP')
                      .fontColor('#9A8E28')
                      .border({ width: 1, color: '#9A8E28', radius: 12 })
                      .padding({ left: 5, right: 5, top: 3, bottom: 3 })
                      .margin({ right: 10 })
                    Text(item.author)
                      .fontColor('#696969')
                  }
                  .width('100%')
                }
                .layoutWeight(1)

                Image($r('app.media.ic_more'))
                  .width(24)
                  .fillColor('#FEFEFE')
              }
              .width('100%')
              .height(80)
              .margin({ bottom: 10 })
              .onClick(() => {
                this.playWithRealUrl(item);
              })
            }
          },
          (item: SongItemType) => item.id
        )
      }
      .scrollBar(BarState.Off)

      if (this.songs.length === 0) {
        Text('正在加载歌曲...')
          .fontColor('#888')
          .margin({ top: 50 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#131313')
    .padding({ left: 10, right: 10 })
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}