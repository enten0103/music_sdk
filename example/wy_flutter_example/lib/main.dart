import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:music_sdk/music_sdk.dart';

void main() {
  runApp(const WyDemoApp());
}

class WyDemoApp extends StatelessWidget {
  const WyDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WyClient Demo',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.red),
      home: const SearchPage(),
    );
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController(text: '周杰伦');
  final _wy = WyClient();
  late final TabController _tabController;
  // songs state
  bool _loadingSongs = false;
  String? _errorSongs;
  List<WySongBrief> _songs = [];
  // playlists state
  bool _loadingPls = false;
  String? _errorPls;
  List<WyPlaylistBrief> _playlists = [];
  // playlists discovery (最热/最新)
  String _order = 'hot'; // 'hot' | 'new'
  final _tagController = TextEditingController(text: '全部');
  // dynamic tags
  List<WyTagGroup> _tagGroups = const [];
  List<WyTag> _hotTags = const [];
  String _selectedTag = '全部';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initTags();
  }

  @override
  void dispose() {
    _tagController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _initTags() async {
    try {
      final tags = await _wy.getTags();
      setState(() {
        _tagGroups = tags.tags;
        _hotTags = tags.hot;
      });
    } catch (e) {
      // 忽略标签加载错误，仍可手动输入分类
    }
  }

  Future<void> _doSearch() async {
    final tabIndex = _tabController.index;
    if (tabIndex == 0) {
      await _doSearchSongs();
    } else {
      await _doSearchPlaylists();
    }
  }

  Future<void> _doSearchSongs() async {
    setState(() {
      _loadingSongs = true;
      _errorSongs = null;
      _songs = [];
    });
    try {
      final res = await _wy.search(_controller.text, page: 1, limit: 20);
      setState(() => _songs = res.list);
    } catch (e) {
      setState(() => _errorSongs = e.toString());
    } finally {
      setState(() => _loadingSongs = false);
    }
  }

  Future<void> _doSearchPlaylists() async {
    setState(() {
      _loadingPls = true;
      _errorPls = null;
      _playlists = [];
    });
    try {
      final res =
          await _wy.searchPlaylists(_controller.text, page: 1, limit: 20);
      setState(() => _playlists = res.list);
    } catch (e) {
      setState(() => _errorPls = e.toString());
    } finally {
      setState(() => _loadingPls = false);
    }
  }

  Future<void> _loadPlazaPlaylists() async {
    setState(() {
      _loadingPls = true;
      _errorPls = null;
      _playlists = [];
    });
    try {
      final res = await _wy.listPlaylists(
        order: _order,
        tag: _tagController.text.isEmpty ? '全部' : _tagController.text,
        page: 1,
        limit: 30,
      );
      setState(() => _playlists = res.list);
    } catch (e) {
      setState(() => _errorPls = e.toString());
    } finally {
      setState(() => _loadingPls = false);
    }
  }

  void _openDetail(WySongBrief s) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailPage(song: s)),
    );
  }

  void _openPlaylistDetail(WyPlaylistBrief p) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlaylistDetailPage(playlist: p)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WyClient Demo'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: '歌曲'), Tab(text: '歌单')],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: '输入关键词',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _doSearch(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _doSearch,
                  child: const Text('搜索'),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSongsView(),
                _buildPlaylistsView(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSongsView() {
    if (_loadingSongs) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorSongs != null) {
      return Center(
          child: Text(_errorSongs!, style: const TextStyle(color: Colors.red)));
    }
    return ListView.separated(
      itemBuilder: (_, i) {
        final s = _songs[i];
        return ListTile(
          leading: s.img.isNotEmpty
              ? Image.network(s.img, width: 56, height: 56, fit: BoxFit.cover)
              : const Icon(Icons.music_note),
          title: Text(s.name),
          subtitle: Text('${s.singer} · ${s.interval}'),
          onTap: () => _openDetail(s),
        );
      },
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemCount: _songs.length,
    );
  }

  Widget _buildPlaylistsView() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              const Text('排序：'),
              const SizedBox(width: 6),
              DropdownButton<String>(
                value: _order,
                items: const [
                  DropdownMenuItem(value: 'hot', child: Text('最热')),
                  DropdownMenuItem(value: 'new', child: Text('最新')),
                ],
                onChanged: (val) {
                  if (val == null) return;
                  setState(() => _order = val);
                },
              ),
              const SizedBox(width: 12),
              // tag dropdown（优先使用动态标签，其次允许手动输入）
              Expanded(
                child: _tagGroups.isEmpty && _hotTags.isEmpty
                    ? TextField(
                        controller: _tagController,
                        decoration: const InputDecoration(
                          hintText: '分类（如 全部/华语/欧美/...）',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (v) => _selectedTag = v,
                      )
                    : _buildTagSelector(),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _loadPlazaPlaylists,
                icon: const Icon(Icons.public),
                label: const Text('获取歌单'),
              ),
            ],
          ),
        ),
        if (_loadingPls)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        else if (_errorPls != null)
          Expanded(
            child: Center(
              child:
                  Text(_errorPls!, style: const TextStyle(color: Colors.red)),
            ),
          )
        else
          Expanded(
            child: ListView.separated(
              itemBuilder: (_, i) {
                final p = _playlists[i];
                return ListTile(
                  leading: p.coverImgUrl.isNotEmpty
                      ? Image.network(p.coverImgUrl,
                          width: 56, height: 56, fit: BoxFit.cover)
                      : const Icon(Icons.queue_music),
                  title: Text(p.name),
                  subtitle: Text(
                      '曲目: ${p.trackCount} · 播放: ${p.playCount} · 创建者: ${p.creatorName}'),
                  onTap: () => _openPlaylistDetail(p),
                );
              },
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemCount: _playlists.length,
            ),
          ),
      ],
    );
  }

  Widget _buildTagSelector() {
    final groupMenus = _tagGroups
        .map((g) => DropdownMenuItem<String>(
              value: g.name,
              enabled: false,
              child: Text(g.name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ))
        .toList();

    final tagMenus = _tagGroups
        .expand((g) => g.list)
        .map(
            (t) => DropdownMenuItem<String>(value: t.name, child: Text(t.name)))
        .toList();

    final hotMenus = _hotTags
        .map((t) => DropdownMenuItem<String>(
            value: t.name, child: Text('${t.name} (热)')))
        .toList();

    final allMenus = <DropdownMenuItem<String>>[
      const DropdownMenuItem<String>(value: '全部', child: Text('全部')),
      ...groupMenus,
      ...tagMenus,
      if (hotMenus.isNotEmpty)
        const DropdownMenuItem<String>(
            value: '__sep__', enabled: false, child: Divider(height: 1)),
      ...hotMenus,
    ];

    return DropdownButton<String>(
      isExpanded: true,
      value: _selectedTag,
      items: allMenus,
      onChanged: (val) {
        if (val == null) return;
        if (val == '__sep__') return; // ignore separator
        setState(() {
          _selectedTag = val;
          _tagController.text = val;
        });
      },
    );
  }
}

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.song});
  final WySongBrief song;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final _wy = WyClient();
  bool _loading = true;
  String? _error;
  String _lyric = '';
  String _tlyric = '';
  String _rlyric = '';
  List<WyQuality> _qualities = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final lyric = await _wy.getLyric(widget.song.songmid);
      final q = await _wy.getQualityDetail(widget.song.songmid);
      setState(() {
        _lyric = lyric.lyric;
        _tlyric = lyric.tlyric;
        _rlyric = lyric.rlyric;
        _qualities = q.types;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.song;
    return Scaffold(
      appBar: AppBar(title: Text(s.name)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child:
                      Text(_error!, style: const TextStyle(color: Colors.red)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (s.img.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(s.img,
                                  width: 120, height: 120, fit: BoxFit.cover),
                            ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.name,
                                    style:
                                        Theme.of(context).textTheme.titleLarge),
                                const SizedBox(height: 4),
                                Text(s.singer),
                                const SizedBox(height: 4),
                                Text('时长：${s.interval}'),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: _qualities
                                      .map((q) => Chip(
                                          label: Text('${q.type} (${q.size})')))
                                      .toList(),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('【原文歌词】',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(_lyric.isEmpty ? '(无)' : _lyric),
                      if (_tlyric.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text('【翻译】',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(_tlyric),
                      ],
                      if (_rlyric.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text('【罗马音】',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(_rlyric),
                      ],
                    ],
                  ),
                ),
    );
  }
}

class PlaylistDetailPage extends StatefulWidget {
  const PlaylistDetailPage({super.key, required this.playlist});
  final WyPlaylistBrief playlist;

  @override
  State<PlaylistDetailPage> createState() => _PlaylistDetailPageState();
}

class _PlaylistDetailPageState extends State<PlaylistDetailPage> {
  final _wy = WyClient();
  bool _loading = true;
  String? _error;
  List<WySongBrief> _tracks = [];

  String get _link =>
      'https://music.163.com/#/playlist?id=${widget.playlist.id}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _tracks = [];
    });
    try {
      final list = await _wy.getPlaylistTracks(widget.playlist.id, limit: 200);
      setState(() => _tracks = list);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  void _openDetail(WySongBrief s) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailPage(song: s)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playlist = widget.playlist;
    return Scaffold(
      appBar: AppBar(title: Text(playlist.name)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child:
                      Text(_error!, style: const TextStyle(color: Colors.red)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (playlist.coverImgUrl.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(playlist.coverImgUrl,
                                  width: 140, height: 140, fit: BoxFit.cover),
                            ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(playlist.name,
                                    style:
                                        Theme.of(context).textTheme.titleLarge),
                                const SizedBox(height: 4),
                                Text('创建者：${playlist.creatorName}'),
                                const SizedBox(height: 4),
                                Text(
                                    '曲目：${playlist.trackCount} · 播放：${playlist.playCount}'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('歌单链接',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      SelectableText(_link),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: _link));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('链接已复制到剪贴板')),
                            );
                          }
                        },
                        icon: const Icon(Icons.copy),
                        label: const Text('复制链接'),
                      ),
                      if (playlist.description.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text('简介',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(playlist.description),
                      ],
                      const SizedBox(height: 16),
                      Text('曲目列表',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      if (_tracks.isEmpty)
                        const Text('(暂无曲目)')
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (_, i) {
                            final s = _tracks[i];
                            return ListTile(
                              leading: s.img.isNotEmpty
                                  ? Image.network(s.img,
                                      width: 48, height: 48, fit: BoxFit.cover)
                                  : const Icon(Icons.music_note),
                              title: Text(s.name),
                              subtitle: Text('${s.singer} · ${s.interval}'),
                              onTap: () => _openDetail(s),
                            );
                          },
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemCount: _tracks.length,
                        ),
                    ],
                  ),
                ),
    );
  }
}
