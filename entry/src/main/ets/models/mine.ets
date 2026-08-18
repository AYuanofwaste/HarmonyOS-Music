// 接口返回类型定义
export interface SongAlbum {
  picUrl: string;
}

export interface Song {
  al: SongAlbum;
}

export interface SongDetailResponse {
  songs: Song[];
}