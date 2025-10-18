# music_sdk examples

本目录提供针对 `WyClient` 的最小可运行示例（console 版）。

## 运行方式

1. 安装依赖（在包根目录）

```powershell
flutter pub get
```

2. 进入 example 项目并安装依赖

```powershell
cd example\wy_example
flutter pub get
```

3. 运行（默认关键字：周杰伦）

```powershell
dart run
```

或指定关键字：

```powershell
dart run 林俊杰
```

输出包含：
- 搜索结果（前 5 条）
- 第一条歌曲的歌词片段、可用音质、封面地址、详情页链接
- 热搜词（前 10 条）
- 联想词（前 10 条）

> 注：网易接口可能存在风控，如遇错误或 403，请稍后重试，或考虑注入 Cookie/代理（后续可扩展）。
