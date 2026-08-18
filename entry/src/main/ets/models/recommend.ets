export interface recommendDailyType{
  img:string //图片
  title:string //简介文字
  type:string //标题文字
  top:string //标题背录色
  bottom: string //简介背景色
}

//推荐歌单
export interface recommendListType {
  img: string
  title: string
  count:string
}

// Banner 接口
export interface BannerItem {
  imageUrl: string
}

export interface BannerTrpRules {
  rules: string[];
}

export interface BannerResponse {
  code: number;
  trp: BannerTrpRules;
  banners: BannerItem[];
}

// 推荐歌单 creator 内部对象
export interface RecommendCreator {
  nickname: string;
  avatarUrl: string;
}

// 接口每一项
export interface RecommendResourceItem {
  id: number;
  name: string;
  picUrl: string;
  playcount: number;
  creator: RecommendCreator;
}

// 接口整体返回结构
export interface RecommendResourceResp {
  code: number;
  recommend: RecommendResourceItem[];
}

// 首页推荐区块接口
export interface HomePageImageInfo {
  imageUrl: string;
}
export interface HomePageMainTitle {
  title: string;
}
export interface HomePageUiElement {
  mainTitle: HomePageMainTitle;
  image: HomePageImageInfo;
}
export interface HomePageCreative {
  uiElement: HomePageUiElement;
}
export interface HomePageBlock {
  blockCode: string;
  creatives: HomePageCreative[];
}
export interface HomePageData {
  cursor: object | null;
  blocks: HomePageBlock[];
}

export  interface HomePageResp {
  code: number;
  data: HomePageData;
}