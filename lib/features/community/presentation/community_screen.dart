import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../activity/presentation/activity_detail_screen.dart';
import '../data/community_store.dart';
import 'comments_screen.dart';
import 'create_post_screen.dart';
import 'friend_profile_screen.dart';
import 'leaderboard_screen.dart';
import 'notifications_screen.dart';
import 'route_recommendation_screen.dart';
import 'search_friends_screen.dart';
import 'segment_screen.dart';
import 'share_activity_screen.dart';
import 'smartwatch_screen.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final _store = CommunityStore.instance;
  String? _selectedKind; // null = semua, 'activity', 'post'
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFeed();
    _store.fetchUnreadCount();
  }

  Future<void> _loadFeed() async {
    setState(() => _isLoading = true);
    try {
      await _store.fetchFeed(kind: _selectedKind);
    } catch (_) {
      // Biarkan item sebelumnya tampil jika gagal memuat ulang
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _selectKind(String? kind) {
    if (_selectedKind == kind) return;
    setState(() => _selectedKind = kind);
    _loadFeed();
  }

  Future<void> _openCreatePostSheet() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Bagikan ke komunitas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.add_a_photo_outlined,
                      color: AppColors.primary, size: 20),
                ),
                title: const Text(
                  'Post foto',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                subtitle: const Text(
                  'Unggah 1–4 foto momen olahragamu',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
                onTap: () => Navigator.pop(ctx, 'photo'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.directions_run,
                      color: AppColors.primary, size: 20),
                ),
                title: const Text(
                  'Post aktivitas',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                subtitle: const Text(
                  'Pilih aktivitas yang sudah tercatat untuk dibagikan',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
                onTap: () => Navigator.pop(ctx, 'activity'),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted || choice == null) return;

    if (choice == 'photo') {
      final created = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const CreatePostScreen()),
      );
      if (created == true && mounted) {
        if (_selectedKind == 'activity') {
          setState(() => _selectedKind = null);
        }
        await _loadFeed();
      }
    } else if (choice == 'activity') {
      final shared = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const ShareActivityScreen()),
      );
      if (shared == true && mounted) {
        if (_selectedKind == 'post') {
          setState(() => _selectedKind = null);
        }
        await _loadFeed();
      }
    }
  }

  Future<void> _confirmDeletePost(CommunityPost post) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus postingan?'),
        content: const Text('Postingan foto ini akan dihapus permanen.'),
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
      await _store.deletePost(post);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Postingan berhasil dihapus.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus postingan: $e')),
      );
    }
  }

  Future<void> _confirmUnshareActivity(CommunityPost post) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tarik dari komunitas?'),
        content: const Text(
          'Aktivitas ini akan dihapus dari feed komunitas, tetapi tetap tersimpan di riwayat pribadimu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Tarik'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    try {
      await _store.unshareActivityPost(post);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aktivitas ditarik dari komunitas.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menarik aktivitas: $e')),
      );
    }
  }

  Future<void> _confirmDeleteActivity(CommunityPost post) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus aktivitas?'),
        content: const Text(
          'Aktivitas ini akan dihapus permanen dari komunitas dan riwayatmu.',
        ),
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
      await _store.deleteActivityPost(post);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aktivitas berhasil dihapus.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus aktivitas: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final visiblePosts = _store.posts;
        final unreadCount = _store.unreadNotificationCount;

        return SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              await _loadFeed();
              await _store.fetchUnreadCount();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Komunitas',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    Row(
                      children: [
                        InkWell(
                          onTap: _openCreatePostSheet,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.add_a_photo_outlined,
                                    color: Colors.white, size: 15),
                                SizedBox(width: 5),
                                Text(
                                  'Post',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Stack(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.notifications_none,
                                  color: AppColors.textDark, size: 22),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const NotificationsScreen()),
                                );
                              },
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                right: 11,
                                top: 11,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.search,
                              color: AppColors.textDark, size: 22),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const SearchFriendsScreen()),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const Text(
                  'Bergerak bersama, melangkah lebih jauh.',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _FilterPill(
                      label: 'Semua',
                      selected: _selectedKind == null,
                      onTap: () => _selectKind(null),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Aktivitas',
                      selected: _selectedKind == 'activity',
                      onTap: () => _selectKind('activity'),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Foto',
                      selected: _selectedKind == 'post',
                      onTap: () => _selectKind('post'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _QuickChip(
                        icon: Icons.emoji_events_outlined,
                        label: 'Leaderboard',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LeaderboardScreen()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _QuickChip(
                        icon: Icons.timeline,
                        label: 'Segment',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SegmentScreen()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _QuickChip(
                        icon: Icons.alt_route,
                        label: 'Rekomendasi Rute',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const RouteRecommendationScreen()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _QuickChip(
                        icon: Icons.watch_outlined,
                        label: 'Smartwatch',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SmartwatchScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (_isLoading && visiblePosts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (visiblePosts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: Text(
                        _selectedKind == 'post'
                            ? 'Belum ada postingan foto. Bagikan momen olahragamu sekarang!'
                            : 'Belum ada aktivitas di feed. Ikuti teman untuk melihat aktivitas mereka!',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ),
                  )
                else
                  for (final post in visiblePosts) ...[
                    _PostCard(
                      key: ValueKey(post.uniqueKey),
                      post: post,
                      onTapProfile: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                FriendProfileScreen(user: post.user),
                          ),
                        );
                      },
                      onToggleLike: () => _store.toggleLike(post),
                      onOpenComments: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CommentsScreen(post: post),
                          ),
                        );
                      },
                      onOpenActivity: !post.isPhotoPost
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ActivityDetailScreen(
                                    activity: post.toActivity(),
                                    isReadOnly: !post.user.isSelf,
                                  ),
                                ),
                              );
                            }
                          : null,
                      onDelete: post.isPhotoPost && post.user.isSelf
                          ? () => _confirmDeletePost(post)
                          : null,
                      onUnshareActivity: !post.isPhotoPost && post.user.isSelf
                          ? () => _confirmUnshareActivity(post)
                          : null,
                      onDeleteActivity: !post.isPhotoPost && post.user.isSelf
                          ? () => _confirmDeleteActivity(post)
                          : null,
                    ),
                    const SizedBox(height: 14),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 15, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    super.key,
    required this.post,
    required this.onTapProfile,
    required this.onToggleLike,
    required this.onOpenComments,
    this.onOpenActivity,
    this.onDelete,
    this.onUnshareActivity,
    this.onDeleteActivity,
  });

  final CommunityPost post;
  final VoidCallback onTapProfile;
  final VoidCallback onToggleLike;
  final VoidCallback onOpenComments;
  final VoidCallback? onOpenActivity;
  final VoidCallback? onDelete;
  final VoidCallback? onUnshareActivity;
  final VoidCallback? onDeleteActivity;

  @override
  Widget build(BuildContext context) {
    final initial =
        post.user.name.isNotEmpty ? post.user.name[0].toUpperCase() : 'U';
    final photoUrl = post.user.photoUrl.trim();
    final hasPhoto =
        photoUrl.startsWith('http://') || photoUrl.startsWith('https://');
    final totalComments =
        post.comments.isNotEmpty ? post.comments.length : post.commentCount;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onTapProfile,
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                  backgroundImage: hasPhoto ? NetworkImage(photoUrl) : null,
                  onBackgroundImageError: hasPhoto ? (_, _) {} : null,
                  child: hasPhoto
                      ? null
                      : Text(
                          initial,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: onTapProfile,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.user.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              post.metaLabel,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textGrey),
                            ),
                          ),
                          if (post.isPhotoPost) ...[
                            const SizedBox(width: 5),
                            Icon(
                              switch (post.visibility) {
                                'public' => Icons.public,
                                'private' => Icons.lock_outline,
                                _ => Icons.people_outline,
                              },
                              size: 12,
                              color: AppColors.hint,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (onDelete != null ||
                  onUnshareActivity != null ||
                  onDeleteActivity != null)
                PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_horiz,
                    size: 18,
                    color: AppColors.textGrey,
                  ),
                  onSelected: (value) {
                    if (value == 'delete') onDelete?.call();
                    if (value == 'unshare') onUnshareActivity?.call();
                    if (value == 'delete_activity') onDeleteActivity?.call();
                  },
                  itemBuilder: (_) => [
                    if (onDelete != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline,
                                size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text(
                              'Hapus postingan',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    if (onUnshareActivity != null)
                      const PopupMenuItem(
                        value: 'unshare',
                        child: Row(
                          children: [
                            Icon(Icons.visibility_off_outlined,
                                size: 18, color: AppColors.textDark),
                            SizedBox(width: 8),
                            Text('Tarik dari komunitas'),
                          ],
                        ),
                      ),
                    if (onDeleteActivity != null)
                      const PopupMenuItem(
                        value: 'delete_activity',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline,
                                size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text(
                              'Hapus aktivitas',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (post.isPhotoPost) ...[
            if (post.images.isNotEmpty)
              _PostImageCarousel(images: post.images)
            else if (post.imageBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  post.imageBytes!,
                  height: 240,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            if (post.caption != null && post.caption!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                post.caption!,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ] else ...[
            InkWell(
              onTap: onOpenActivity,
              borderRadius: BorderRadius.circular(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  if (post.caption != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      post.caption!,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textGrey),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    height: 125,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9ECE8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CustomPaint(painter: _FeedRoutePainter()),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.play_circle_outline,
                                      size: 13, color: AppColors.primary),
                                  SizedBox(width: 4),
                                  Text(
                                    'Detail & Putar Rute',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Align(
                            alignment: Alignment.bottomRight,
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Text(
                                '© OpenStreetMap',
                                style: TextStyle(
                                    fontSize: 9, color: AppColors.textGrey),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _PostStat(value: post.distance, label: 'Jarak'),
                      _PostStat(value: post.duration, label: 'Durasi'),
                      _PostStat(value: post.pace, label: 'Menit/km'),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AppColors.border),
          ),
          Row(
            children: [
              InkWell(
                onTap: onToggleLike,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                  child: Row(
                    children: [
                      Icon(
                        post.isLiked ? Icons.favorite : Icons.favorite_border,
                        size: 17,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${post.likes} suka',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 22),
              InkWell(
                onTap: onOpenComments,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.chat_bubble_outline,
                        size: 16,
                        color: AppColors.textGrey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$totalComments komentar',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PostImageCarousel extends StatefulWidget {
  const _PostImageCarousel({required this.images});
  final List<PostImageItem> images;

  @override
  State<_PostImageCarousel> createState() => _PostImageCarouselState();
}

class _PostImageCarouselState extends State<_PostImageCarousel> {
  int _index = 0;

  void _openFullScreen(int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _FullScreenPhotoViewer(
          images: widget.images,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.images.length;

    return Column(
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 260,
                width: double.infinity,
                child: total == 1
                    ? GestureDetector(
                        onTap: () => _openFullScreen(0),
                        child: _NetworkPostImage(url: widget.images.first.url),
                      )
                    : PageView.builder(
                        itemCount: total,
                        onPageChanged: (i) => setState(() => _index = i),
                        itemBuilder: (_, i) => GestureDetector(
                          onTap: () => _openFullScreen(i),
                          child: _NetworkPostImage(url: widget.images[i].url),
                        ),
                      ),
              ),
            ),
            if (total > 1)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_index + 1}/$total',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (total > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              total,
              (i) => Container(
                width: i == _index ? 16 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == _index
                      ? AppColors.primary
                      : AppColors.primary.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _FullScreenPhotoViewer extends StatefulWidget {
  const _FullScreenPhotoViewer({
    required this.images,
    required this.initialIndex,
  });

  final List<PostImageItem> images;
  final int initialIndex;

  @override
  State<_FullScreenPhotoViewer> createState() => _FullScreenPhotoViewerState();
}

class _FullScreenPhotoViewerState extends State<_FullScreenPhotoViewer> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.images.length;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: total,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) => InteractiveViewer(
              minScale: 1.0,
              maxScale: 4.0,
              child: Center(
                child: Image.network(
                  widget.images[i].url,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  },
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white54,
                    size: 48,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 26),
                    onPressed: () => Navigator.pop(context),
                  ),
                  if (total > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '${_index + 1}/$total',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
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
  }
}

class _NetworkPostImage extends StatelessWidget {
  const _NetworkPostImage({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: const Color(0xFFE9ECE8),
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
      errorBuilder: (_, _, _) => Container(
        color: const Color(0xFFE9ECE8),
        child: const Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: AppColors.textGrey,
            size: 32,
          ),
        ),
      ),
    );
  }
}

class _PostStat extends StatelessWidget {
  const _PostStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

class _FeedRoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final parkPaint = Paint()..color = const Color(0xFFD5E0D2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width * 0.55, size.height * 0.52),
          width: size.width * 0.55,
          height: size.height * 0.52,
        ),
        const Radius.circular(10),
      ),
      parkPaint,
    );

    final routePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.32, size.height * 0.72)
      ..lineTo(size.width * 0.28, size.height * 0.44)
      ..lineTo(size.width * 0.45, size.height * 0.24)
      ..lineTo(size.width * 0.78, size.height * 0.40)
      ..lineTo(size.width * 0.64, size.height * 0.78)
      ..close();

    canvas.drawPath(path, routePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
