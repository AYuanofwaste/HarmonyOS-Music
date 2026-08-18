// 歌曲类型
export interface songItemType {
  img: string;
  name: string;
  author: string;
  url: string;
  id: string;
}

// 动态类型
export interface momentListType {
  author: string;
  avatar: string;
  content: string;
  comment: number;
  like: number;
  song: songItemType;
}

// 评论用户
export interface CommentUser {
  nickname: string;
  avatarUrl: string;
}

// 热门评论
export interface HotComment {
  user: CommentUser;
  content: string;
  likedCount: number;
}

// 评论接口返回
export interface CommentResponse {
  hotComments: HotComment[];
}

// 评论结果
export interface CommentResult {
  nickname: string;
  avatarUrl: string;
  content: string;
  likedCount: number;
}

// 歌曲接口返回结构
export interface SongArtist {
  name: string;
}

export interface Album {
  picUrl: string;
}

export interface SongItem {
  id: number;
  name: string;
  al?: Album;
  ar: SongArtist[];
}

export interface SongResponse {
  songs: SongItem[];
}