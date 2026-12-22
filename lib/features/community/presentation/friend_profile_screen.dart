import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../activity/presentation/activity_detail_screen.dart';
import '../data/community_store.dart';
import 'comments_screen.dart';

class FriendProfileScreen extends StatefulWidget {
  const FriendProfileScreen({super.key, required this.user});

  final CommunityUser user;

  @override
  State<FriendProfileScreen> createState() => _FriendProfileScreenState();
}

class _FriendProfileScreenState extends State<FriendProfileScreen> {
  final store = CommunityStore.instance;
  late CommunityUser _user;
  List<CommunityPost> _photoPosts = [];
  bool _loadingPosts = true;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadUserProfile(),
      _loadPhotoPosts(),
    ]);
  }

  Future<void> _loadUserProfile() async {
    try {
      final fresh = await store.fetchUserProfile(widget.user.id);
      if (!mounted) return;
      setState(() => _user = fresh);
    } catch (_) {
      // Biarkan data awal jika gagal memuat profil terbaru
    }
  }

  Future<void> _loadPhotoPosts() async {
    try {
      final fetched = await store.fetchUserPosts(widget.user.id);
      if (!mounted) return;
      setState(() => _photoPosts = fetched);
    } catch (_) {
      // Biarkan kosong jika gagal memuat post foto
    } finally {
      if (mounted) setState(() => _loadingPosts = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final activityPosts = store.posts
            .where((p) => !p.isPhotoPost && p.user.id == user.id)
            .toList();
        final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : 'D';
        final photoUrl = user.photoUrl.trim();
        final hasPhoto =
            photoUrl.startsWith('http://') || photoUrl.startsWith('https://');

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
              'Profil teman',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            titleSpacing: 0,
          ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 34,
                          backgroundColor:
                              AppColors.primary.withValues(alpha: 0.15),
                          backgroundImage:
                              hasPhoto ? NetworkImage(photoUrl) : null,
                          onBackgroundImageError: hasPhoto ? (_, _) {} : null,
                          child: hasPhoto
                              ? null
                              : Text(
                                  initial,
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user.city.isNotEmpty
                                    ? '${user.username} · ${user.city}'
                                    : user.username,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textGrey,
                                ),
                              ),
                              if (user.bio.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  user.bio,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _MiniStat(
                              value: '${user.followers}', label: 'Pengikut'),
                          _MiniStat(
                              value: '${user.following}', label: 'Mengikuti'),
                          _MiniStat(
                              value: '${user.activitiesCount}',
                              label: 'Aktivitas'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!user.isSelf)
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton(
                          onPressed: () => store.toggleFollow(user),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: user.isFollowing
                                ? AppColors.primary.withValues(alpha: 0.14)
                                : AppColors.primary,
                            foregroundColor: user.isFollowing
                                ? AppColors.primary
                                : Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            user.isFollowing ? 'Mengikuti' : 'Ikuti',
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    const Text(
                      'Postingan foto',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_loadingPosts)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      )
                    else if (_photoPosts.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Belum ada postingan foto.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textGrey,
                          ),
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 6,
                        ),
                        itemCount: _photoPosts.length,
                        itemBuilder: (_, index) {
                          final post = _photoPosts[index];
                          final thumb = post.images.isNotEmpty
                              ? post.images.first.url
                              : '';
                          return InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CommentsScreen(post: post),
                              ),
                            ),
                            borderRadius: BorderRadius.circular(10),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: thumb.isNotEmpty
                                      ? Image.network(
                                          thumb,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) =>
                                              Container(
                                            color: const Color(0xFFE9ECE8),
                                            child: const Icon(
                                              Icons.broken_image_outlined,
                                              color: AppColors.textGrey,
                                            ),
                                          ),
                                        )
                                      : Container(
                                          color: const Color(0xFFE9ECE8),
                                          child: const Icon(
                                            Icons.photo_outlined,
                                            color: AppColors.textGrey,
                                          ),
                                        ),
                                ),
                                if (post.images.length > 1)
                                  const Positioned(
                                    top: 6,
                                    right: 6,
                                    child: Icon(
                                      Icons.collections_rounded,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    if (activityPosts.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Aktivitas publik',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            'Terbaru',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (final post in activityPosts) ...[
                        InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ActivityDetailScreen(
                                activity: post.toActivity(),
                                isReadOnly: !post.user.isSelf,
                              ),
                            ),
                          ),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  post.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  post.metaLabel,
                                  style: const TextStyle(
                                      fontSize: 11, color: AppColors.textGrey),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  height: 120,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE9ECE8),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(
                                    child: Icon(Icons.map_outlined,
                                        color: AppColors.primary, size: 36),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _MiniStat(
                                          value: post.distance, label: 'Jarak'),
                                    ),
                                    Expanded(
                                      child: _MiniStat(
                                          value: post.duration, label: 'Durasi'),
                                    ),
                                    Expanded(
                                      child: _MiniStat(
                                          value: post.pace, label: 'Menit/km'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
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
          style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
        ),
      ],
    );
  }
}
