import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

/// AniList-powered discovery and trace.moe screenshot recognition.
class AnimeToolsScreen extends StatefulWidget {
  const AnimeToolsScreen({super.key});

  @override
  State<AnimeToolsScreen> createState() => _AnimeToolsScreenState();
}

class _AnimeToolsScreenState extends State<AnimeToolsScreen> {
  final _searchController = TextEditingController();
  bool _searching = false;
  bool _tracing = false;
  String? _error;
  List<Map<String, dynamic>> _anime = [];
  List<Map<String, dynamic>> _matches = [];

  static const _aniListQuery = r'''
    query ($search: String) {
      Page(page: 1, perPage: 12) {
        media(search: $search, type: ANIME, sort: SEARCH_MATCH) {
          id
          title { romaji english native }
          coverImage { large }
          description(asHtml: false)
          episodes
          averageScore
          bannerImage
          format
          status
          seasonYear
          genres
          siteUrl
        }
      }
    }
  ''';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchAniList() async {
    final term = _searchController.text.trim();
    if (term.isEmpty) return;
    setState(() {
      _searching = true;
      _error = null;
      _anime = [];
    });
    try {
      final response = await http
          .post(
            Uri.parse('https://graphql.anilist.co'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'query': _aniListQuery,
              'variables': {'search': term},
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception('AniList returned HTTP ${response.statusCode}.');
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (body['errors'] != null) throw Exception('AniList search failed.');
      final page = (body['data'] as Map)['Page'] as Map;
      final items = (page['media'] as List).cast<Map<String, dynamic>>();
      if (mounted) setState(() => _anime = items);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _openAniList(String? url) async {
    if (url == null || url.isEmpty) return;
    try {
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open AniList link.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open AniList link.')),
        );
      }
    }
  }

  Future<void> _traceScreenshot() async {
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (!mounted || picked == null || picked.files.isEmpty) return;

      final file = picked.files.single;
      final bytes = file.bytes;
      if (bytes == null) {
        setState(() => _error = 'Could not read the selected image.');
        return;
      }

      setState(() {
        _tracing = true;
        _error = null;
        _matches = [];
      });

      try {
        final request = http.MultipartRequest(
          'POST',
          Uri.parse('https://api.trace.moe/search?anilistInfo'),
        )..files.add(
            http.MultipartFile.fromBytes('image', bytes, filename: file.name),
          );
        final streamed = await request.send().timeout(
          const Duration(seconds: 45),
        );
        final response = await http.Response.fromStream(streamed);
        if (response.statusCode != 200) {
          final detail = response.body.length > 180
              ? response.body.substring(0, 180)
              : response.body;
          throw Exception(
            'trace.moe returned HTTP ${response.statusCode}: $detail',
          );
        }
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final results = (body['result'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList();
        if (mounted) setState(() => _matches = results);
      } catch (e) {
        if (mounted) setState(() => _error = e.toString());
      } finally {
        if (mounted) setState(() => _tracing = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Image selection failed: $e');
      }
    }
  }

  String _title(Map data) {
    final title = data['title'];
    if (title is Map) {
      return (title['english'] ?? title['romaji'] ?? title['native'] ?? 'Unknown anime').toString();
    }
    return 'Unknown anime';
  }

  Widget _infoChip(IconData icon, String label) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13),
            const SizedBox(width: 4),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }

  String _time(dynamic seconds) {
    final value = (seconds is num ? seconds : 0).floor();
    final minutes = value ~/ 60;
    return '${minutes.toString().padLeft(2, '0')}:${(value % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Anime tools')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Text('Discover anime', style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text('Search AniList’s public anime catalogue.',
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _searchAniList(),
                  decoration: const InputDecoration(
                    hintText: 'Search anime titles',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _searching ? null : _searchAniList,
                icon: _searching
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.arrow_forward),
              ),
            ],
          ),
          if (_searching) const LinearProgressIndicator(),
          if (_anime.isEmpty &&
              !_searching &&
              _searchController.text.trim().isNotEmpty &&
              _error == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text('No anime found. Try another title.'),
            ),
          if (_anime.isNotEmpty) ...[
            const SizedBox(height: 12),
            ..._anime.map((item) {
              final cover = (item['coverImage'] as Map?)?['large'] as String?;
              final banner = item['bannerImage'] as String?;
              final score = item['averageScore'];
              final year = item['seasonYear'];
              final format = item['format']?.toString().replaceAll('_', ' ');
              final status = item['status']?.toString().replaceAll('_', ' ');
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    final url = item['siteUrl'] as String?;
                    if (url != null) _openAniList(url);
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (banner != null)
                        SizedBox(
                          height: 112,
                          width: double.infinity,
                          child: Image.network(
                            banner,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(9),
                              child: cover == null
                                  ? Container(
                                      width: 76,
                                      height: 104,
                                      color: theme.colorScheme.surfaceContainerHighest,
                                      child: const Icon(Icons.movie),
                                    )
                                  : Image.network(
                                      cover,
                                      width: 76,
                                      height: 104,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(
                                        width: 76,
                                        height: 104,
                                        color: theme.colorScheme.surfaceContainerHighest,
                                        child: const Icon(Icons.broken_image),
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _title(item),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      if (score != null)
                                        _infoChip(Icons.star_rounded, '${(score / 10).toStringAsFixed(1)}/10'),
                                      if (year != null)
                                        _infoChip(Icons.calendar_month, year.toString()),
                                      if (format != null)
                                        _infoChip(Icons.movie_outlined, format),
                                    ],
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    [
                                      if (item['episodes'] != null) '${item['episodes']} episodes',
                                      if (status != null) status,
                                    ].join(' • '),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.open_in_new, size: 18),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
          const SizedBox(height: 28),
          Text('Find anime from a screenshot',
              style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Choose a frame from an episode. trace.moe compares it with indexed anime scenes and returns the likely title, episode and timestamp.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _tracing ? null : _traceScreenshot,
            icon: _tracing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.image_search),
            label: Text(_tracing ? 'Searching screenshot…' : 'Choose screenshot'),
          ),
          if (_matches.isNotEmpty) ...[
            const SizedBox(height: 12),
            ..._matches.take(5).map((match) {
              final info = match['anilist'] is Map
                  ? match['anilist'] as Map
                  : <String, dynamic>{};
              final title = _title(info);
              final episode = match['episode']?.toString() ?? '?';
              final at = _time(match['at']);
              final similarity = match['similarity'];
              final image = match['image'] as String?;
              return Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (image != null)
                      Image.network(
                        image,
                        width: double.infinity,
                        height: 170,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox(height: 80),
                      ),
                    ListTile(
                      title: Text(title),
                      subtitle: Text(
                        'Episode $episode • $at'
                        '${similarity is num ? ' • ${(similarity * 100).toStringAsFixed(1)}% match' : ''}',
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 12),
          Text(
            'Powered by AniList and trace.moe. Public catalogue/search requests; availability and quotas depend on each service.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
