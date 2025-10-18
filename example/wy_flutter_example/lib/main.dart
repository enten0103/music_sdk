import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:music_sdk/music_sdk.dart';

void main() {
  runApp(const WyDemoApp());
}

class WyDemoApp extends StatefulWidget {
  const WyDemoApp({super.key});

  @override
  State<WyDemoApp> createState() => _WyDemoAppState();
}

class _WyDemoAppState extends State<WyDemoApp> {
  late MusicClient _client;

  @override
  void initState() {
    super.initState();
    _client = TxAdapter(TxClient());
  }

  void _switchSource(MusicSource src) {
    print(src);
    setState(() {
      _client =
          src == MusicSource.tx ? TxAdapter(TxClient()) : WyAdapter(WyClient());
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MusicClient Demo',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.red),
      home: SearchPage(client: _client, onSwitch: _switchSource),
    );
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, required this.client, required this.onSwitch});
  final MusicClient client;
  final void Function(MusicSource) onSwitch;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController(text: '周杰伦');
  late final TabController _tabController;
  // songs state
  bool _loadingSongs = false;
  String? _errorSongs;
  List<SongBriefCommon> _songs = [];
  // playlists state
  bool _loadingPls = false;
  String? _errorPls;
  List<PlaylistBriefCommon> _playlists = [];
  // plaza mode (最热/最新/按标签)
  bool _plazaMode = false; // false=搜索模式, true=广场模式
  String _order = 'hot'; // 'hot' | 'new'
  List<_TagItem> _tags = [];
  _TagItem? _selectedTag;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _doSearch() async {
    final tabIndex = _tabController.index;
    if (tabIndex == 0) {
      await _doSearchSongs();
    } else {
      if (_plazaMode) {
        await _doLoadPlaza();
      } else {
        await _doSearchPlaylists();
      }
    }
  }

  Future<void> _doSearchSongs() async {
    setState(() {
      _loadingSongs = true;
      _errorSongs = null;
      _songs = [];
    });
    try {
      final res =
          await widget.client.search(_controller.text, page: 1, limit: 20);
      setState(() => _songs = res.items);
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
      final res = await widget.client
          .searchPlaylists(_controller.text, page: 1, limit: 20);
      setState(() => _playlists = res.items);
    } catch (e) {
      setState(() => _errorPls = e.toString());
    } finally {
      setState(() => _loadingPls = false);
    }
  }

  Future<void> _ensureTagsLoaded() async {
    if (_tags.isNotEmpty) return;
    try {
      // 为简化，在示例中直接调用具体客户端，而不走 MusicClient 接口
      if (widget.client.source == MusicSource.wy) {
        final wy = WyClient();
        final tags = await wy.getTags();
        final list = <_TagItem>[];
        list.add(const _TagItem(id: '', name: '全部'));
        for (final g in tags.tags) {
          for (final t in g.list) {
            list.add(_TagItem(id: t.id, name: t.name));
          }
        }
        setState(() {
          _tags = list;
          _selectedTag = _tags.first;
        });
      } else {
        final tx = TxClient();
        final tags = await tx.getTags();
        final list = <_TagItem>[];
        list.add(const _TagItem(id: '', name: '全部'));
        for (final g in tags.tags) {
          for (final t in g.list) {
            list.add(_TagItem(id: t.id, name: t.name));
          }
        }
        // 热门标签合并（去重）
        final exist = list.map((e) => e.id).toSet();
        for (final t in tags.hot) {
          if (!exist.contains(t.id)) list.add(_TagItem(id: t.id, name: t.name));
        }
        setState(() {
          _tags = list;
          _selectedTag = _tags.first;
        });
      }
    } catch (e) {
      // 标签加载失败不阻塞后续流程，仅提示
      setState(() => _errorPls = '加载标签失败: $e');
    }
  }

  Future<void> _doLoadPlaza() async {
    setState(() {
      _loadingPls = true;
      _errorPls = null;
      _playlists = [];
    });
    try {
      if (widget.client.source == MusicSource.wy) {
        final wy = WyClient();
        final tagName = _selectedTag?.name ?? '全部';
        final res = await wy.listPlaylists(
          order: _order,
          tag: tagName,
          page: 1,
          limit: 30,
        );
        final items = res.list
            .map((p) => PlaylistBriefCommon(
                  id: p.id.toString(),
                  name: p.name,
                  coverUrl: p.coverImgUrl,
                  creator: p.creatorName,
                  trackCount: p.trackCount,
                  playCount: p.playCount,
                  source: MusicSource.wy,
                ))
            .toList();
        setState(() => _playlists = items);
      } else {
        final tx = TxClient();
        final sortId = _order == 'hot' ? 5 : 2;
        final tagId =
            (_selectedTag?.id ?? '').isEmpty ? null : _selectedTag!.id;
        final res = await tx.listPlaylists(
          sortId: sortId,
          tagId: tagId,
          page: 1,
          limit: 36,
        );
        final items = res.items
            .map((p) => PlaylistBriefCommon(
                  id: p.disstid,
                  name: p.name,
                  coverUrl: p.cover,
                  creator: p.creator,
                  trackCount: p.trackCount,
                  playCount: p.playCount,
                  source: MusicSource.tx,
                ))
            .toList();
        setState(() => _playlists = items);
      }
    } catch (e) {
      setState(() => _errorPls = e.toString());
    } finally {
      setState(() => _loadingPls = false);
    }
  }

  void _openDetail(SongBriefCommon s) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => DetailPage(client: widget.client, song: s)),
    );
  }

  void _openPlaylistDetail(PlaylistBriefCommon p) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) =>
              PlaylistDetailPage(client: widget.client, playlist: p)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MusicClient Demo'),
        actions: [
          PopupMenuButton<MusicSource>(
            onSelected: widget.onSwitch,
            itemBuilder: (context) => const [
              PopupMenuItem(value: MusicSource.wy, child: Text('网易云 (wy)')),
              PopupMenuItem(value: MusicSource.tx, child: Text('QQ音乐 (tx)')),
            ],
            icon: const Icon(Icons.swap_horiz),
            tooltip: '切换源',
          ),
        ],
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
                _buildPlaylistsContainer(),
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
          leading: s.picUrl.isNotEmpty
              ? Image.network(s.picUrl,
                  width: 56, height: 56, fit: BoxFit.cover)
              : const Icon(Icons.music_note),
          title: Text(s.name),
          subtitle: Text('${s.artists.join('/')} · '
              '${s.duration.inMinutes}:${(s.duration.inSeconds % 60).toString().padLeft(2, '0')}'),
          onTap: () => _openDetail(s),
        );
      },
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemCount: _songs.length,
    );
  }

  Widget _buildPlaylistsView() {
    if (_loadingPls) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorPls != null) {
      return Center(
          child: Text(_errorPls!, style: const TextStyle(color: Colors.red)));
    }
    return ListView.separated(
      itemBuilder: (_, i) {
        final p = _playlists[i];
        return ListTile(
          leading: p.coverUrl.isNotEmpty
              ? Image.network(p.coverUrl,
                  width: 56, height: 56, fit: BoxFit.cover)
              : const Icon(Icons.queue_music),
          title: Text(p.name),
          subtitle:
              Text('曲目: ${p.trackCount ?? '-'} · 播放: ${p.playCount ?? '-'}'),
          onTap: () => _openPlaylistDetail(p),
        );
      },
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemCount: _playlists.length,
    );
  }

  Widget _buildPlaylistsContainer() {
    return Column(
      children: [
        // 模式切换（搜索 / 广场）和广场筛选
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('搜索'),
                selected: !_plazaMode,
                onSelected: (v) {
                  if (v) setState(() => _plazaMode = false);
                },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('广场'),
                selected: _plazaMode,
                onSelected: (v) async {
                  if (v) {
                    setState(() => _plazaMode = true);
                    await _ensureTagsLoaded();
                  }
                },
              ),
              const Spacer(),
              if (_plazaMode) ...[
                DropdownButton<String>(
                  value: _order,
                  items: const [
                    DropdownMenuItem(value: 'hot', child: Text('最热')),
                    DropdownMenuItem(value: 'new', child: Text('最新')),
                  ],
                  onChanged: (v) async {
                    if (v == null) return;
                    setState(() => _order = v);
                    await _doLoadPlaza();
                  },
                ),
                const SizedBox(width: 8),
                DropdownButton<_TagItem>(
                  value: _selectedTag,
                  hint: const Text('选择标签'),
                  items: _tags
                      .map((t) =>
                          DropdownMenuItem(value: t, child: Text(t.name)))
                      .toList(),
                  onChanged: (v) async {
                    setState(() => _selectedTag = v);
                    await _doLoadPlaza();
                  },
                ),
              ],
            ],
          ),
        ),
        Expanded(child: _buildPlaylistsView()),
      ],
    );
  }
}

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.client, required this.song});
  final MusicClient client;
  final SongBriefCommon song;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _loading = true;
  String? _error;
  String _lyric = '';
  String _tlyric = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final lyric = await widget.client.getLyric(widget.song.id);
      setState(() {
        _lyric = lyric.lyric;
        _tlyric = lyric.tlyric ?? '';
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
                          if (s.picUrl.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(s.picUrl,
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
                                Text(s.artists.join('/')),
                                const SizedBox(height: 4),
                                Text('时长：${s.duration.inMinutes}:'
                                    '${(s.duration.inSeconds % 60).toString().padLeft(2, '0')}'),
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
                    ],
                  ),
                ),
    );
  }
}

class PlaylistDetailPage extends StatefulWidget {
  const PlaylistDetailPage(
      {super.key, required this.client, required this.playlist});
  final MusicClient client;
  final PlaylistBriefCommon playlist;

  @override
  State<PlaylistDetailPage> createState() => _PlaylistDetailPageState();
}

class _PlaylistDetailPageState extends State<PlaylistDetailPage> {
  bool _loading = true;
  String? _error;
  List<SongBriefCommon> _tracks = [];

  String get _link => widget.playlist.source == MusicSource.wy
      ? 'https://music.163.com/#/playlist?id=${widget.playlist.id}'
      : 'https://y.qq.com/n/ryqq/playlist/${widget.playlist.id}';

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
      final list =
          await widget.client.getPlaylistTracks(widget.playlist.id, limit: 200);
      setState(() => _tracks = list);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  void _openDetail(SongBriefCommon s) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => DetailPage(client: widget.client, song: s)),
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
                          if (playlist.coverUrl.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(playlist.coverUrl,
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
                                if (playlist.creator?.isNotEmpty == true)
                                  Text('创建者：${playlist.creator}'),
                                const SizedBox(height: 4),
                                Text(
                                    '曲目：${playlist.trackCount ?? '-'} · 播放：${playlist.playCount ?? '-'}'),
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
                      // 通用模型不含简介，省略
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
                              leading: s.picUrl.isNotEmpty
                                  ? Image.network(s.picUrl,
                                      width: 48, height: 48, fit: BoxFit.cover)
                                  : const Icon(Icons.music_note),
                              title: Text(s.name),
                              subtitle: Text('${s.artists.join('/')} · '
                                  '${s.duration.inMinutes}:${(s.duration.inSeconds % 60).toString().padLeft(2, '0')}'),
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

class _TagItem {
  final String id;
  final String name;
  const _TagItem({required this.id, required this.name});
  @override
  String toString() => name;
}
