export interface SongItemType {
  img: string
  name: string
  author: string
  url: string
  id:string
}

// 歌手信息结构
export interface NetEaseArtist {
  id: number;
  name: string;
}

// 专辑信息结构
export interface NetEaseAlbum {
  id: number;
  name: string;
  picUrl: string;
}

// 单首歌曲结构
export  interface NetEaseSong {
  id: number;
  name: string;
  ar: NetEaseArtist[];
  al: NetEaseAlbum;
}

// 完整的网易云接口返回根结构
export  interface NetEaseResponse {
  songs: NetEaseSong[];
  code: number;
}


export interface Artist {
  name: string;
}

export interface Album {
  picUrl: string;
}

export interface ApiSong {
  id: number;
  name: string;
  ar?: Artist[];
  al?: Album;
}

export interface ApiResponse {
  code: number;
  songs: ApiSong[];
}

export interface SongUrlData {
  id: number;
  url: string;
  code: number;
}

export interface SongUrlResponse {
  data: SongUrlData[];
  code: number;
}