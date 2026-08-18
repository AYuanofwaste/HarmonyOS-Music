# HarmonyOS Music - 云音乐

一款基于 **HarmonyOS (鸿蒙)** 平台开发的音乐播放应用，采用 **ArkTS + ArkUI** 技术栈，对接**网易云音乐 API** 实现歌曲推荐、搜索、播放、评论动态等完整音乐体验。

---

## 功能特性

- **启动广告页** — 5 秒倒计时启动页，支持手动跳过
- **推荐模块** — 轮播 Banner、每日推荐歌单、个性化歌单推荐
- **发现模块** — 热门歌曲列表，点击即播，实时显示播放动效
- **动态模块** — 社交互动广场，展示歌曲热门评论与用户动态
- **个人中心** — 歌曲封面墙背景、用户信息展示（关注 / 粉丝 / 获赞）
- **完整播放器** — 专辑封面旋转动画、进度条拖拽、播放 / 暂停 / 上一首 / 下一首
- **播放模式切换** — 顺序播放、随机播放、单曲循环三种模式
- **播放列表管理** — 滑动删除歌曲、点击查看完整播放列表
- **后台音乐播放** — 退至后台仍可持续播放，支持锁屏及通知栏控制
- **AVSession 媒体会话** — 系统级媒体控制集成（播放 / 暂停 / 切歌 / 进度调节）

---

## 技术架构

| 类别 | 技术 |
|------|------|
| 开发平台 | HarmonyOS (OpenHarmony) |
| 开发语言 | ArkTS (TypeScript) |
| UI 框架 | ArkUI 声明式 UI |
| SDK 版本 | 5.1.1 (API 19) |
| 开发工具 | DevEco Studio (最新版) |
| 音频播放 | `@kit.MediaKit` (AVPlayer) |
| 媒体会话 | `@kit.AVSessionKit` (AVSession) |
| 后台任务 | `@kit.BackgroundTasksKit` (Long-term Task) |
| 网络请求 | `@ohos.net.http` |
| 状态管理 | AppStorageV2 + @ObservedV2 / @Trace |
| 路由导航 | NavPathStack + route_map.json |
| 后端数据 | [NeteaseCloudMusicApi](https://github.com/Binaryify/NeteaseCloudMusicApi) |

---

## 项目结构

```
HarmonyOS_Music/
├── AppScope/
│   └── app.json5                        # 应用全局配置
├── entry/
│   └── src/main/
│       ├── ets/
│       │   ├── entryability/
│       │   │   └── EntryAbility.ets     # 应用入口 Ability
│       │   ├── pages/
│       │   │   ├── Index.ets            # 根页面 (Navigation 容器)
│       │   │   ├── start.ets            # 启动广告页 (5s 倒计时)
│       │   │   ├── layout.ets           # 主布局页 (底部 Tab 导航)
│       │   │   ├── Recommend.ets        # 推荐页 (Banner + 每日推荐 + 歌单)
│       │   │   ├── Find.ets             # 发现页 (歌曲列表 + 播放)
│       │   │   ├── Moment.ets           # 动态页 (评论互动广场)
│       │   │   ├── Mine.ets             # 我的页 (个人中心 + 封面墙)
│       │   │   └── Play.ets             # 播放页 (完整播放器 UI)
│       │   ├── models/
│       │   │   ├── music.ets            # 歌曲类型定义
│       │   │   ├── globalMusic.ets      # 全局播放状态 (ObservedV2)
│       │   │   ├── recommend.ets        # 推荐模块类型定义
│       │   │   ├── moment.ets           # 动态模块类型定义
│       │   │   └── mine.ets             # 我的模块类型定义
│       │   └── utils/
│       │       ├── AvPlayerManager.ets  # 播放器管理 (核心)
│       │       └── AvSessionManager.ets # 媒体会话 + 后台任务管理
│       ├── resources/                    # 资源文件 (图片/字符串/颜色)
│       └── module.json5                 # 模块配置 (权限/路由/Ability)
├── build-profile.json5                  # 构建配置
├── oh-package.json5                     # 包管理配置
└── code-linter.json5                    # 代码规范配置
```

---

## 环境要求

- **DevEco Studio** — 最新版本（建议 5.0+）
- **HarmonyOS SDK** — API 19 (5.1.1)
- **模拟器 / 真机** — HarmonyOS 5.0+ 设备（手机 / 平板 / 2in1）
- **Node.js** — 用于运行后端 API 服务

---

## 安装与运行

### 1. 启动后端 API 服务

本项目使用 [NeteaseCloudMusicApi](https://github.com/Binaryify/NeteaseCloudMusicApi) 作为后端数据源，需先在本地启动该服务：

```bash
# 克隆 API 项目
git clone https://github.com/Binaryify/NeteaseCloudMusicApi.git
cd NeteaseCloudMusicApi

# 安装依赖
npm install

# 启动服务 (默认端口 3000)
node app.js
```

服务启动后默认监听 `http://localhost:3000`。

> 项目中的 API 请求地址为 `http://10.0.2.2:3000`（`10.0.2.2` 是鸿蒙模拟器访问宿主机 localhost 的映射地址）。如果使用真机调试，需要将地址替换为实际的局域网 IP。

### 2. 导入并运行项目

1. 打开 **DevEco Studio**
2. 选择 `File > Open`，导入本项目根目录
3. 等待 Gradle / Hvigor 同步完成
4. 选择目标设备（模拟器或真机）
5. 点击 `Run` 运行项目

---

## 页面说明

| 页面 | 路由名 | 说明 |
|------|--------|------|
| 启动页 | `Start` | 应用启动广告页，5 秒倒计时后自动跳转，支持手动跳过 |
| 主布局 | `Layout` | 底部 4 个 Tab 导航容器（推荐 / 发现 / 动态 / 我的） |
| 推荐 | `Recommend` | 搜索栏 + Banner 轮播 + 每日推荐卡片 + 推荐歌单列表 |
| 发现 | `Find` | 歌曲列表，显示播放动效，点击获取真实播放地址并播放 |
| 动态 | `Moment` | 互动广场，展示每首歌的热门评论及用户动态 |
| 我的 | `Mine` | 个人主页，4×8 歌曲封面背景墙 + 用户信息 |
| 播放 | `Play` | 全屏播放器，含专辑封面动画、进度条、播放控制、播放列表面板 |

---

## 核心功能详解

### 音乐播放 (AvPlayerManager)

基于 `@kit.MediaKit` 的 `AVPlayer` 实现，核心逻辑封装在 `AvPlayerManager` 单例中：

- `singPlay(song)` — 播放指定歌曲，自动处理列表管理和状态同步
- `changeSong()` — 切歌，重置播放器并设置新的播放资源
- `prePlay()` / `nextPlay()` — 根据当前播放模式计算下一首索引
- `seekPlay(value)` — 拖拽进度条跳转
- `paused()` — 暂停播放
- `removeSong(index)` — 从播放列表删除歌曲，自动处理边界情况

播放器状态流转：`initialized → prepared → playing → completed`，播放完成后自动触发下一首。

### 后台播放 (AvSessionManager)

通过 `backgroundTaskManager` 申请 `AUDIO_PLAYBACK` 类型长时任务，确保应用退至后台后音乐持续播放。同时创建 `AVSession` 媒体会话，实现：

- 锁屏界面媒体控制（播放 / 暂停 / 上一首 / 下一首）
- 通知栏媒体控制面板
- 系统级进度同步

### 全局状态管理

使用 ArkUI 的 `AppStorageV2` + `@ObservedV2` / `@Trace` 实现跨组件状态共享：

```
GlobalMusic 类包含：
- 当前歌曲信息 (id, name, author, img, url)
- 播放进度 (time, duration)
- 播放列表 (playList, playIndex)
- 播放状态 (isPlay)
- 播放模式 (playModel: auto / random / repeat)
```

所有组件通过 `AppStorageV2.connect(GlobalMusic, 'SONG_KEY', ...)` 连接同一全局实例，实现播放状态实时同步。

### 路由导航

采用 `NavPathStack` + 声明式路由配置：

- `Index.ets` 作为根 `Navigation` 容器，通过 `AppStorageV2` 全局共享 `NavPathStack`
- `route_map.json` 声明路由映射（Start / Layout / Play）
- 子页面通过 `pathStack.pushPathByName()` / `replacePathByName()` 实现跳转

---

## API 接口文档

本项目对接 [NeteaseCloudMusicApi](https://github.com/Binaryify/NeteaseCloudMusicApi)，以下为实际使用的接口：

### 1. 获取 Banner 轮播图

```
GET /banner
```

**使用页面**: 推荐页 (`Recommend.ets`)

**返回示例**:
```json
{
  "code": 200,
  "banners": [
    { "imageUrl": "https://..." }
  ]
}
```

### 2. 首页推荐区块

```
GET /homepage/block/page
```

**使用页面**: 推荐页 (`Recommend.ets`)

**说明**: 获取首页推荐区块数据，筛选 `blockCode` 为 `HOMEPAGE_BLOCK_PLAYLIST_RCMD` 的区块，取前 4 个 creative 展示每日推荐卡片。

### 3. 推荐歌单

```
GET /recommend/resource
```

**使用页面**: 推荐页 (`Recommend.ets`)

**返回示例**:
```json
{
  "code": 200,
  "recommend": [
    {
      "id": 1,
      "name": "歌单名称",
      "picUrl": "https://...",
      "playcount": 123456
    }
  ]
}
```

### 4. 歌曲详情

```
GET /song/detail?ids={id1},{id2},...
```

**使用页面**: 发现页、动态页、我的页

**说明**: 批量获取歌曲详细信息（名称、歌手、封面图等）。支持逗号分隔多个 ID。

### 5. 获取歌曲播放地址

```
GET /song/url/v1?id={songId}&level=exhigh
```

**使用页面**: 发现页 (`Find.ets`)

**说明**: 获取歌曲的真实音频播放 URL，音质等级为 `exhigh`。

**返回示例**:
```json
{
  "code": 200,
  "data": [
    {
      "id": 123,
      "url": "https://...",
      "code": 200
    }
  ]
}
```

### 6. 歌曲热门评论

```
GET /comment/music?id={songId}&limit=1
```

**使用页面**: 动态页 (`Moment.ets`)

**说明**: 获取歌曲热门评论，取第 2 条热门评论展示在动态中。

---

## 权限说明

| 权限 | 用途 |
|------|------|
| `ohos.permission.INTERNET` | 网络请求，访问网易云音乐 API |
| `ohos.permission.KEEP_BACKGROUND_RUNNING` | 后台长时任务，退至后台后持续播放音乐 |

配置位于 `entry/src/main/module.json5`，同时 Ability 配置了 `audioPlayback` 后台模式。

---

## 致谢

- [黑马云音乐](https://gitee.com/itheima361163185/HeimaMusic) — 本项目参考黑马云音乐的鸿蒙音乐应用开发教程
- [NeteaseCloudMusicApi](https://github.com/Binaryify/NeteaseCloudMusicApi) — 网易云音乐非官方 API，提供丰富的音乐数据接口
- [HarmonyOS 开发者文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/) — 鸿蒙官方开发指南
- [ArkUI 框架文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkui-overview) — 声明式 UI 开发框架

---

## 开源许可证

本项目仅供学习交流使用，音乐资源版权归原创作者所有。请勿用于商业用途。
