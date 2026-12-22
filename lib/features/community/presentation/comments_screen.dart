import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../profile/data/profile_store.dart';
import '../data/community_store.dart';

class CommentsScreen extends StatefulWidget {
  const CommentsScreen({super.key, required this.post});

  final CommunityPost post;

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final _store = CommunityStore.instance;
  final _commentCtrl = TextEditingController();
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    try {
      await _store.fetchComments(widget.post);
    } catch (_) {
      // Biarkan UI menampilkan list kosong / komentar yang ada jika gagal
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    _commentCtrl.clear();
    FocusScope.of(context).unfocus();

    try {
      await _store.addComment(widget.post, text);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengirim komentar: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _confirmDeleteComment(ActivityComment comment) async {
    if (comment.id == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus komentar?'),
        content: const Text('Komentar ini akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    try {
      await _store.deleteComment(widget.post, comment.id!);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus komentar: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final myId = ProfileStore.instance.userId?.toString();
    final myInitial = ProfileStore.instance.displayName.isNotEmpty
        ? ProfileStore.instance.displayName[0].toUpperCase()
        : 'R';
    final isPhotoPost = widget.post.isPhotoPost;
    final thumbUrl =
        isPhotoPost && widget.post.images.isNotEmpty
            ? widget.post.images.first.url
            : '';

    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final comments = widget.post.comments;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Komentar',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            titleSpacing: 0,
          ),
          body: Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadComments,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    children: [
                      // Kartu ringkasan aktivitas / post foto di atas
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: thumbUrl.isNotEmpty
                                  ? Image.network(
                                      thumbUrl,
                                      width: 48,
                                      height: 48,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(
                                        width: 48,
                                        height: 48,
                                        color: const Color(0xFFE9ECE8),
                                        child: const Icon(
                                          Icons.photo_outlined,
                                          color: AppColors.primary,
                                          size: 22,
                                        ),
                                      ),
                                    )
                                  : Container(
                                      width: 48,
                                      height: 48,
                                      color: const Color(0xFFE9ECE8),
                                      child: Icon(
                                        isPhotoPost
                                            ? Icons.photo_outlined
                                            : Icons.route_outlined,
                                        color: AppColors.primary,
                                        size: 24,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.post.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    isPhotoPost
                                        ? widget.post.user.name
                                        : '${widget.post.user.name} · ${widget.post.distance}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textGrey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        '${comments.length} komentar',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_isLoading && comments.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (comments.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text(
                              'Belum ada komentar. Jadilah yang pertama!',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ),
                        )
                      else
                        for (int i = 0; i < comments.length; i++) ...[
                          _CommentTile(
                            comment: comments[i],
                            canDelete: comments[i].id != null &&
                                ((myId != null &&
                                        comments[i].authorId == myId) ||
                                    widget.post.user.isSelf),
                            onDelete: () => _confirmDeleteComment(comments[i]),
                          ),
                          if (i < comments.length - 1)
                            const Divider(height: 22, color: AppColors.border),
                        ],
                    ],
                  ),
                ),
              ),
              // Input komentar di bagian bawah
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 17,
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.15),
                        child: Text(
                          myInitial,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: TextField(
                            controller: _commentCtrl,
                            style: const TextStyle(fontSize: 13),
                            onSubmitted: (_) => _submitComment(),
                            decoration: const InputDecoration(
                              hintText: 'Tulis komentar...',
                              hintStyle: TextStyle(
                                fontSize: 13,
                                color: AppColors.hint,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 11),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: _isSubmitting ? null : _submitComment,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _isSubmitting
                                ? AppColors.primary.withValues(alpha: 0.5)
                                : AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: _isSubmitting
                              ? const Padding(
                                  padding: EdgeInsets.all(11),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.send_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.canDelete,
    required this.onDelete,
  });

  final ActivityComment comment;
  final bool canDelete;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final initial = comment.authorName.isNotEmpty
        ? comment.authorName[0].toUpperCase()
        : 'U';
    final photo = comment.authorPhotoUrl.trim();
    final hasPhoto =
        photo.startsWith('http://') || photo.startsWith('https://');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 17,
          backgroundColor: AppColors.primary.withValues(alpha: 0.14),
          backgroundImage: hasPhoto ? NetworkImage(photo) : null,
          onBackgroundImageError: hasPhoto ? (_, _) {} : null,
          child: hasPhoto
              ? null
              : Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                comment.authorName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                comment.text,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.35,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                comment.timeAgo,
                style: const TextStyle(fontSize: 11, color: AppColors.hint),
              ),
            ],
          ),
        ),
        if (canDelete)
          IconButton(
            icon: const Icon(Icons.delete_outline,
                size: 18, color: AppColors.hint),
            onPressed: onDelete,
            tooltip: 'Hapus komentar',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
      ],
    );
  }
}
