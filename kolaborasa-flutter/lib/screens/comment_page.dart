import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../services/comment_service.dart';

class CommentPage extends StatefulWidget {
  final int ideaId;
  final int userId;

  const CommentPage({
    super.key,
    required this.ideaId,
    required this.userId,
  });

  @override
  State<CommentPage> createState() => _CommentPageState();
}

class _CommentPageState extends State<CommentPage> {
  late final CommentService commentService;

  final TextEditingController commentController =
      TextEditingController();

  List<dynamic> comments = [];

  int rating = 5;
  bool loading = false;
  bool sending = false;

  @override
  void initState() {
    super.initState();

    commentService = CommentService(
      ApiClient.instance.dio,
    );

    getComments();
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  // Mengambil komentar
  Future<void> getComments() async {
    if (!mounted) return;

    setState(() => loading = true);

    try {
      final result =
          await commentService.getComments(widget.ideaId);

      if (!mounted) return;

      setState(() {
        comments = result;
      });
    } catch (e) {
      showMessage('Gagal mengambil komentar: $e');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  // Mengirim komentar
  Future<void> sendComment() async {
    if (commentController.text.trim().isEmpty) {
      showMessage('Komentar tidak boleh kosong');
      return;
    }

    setState(() => sending = true);

    try {
      await commentService.addComment(
        ideaId: widget.ideaId,
        userId: widget.userId,
        content: commentController.text.trim(),
        rating: rating,
      );

      if (!mounted) return;

      commentController.clear();

      await getComments();

      showMessage('Komentar berhasil ditambahkan');
    } catch (e) {
      showMessage('Gagal mengirim komentar: $e');
    } finally {
      if (mounted) {
        setState(() => sending = false);
      }
    }
  }

  // Like dan unlike komentar
  Future<void> likeComment(int commentId) async {
    try {
      final result = await commentService.toggleLike(
        commentId: commentId,
        userId: widget.userId,
      );

      await getComments();

      showMessage(
        result['message']?.toString() ??
            'Berhasil memperbarui like',
      );
    } catch (e) {
      showMessage('Gagal memberikan like: $e');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Komentar'),
      ),
      body: Column(
        children: [
          Expanded(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : comments.isEmpty
                    ? const Center(
                        child: Text('Belum ada komentar'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: comments.length,
                        itemBuilder: (context, index) {
                          final item = comments[index];
                          final user = item['user'] ?? {};

                          final commentId =
                              int.parse(item['id'].toString());

                          final jumlahLike =
                              item['likes_count'] ?? 0;

                          return Card(
                            margin: const EdgeInsets.only(
                              bottom: 12,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user['name']?.toString() ??
                                        'Pengguna',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    item['content']?.toString() ?? '',
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Rating: ${item['rating'] ?? 5}/5',
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.end,
                                    children: [
                                      IconButton(
                                        onPressed: () =>
                                            likeComment(commentId),
                                        icon: const Icon(
                                          Icons.thumb_up_alt_outlined,
                                        ),
                                      ),
                                      Text('$jumlahLike'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),

          // Form tambah komentar
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DropdownButtonFormField<int>(
                  initialValue: rating,
                  decoration: const InputDecoration(
                    labelText: 'Rating',
                  ),
                  items: List.generate(
                    5,
                    (index) => DropdownMenuItem<int>(
                      value: index + 1,
                      child: Text('${index + 1} Bintang'),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      rating = value ?? 5;
                    });
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: commentController,
                  decoration: const InputDecoration(
                    hintText: 'Tulis komentar...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: sending ? null : sendComment,
                    child: Text(
                      sending
                          ? 'Mengirim...'
                          : 'Kirim Komentar',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}