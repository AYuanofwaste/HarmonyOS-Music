import {media} from '@kit.MediaKit'
import { GlobalMusic } from '../models/globalMusic'
import { SongItemType } from '../models/music'
import { AppStorageV2 } from '@kit.ArkUI'
import { sessionManager } from './AvSessionManager'

/*
1. 后台长时任务管理
通过startBackgroundTask()方法使用backgroundTaskManager申请音频播放类型的长时任务，确保应用退至后台时仍能持续播放音乐。这里配置了WantAgent用于拉起指定Ability，并设置子模式为AUDIO_PLAYBACK[网页4]

2. 播放控制会话管理

通过avSession.createAVSession创建音频会话
注册播放/暂停/切歌/进度调节等事件监听，与播放器模块交互
使用setAVMetadata()设置歌曲元数据（标题、封面等）
通过setAVPlayBackState()同步播放状态（播放进度、播放/暂停状态）
3. 全局状态管理
采用ArkUI的AppStorageV2连接全局音乐状态GlobalMusic，实现播放状态跨组件同步

4. 系统交互

响应锁屏界面/通知栏的播放控制操作
与playerManager模块交互执行实际播放操作
该类的典型使用场景包括：
音乐类应用后台播放、车机系统音频控制、智能手表音乐控制等需要跨设备或系统界面交互的音频播放场景。
代码中通过backgroundTaskManager和avSession的配合，完整实现了鸿蒙后台音频播放的核心逻辑链[网页1][网页4]。
 */
//音乐管理工具类
class AvPlayerManager{
  //属性+方法
  //播放器
  player: media.AVPlayer | null = null
  //共享播放数据
  curSong:GlobalMusic = AppStorageV2.connect(GlobalMusic,'SONG_KEY',()=>new GlobalMusic())!
  //定义方法 创建播放器 + 监听播放器的状态
  async  init() {
    if(!this.player){
      this.player = await media.createAVPlayer()
    }
    //监听状态
    this.player.on('stateChange',(state)=>{
      if(state === 'initialized'){
        this.player?.prepare()
      }else if(state === 'prepared'){
        this.player?.play()
        this.curSong.isPlay = true
      }else if(state === 'completed'){
        this.nextPlay(true)
      }else if(state === 'released'){
        this.curSong.reset()
      }
    })

    //监听时间变化
    this.player.on('durationUpdate',(duration)=>{
      this.curSong.duration = duration
      sessionManager.setAVMetedata(this.curSong.playList[this.curSong.playIndex])
    })

    this.player.on('timeUpdate',(time)=>{
      this.curSong.time = time
      sessionManager.setAVPlayBackState()
    })
  }

  //播放歌曲 + 设置播放资源
  // singPlay(song:SongItemType){
  //   this.player!.url = song.url
  //   this.curSong.img = song.img
  // }
  singPlay(song:SongItemType){
    //申请长时任务
    sessionManager.startBackgroundTask()
    sessionManager.setAVPlayBackState()
    const inList  =  this.curSong.playList.some(item => item.id === song.id)
    if(inList){
      //在列表里
      //查看是否正在播放，true-->播放即可  false-->切换歌曲
      if(this.curSong.url === song.url){
        this.player?.play()
        this.curSong.isPlay = true
      }else{
        //设置新的索引->切歌
        this.curSong.playIndex = this.curSong.playList.findIndex(item => item.id === song.id)
        //切歌
        this.changeSong()
      }
    }else{
      //不在播放列表=> 添加到列表+切换歌曲
      this.curSong.playList.unshift(song)
      this.curSong.playIndex = 0
      //切换歌曲
      this.changeSong()
    }
  }

  //切歌
  async changeSong(){
    await this.player?.reset()
    this.curSong.duration = 0
    this.curSong.time = 0
    this.curSong.img = this.curSong.playList[this.curSong.playIndex].img
    this.curSong.name = this.curSong.playList[this.curSong.playIndex].name
    this.curSong.author = this.curSong.playList[this.curSong.playIndex].author
    this.curSong.url = this.curSong.playList[this.curSong.playIndex].url
    this.player!.url = this.curSong.url

  }

  //跳转进度
  seekPlay(value:number){
    this.player?.seek(value)
  }

  //暂停方法
  paused(){
    this.player?.pause()
    this.curSong.isPlay = false
    sessionManager.setAVPlayBackState()
  }
  //上一首:根据播放模式计算索引
  prePlay(){
    if(this.curSong.playModel === 'random'){
      this.curSong.playIndex = Math.floor(Math.random() * this.curSong.playList.length)
    }else {
      this.curSong.playIndex--
      if (this.curSong.playIndex < 0) {
        this.curSong.playIndex = this.curSong.playList.length - 1
      }
    }
    this.singPlay(this.curSong.playList[this.curSong.playIndex])
  }
  //下一首:根据播放模式计算索引
  nextPlay(autoNextPlay?:boolean){
    if(this.curSong.playModel === 'auto'){ //列表
      this.curSong.playIndex++
      if(this.curSong.playIndex >= this.curSong.playList.length){
        this.curSong.playIndex =  0
      }

    }else if(this.curSong.playModel === 'repeat' && autoNextPlay===true){  //重复
      this.curSong.playIndex = this.curSong.playIndex
    }else if(this.curSong.playModel === 'random'){ //随机
      this.curSong.playIndex = Math.floor(Math.random() * this.curSong.playList.length)  //向下取值

    }
    this.singPlay(this.curSong.playList[this.curSong.playIndex])
  }

  //列表移除歌曲
  removeSong(index:number){
    if(index === this.curSong.playIndex){
      //删除的是正在播放的
      if(this.curSong.playList.length>1){
        //列表里多首歌
        this.curSong.playList.splice(index,1)
        //若删除的在最后
        if(this.curSong.playIndex >= this.curSong.playList.length){
          this.curSong.playIndex = 0
        }
        this.singPlay(this.curSong.playList[this.curSong.playIndex])
      }else {
        //列表里只有一首歌
        //重置播放器
        this.player?.reset()
        //重置数据
        this.curSong.reset()
      }
    }else{
      //删除的是正在播放的
      if(index < this.curSong.playIndex){
        //要删除的在播放的前面
        this.curSong.playIndex--

      }else{
        this.curSong.playIndex++
      }
      this.curSong.playList.splice(index,1) //删除索引为 index 的  删一个
    }
  }

  //释放播放器 播放数据
  async release(){
    await this.player?.release()
  }

}


//导出对象
export const playerManager:AvPlayerManager = new AvPlayerManager()