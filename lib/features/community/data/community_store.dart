import 'package:flutter/foundation.dart';
import '../../../core/services/api_service.dart';
import '../../activity/domain/activity.dart';
import '../../profile/data/profile_store.dart';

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
    this.isFollowing = false,
    this.isSelf = false,
    this.photoUrl = '',
  });

  final String id;
  final String name;
  final String username;
  final String city;
  final String bio;
  int followers;
  final int following;
  final int activitiesCount;
  bool isFollowing;
  final bool isSelf;
  final String photoUrl;

  factory CommunityUser.fromBackendJson(Map<String, dynamic> json) {
    final idVal = json['id']?.toString() ?? '';
    final nameVal = json['name']?.toString() ?? 'User';
    return CommunityUser(
      id: idVal,
      name: nameVal,
      username: '@${nameVal.toLowerCase().replaceAll(' ', '')}',
      city: 'Jakarta',
      bio: 'Member Stride App',
      followers: (json['followers_count'] as num?)?.toInt() ?? 0,
      following: (json['following_count'] as num?)?.toInt() ?? 0,
      activitiesCount: 0,
      isFollowing: json['is_following'] == true,
      isSelf: json['is_self'] == true,
      photoUrl: json['photo_url']?.toString() ?? '',
    );
  }
}

class ActivityComment {
  const ActivityComment({
    required this.authorName,
    required this.text,
    required this.timeAgo,
  });

  final String authorName;
  final String text;
  final String timeAgo;
}

class CommunityPost {
  CommunityPost({
    required this.id,
    required this.user,
    required this.type,
    required this.title,
    required this.metaLabel,
    required this.distance,
    required this.duration,
    required this.pace,
    required this.likes,
    required this.comments,
    this.isLiked = false,
    this.imageBytes,
    this.caption,
  });

  final String id;
  final CommunityUser user;
  final ActivityType type;
  final String title;
  final String metaLabel;
  final String distance;
  final String duration;
  final String pace;
  int likes;
  bool isLiked;
  final List<ActivityComment> comments;
  final Uint8List? imageBytes;
  final String? caption;

  factory CommunityPost.fromBackendJson(Map<String, dynamic> json) {
    final idVal = json['id']?.toString() ?? '';
    final titleVal = json['title']?.toString() ?? 'Aktivitas';
    final typeVal = ActivityTypeX.fromBackendStr(json['type']?.toString());
    final distM = (json['distance_m'] as num?)?.toDouble() ?? 0.0;
    final durS = (json['duration_s'] as num?)?.toInt() ?? 0;
    final paceS = (json['avg_pace_s_per_km'] as num?)?.toInt() ?? 0;

    final userJson = json['user'] as Map<String, dynamic>? ?? {};
    final userObj = CommunityUser.fromBackendJson(userJson);

    final likeCount = (json['like_count'] as num?)?.toInt() ?? 0;
    final isLikedByMe = json['liked_by_me'] == true;

    final distKm = distM / 1000.0;
    final distStr = '${distKm.toStringAsFixed(2).replaceAll('.', ',')} km';
    final durMin = (durS / 60).floor();
    final durSecRem = durS % 60;
    final durStr = '$durMin:${durSecRem.toString().padLeft(2, '0')}';
    final pMin = (paceS / 60).floor();
    final pSecRem = paceS % 60;
    final paceStr = '$pMin:${pSecRem.toString().padLeft(2, '0')}';

    return CommunityPost(
      id: idVal,
      user: userObj,
      type: typeVal,
      title: titleVal,
      metaLabel: '${typeVal.shortLabel} · Hari ini',
      distance: distStr,
      duration: durStr,
      pace: paceStr,
      likes: likeCount,
      isLiked: isLikedByMe,
      comments: [],
    );
  }
}

class AppNotificationItem {
  AppNotificationItem({
    this.id,
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    required this.section,
    required this.iconType,
    this.isUnread = true,
  });

  final int? id;
  final String title;
  final String subtitle;
  final String timeLabel;
  final String section;
  final String iconType;
  bool isUnread;

  factory AppNotificationItem.fromBackendJson(Map<String, dynamic> json) {
    final idVal = json['id'] as int?;
    final typeStr = json['type']?.toString() ?? '';
    final actor = json['actor'] as Map<String, dynamic>? ?? {};
    final actorName = actor['name']?.toString() ?? 'Seseorang';
    final isRead = json['read_at'] != null || json['is_read'] == true;

    String titleStr = '';
    String subStr = '';
    String icon = 'info';

    switch (typeStr) {
      case 'like':
        titleStr = '$actorName menyukai aktivitas Anda';
        subStr = json['activity_title']?.toString() ?? 'Aktivitas';
        icon = 'like';
        break;
      case 'comment':
        titleStr = '$actorName mengomentari aktivitas Anda';
        subStr = json['preview']?.toString() ?? 'Komentar baru';
        icon = 'comment';
        break;
      case 'follow':
        titleStr = '$actorName mulai mengikuti Anda';
        subStr = 'Lihat profil dan ikuti kembali.';
        icon = 'follow';
        break;
      default:
        titleStr = 'Notifikasi Stride';
        subStr = json['preview']?.toString() ?? '';
        icon = 'info';
    }

    return AppNotificationItem(
      id: idVal,
      title: titleStr,
      subtitle: subStr,
      timeLabel: 'Baru saja',
      section: 'Hari ini',
      iconType: icon,
      isUnread: !isRead,
    );
  }
}

class CommunityStore extends ChangeNotifier {
  CommunityStore._() {
    _initData();
  }
  static final CommunityStore instance = CommunityStore._();

  List<CommunityUser> users = [];
  List<CommunityPost> posts = [];
  List<AppNotificationItem> notifications = [];
  int unreadNotificationCountBackend = 0;
  bool isLoadingFeed = false;

  void _initData() {
    final dimas = CommunityUser(
      id: 'u1',
      name: 'Dimas Pratama',
      username: '@dimaslari',
      city: 'Jakarta',
      bio: 'Menikmati kota, satu kilometer setiap pagi.',
      followers: 248,
      following: 186,
      activitiesCount: 42,
      isFollowing: true,
    );

    final ayu = CommunityUser(
      id: 'u2',
      name: 'Ayu Lestari',
      username: '@ayulestari',
      city: 'Jakarta',
      bio: 'Lari santai akhir pekan & kopi pagi.',
      followers: 194,
      following: 152,
      activitiesCount: 35,
      isFollowing: true,
    );

    final bima = CommunityUser(
      id: 'u3',
      name: 'Bima Saputra',
      username: '@bimagowes',
      city: 'Tangerang',
      bio: 'Gowes jarak jauh & eksplor rute baru.',
      followers: 120,
      following: 98,
      activitiesCount: 28,
      isFollowing: false,
    );

    final selfUser = CommunityUser(
      id: 'u_self',
      name: ProfileStore.instance.displayName,
      username: '@rinaputri',
      city: 'Akun Anda',
      bio: 'Langkah kecil, cerita besar.',
      followers: 84,
      following: 62,
      activitiesCount: ProfileStore.instance.totalActivities,
      isFollowing: true,
      isSelf: true,
    );

    users = [dimas, ayu, bima, selfUser];

    posts = [
      CommunityPost(
        id: 'p1',
        user: dimas,
        type: ActivityType.lari,
        title: 'Putaran pagi di Senayan',
        metaLabel: 'Lari · Hari ini, 06.12 · Jakarta',
        distance: '5,20 km',
        duration: '32:00',
        pace: '6:09',
        likes: 24,
        comments: [
          const ActivityComment(
            authorName: 'Ayu Lestari',
            text: 'Pace-nya makin mantap, Dim! 🔥',
            timeAgo: '12 menit lalu',
          ),
          const ActivityComment(
            authorName: 'Rina Putri',
            text: 'Rutenya adem banget. Besok ikut, ya!',
            timeAgo: '8 menit lalu',
          ),
        ],
      ),
      CommunityPost(
        id: 'p2',
        user: ayu,
        type: ActivityType.lari,
        title: 'Lari santai di Senayan',
        metaLabel: 'Lari · Hari ini, 08.12 · Jakarta',
        distance: '5,20 km',
        duration: '36:24',
        pace: '7:00',
        likes: 18,
        comments: [
          const ActivityComment(
            authorName: 'Dimas Pratama',
            text: 'Mantap konsisten terus pagi-pagi!',
            timeAgo: '20 menit lalu',
          ),
        ],
      ),
    ];

    notifications = [
      AppNotificationItem(
        title: 'Dimas menyukai aktivitas Anda',
        subtitle: 'Lari pagi di Senayan',
        timeLabel: '5 menit lalu',
        section: 'Hari ini',
        iconType: 'like',
        isUnread: true,
      ),
      AppNotificationItem(
        title: 'Ayu mengomentari aktivitas Anda',
        subtitle: '“Semangat terus, Rina! 🔥”',
        timeLabel: '12 menit lalu',
        section: 'Hari ini',
        iconType: 'comment',
        isUnread: true,
      ),
    ];
  }

  int get unreadNotificationCount {
    if (ApiService.instance.authToken != null && unreadNotificationCountBackend >= 0) {
      return unreadNotificationCountBackend;
    }
    return notifications.where((n) => n.isUnread).length;
  }

  Future<void> fetchFeed() async {
    if (ApiService.instance.authToken == null) return;
    isLoadingFeed = true;
    notifyListeners();

    try {
      final feedList = await ApiService.instance.getFeed();
      if (feedList.isNotEmpty) {
        posts = feedList.map((j) => CommunityPost.fromBackendJson(j)).toList();
      }
    } catch (e) {
      debugPrint('Failed to fetch feed: $e');
    } finally {
      isLoadingFeed = false;
      notifyListeners();
    }
  }

  Future<void> fetchNotifications() async {
    if (ApiService.instance.authToken == null) return;
    try {
      final list = await ApiService.instance.getNotifications();
      if (list.isNotEmpty) {
        notifications = list.map((j) => AppNotificationItem.fromBackendJson(j)).toList();
      }
      unreadNotificationCountBackend =
          await ApiService.instance.getUnreadNotificationCount();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to fetch notifications: $e');
    }
  }

  void addPhotoPost({
    required String title,
    required String caption,
    Uint8List? imageBytes,
    String distance = '3,50 km',
    String duration = '24:00',
    String pace = '6:51',
  }) {
    final self = users.firstWhere((u) => u.isSelf, orElse: () => users.first);
    posts.insert(
      0,
      CommunityPost(
        id: 'p_${DateTime.now().millisecondsSinceEpoch}',
        user: self,
        type: ActivityType.lari,
        title: title.trim().isEmpty ? 'Momen olahraga hari ini' : title.trim(),
        metaLabel: 'Lari · Baru saja · Jakarta',
        distance: distance,
        duration: duration,
        pace: pace,
        likes: 0,
        comments: [],
        imageBytes: imageBytes,
        caption: caption.trim().isEmpty ? null : caption.trim(),
      ),
    );
    notifyListeners();
  }

  Future<void> toggleLike(CommunityPost post) async {
    post.isLiked = !post.isLiked;
    post.likes += post.isLiked ? 1 : -1;
    notifyListeners();

    if (ApiService.instance.authToken != null && int.tryParse(post.id) != null) {
      try {
        if (post.isLiked) {
          await ApiService.instance.likeActivity(post.id);
        } else {
          await ApiService.instance.unlikeActivity(post.id);
        }
      } catch (e) {
        debugPrint('Failed to toggle like on backend: $e');
      }
    }
  }

  Future<void> addComment(CommunityPost post, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    post.comments.add(
      ActivityComment(
        authorName: ProfileStore.instance.displayName,
        text: trimmed,
        timeAgo: 'Baru saja',
      ),
    );
    notifyListeners();

    if (ApiService.instance.authToken != null && int.tryParse(post.id) != null) {
      try {
        await ApiService.instance.addComment(post.id, trimmed);
      } catch (e) {
        debugPrint('Failed to add comment on backend: $e');
      }
    }
  }

  Future<void> toggleFollow(CommunityUser user) async {
    if (user.isSelf) return;
    user.isFollowing = !user.isFollowing;
    user.followers += user.isFollowing ? 1 : -1;
    notifyListeners();

    if (ApiService.instance.authToken != null && int.tryParse(user.id) != null) {
      try {
        if (user.isFollowing) {
          await ApiService.instance.followUser(user.id);
        } else {
          await ApiService.instance.unfollowUser(user.id);
        }
      } catch (e) {
        debugPrint('Failed to toggle follow on backend: $e');
      }
    }
  }

  Future<void> markAllNotificationsRead() async {
    for (final n in notifications) {
      n.isUnread = false;
    }
    unreadNotificationCountBackend = 0;
    notifyListeners();

    if (ApiService.instance.authToken != null) {
      try {
        await ApiService.instance.markNotificationsRead();
      } catch (e) {
        debugPrint('Failed to mark notifications read: $e');
      }
    }
  }
}
