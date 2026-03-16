import '../models/post_model.dart';
import '../models/story_model.dart';
import '../models/user_model.dart';

/// Simulates network latency of 1.5 seconds before returning data.
class PostRepository {
  static const _delay = Duration(milliseconds: 1500);

  // ---------------------------------------------------------------------------
  // Mock users
  // ---------------------------------------------------------------------------
  static final List<UserModel> _users = [
    const UserModel(
      id: 'u1',
      username: 'alex.wanderlust',
      displayName: 'Alex Carter',
      avatarUrl: 'https://randomuser.me/api/portraits/men/1.jpg',
      isVerified: true,
    ),
    const UserModel(
      id: 'u2',
      username: 'sofia.lens',
      displayName: 'Sofia Reyes',
      avatarUrl: 'https://randomuser.me/api/portraits/women/2.jpg',
    ),
    const UserModel(
      id: 'u3',
      username: 'noah.clicks',
      displayName: 'Noah Williams',
      avatarUrl: 'https://randomuser.me/api/portraits/men/3.jpg',
      isVerified: true,
    ),
    const UserModel(
      id: 'u4',
      username: 'maya.travels',
      displayName: 'Maya Patel',
      avatarUrl: 'https://randomuser.me/api/portraits/women/4.jpg',
    ),
    const UserModel(
      id: 'u5',
      username: 'liam.shoots',
      displayName: 'Liam Johnson',
      avatarUrl: 'https://randomuser.me/api/portraits/men/5.jpg',
    ),
    const UserModel(
      id: 'u6',
      username: 'emma.vibes',
      displayName: 'Emma Davis',
      avatarUrl: 'https://randomuser.me/api/portraits/women/6.jpg',
      isVerified: true,
    ),
    const UserModel(
      id: 'u7',
      username: 'james.captures',
      displayName: 'James Brown',
      avatarUrl: 'https://randomuser.me/api/portraits/men/7.jpg',
    ),
    const UserModel(
      id: 'u8',
      username: 'olivia.frames',
      displayName: 'Olivia Wilson',
      avatarUrl: 'https://randomuser.me/api/portraits/women/8.jpg',
    ),
    const UserModel(
      id: 'u9',
      username: 'ethan.moments',
      displayName: 'Ethan Taylor',
      avatarUrl: 'https://randomuser.me/api/portraits/men/9.jpg',
    ),
    const UserModel(
      id: 'u10',
      username: 'ava.golden',
      displayName: 'Ava Anderson',
      avatarUrl: 'https://randomuser.me/api/portraits/women/10.jpg',
      isVerified: true,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Mock image pools (picsum.photos for reliable, high-quality images)
  // ---------------------------------------------------------------------------
  static const List<String> _singleImages = [
    'https://picsum.photos/seed/sunset42/600/750',
    'https://picsum.photos/seed/forest99/600/750',
    'https://picsum.photos/seed/mountain7/600/750',
    'https://picsum.photos/seed/city55/600/750',
    'https://picsum.photos/seed/beach12/600/750',
    'https://picsum.photos/seed/coffeetime/600/750',
    'https://picsum.photos/seed/artgallery/600/750',
    'https://picsum.photos/seed/traveldiary/600/750',
    'https://picsum.photos/seed/nature88/600/750',
    'https://picsum.photos/seed/skyview/600/750',
    'https://picsum.photos/seed/urban33/600/750',
    'https://picsum.photos/seed/misty66/600/750',
    'https://picsum.photos/seed/golden44/600/750',
    'https://picsum.photos/seed/winter11/600/750',
    'https://picsum.photos/seed/spring22/600/750',
    'https://picsum.photos/seed/autumn77/600/750',
    'https://picsum.photos/seed/desert21/600/750',
    'https://picsum.photos/seed/lakeside9/600/750',
    'https://picsum.photos/seed/rooftop3/600/750',
    'https://picsum.photos/seed/meadows5/600/750',
  ];

  static const List<List<String>> _carouselSets = [
    [
      'https://picsum.photos/seed/trip1a/600/750',
      'https://picsum.photos/seed/trip1b/600/750',
      'https://picsum.photos/seed/trip1c/600/750',
    ],
    [
      'https://picsum.photos/seed/event2a/600/750',
      'https://picsum.photos/seed/event2b/600/750',
    ],
    [
      'https://picsum.photos/seed/portfolio3a/600/750',
      'https://picsum.photos/seed/portfolio3b/600/750',
      'https://picsum.photos/seed/portfolio3c/600/750',
      'https://picsum.photos/seed/portfolio3d/600/750',
    ],
    [
      'https://picsum.photos/seed/road4a/600/750',
      'https://picsum.photos/seed/road4b/600/750',
      'https://picsum.photos/seed/road4c/600/750',
    ],
    [
      'https://picsum.photos/seed/arch5a/600/750',
      'https://picsum.photos/seed/arch5b/600/750',
    ],
  ];

  static const List<String> _captions = [
    'Chasing sunsets and good vibes ✨ #travel #wanderlust',
    'Every leaf speaks bliss to me, fluttering from the autumn tree 🍂 #nature #autumn',
    'The mountains are calling and I must go 🏔️ #hiking #adventure',
    'Life is short, eat the cake and chase the dream 🎂 #lifestyle',
    'Golden hour never disappoints 🌅 #photography #goldenHour',
    'Find me where the wifi is weak and the coffee is strong ☕ #explore',
    'Creating memories one frame at a time 📸 #art #photography',
    'Not all who wander are lost 🌍 #travel #explore',
    'Sundays were made for lazy mornings ☀️ #weekend #relax',
    'Keep your face always toward the sunshine 🌻 #positivity',
    'Adventure awaits just beyond the horizon 🌊 #ocean #peace',
    'The best views come after the hardest climbs 💪 #motivation',
    'Capturing moments before they become memories 📷 #photography',
    'Less WiFi, more sunsets 🌄 #offgrid #nature',
    'Somewhere between chaos and calm ✌️ #mindfulness',
  ];

  static const List<String> _locations = [
    'Santorini, Greece',
    'Kyoto, Japan',
    'Patagonia, Chile',
    'Amalfi Coast, Italy',
    'Banff, Canada',
    'Bali, Indonesia',
    'New York, USA',
    'Cape Town, South Africa',
    'Iceland',
    'Machu Picchu, Peru',
  ];

  static const List<String> _timeAgo = [
    '2 minutes ago',
    '14 minutes ago',
    '1 hour ago',
    '3 hours ago',
    '5 hours ago',
    '8 hours ago',
    '12 hours ago',
    '1 day ago',
    '2 days ago',
  ];

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  Future<List<StoryModel>> fetchStories() async {
    await Future.delayed(_delay);
    final own = UserModel(
      id: 'me',
      username: 'your_story',
      displayName: 'Your Story',
      avatarUrl: 'https://randomuser.me/api/portraits/men/32.jpg',
    );
    return [
      StoryModel(id: 's0', user: own, isOwn: true),
      ..._users.take(8).toList().asMap().entries.map(
            (e) => StoryModel(
              id: 's${e.key + 1}',
              user: e.value,
              isSeen: e.key > 4,
            ),
          ),
    ];
  }

  Future<List<PostModel>> fetchPosts({int page = 1, int pageSize = 10}) async {
    await Future.delayed(_delay);
    final startId = (page - 1) * pageSize + 1;
    return List.generate(pageSize, (i) {
      final globalIndex = startId + i - 1;
      final user = _users[globalIndex % _users.length];
      final isCarousel = globalIndex % 4 == 2; // every 4th post is a carousel
      final images = isCarousel
          ? _carouselSets[globalIndex % _carouselSets.length]
          : [_singleImages[globalIndex % _singleImages.length]];
      return PostModel(
        id: 'post_$globalIndex',
        user: user,
        imageUrls: images,
        caption: _captions[globalIndex % _captions.length],
        location: globalIndex % 3 == 0
            ? _locations[globalIndex % _locations.length]
            : null,
        likeCount: 1000 + (globalIndex * 137) % 49000,
        commentCount: 20 + (globalIndex * 43) % 980,
        timeAgo: _timeAgo[globalIndex % _timeAgo.length],
        isLiked: false,
        isSaved: false,
      );
    });
  }
}
