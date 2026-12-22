import 'package:flutter/foundation.dart';
import '../../../core/services/api_client.dart';
import '../../../core/utils/formatters.dart';
import '../../activity/data/activity_repository.dart';
import '../../activity/domain/activity.dart';
import '../../profile/data/profile_store.dart';

class PostImageItem {
  const PostImageItem({
    required this.url,
    required this.width,
    required this.height,
  });

  final String url;
  final int width;
  final int height;
}

class CommunityUser {
  CommunityUser({
    required this.id,
    required this.name,
    required this.username,
    required this.city,
    required this.bio,
    required this.followers,
    required this.following,
    required this.activitiesCount,
    this.photoUrl = '',
    this.isFollowing = false,
    this.isSelf = false,
  });

  final String id;
  final String name;
  final String username;
  final String city;
  final String bio;
  final String photoUrl;
  int followers;
  final int following;
  final int activitiesCount;
  bool isFollowing;
  final bool isSelf;

  factory CommunityUser.fromApi(Map<String, dynamic> m) {
    final id = m['id']?.toString() ?? '';
    final name = m['name']?.toString() ?? 'Pengguna';
    final selfId = ProfileStore.instance.userId?.toString();
    final isSelf = m['is_self'] == true || (selfId != null && selfId == id);
    return CommunityUser(
      id: id,
      name: name,
      username: '@${name.toLowerCase().replaceAll(' ', '')}',
      city: '',
      bio: '',
      photoUrl: ApiClient.resolveMediaUrl(m['photo_url']?.toString() ?? ''),
      followers: (m['followers_count'] as num?)?.toInt() ?? 0,
      following: (m['following_count'] as num?)?.toInt() ?? 0,
      activitiesCount: (m['activities_count'] as num?)?.toInt() ?? 0,
      isFollowing: m['is_following'] == true,
      isSelf: isSelf,
    );
  }
}

class ActivityComment {
  const ActivityComment({
    this.id,
    this.authorId,
    required this.authorName,
    this.authorPhotoUrl = '',
    required this.text,
    required this.timeAgo,
  });

  final String? id;
  final String? authorId;
  final String authorName;
  final String authorPhotoUrl;
  final String text;
  final String timeAgo;
}

class CommunityPost {
  CommunityPost({
    required this.id,
    this.kind = 'activity',
    required this.user,
    required this.type,
    required this.title,
    required this.metaLabel,
    required this.distance,
    required this.duration,
    required this.pace,
    required this.likes,
    required this.comments,
    this.commentCount = 0,
    this.isLiked = false,
    this.images = const [],
    this.visibility = 'followers',
    this.startedAt,
    this.distanceKm = 0,
    this.durationSec = 0,
    this.calories = 0,
    this.isManual = false,
    this.imageBytes,
    this.caption,
  });

  final String id;
  final String kind; // 'activity' | 'post'
  final CommunityUser user;
  final ActivityType type;
  final String title;
  final String metaLabel;
  final String distance;
  final String duration;
  final String pace;
  int likes;
  int commentCount;
  bool isLiked;
  final List<ActivityComment> comments;
  final List<PostImageItem> images;
  final String visibility;
  final DateTime? startedAt;
  final double distanceKm;
  final int durationSec;
  final int calories;
  final bool isManual;
  final Uint8List? imageBytes;
  final String? caption;

  bool get isPhotoPost => kind == 'post';
  String get uniqueKey => '$kind:$id';

  Activity toActivity() => Activity(
        id: id,
        type: type,
        title: title,
        startedAt: startedAt ?? DateTime.now(),
        distanceKm: distanceKm,
        durationSec: durationSec,
        calories: calories,
        visibility: visibility,
        isManual: isManual,
      );
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.user,
    required this.distanceKm,
    required this.durationSec,
    required this.activities,
    required this.isMe,
  });

  final int rank;
  final CommunityUser user;
  final double distanceKm;
  final int durationSec;
  final int activities;
  final bool isMe;
}

class AppNotificationItem {
  AppNotificationItem({
    this.id,
    this.actorId,
    this.postId,
    this.postImageUrl = '',
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    required this.section,
    required this.iconType,
    this.isUnread = true,
  });

  final int? id;
  final String? actorId;
  final String? postId;
  final String postImageUrl;
  final String title;
  final String subtitle;
  final String timeLabel;
  final String section;
  final String iconType;
  bool isUnread;
}

class CommunityStore extends ChangeNotifier {
  CommunityStore._();
  static final CommunityStore instance = CommunityStore._();

  final _api = ApiClient.instance;

  List<CommunityUser> users = [];
  List<CommunityPost> posts = [];
  List<LeaderboardEntry> leaderboard = [];
  LeaderboardEntry? myLeaderboardEntry;
  List<AppNotificationItem> notifications = [];
  int _remoteUnreadCount = 0;

  int get unreadNotificationCount => _remoteUnreadCount > 0
      ? _remoteUnreadCount
      : notifications.where((n) => n.isUnread).length;

  CommunityPost _parsePostResponse(Map<String, dynamic> m) {
    final created =
        DateTime.tryParse(m['created_at']?.toString() ?? '')?.toLocal() ??
            DateTime.now();
    final userMap = (m['user'] as Map<String, dynamic>?) ?? {};
    final user = CommunityUser.fromApi(userMap);
    final rawImages = (m['images'] as List<dynamic>?) ?? const [];
    final images = rawImages
        .map((imgRaw) {
          final img = imgRaw as Map<String, dynamic>;
          return PostImageItem(
            url: ApiClient.resolveMediaUrl(img['url']?.toString() ?? ''),
            width: (img['width'] as num?)?.toInt() ?? 0,
            height: (img['height'] as num?)?.toInt() ?? 0,
          );
        })
        .where((img) => img.url.isNotEmpty)
        .toList();
    final caption = m['caption']?.toString().trim() ?? '';

    return CommunityPost(
      id: m['id']?.toString() ?? '',
      kind: 'post',
      user: user,
      type: ActivityType.lari,
      title: caption.isNotEmpty ? caption : 'Postingan foto',
      metaLabel: 'Foto · ${Formatters.relativeDate(created)}',
      distance: '',
      duration: '',
      pace: '',
      likes: (m['like_count'] as num?)?.toInt() ?? 0,
      commentCount: (m['comment_count'] as num?)?.toInt() ?? 0,
      isLiked: m['liked_by_me'] == true,
      comments: [],
      images: images,
      visibility: m['visibility']?.toString() ?? 'followers',
      caption: caption.isNotEmpty ? caption : null,
    );
  }

  CommunityPost _parseFeedItem(Map<String, dynamic> m) {
    if (m['kind']?.toString() == 'post') {
      return _parsePostResponse(m);
    }

    final type = ProfileStore.typeFromApi(m['type']?.toString());
    final distKm = ((m['distance_m'] as num?)?.toDouble() ?? 0) / 1000;
    final durSec = (m['duration_s'] as num?)?.toInt() ?? 0;
    final paceSec = (m['avg_pace_s_per_km'] as num?)?.toInt() ?? 0;
    final started =
        DateTime.tryParse(m['started_at']?.toString() ?? '')?.toLocal() ??
            DateTime.now();
    final userMap = (m['user'] as Map<String, dynamic>?) ?? {};
    final user = CommunityUser.fromApi(userMap);
    final cCount = (m['comment_count'] as num?)?.toInt() ?? 0;

    return CommunityPost(
      id: m['id']?.toString() ?? '',
      kind: 'activity',
      user: user,
      type: type,
      title: m['title']?.toString() ?? 'Aktivitas',
      metaLabel: '${type.shortLabel} · ${Formatters.relativeDate(started)}',
      distance: Formatters.distanceShort(distKm),
      duration: Formatters.durationShort(durSec),
      pace: type == ActivityType.sepeda
          ? Formatters.speed(paceSec)
          : Formatters.pace(paceSec),
      likes: (m['like_count'] as num?)?.toInt() ?? 0,
      commentCount: cCount,
      isLiked: m['liked_by_me'] == true,
      comments: [],
      visibility: m['visibility']?.toString() ?? 'followers',
      startedAt: started,
      distanceKm: distKm,
      durationSec: durSec,
      calories: (m['calories'] as num?)?.toInt() ?? 0,
      isManual: m['is_manual'] == true,
    );
  }

  Future<void> fetchFeed({int page = 1, int limit = 20, String? kind}) async {
    final query = <String, String>{
      'page': '$page',
      'limit': '$limit',
      if (kind != null && kind.isNotEmpty) 'kind': kind,
    };
    final data = await _api.get('/feed', query: query) as List<dynamic>;

    final mapped =
        data.map((raw) => _parseFeedItem(raw as Map<String, dynamic>)).toList();

    posts = page == 1 ? mapped : [...posts, ...mapped];
    notifyListeners();
  }

  Future<CommunityPost> createPost({
    required List<({Uint8List bytes, String filename})> files,
    String caption = '',
    String visibility = 'followers',
  }) async {
    final data = await _api.uploadFiles(
      '/posts',
      field: 'images',
      files: files,
      fields: {
        'caption': caption.trim(),
        'visibility': visibility,
      },
    ) as Map<String, dynamic>;

    final created = _parsePostResponse(data);
    posts.insert(0, created);
    notifyListeners();
    return created;
  }

  Future<CommunityPost> fetchPostById(String postId) async {
    final data = await _api.get('/posts/$postId') as Map<String, dynamic>;
    return _parsePostResponse(data);
  }

  Future<void> deletePost(CommunityPost post) async {
    if (!post.isPhotoPost) return;
    await _api.delete('/posts/${post.id}');
    posts.removeWhere((p) => p.isPhotoPost && p.id == post.id);
    notifyListeners();
  }

  Future<void> unshareActivityPost(CommunityPost post) async {
    if (post.isPhotoPost) return;
    await _api.put('/activities/${post.id}', body: {'visibility': 'private'});
    posts.removeWhere((p) => !p.isPhotoPost && p.id == post.id);
    notifyListeners();
    await ActivityRepository.instance.fetchActivities();
  }

  Future<void> deleteActivityPost(CommunityPost post) async {
    if (post.isPhotoPost) return;
    await _api.delete('/activities/${post.id}');
    posts.removeWhere((p) => !p.isPhotoPost && p.id == post.id);
    notifyListeners();
    await Future.wait([
      ActivityRepository.instance.fetchActivities(),
      ProfileStore.instance.fetchProfile(),
      ProfileStore.instance.fetchSummary(),
    ]);
  }

  Future<List<CommunityPost>> fetchUserPosts(
    String userId, {
    int page = 1,
    int limit = 20,
  }) async {
    final data = await _api.get(
      '/users/$userId/posts',
      query: {'page': '$page', 'limit': '$limit'},
    ) as List<dynamic>;
    return data
        .map((raw) => _parsePostResponse(raw as Map<String, dynamic>))
        .toList();
  }

  String _engagementBase(CommunityPost post) =>
      post.isPhotoPost ? '/posts/${post.id}' : '/activities/${post.id}';

  Future<void> toggleLike(CommunityPost post) async {
    final path = '${_engagementBase(post)}/like';
    if (post.isLiked) {
      final res = await _api.delete(path);
      post.isLiked = res is Map ? res['liked'] == true : false;
      post.likes = (res is Map && res['like_count'] is num)
          ? (res['like_count'] as num).toInt()
          : (post.likes - 1).clamp(0, 1 << 30);
    } else {
      final res = await _api.post(path) as Map<String, dynamic>;
      post.isLiked = res['liked'] == true;
      post.likes = (res['like_count'] as num?)?.toInt() ?? post.likes + 1;
    }
    notifyListeners();
  }

  Future<void> fetchComments(CommunityPost post) async {
    final data =
        await _api.get('${_engagementBase(post)}/comments') as List<dynamic>;
    post.comments
      ..clear()
      ..addAll(data.map((raw) {
        final m = raw as Map<String, dynamic>;
        final u = (m['user'] as Map<String, dynamic>?) ?? {};
        final created =
            DateTime.tryParse(m['created_at']?.toString() ?? '')?.toLocal();
        return ActivityComment(
          id: m['id']?.toString(),
          authorId: u['id']?.toString(),
          authorName: u['name']?.toString() ?? 'Pengguna',
          authorPhotoUrl:
              ApiClient.resolveMediaUrl(u['photo_url']?.toString() ?? ''),
          text: m['content']?.toString() ?? '',
          timeAgo: created != null ? Formatters.relativeDate(created) : '',
        );
      }));
    post.commentCount = post.comments.length;
    notifyListeners();
  }

  Future<void> addComment(CommunityPost post, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final res = await _api.post(
      '${_engagementBase(post)}/comments',
      body: {'content': trimmed},
    ) as Map<String, dynamic>;
    final u = (res['user'] as Map<String, dynamic>?) ?? {};
    post.comments.add(
      ActivityComment(
        id: res['id']?.toString(),
        authorId: u['id']?.toString() ?? ProfileStore.instance.userId?.toString(),
        authorName: u['name']?.toString() ?? ProfileStore.instance.displayName,
        authorPhotoUrl: ApiClient.resolveMediaUrl(
          u['photo_url']?.toString() ?? ProfileStore.instance.photoUrl,
        ),
        text: res['content']?.toString() ?? trimmed,
        timeAgo: 'Baru saja',
      ),
    );
    post.commentCount = post.comments.length;
    notifyListeners();
  }

  Future<void> deleteComment(CommunityPost post, String commentId) async {
    final path = post.isPhotoPost
        ? '/posts/${post.id}/comments/$commentId'
        : '/comments/$commentId';
    await _api.delete(path);
    post.comments.removeWhere((c) => c.id == commentId);
    post.commentCount = post.comments.length;
    notifyListeners();
  }

  Future<List<CommunityUser>> searchUsers(String query) async {
    final q = query.trim();
    if (q.length < 2) return [];
    final data = await _api.get('/users', query: {'q': q}) as List<dynamic>;
    users = data
        .map((e) => CommunityUser.fromApi(e as Map<String, dynamic>))
        .toList();
    notifyListeners();
    return users;
  }

  Future<CommunityUser> fetchUserProfile(String userId) async {
    final data = await _api.get('/users/$userId') as Map<String, dynamic>;
    return CommunityUser.fromApi(data);
  }

  Future<List<CommunityUser>> fetchFollowers(
    String userId, {
    int page = 1,
    int limit = 20,
  }) async {
    final data = await _api.get(
      '/users/$userId/followers',
      query: {'page': '$page', 'limit': '$limit'},
    ) as List<dynamic>;
    return data
        .map((e) => CommunityUser.fromApi(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<CommunityUser>> fetchFollowing(
    String userId, {
    int page = 1,
    int limit = 20,
  }) async {
    final data = await _api.get(
      '/users/$userId/following',
      query: {'page': '$page', 'limit': '$limit'},
    ) as List<dynamic>;
    return data
        .map((e) => CommunityUser.fromApi(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> toggleFollow(CommunityUser user) async {
    if (user.isSelf) return;
    if (user.isFollowing) {
      await _api.delete('/users/${user.id}/follow');
      user.isFollowing = false;
      user.followers = (user.followers - 1).clamp(0, 1 << 30);
    } else {
      final res =
          await _api.post('/users/${user.id}/follow') as Map<String, dynamic>;
      user.isFollowing = res['is_following'] == true;
      user.followers += 1;
    }
    notifyListeners();

    // Sinkronkan ulang angka pengikut & status follow langsung dari server
    try {
      final fresh = await fetchUserProfile(user.id);
      user.followers = fresh.followers;
      user.isFollowing = fresh.isFollowing;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> fetchLeaderboard({
    String period = 'week',
    String metric = 'distance',
    ActivityType? type,
    String tz = 'Asia/Jakarta',
  }) async {
    final query = <String, String>{
      'period': period,
      'metric': metric,
      'tz': tz,
      if (type != null) 'type': ProfileStore.typeToApi(type),
    };
    final data =
        await _api.get('/leaderboard', query: query) as Map<String, dynamic>;
    LeaderboardEntry parseEntry(Map<String, dynamic> m) {
      final u = (m['user'] as Map<String, dynamic>?) ?? {};
      return LeaderboardEntry(
        rank: (m['rank'] as num?)?.toInt() ?? 0,
        user: CommunityUser.fromApi(u),
        distanceKm: ((m['distance_m'] as num?)?.toDouble() ?? 0) / 1000,
        durationSec: (m['duration_s'] as num?)?.toInt() ?? 0,
        activities: (m['activities'] as num?)?.toInt() ?? 0,
        isMe: m['is_me'] == true,
      );
    }

    final rawEntries = (data['entries'] as List<dynamic>?) ?? const [];
    leaderboard =
        rawEntries.map((e) => parseEntry(e as Map<String, dynamic>)).toList();
    final me = data['me'] as Map<String, dynamic>?;
    myLeaderboardEntry = me != null ? parseEntry(me) : null;
    notifyListeners();
  }

  Future<void> fetchUnreadCount() async {
    final data =
        await _api.get('/notifications/unread-count') as Map<String, dynamic>;
    _remoteUnreadCount = (data['unread_count'] as num?)?.toInt() ?? 0;
    notifyListeners();
  }

  Future<void> fetchNotifications() async {
    final data = await _api.get('/notifications') as List<dynamic>;
    notifications = data.map((raw) {
      final m = raw as Map<String, dynamic>;
      final type = m['type']?.toString() ?? 'info';
      final actorMap = (m['actor'] as Map<String, dynamic>?) ?? {};
      final actor = actorMap['name']?.toString() ?? 'Seseorang';
      final actorId = actorMap['id']?.toString();
      final postId = m['post_id']?.toString();
      final postImageUrl =
          ApiClient.resolveMediaUrl(m['post_image_url']?.toString() ?? '');
      final actTitle = m['activity_title']?.toString() ?? '';
      final preview = m['preview']?.toString() ?? '';
      final created =
          DateTime.tryParse(m['created_at']?.toString() ?? '')?.toLocal();

      final isPost = postId != null && postId.isNotEmpty;
      final title = switch (type) {
        'like' => isPost
            ? '$actor menyukai postingan Anda'
            : '$actor menyukai aktivitas Anda',
        'comment' => isPost
            ? '$actor mengomentari postingan Anda'
            : '$actor mengomentari aktivitas Anda',
        'follow' => '$actor mulai mengikuti Anda',
        _ => 'Notifikasi',
      };
      final subtitle = preview.isNotEmpty
          ? '“$preview”'
          : (actTitle.isNotEmpty
              ? actTitle
              : (isPost
                  ? 'Ketuk untuk melihat postingan.'
                  : 'Lihat profil dan ikuti kembali.'));

      return AppNotificationItem(
        id: (m['id'] as num?)?.toInt(),
        actorId: actorId,
        postId: postId,
        postImageUrl: postImageUrl,
        title: title,
        subtitle: subtitle,
        timeLabel: created != null ? Formatters.relativeDate(created) : '',
        section: 'Terbaru',
        iconType: type,
        isUnread: m['is_read'] != true,
      );
    }).toList();
    _remoteUnreadCount = notifications.where((n) => n.isUnread).length;
    notifyListeners();
  }

  Future<void> markAllNotificationsRead({List<int>? ids}) async {
    final res = await _api.post(
      '/notifications/read',
      body: ids == null ? {} : {'ids': ids},
    ) as Map<String, dynamic>;
    for (final n in notifications) {
      if (ids == null || (n.id != null && ids.contains(n.id))) {
        n.isUnread = false;
      }
    }
    _remoteUnreadCount = (res['unread_count'] as num?)?.toInt() ?? 0;
    notifyListeners();
  }

  void reset() {
    users = [];
    posts = [];
    leaderboard = [];
    myLeaderboardEntry = null;
    notifications = [];
    _remoteUnreadCount = 0;
    notifyListeners();
  }
}
