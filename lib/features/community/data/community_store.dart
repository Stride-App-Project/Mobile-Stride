import 'dart:typed_data';
import 'package:flutter/foundation.dart';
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
}

class AppNotificationItem {
  AppNotificationItem({
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    required this.section,
    required this.iconType,
    this.isUnread = true,
  });

  final String title;
  final String subtitle;
  final String timeLabel;
  final String section;
  final String iconType;
  bool isUnread;
}

class CommunityStore extends ChangeNotifier {
  CommunityStore._() {
    _initData();
  }
  static final CommunityStore instance = CommunityStore._();

  late final List<CommunityUser> users;
  late final List<CommunityPost> posts;
  late final List<AppNotificationItem> notifications;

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
          const ActivityComment(
            authorName: 'Dimas Pratama',
            text: 'Siap! Ketemu jam 6 di pintu utama 😊',
            timeAgo: '5 menit lalu',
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
          const ActivityComment(
            authorName: 'Bima Saputra',
            text: 'Keren banget ritmenya stabil.',
            timeAgo: '15 menit lalu',
          ),
        ],
      ),
      CommunityPost(
        id: 'p3',
        user: bima,
        type: ActivityType.sepeda,
        title: 'Gowes pagi Lingkar BSD',
        metaLabel: 'Sepeda · Kemarin, 06.45 · Tangerang',
        distance: '18,40 km',
        duration: '48:10',
        pace: '22,9',
        likes: 31,
        comments: [
          const ActivityComment(
            authorName: 'Dimas Pratama',
            text: 'Kenceng banget speed-nya Bim!',
            timeAgo: '1 hari lalu',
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
      AppNotificationItem(
        title: 'Bima mulai mengikuti Anda',
        subtitle: 'Lihat profil dan ikuti kembali.',
        timeLabel: '35 menit lalu',
        section: 'Hari ini',
        iconType: 'follow',
        isUnread: false,
      ),
      AppNotificationItem(
        title: 'Targetmu tinggal 8 km lagi!',
        subtitle: 'Sudah 12 dari 20 km minggu ini. Yuk, lanjutkan langkah kecilmu.',
        timeLabel: 'Kemarin · 17.00',
        section: 'Kemarin',
        iconType: 'target',
        isUnread: false,
      ),
      AppNotificationItem(
        title: 'Tetap terhubung dengan jejakmu',
        subtitle: 'Atur jenis notifikasi melalui pengaturan profil.',
        timeLabel: 'Kemarin',
        section: 'Kemarin',
        iconType: 'info',
        isUnread: false,
      ),
    ];
  }

  int get unreadNotificationCount =>
      notifications.where((n) => n.isUnread).length;

  void addPhotoPost({
    required String title,
    required String caption,
    Uint8List? imageBytes,
    String distance = '3,50 km',
    String duration = '24:00',
    String pace = '6:51',
  }) {
    final self = users.firstWhere((u) => u.isSelf);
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

  void toggleLike(CommunityPost post) {
    post.isLiked = !post.isLiked;
    post.likes += post.isLiked ? 1 : -1;
    notifyListeners();
  }

  void addComment(CommunityPost post, String text) {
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
  }

  void toggleFollow(CommunityUser user) {
    if (user.isSelf) return;
    user.isFollowing = !user.isFollowing;
    user.followers += user.isFollowing ? 1 : -1;
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (final n in notifications) {
      n.isUnread = false;
    }
    notifyListeners();
  }
}