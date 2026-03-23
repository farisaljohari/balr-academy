/// مصدر محلي (Fake) يعيد مصفوفة main_drills:
/// [ { Id, Image, Title }, ... ] + درلز لكل Main Id
class MainDrillsLocalDataSource {
  // صور شبكة عامة (HTTPS)
  static const List<Map<String, dynamic>> _mainDrills = [
    {
      'Id': 'cat_ball',
      'Image':
          'https://images.unsplash.com/photo-1517927033932-b3d18e61fb3a?w=1200&q=80&auto=format&fit=crop',
      'Title': 'Ball Mastery',
    },
    {
      'Id': 'cat_passing',
      'Image':
          'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=1200&q=80&auto=format&fit=crop',
      'Title': 'Passing',
    },
    {
      'Id': 'cat_dribbling',
      'Image':
          'https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=1200&q=80&auto=format&fit=crop',
      'Title': 'Dribbling',
    },
    {
      'Id': 'cat_shooting',
      'Image':
          'https://images.unsplash.com/photo-1471295253337-3ceaaedca402?w=1200&q=80&auto=format&fit=crop',
      'Title': 'Shooting',
    },
  ];

  /// drills لكل main Id (يمكن تمزج network/asset براحِتك)
  static final Map<String, List<Map<String, dynamic>>> _drillsByMainId = {
    'cat_ball': [
      {
        'title': 'Toe Taps',
        'image':
            'https://images.unsplash.com/photo-1521417531039-94e63b833f59?w=1200&q=80&auto=format&fit=crop',
        'duration': '60 s',
        'reps': '1',
        'distance': '—',
        'calories': '10',
        'level': 'Beginner',
        'ageGroup': 'U-6',
        'improves': ['Touch', 'Coordination'],
        'equipment': [
          {'icon': 'sports_soccer', 'label': 'Ball'},
        ],
      },
      {
        'title': 'Foundations',
        'image':
            'https://images.unsplash.com/photo-1517649763962-0c623066013b?w=1200&q=80&auto=format&fit=crop',
        'duration': '60 s',
        'reps': '1',
        'distance': '—',
        'calories': '12',
        'level': 'Beginner',
        'ageGroup': 'U-8',
        'improves': ['Both Feet', 'Rhythm'],
        'equipment': [
          {'icon': 'sports_soccer', 'label': 'Ball'},
        ],
      },
    ],
    'cat_passing': [
      {
        'title': 'Wall Pass',
        'image':
            'https://images.unsplash.com/photo-1502877338535-766e1452684a?w=1200&q=80&auto=format&fit=crop',
        'duration': '2 x 60 s',
        'reps': '2',
        'distance': '—',
        'calories': '20',
        'level': 'Intermediate',
        'ageGroup': 'U-10',
        'improves': ['Passing', 'First Touch'],
        'equipment': [
          {'icon': 'dashboard', 'label': 'Wall'},
          {'icon': 'sports_soccer', 'label': 'Ball'},
        ],
      },
    ],
    'cat_dribbling': [
      {
        'title': 'Cone Slalom',
        'image':
            'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=1200&q=80&auto=format&fit=crop',
        'duration': '3 sets',
        'reps': '3',
        'distance': '15 m',
        'calories': '30',
        'level': 'Intermediate',
        'ageGroup': 'U-12',
        'improves': ['Dribbling', 'Agility'],
        'equipment': [
          {'icon': 'speed', 'label': 'Cones'},
          {'icon': 'sports_soccer', 'label': 'Ball'},
        ],
      },
    ],
    'cat_shooting': [
      {
        'title': 'First-time Finishes',
        'image':
            'https://images.unsplash.com/photo-1508349937151-22b68b72d5d6?w=1200&q=80&auto=format&fit=crop',
        'duration': '2 x 90 s',
        'reps': '2',
        'distance': '—',
        'calories': '35',
        'level': 'Pro',
        'ageGroup': 'U-14',
        'improves': ['Finishing', 'Timing'],
        'equipment': [
          {'icon': 'fitness_center', 'label': 'Goal'},
          {'icon': 'sports_soccer', 'label': 'Ball'},
        ],
      },
    ],
  };

  List<Map<String, dynamic>> fetchMainDrillsRaw() => _mainDrills;

  List<Map<String, dynamic>> fetchDrillsByMainId(String mainId) =>
      List<Map<String, dynamic>>.from(_drillsByMainId[mainId] ?? const []);
}
