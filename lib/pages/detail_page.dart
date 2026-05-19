import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/game_model.dart';
import '../services/api_service.dart';

class DetailPage extends StatefulWidget {
  final int gameId;
  const DetailPage({super.key, required this.gameId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Map<String, dynamic>? _gameDetail;
  bool _isLoading = true;
  String? _errorMsg;

  late Box<GameModel> _libraryBox;

  @override
  void initState() {
    super.initState();
    _libraryBox = Hive.box<GameModel>('library');
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMsg = null;
      });
      final detail = await ApiService.fetchGameDetail(widget.gameId);
      setState(() {
        _gameDetail = detail;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMsg = 'Gagal memuat detail game.';
        _isLoading = false;
      });
    }
  }

  bool get _isInLibrary => _libraryBox.containsKey(widget.gameId);

  void _toggleLibrary() {
    if (_gameDetail == null) return;

    if (_isInLibrary) {
      _libraryBox.delete(widget.gameId);
      _showSnackBar('Game dihapus dari library');
    } else {
      final game = GameModel(
        id: _gameDetail!['id'] ?? widget.gameId,
        title: _gameDetail!['title'] ?? '',
        thumbnail: _gameDetail!['thumbnail'] ?? '',
        genre: _gameDetail!['genre'] ?? '',
        platform: _gameDetail!['platform'] ?? '',
      );
      _libraryBox.put(widget.gameId, game);
      _showSnackBar('Game ditambahkan ke library!');
    }
    setState(() {});
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _gameDetail?['title'] ?? 'Detail',
          style: const TextStyle(fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF00C896)),
            SizedBox(height: 16),
            Text('Memuat detail game...', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    if (_errorMsg != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(_errorMsg!, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadDetail,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (_gameDetail == null) return const SizedBox();

    final d = _gameDetail!;
    final screenshots =
        (d['screenshots'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ??
        [];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            height: 220,
            child:
                d['thumbnail'] != null && d['thumbnail'].toString().isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: d['thumbnail'].toString(),
                    fit: BoxFit.cover,
                    placeholder: (_, __) =>
                        Container(color: const Color(0xFF2A2A2A)),
                    errorWidget: (_, __, ___) => Container(
                      color: const Color(0xFF2A2A2A),
                      child: const Icon(
                        Icons.videogame_asset,
                        size: 80,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : Container(
                    color: const Color(0xFF2A2A2A),
                    child: const Icon(
                      Icons.videogame_asset,
                      size: 80,
                      color: Colors.grey,
                    ),
                  ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    _buildChip(d['genre']?.toString() ?? ''),
                    _buildChip(
                      d['platform']?.toString() ?? '',
                      color: const Color(0xFF3A7BD5),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Text(
                  d['title']?.toString() ?? '',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    _buildInfoCol(
                      'Release Date',
                      d['release_date']?.toString() ?? '-',
                    ),
                    _buildInfoCol(
                      'Publisher',
                      d['publisher']?.toString() ?? '-',
                    ),
                    _buildInfoCol(
                      'Developer',
                      d['developer']?.toString() ?? '-',
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _toggleLibrary,
                    icon: Icon(
                      _isInLibrary ? Icons.check : Icons.add,
                      size: 20,
                    ),
                    label: Text(_isInLibrary ? 'In Library' : 'Get'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isInLibrary
                          ? const Color(0xFF2A2A2A)
                          : Colors.indigo,
                      foregroundColor: _isInLibrary
                          ? Colors.indigo
                          : Colors.white,
                      side: _isInLibrary
                          ? const BorderSide(color: Color(0xFF00C896))
                          : null,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                if (screenshots.isNotEmpty) ...[
                  const Text(
                    'Screenshots',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 140,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: screenshots.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final imgUrl =
                            screenshots[i]['image']?.toString() ?? '';
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                            imageUrl: imgUrl,
                            width: 220,
                            height: 140,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              width: 220,
                              height: 140,
                              color: const Color(0xFF2A2A2A),
                            ),
                            errorWidget: (_, __, ___) => Container(
                              width: 220,
                              height: 140,
                              color: const Color(0xFF2A2A2A),
                              child: const Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                const Text(
                  'Overview',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  d['description']?.toString() ?? 'Tidak ada deskripsi.',
                  style: TextStyle(
                    color: Colors.grey[300],
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, {Color color = const Color(0xFF00C896)}) {
    if (label.isEmpty) return const SizedBox();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildInfoCol(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
