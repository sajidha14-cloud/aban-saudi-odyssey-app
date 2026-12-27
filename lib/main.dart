import 'dart:async';
import 'dart:convert';
import 'dart:io' show File, SocketException;
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

const String kSiteBaseUrl = 'http://192.168.0.121/ksa_travel';
const String kCreateBookingUrl = '$kSiteBaseUrl/api/(create_booking).php';
const String kAskQuestionUrl = '$kSiteBaseUrl/api/(ask_question).php';
const String kAiChatUrl = '$kSiteBaseUrl/ai_chat_api.php';
const String kSubmitReviewUrl = '$kSiteBaseUrl/submit_review.php';
const String kGetReviewsUrl = '$kSiteBaseUrl/api/(get_reviews).php';

const Color kPurple = Color(0xFF8D44AD);
const Color kDark = Color(0xFF222222);
const Color kLightBg = Color(0xFFEEEEEE);
const Color kMutedText = Color(0xFF777777);

const Map<String, List<String>> kAirlineAirports = {
  'Saudia': [
    'King Abdulaziz',
    'King Khalid',
    'Dubai',
    'Cairo',
    'London Heathrow',
    'John F. Kennedy',
  ],
  'Riyadh Air': [
    'Chhatrapati Shivaji Maharaj',
    'Dubai',
    'London Heathrow',
    'Ninoy Aquino',
    'Soekarno-Hatta',
    'Islamabad',
    'Allama Iqbal',
    'King Abdulaziz',
    'Cairo',
    'Hazrat Shahjalal',
    'Suvarnabhumi',
    'Adolfo Suárez Madrid–Barajas',
    'Kuala Lumpur',
  ],
  'flynas': [
    'Dubai',
    'Cairo',
    'Istanbul',
    'Addis Ababa Bole',
    'King Khalid',
    'King Fahd',
    'King Abdulaziz',
    'Prince Mohammed bin Abdulaziz',
  ],
  'flyadeal': [
    'Cairo',
    'King Fahd',
    'Damascus',
    'King Abdulaziz',
    'Istanbul',
    'Abha',
    'Prince Mohammed bin Abdulaziz',
    'King Khalid',
  ],
};

void main() {
  runApp(const AbansSaudiOdysseyApp());
}

Widget _centeredSection(Widget child, {double maxWidth = 1040}) {
  return Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

class AbansSaudiOdysseyApp extends StatelessWidget {
  const AbansSaudiOdysseyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Aban's Saudi Odyssey - Mobile App",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPurple,
          primary: kPurple,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final clampedScaler = media.textScaler.clamp(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.2,
        );
        return MediaQuery(
          data: media.copyWith(textScaler: clampedScaler),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const OdysseySplashLoader(child: OdysseyMainShell()),
    );
  }
}

class OdysseySplashLoader extends StatefulWidget {
  final Widget child;
  const OdysseySplashLoader({super.key, required this.child});

  @override
  State<OdysseySplashLoader> createState() => _OdysseySplashLoaderState();
}

class _OdysseySplashLoaderState extends State<OdysseySplashLoader> {
  bool _visible = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) {
        setState(() => _visible = false);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        IgnorePointer(
          ignoring: !_visible,
          child: AnimatedOpacity(
            opacity: _visible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              color: Colors.white,
              width: double.infinity,
              height: double.infinity,
              padding: const EdgeInsets.all(24),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  KsaImg(
                    file: 'Loading.gif',
                    height: 150,
                    fit: BoxFit.contain,
                    fallbackIcon: Icons.explore,
                  ),
                  SizedBox(height: 16),
                  Text(
                    "ABAN'S SAUDI ODYSSEY",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: kDark,
                      letterSpacing: 1,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Exploring the Kingdom of Saudi Arabia...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: kPurple,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class KsaImg extends StatelessWidget {
  final String file;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData fallbackIcon;

  const KsaImg({
    super.key,
    required this.file,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.image_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final assetPath = 'assets/images/$file';
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          color: const Color(0xFFF3E5F5),
          alignment: Alignment.center,
          child: Icon(fallbackIcon, color: kPurple, size: 28),
        );
      },
    );
  }
}

class KsaPackageData {
  final String title;
  final String description;
  final String price;
  final String imageFile;
  final String bookingLocation;

  const KsaPackageData({
    required this.title,
    required this.description,
    required this.price,
    required this.imageFile,
    required this.bookingLocation,
  });
}

const List<KsaPackageData> kAllPackages = [
  KsaPackageData(
    title: '3-Day All-Inclusive VIP Journey Through Qiddiya City',
    description:
        "Indulge in an unforgettable 3-day VIP escape to Qiddiya, where every detail is curated for your comfort. Your stay includes premium hotel accommodations, complimentary breakfast each morning, all-inclusive dining, and seamless private transfers. Step past the crowds with exclusive access to top attractions, letting you focus purely on the thrill and wonder of Saudi Arabia’s capital of entertainment.",
    price: '\$121 onwards (T&C Apply)',
    imageFile: 'Home-Packages-1.jpg',
    bookingLocation: 'Qiddiya City',
  ),
  KsaPackageData(
    title: 'Experience the magic of the Red Sea on a 3-day coastal getaway',
    description:
        'Discover the breathtaking beauty of the Red Sea on a 3-day coastal getaway. Enjoy crystal-clear waters, vibrant marine life, and pristine beaches. Our all-inclusive packages feature luxury accommodations, delicious cuisine, and exciting water activities for a truly unforgettable experience.',
    price: '\$36 onwards (T&C Apply)',
    imageFile: 'Home-Packages-2.jpg',
    bookingLocation: 'Red Sea',
  ),
  KsaPackageData(
    title: 'Connect with faith and history in the holy cities of Mecca and Medina',
    description:
        "Embark on a deeply moving spiritual journey through the sacred cities of Mecca and Medina. Walk in the footsteps of the prophets as you immerse yourself in the rich history, heritage, and profound serenity of these holy sites. This thoughtfully curated package includes expert-led guided tours of key religious landmarks and a comfortable stay in a traditional-style hotel. (Please note: In accordance with local regulations, this package is exclusively available to Muslim travelers.)",
    price: '\$124 onwards (T&C Apply)',
    imageFile: 'Home-Packages-3.jpg',
    bookingLocation: 'Mecca & Medina',
  ),
  KsaPackageData(
    title: "Experience AlUla's living history, where ancient Hegra meets mirrored Maraya",
    description:
        "Step into a timeless journey where the past and future collide in the heart of the Saudi desert. Experience AlUla’s living history, where ancient Hegra meets mirrored Maraya, offering an unforgettable blend of heritage and modern wonder. Explore the towering, hand-carved Nabataean tombs of Hegra, Saudi Arabia’s first UNESCO World Heritage Site, before standing in awe before Maraya, the world’s largest mirrored building that seamlessly reflects the surrounding dramatic sandstone canyons. This curated package invites you to wander through lush oases, stargaze under pristine desert skies, and immerse yourself in the rich culture and breathtaking landscapes of AlUla.",
    price: '\$36 onwards (T&C Apply)',
    imageFile: 'Packages-4.jpg',
    bookingLocation: 'Al Ula',
  ),
  KsaPackageData(
    title: 'Plan your cultural escape to Diriyah, the original home of the House of Saud, and nearby towns',
    description:
        "Journey back to the birthplace of the Kingdom on an enriching getaway filled with heritage and charm. Plan your cultural escape to Diriyah, the original home of the House of Saud, and nearby towns, where storied mud-brick architecture meets vibrant modern hospitality. Stroll through the historic alleyways of At-Turaif, a UNESCO World Heritage Site, savor authentic Najdi cuisine at Bujairi Terrace, and venture out to explore the hidden gems, lush palm groves, and traditional souqs of surrounding historic towns. This curated package offers an authentic glimpse into Saudi Arabia’s royal roots and timeless traditions.",
    price: '\$36 onwards (T&C Apply)',
    imageFile: 'Packages-5.jpg',
    bookingLocation: 'Diriyah',
  ),
  KsaPackageData(
    title: 'Plan your city getaway to Riyadh for sky-high views, luxury shopping, and fine dining',
    description:
        "Discover the vibrant energy of Saudi Arabia’s dynamic capital on an unforgettable urban retreat. Plan your city getaway to Riyadh for sky-high views, luxury shopping, and fine dining, blending sleek modernity with rich cosmopolitan flair. Take in sweeping panoramic vistas from the iconic Kingdom Centre Sky Bridge, browse world-renowned designer boutiques at premier destinations like Centria Mall and VIA Riyadh, and indulge in exquisite culinary creations at the city’s top gourmet restaurants. This curated package delivers the ultimate blend of sophistication, leisure, and world-class hospitality in the heart of Riyadh.",
    price: '\$36 onwards (T&C Apply)',
    imageFile: 'Packages-6.jpg',
    bookingLocation: 'Riyadh',
  ),
  KsaPackageData(
    title: 'Book your full-day escape to Al-Ahsa’s historic oasis, ancient souqs, and local cuisine',
    description:
        "Step into a lush paradise where centuries of history and vibrant traditions come alive. Book your full-day escape to Al-Ahsa’s historic oasis, ancient souqs, and local cuisine for a captivating journey through the world’s largest palm oasis and a UNESCO World Heritage Site. Wander beneath millions of swaying date palms, explore the storied stalls of Souq Al-Qaisariya—one of the oldest markets in the Arabian Peninsula—and savor authentic Hasawi dishes bursting with rich, traditional flavors. This curated day trip offers an unforgettable blend of natural beauty, cultural discovery, and warm local hospitality.",
    price: '\$36 onwards (T&C Apply)',
    imageFile: 'Packages-7.jpg',
    bookingLocation: 'Al Ahsa',
  ),
  KsaPackageData(
    title: 'From KAEC to Historic Jeddah: 2-Day Guided Tour with Transfers & Entry Fees',
    description:
        "Experience a seamless coastal journey where modern luxury meets centuries of Red Sea heritage. Travel from King Abdullah Economic City (KAEC) to Historic Jeddah on a 2-day guided tour with transfers and entry fees included, making your cultural exploration completely effortless. Wander through the enchanting coral-stone alleyways of Al-Balad, a UNESCO World Heritage Site, admire its iconic wooden Roshan balconies, and uncover the rich maritime history of this ancient port city alongside an expert local guide. With comfortable round-trip transportation and all attraction tickets arranged for you, this curated getaway lets you immerse yourself in Jeddah’s timeless charm and vibrant waterfront atmosphere without a single worry.",
    price: '\$900 onwards (T&C Apply)',
    imageFile: 'Packages-8.jpg',
    bookingLocation: 'King Abdullah Economic City & Jeddah',
  ),
  KsaPackageData(
    title: 'Conquer Riyadh’s Red Sands by day and dine under the stars—sandboarding, archery, and dinner included',
    description:
        "Trade the city skyline for rolling golden dunes on an action-packed Arabian desert adventure. Conquer Riyadh’s Red Sands by day and dine under the stars, with sandboarding, archery, and a delicious dinner all included for an unforgettable escape. Feel the adrenaline rush as you carve down towering crimson slopes on a sandboard and test your precision with traditional desert archery before watching the sun dip below the horizon. As night falls, gather around a warm Bedouin-style camp to savor a hearty feast and relax beneath a blanket of sparkling desert stars",
    price: '\$36 onwards (T&C Apply)',
    imageFile: 'Packages-9.jpg',
    bookingLocation: 'Riyadh (Arabian Desert)',
  ),
  KsaPackageData(
    title: 'Explore Madinah’s sacred Seerah sites together—reserve your spot on our guided group tour',
    description:
        "Embark on a deeply moving spiritual journey through the footsteps of Islamic history. Explore Madinah’s sacred Seerah sites together—reserve your spot on our guided group tour for an enriching and seamless experience. Walk alongside knowledgeable guides as you visit iconic landmarks such as Quba Mosque, Mount Uhud, and Masjid al-Qiblatayn, gaining profound insights into the stories and events that shaped the early Muslim community. Designed for comfort, reflection, and shared discovery, this curated group tour takes care of all the logistics so you can focus fully on the serenity and heritage of the Radiant City.  (Please note: In accordance with local regulations, this package is exclusively available to Muslim travelers.)",
    price: '\$36 onwards (T&C Apply)',
    imageFile: 'Packages-10.jpg',
    bookingLocation: 'Medina',
  ),
  KsaPackageData(
    title: 'Abha Highlands Escape: Full-Day Art, Lake & Mountain Tour with Lunch',
    description:
        "Escape to the cool, mist-covered peaks of southern Saudi Arabia for a refreshing day of culture and natural beauty. Join our Abha Highlands Escape—a full-day art, lake, and mountain tour with lunch included—for an unforgettable journey through the heart of the Asir region. Wander through the vibrant murals and traditional galleries of the historic Al Muftaha Art Village, take in the tranquil waters of Abha Dam Lake, and soak up panoramic views from the lush heights of Green Mountain. Complete with a delicious local lunch and seamless guiding, this curated experience lets you savor the scenic charm and artistic soul of Abha in complete comfort.",
    price: '\$16 onwards (T&C Apply)',
    imageFile: 'Packages-11.jpg',
    bookingLocation: 'Abha',
  ),
  KsaPackageData(
    title: '4-Day Taif Heritage, Nature & Mountain Adventure',
    description:
        "Retreat to the cool mountain air of Saudi Arabia’s \"City of Roses\" on an unforgettable four-day escape. Experience our 4-Day Taif Heritage, Nature & Mountain Adventure, designed to blend rich Hijazi history with breathtaking highland scenery. Stroll through fragrant rose farms and traditional distilleries, step back in time at the grand Shubra Palace and historic souqs, and take in sweeping canyon views along the winding Al Hada mountain road and cable cars. Complete with outdoor adventures in the lush valleys of Al Shafa, this curated multi-day getaway offers the ultimate mix of culture, relaxation, and mountain exploration.",
    price: '\$16 onwards (T&C Apply)',
    imageFile: 'Packages-12.jpg',
    bookingLocation: 'Taif',
  ),
];

const List<String> kDestinations = [
  'Qiddiya City',
  'Red Sea',
  'Mecca & Medina',
  'Al Ula',
  'Diriyah',
  'Riyadh',
  'Al Ahsa',
  'King Abdullah Economic City & Jeddah',
  'Riyadh (Arabian Desert)',
  'Medina',
  'Abha',
  'Taif',
];

class OdysseyMainShell extends StatefulWidget {
  const OdysseyMainShell({super.key});

  @override
  State<OdysseyMainShell> createState() => _OdysseyMainShellState();
}

class _OdysseyMainShellState extends State<OdysseyMainShell> {
  int _tab = 0;
  String? _preselectedLocation;
  bool _offline = false;
  bool _playingOfflineGame = false;
  late Timer _clockTimer;
  String _ksaTimeLabel = '';

  @override
  void initState() {
    super.initState();
    _updateClock();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateClock());
  }

  void _updateClock() {
    final ksaNow = DateTime.now().toUtc().add(const Duration(hours: 3));
    final hour12 = ksaNow.hour == 0
        ? 12
        : (ksaNow.hour > 12 ? ksaNow.hour - 12 : ksaNow.hour);
    final amPm = ksaNow.hour >= 12 ? 'PM' : 'AM';
    final mm = ksaNow.minute.toString().padLeft(2, '0');
    final ss = ksaNow.second.toString().padLeft(2, '0');
    if (mounted) {
      setState(() => _ksaTimeLabel = 'KSA: $hour12:$mm:$ss $amPm');
    }
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  void _openBookWithLocation(String? loc) {
    setState(() {
      _preselectedLocation = loc;
      _tab = 3;
    });
  }

  void _setOffline(bool val) {
    if (_offline != val && mounted) {
      setState(() {
        _offline = val;
        if (!val) _playingOfflineGame = false;
      });
    }
  }

  void _openSaudiAiSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SaudiAiChatSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 840;

    final pages = [
      HomeTab(
        onOpenPackages: () => setState(() => _tab = 2),
        onOpenAbout: () => setState(() => _tab = 1),
        onOpenBook: (loc) => _openBookWithLocation(loc),
        onOpenAsk: () => setState(() => _tab = 4),
      ),
      AboutTab(onOpenBook: () => _openBookWithLocation(null)),
      PackagesTab(onSelectPackage: (loc) => _openBookWithLocation(loc)),
      BookTab(
        initialLocation: _preselectedLocation,
        onOffline: () => _setOffline(true),
        onOnline: () => _setOffline(false),
      ),
      AskQuestionsTab(
        onOffline: () => _setOffline(true),
        onOnline: () => _setOffline(false),
      ),
    ];

    final mainBody = Stack(
      children: [
        pages[_tab],
        if (_offline && !_playingOfflineGame)
          NoNetworkOverlay(
            onRetry: () => _setOffline(false),
            onPlayGame: () => setState(() => _playingOfflineGame = true),
          ),
        if (_playingOfflineGame)
          OfflineSaudiRunnerGame(
            onExit: () => setState(() => _playingOfflineGame = false),
          ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: kDark,
        elevation: 2,
        title: Text(
          width < 420
              ? "Aban's Saudi Odyssey"
              : "Aban's Saudi Odyssey - Travel and Tourism",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              _ksaTimeLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      body: useRail
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _tab,
                  onDestinationSelected: (i) => setState(() => _tab = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(icon: Icon(Icons.home), label: Text('Home')),
                    NavigationRailDestination(icon: Icon(Icons.info_outline), label: Text('About')),
                    NavigationRailDestination(icon: Icon(Icons.card_travel), label: Text('Package')),
                    NavigationRailDestination(icon: Icon(Icons.luggage), label: Text('Book')),
                    NavigationRailDestination(icon: Icon(Icons.help_outline), label: Text('Ask')),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: mainBody),
              ],
            )
          : mainBody,
      floatingActionButton: (_offline || _playingOfflineGame)
          ? null
          : FloatingActionButton.extended(
              onPressed: _openSaudiAiSheet,
              backgroundColor: kPurple,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.smart_toy),
              label: const Text('Ask Saudi AI'),
            ),
      bottomNavigationBar: useRail
          ? null
          : NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() => _tab = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.info_outline), label: Text('About')),
                NavigationDestination(icon: Icon(Icons.card_travel), label: Text('Package')),
                NavigationDestination(icon: Icon(Icons.luggage), label: Text('Book')),
                NavigationDestination(icon: Icon(Icons.help_outline), label: Text('Ask')),
                NavigationDestination(icon: Icon(Icons.info_outline), label: 'About'),
                NavigationDestination(icon: Icon(Icons.card_travel), label: 'Package'),
                NavigationDestination(icon: Icon(Icons.luggage), label: 'Book'),
                NavigationDestination(icon: Icon(Icons.help_outline), label: 'Ask'),
              ],
            ),
    );
  }
}

class NoNetworkOverlay extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onPlayGame;
  const NoNetworkOverlay({
    super.key,
    required this.onRetry,
    required this.onPlayGame,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xEB222222),
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(24),
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const KsaImg(
                    file: 'no_network.gif',
                    width: 130,
                    height: 130,
                    fit: BoxFit.cover,
                    fallbackIcon: Icons.wifi_off,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'NO NETWORK',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kPurple),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Please check your internet connection and try again.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kMutedText),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPurple,
                          foregroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(),
                        ),
                        onPressed: onPlayGame,
                        icon: const Icon(Icons.sports_esports),
                        label: const Text('Play Game'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kDark,
                          foregroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(),
                        ),
                        onPressed: onRetry,
                        child: const Text('RETRY'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RunnerLandmark {
  double x;
  double y;
  final String label;
  bool collected = false;
  _RunnerLandmark(this.x, this.y, this.label);
}

class _RunnerAirport {
  double x;
  final double w;
  final double h;
  final double y;
  _RunnerAirport(this.x, this.w, this.h, this.y);
}

class OfflineSaudiRunnerGame extends StatefulWidget {
  final VoidCallback onExit;
  const OfflineSaudiRunnerGame({super.key, required this.onExit});

  @override
  State<OfflineSaudiRunnerGame> createState() => _OfflineSaudiRunnerGameState();
}

class _OfflineSaudiRunnerGameState extends State<OfflineSaudiRunnerGame> {
  static const double _gameW = 360;
  static const double _gameH = 260;
  static const double _groundY = 210;
  static const List<String> _landmarksList = [
    'AlUla',
    'Diriyah',
    'Red Sea',
    'Riyadh',
    'Abha',
    'Taif',
  ];

  final Random _rng = Random();
  Timer? _loop;

  double _playerY = _groundY;
  double _vy = 0;
  bool _onGround = true;
  bool _ducking = false;
  double _speed = 155;
  double _distanceScore = 0;
  int _landmarkScore = 0;
  int _bestScore = 0;
  double _spawnTimer = 0.8;
  bool _gameOver = false;
  String _gameOverMsg = '';

  final List<_RunnerLandmark> _landmarks = [];
  final List<_RunnerAirport> _airports = [];

  @override
  void initState() {
    super.initState();
    _reset();
    _loop = Timer.periodic(const Duration(milliseconds: 16), (_) => _step(0.016));
  }

  void _reset() {
    setState(() {
      _playerY = _groundY;
      _vy = 0;
      _onGround = true;
      _ducking = false;
      _speed = 155;
      _distanceScore = 0;
      _landmarkScore = 0;
      _spawnTimer = 0.7;
      _gameOver = false;
      _gameOverMsg = '';
      _landmarks.clear();
      _airports.clear();
    });
  }

  void _jump() {
    if (_gameOver) {
      _reset();
      return;
    }
    if (_onGround) {
      _vy = -420;
      _onGround = false;
    }
  }

  void _step(double dt) {
    if (_gameOver || !mounted) return;

    setState(() {
      _speed = min(340, _speed + 4.0 * dt);
      _distanceScore += _speed * dt * 0.04;

      if (!_onGround) {
        _vy += 1250 * dt;
        _playerY += _vy * dt;
        if (_playerY >= _groundY) {
          _playerY = _groundY;
          _vy = 0;
          _onGround = true;
        }
      }

      _spawnTimer -= dt;
      if (_spawnTimer <= 0) {
        final spawnX = _gameW + 24;
        final elevated = _rng.nextDouble() < 0.25;
        final apH = elevated ? 22.0 : 32.0;
        final apY = elevated ? (_groundY - 54.0) : (_groundY - apH);
        _airports.add(_RunnerAirport(spawnX, 38, apH, apY));

        final lmY = _groundY - (_rng.nextDouble() < 0.6 ? 56.0 : 18.0);
        _landmarks.add(
          _RunnerLandmark(
            spawnX + 55 + _rng.nextInt(55),
            lmY,
            _landmarksList[_rng.nextInt(_landmarksList.length)],
          ),
        );
        _spawnTimer = (1.1 + _rng.nextDouble() * 0.65) * (155 / _speed);
      }

      final pH = (_ducking && _onGround) ? 20.0 : 34.0;
      final pRect = Rect.fromLTWH(56, _playerY - pH, 24, pH);

      for (final lm in _landmarks) {
        lm.x -= _speed * dt;
        if (!lm.collected) {
          final lRect = Rect.fromCenter(center: Offset(lm.x, lm.y), width: 22, height: 22);
          if (pRect.overlaps(lRect)) {
            lm.collected = true;
            _landmarkScore += 25;
          }
        }
      }

      for (final ap in _airports) {
        ap.x -= _speed * dt;
        final aRect = Rect.fromLTWH(ap.x, ap.y, ap.w, ap.h);
        if (pRect.overlaps(aRect)) {
          _gameOver = true;
          _gameOverMsg = 'Hit an AIRPORT — flown out of KSA!';
        }
      }

      _landmarks.removeWhere((l) => l.x < -30 || l.collected);
      _airports.removeWhere((a) => a.x < -50);

      final total = _distanceScore.floor() + _landmarkScore;
      if (total > _bestScore) _bestScore = total;
    });
  }

  @override
  void dispose() {
    _loop?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalScore = _distanceScore.floor() + _landmarkScore;
    return Container(
      color: const Color(0xF5222222),
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            color: Colors.white,
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Saudi Odyssey Runner',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kPurple),
                      ),
                    ),
                    IconButton(onPressed: widget.onExit, icon: const Icon(Icons.close)),
                  ],
                ),
                Text(
                  'Score: $totalScore   |   Best: $_bestScore   |   Places: ${_landmarkScore ~/ 25}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final boardW = constraints.maxWidth.clamp(220.0, 440.0);
                    final boardH = boardW * (_gameH / _gameW);
                    return GestureDetector(
                      onTap: _jump,
                      child: Container(
                        width: boardW,
                        height: boardH,
                        decoration: BoxDecoration(border: Border.all(color: kDark)),
                        child: CustomPaint(
                          painter: _RunnerPainter(
                            playerY: _playerY,
                            ducking: _ducking && _onGround,
                            landmarks: _landmarks,
                            airports: _airports,
                            gameOver: _gameOver,
                            gameOverMsg: _gameOverMsg,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPurple,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _jump,
                      child: Text(_gameOver ? 'Play Again' : 'JUMP'),
                    ),
                    GestureDetector(
                      onTapDown: (_) => setState(() => _ducking = true),
                      onTapUp: (_) => setState(() => _ducking = false),
                      onTapCancel: () => setState(() => _ducking = false),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kDark,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {},
                        child: const Text('DUCK'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RunnerPainter extends CustomPainter {
  final double playerY;
  final bool ducking;
  final List<_RunnerLandmark> landmarks;
  final List<_RunnerAirport> airports;
  final bool gameOver;
  final String gameOverMsg;

  _RunnerPainter({
    required this.playerY,
    required this.ducking,
    required this.landmarks,
    required this.airports,
    required this.gameOver,
    required this.gameOverMsg,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / _OfflineSaudiRunnerGameState._gameW;
    final scaleY = size.height / _OfflineSaudiRunnerGameState._gameH;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    canvas.drawRect(const Rect.fromLTWH(0, 0, 360, 260), Paint()..color = const Color(0xFFF7F4EC));
    canvas.drawRect(
      const Rect.fromLTWH(0, 210, 360, 50),
      Paint()..color = const Color(0xFFDAB981),
    );
    canvas.drawLine(const Offset(0, 210), const Offset(360, 210), Paint()..color = kDark..strokeWidth = 2);

    for (final lm in landmarks) {
      canvas.drawCircle(Offset(lm.x, lm.y), 9, Paint()..color = const Color(0xFFD4A017));
      final tp = TextPainter(
        text: TextSpan(
          text: lm.label,
          style: const TextStyle(color: kDark, fontSize: 9, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(lm.x - tp.width / 2, lm.y - 20));
    }

    for (final ap in airports) {
      canvas.drawRect(Rect.fromLTWH(ap.x, ap.y, ap.w, ap.h), Paint()..color = const Color(0xFFB71C1C));
      final tp = TextPainter(
        text: const TextSpan(
          text: 'AIRPORT',
          style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(ap.x + (ap.w - tp.width) / 2, ap.y + 4));
    }

    final h = ducking ? 20.0 : 34.0;
    canvas.drawRect(Rect.fromLTWH(56, playerY - h, 24, h), Paint()..color = kPurple);

    if (gameOver) {
      canvas.drawRect(const Rect.fromLTWH(0, 0, 360, 260), Paint()..color = const Color(0xAA222222));
      final tp = TextPainter(
        text: TextSpan(
          text: '$gameOverMsg\nTap JUMP to restart',
          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 336);
      tp.paint(canvas, Offset((360 - tp.width) / 2, (260 - tp.height) / 2));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RunnerPainter oldDelegate) => true;
}

class SaudiAiChatSheet extends StatefulWidget {
  const SaudiAiChatSheet({super.key});

  @override
  State<SaudiAiChatSheet> createState() => _SaudiAiChatSheetState();
}

class _SaudiAiChatSheetState extends State<SaudiAiChatSheet> {
  final TextEditingController _input = TextEditingController();
  final List<({bool isUser, String text})> _messages = [
    (
      isUser: false,
      text:
          "Assalamu Alaikum! I’m your Aban’s Saudi Odyssey AI guide. Ask me about AlUla, Riyadh, Red Sea packages, prices, or departure airports!",
    ),
  ];
  final List _history = [];
  bool _sending = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String text) async {
    final clean = text.trim();
    if (clean.isEmpty || _sending) return;

    setState(() {
      _messages.add((isUser: true, text: clean));
      _sending = true;
    });
    _input.clear();

    try {
      final res = await http
          .post(
            Uri.parse(kAiChatUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': clean,
              'history': _history,
            }),
          )
          .timeout(const Duration(seconds: 20));

      final decoded = jsonDecode(res.body);
      final reply = (decoded is Map<String, dynamic>
              ? (decoded['reply'] ?? decoded['error'] ?? res.body)
              : res.body)
          .toString();

      if (mounted) {
        setState(() {
          _messages.add((isUser: false, text: reply));
          _history.add({'role': 'user', 'text': clean});
          _history.add({'role': 'model', 'text': reply});
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add((isUser: false, text: 'Connection error: $e'));
        });
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom;
    final bubbleMaxW = min(460.0, media.size.width * 0.78);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: media.size.height * 0.88,
      ),
      child: Container(
        height: media.size.height * 0.74 + bottomInset,
        padding: EdgeInsets.only(bottom: bottomInset),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: kDark,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Saudi Odyssey AI Guide',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: _messages.length,
                itemBuilder: (_, idx) {
                  final m = _messages[idx];
                  return Align(
                    alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      constraints: BoxConstraints(maxWidth: bubbleMaxW),
                      decoration: BoxDecoration(
                        color: m.isUser ? kPurple : const Color(0xFFF7F4EC),
                        border: Border.all(color: m.isUser ? kPurple : kDark),
                      ),
                      child: Text(
                        m.text,
                        style: TextStyle(color: m.isUser ? Colors.white : kDark, height: 1.45),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_sending) const LinearProgressIndicator(color: kPurple),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: kDark))),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      decoration: const InputDecoration(
                        hintText: 'Ask about Saudi Arabia...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: _sendMessage,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    style: IconButton.styleFrom(backgroundColor: kPurple, foregroundColor: Colors.white),
                    onPressed: () => _sendMessage(_input.text),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OdysseyBtn extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const OdysseyBtn({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: kDark,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        shape: const RoundedRectangleBorder(),
      ),
      onPressed: onPressed,
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

class HomeTab extends StatelessWidget {
  final VoidCallback onOpenPackages;
  final VoidCallback onOpenAbout;
  final void Function(String? location) onOpenBook;
  final VoidCallback onOpenAsk;

  const HomeTab({
    super.key,
    required this.onOpenPackages,
    required this.onOpenAbout,
    required this.onOpenBook,
    required this.onOpenAsk,
  });

  static const slides = [
    ('Home-slide-1.jpg', 'EXPLORE, DISCOVER, TRAVEL', 'DISCOVER THE WONDERS OF SAUDI ARABIA!'),
    ('Home-slide-2.jpg', 'EXPLORE, DISCOVER, TRAVEL', 'EXPLORE THE CITIES OF RIYADH AND MUCH MORE!'),
    ('Home-slide-3.jpg', 'EXPLORE, DISCOVER, TRAVEL', 'VISIT THE HISTORICAL SITES OF SAUDI ARABIA!'),
  ];

  static const services = [
    ('Services-Icon-1-Photoroom.png', 'Saudi Tourist eVisa Portal'),
    ('Services-Icon-2-Photoroom.png', 'Packages'),
    ('Services-Icon-3-Photoroom.png', 'City & Regional Guides'),
    ('Services-Icon-4-Photoroom.png', 'Curated Itineraries'),
    ('Services-Icon-5-Photoroom.png', 'Tours'),
    ('Services-Icon-6-Photoroom.png', 'Multichannel Assistance'),
  ];

  @override
  Widget build(BuildContext context) {
    final homePkgs = kAllPackages.take(3).toList();
    final heroHeight = (MediaQuery.sizeOf(context).height * 0.46).clamp(280.0, 440.0);

    return ListView(
      padding: const EdgeInsets.only(bottom: 84),
      children: [
        SizedBox(
          height: heroHeight,
          child: PageView.builder(
            itemCount: slides.length,
            itemBuilder: (_, idx) {
              final s = slides[idx];
              return Stack(
                fit: StackFit.expand,
                children: [
                  KsaImg(file: s.$1, fit: BoxFit.cover),
                  Container(color: const Color(0x88000000)),
                  Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              s.$2,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.$3,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 14),
                            OdysseyBtn(label: 'Discover More', onPressed: onOpenPackages),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        _centeredSection(
          Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 12.0;
                final cols = constraints.maxWidth >= 900
                    ? 4
                    : (constraints.maxWidth >= 600 ? 3 : 2);
                final tileWidth = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                return Column(
                  children: [
                    const Text(
                      'OUR SERVICES',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kDark),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: services
                          .map(
                            (item) => SizedBox(
                              width: tileWidth,
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 132),
                                color: kPurple,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    KsaImg(file: item.$1, height: 46, fit: BoxFit.contain),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.$2,
                                      textAlign: TextAlign.center,
                                      softWrap: true,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        Container(
          color: kLightBg,
          padding: const EdgeInsets.all(16),
          child: _centeredSection(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const KsaImg(file: 'Home-About-Us.jpg', height: 220, width: double.infinity),
                const SizedBox(height: 14),
                const Text(
                  'About Us',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kDark),
                ),
                const SizedBox(height: 8),
                const Text(
                  'We are a leading travel company from Saudi Arabia, dedicated to providing exceptional experiences for our clients. With years of experience in the industry, we strive to make every Saudi journey memorable and enjoyable. Let us take you on a journey of discovery and adventure through the rich culture and stunning landscapes of our beautiful kingdom.',
                  style: TextStyle(color: kMutedText, height: 1.55),
                ),
                const SizedBox(height: 12),
                OdysseyBtn(label: 'Read More', onPressed: onOpenAbout),
              ],
            ),
          ),
        ),
        _centeredSection(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'OUR PACKAGES',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kDark),
                ),
                const SizedBox(height: 14),
                ...homePkgs.map(
                  (p) => Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      border: Border.all(color: kDark),
                      color: Colors.white,
                    ),
                    child: Column(
                      children: [
                        KsaImg(file: p.imageFile, height: 210, width: double.infinity),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              Text(
                                p.title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                p.description,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: kMutedText, height: 1.5),
                              ),
                              const SizedBox(height: 12),
                              OdysseyBtn(
                                label: 'Book Now',
                                onPressed: () => onOpenBook(p.bookingLocation),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                OdysseyBtn(label: 'Load More', onPressed: onOpenPackages),
              ],
            ),
          ),
        ),
        Container(
          color: kLightBg,
          padding: const EdgeInsets.all(20),
          child: _centeredSection(
            Column(
              children: [
                const Text(
                  'UPTO 80% OFF',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kDark),
                ),
                const SizedBox(height: 8),
                const Text(
                  "The first 81 travelers to book with us can enjoy up to 80% off their selected package. Don't miss out on this incredible opportunity to save big on your next adventure!",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kMutedText, height: 1.55),
                ),
                const SizedBox(height: 12),
                OdysseyBtn(label: 'Book Now', onPressed: () => onOpenBook(null)),
              ],
            ),
          ),
        ),
        SiteFooterBlock(
          onOpenAsk: onOpenAsk,
          onOpenAbout: onOpenAbout,
        ),
      ],
    );
  }
}

class PackagesTab extends StatelessWidget {
  final void Function(String location) onSelectPackage;
  const PackagesTab({super.key, required this.onSelectPackage});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
      children: [
        _centeredSection(
          Column(
            children: [
              const Text(
                'TOP DESTINATIONS',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kDark),
              ),
              const SizedBox(height: 14),
              ...kAllPackages.map(
                (p) => Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(border: Border.all(color: kDark), color: Colors.white),
                  child: Column(
                    children: [
                      KsaImg(file: p.imageFile, height: 210, width: double.infinity),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            Text(
                              p.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              p.description,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: kMutedText, height: 1.5),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              p.price,
                              style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 10),
                            OdysseyBtn(
                              label: 'Book Now',
                              onPressed: () => onSelectPackage(p.bookingLocation),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class BookTab extends StatefulWidget {
  final String? initialLocation;
  final VoidCallback onOffline;
  final VoidCallback onOnline;

  const BookTab({
    super.key,
    this.initialLocation,
    required this.onOffline,
    required this.onOnline,
  });

  @override
  State<BookTab> createState() => _BookTabState();
}

class _BookTabState extends State<BookTab> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _guests = TextEditingController(text: '1');
  final _arrivals = TextEditingController(text: '2026-12-26');
  final _leaving = TextEditingController(text: '2026-12-31');

  String? _location;
  String? _airline;
  String? _departureAirport;
  bool _submitting = false;
  String? _resultMessage;

  static const airlines = [
    ('Saudia', 'Saudia (Saudi Arabian Airlines)', 'Saudia.png'),
    ('Riyadh Air', 'Riyadh Air', 'Riyadh Air.png'),
    ('flynas', 'flynas', 'Flynas.png'),
    ('flyadeal', 'flyadeal', 'flydeal.png'),
  ];

  @override
  void initState() {
    super.initState();
    _location = widget.initialLocation;
  }

  @override
  void didUpdateWidget(covariant BookTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialLocation != null && widget.initialLocation != oldWidget.initialLocation) {
      setState(() => _location = widget.initialLocation);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    _guests.dispose();
    _arrivals.dispose();
    _leaving.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController controller, {DateTime? minDate}) async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(controller.text) ?? now;
    final firstDate = minDate ?? DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(firstDate) ? firstDate : initial,
      firstDate: firstDate,
      lastDate: DateTime(now.year + 3, 12, 31),
    );
    if (picked != null && mounted) {
      final mm = picked.month.toString().padLeft(2, '0');
      final dd = picked.day.toString().padLeft(2, '0');
      setState(() => controller.text = '${picked.year}-$mm-$dd');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_location == null || _location!.isEmpty) {
      setState(() => _resultMessage = 'Please select your KSA destination.');
      return;
    }
    if (_airline == null || _airline!.isEmpty) {
      setState(() => _resultMessage = 'Please select your preferred airline before submitting!');
      return;
    }
    if (_departureAirport == null || _departureAirport!.isEmpty) {
      setState(() => _resultMessage = 'Please select your departure airport before submitting!');
      return;
    }

    setState(() {
      _submitting = true;
      _resultMessage = null;
    });

    try {
      final res = await http
          .post(
            Uri.parse(kCreateBookingUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': _name.text.trim(),
              'email': _email.text.trim(),
              'phone': _phone.text.trim(),
              'address': _address.text.trim(),
              'location': _location,
              'guests': int.tryParse(_guests.text.trim()) ?? 1,
              'airline': _airline,
              'departure_airport': _departureAirport,
              'arrivals': _arrivals.text.trim(),
              'leaving': _leaving.text.trim(),
            }),
          )
          .timeout(const Duration(seconds: 12));

      widget.onOnline();
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        setState(() {
          _resultMessage = (decoded['message'] ?? decoded['warning'] ?? decoded['error'] ?? res.body).toString();
        });
      } else {
        setState(() => _resultMessage = res.body);
      }
    } on TimeoutException {
      widget.onOffline();
    } catch (e) {
      if (!kIsWeb && e is SocketException) {
        widget.onOffline();
      } else {
        setState(() => _resultMessage = 'Error: $e');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableAirports = _airline != null ? (kAirlineAirports[_airline] ?? const <String>[]) : const <String>[];

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
        children: [
          _centeredSection(
            maxWidth: 720,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'BOOK YOUR TRIP TO SAUDI ARABIA NOW!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kDark),
                ),
                const SizedBox(height: 14),
                Container(
                  color: kLightBg,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(
                          labelText: 'Name *',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _email,
                        decoration: const InputDecoration(
                          labelText: 'Email *',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || !v.contains('@')) ? 'Valid email required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone # *',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _address,
                        decoration: const InputDecoration(
                          labelText: 'Your address *',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: kDestinations.contains(_location) ? _location : null,
                        decoration: const InputDecoration(
                          labelText: 'Where do you want to go in Saudi Arabia? *',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                        ),
                        items: kDestinations
                            .map((d) => DropdownMenuItem(value: d, child: Text(d, overflow: TextOverflow.ellipsis)))
                            .toList(),
                        onChanged: (val) => setState(() => _location = val),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _guests,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Number of guests *',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || (int.tryParse(v) ?? 0) < 1) ? 'At least 1 guest' : null,
                      ),
                      const SizedBox(height: 12),
                      const Text('Preferred airline *', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      ...airlines.map(
                        (a) {
                          final selected = _airline == a.$1;
                          return InkWell(
                            onTap: () {
                              setState(() {
                                _airline = a.$1;
                                _departureAirport = null;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Icon(
                                    selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                                    color: selected ? kPurple : kMutedText,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  KsaImg(file: a.$3, width: 32, height: 24, fit: BoxFit.contain),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(a.$2, softWrap: true)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: availableAirports.contains(_departureAirport) ? _departureAirport : null,
                        decoration: InputDecoration(
                          labelText: _airline == null ? 'Select an airline first' : 'Departure airport *',
                          fillColor: Colors.white,
                          filled: true,
                          border: const OutlineInputBorder(),
                        ),
                        items: availableAirports
                            .map((ap) => DropdownMenuItem(value: ap, child: Text(ap, overflow: TextOverflow.ellipsis)))
                            .toList(),
                        onChanged: _airline == null ? null : (val) => setState(() => _departureAirport = val),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _arrivals,
                        readOnly: true,
                        onTap: () => _pickDate(_arrivals),
                        decoration: const InputDecoration(
                          labelText: 'Arrivals (YYYY-MM-DD) *',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _leaving,
                        readOnly: true,
                        onTap: () => _pickDate(
                          _leaving,
                          minDate: DateTime.tryParse(_arrivals.text),
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Leaving (YYYY-MM-DD) *',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      OdysseyBtn(
                        label: _submitting ? 'Submitting...' : 'Submit',
                        onPressed: _submitting ? () {} : _submit,
                      ),
                      if (_resultMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(_resultMessage!, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ],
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

class AskQuestionsTab extends StatefulWidget {
  final VoidCallback onOffline;
  final VoidCallback onOnline;

  const AskQuestionsTab({
    super.key,
    required this.onOffline,
    required this.onOnline,
  });

  @override
  State<AskQuestionsTab> createState() => _AskQuestionsTabState();
}

class _AskQuestionsTabState extends State<AskQuestionsTab> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _question = TextEditingController();
  bool _sending = false;
  String? _status;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _question.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _sending = true;
      _status = null;
    });

    try {
      final res = await http
          .post(
            Uri.parse(kAskQuestionUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': _name.text.trim(),
              'email': _email.text.trim(),
              'question': _question.text.trim(),
            }),
          )
          .timeout(const Duration(seconds: 12));

      widget.onOnline();
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        setState(() => _status = (decoded['message'] ?? decoded['error'] ?? res.body).toString());
      } else {
        setState(() => _status = res.body);
      }
    } on TimeoutException {
      widget.onOffline();
    } catch (e) {
      if (!kIsWeb && e is SocketException) {
        widget.onOffline();
      } else {
        setState(() => _status = 'Error: $e');
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
        children: [
          _centeredSection(
            maxWidth: 720,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'ASK QUESTIONS',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kDark),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Have questions about our KSA tour packages, Riyadh & AlUla itineraries, or bookings? Feel free to reach out to us!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kMutedText),
                ),
                const SizedBox(height: 14),
                Container(
                  color: kLightBg,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(
                          labelText: 'Your Name *',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _email,
                        decoration: const InputDecoration(
                          labelText: 'Your Email *',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || !v.contains('@')) ? 'Valid email required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _question,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Your Question *',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 14),
                      OdysseyBtn(
                        label: _sending ? 'Submitting...' : 'Submit',
                        onPressed: _sending ? () {} : _send,
                      ),
                      if (_status != null) ...[
                        const SizedBox(height: 12),
                        Text(_status!, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ],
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

class _ReviewItem {
  final String name;
  final String avatarFile;
  final String? localAvatarPath;
  final Uint8List? avatarBytes;
  final int stars;
  final String text;

  const _ReviewItem({
    required this.name,
    required this.avatarFile,
    this.localAvatarPath,
    this.avatarBytes,
    required this.stars,
    required this.text,
  });
}

class AboutTab extends StatefulWidget {
  final VoidCallback onOpenBook;
  const AboutTab({super.key, required this.onOpenBook});

  @override
  State<AboutTab> createState() => _AboutTabState();
}

class _AboutTabState extends State<AboutTab> {
  final _revFormKey = GlobalKey<FormState>();
  final _revName = TextEditingController();
  final _revText = TextEditingController();
  final _revPhotoPath = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedPhoto;
  Uint8List? _pickedPhotoBytes;
  int _selectedStars = 5;
  bool _submittingReview = false;
  String? _reviewBanner;

  final List<_ReviewItem> _reviews = [
    const _ReviewItem(
      name: 'Sara John',
      avatarFile: 'Sara-John-Traveller.png',
      stars: 5,
      text: 'This was the best trip ever to the Red Sea. Me and my partner went seadiving, ate seafood, and swam in the warm swimming pool. 5 STARS! No exceptions!',
    ),
    const _ReviewItem(
      name: 'Smith Doe',
      avatarFile: 'Smith-Joe-Traveller.png',
      stars: 5,
      text: 'The Qiddiya Package was the best package ever! I went to Six Flags Qiddiya City, and Aquarabia. I also went to the National Golf Club near Qiddiya City. I enjoyed every ride. They gave me a resort in Al-Muzzhamiya. The best day ever. 5 STARS! No exceptions!',
    ),
    const _ReviewItem(
      name: 'Muhammed Ali bin Qasmi bin Salman bin Abdulaziz bin Saud',
      avatarFile: 'Muhammed-Ali-bin-Qasmi-bin-Salman-bin-Abdulaziz-bin-Saud-Traveller.png',
      stars: 4,
      text: "This was my first time visiting the holy cities of Mecca and Medina. I always wished to go there and perform Hajj. Now I even went to the Prophet's Mosque. Thank you for making this dream possible with such cheap prices. 4 STARS! No exceptions! May Allah bless you!",
    ),
    const _ReviewItem(
      name: 'John Doe',
      avatarFile: 'John-Doe-Travleller.png',
      stars: 4,
      text: 'I am an US archaeologist. I have visited Al Ula, and lo, so many historic sites. I studied them. Thank you for this package. 4 STARS!',
    ),
    const _ReviewItem(
      name: 'Adam Wood',
      avatarFile: 'Adam-Wood-Traveller.png',
      stars: 5,
      text: 'I always wished to visit Riyadh. You made that dream possible. I explored places, went to skyscrapers, and eat some fancy food in some fancy restuarants. Thank you for making my wish possible. 5 STARS! No exceptions!',
    ),
    const _ReviewItem(
      name: 'Alina John',
      avatarFile: 'Lara-John-Traveller.jpg',
      stars: 5,
      text: 'I went to Abha. The view was great. All of this was possible cheaply. 5 STARS!',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadServerReviews();
  }

  Future<void> _loadServerReviews() async {
    try {
      final res = await http.get(Uri.parse(kGetReviewsUrl)).timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        final list = decoded is List ? decoded : (decoded is Map && decoded['reviews'] is List ? decoded['reviews'] : const []);
        final fetched = <_ReviewItem>[];
        for (final row in list) {
          if (row is Map) {
            final name = (row['user_name'] ?? row['name'] ?? '').toString().trim();
            final text = (row['review_text'] ?? row['review'] ?? '').toString().trim();
            final stars = int.tryParse((row['rating'] ?? '5').toString()) ?? 5;
            if (name.isNotEmpty && text.isNotEmpty) {
              fetched.add(
                _ReviewItem(
                  name: name,
                  avatarFile: 'default_avatar.png',
                  stars: stars.clamp(1, 5),
                  text: text,
                ),
              );
            }
          }
        }
        if (fetched.isNotEmpty && mounted) {
          setState(() {
            _reviews.insertAll(0, fetched);
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pickedPhoto = file;
        _pickedPhotoBytes = bytes;
        _revPhotoPath.text = file.name.isNotEmpty ? file.name : file.path;
        _reviewBanner = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _reviewBanner = 'Photo selection unavailable: $e';
        });
      }
    }
  }

  @override
  void dispose() {
    _revName.dispose();
    _revText.dispose();
    _revPhotoPath.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (!_revFormKey.currentState!.validate()) return;
    setState(() {
      _submittingReview = true;
      _reviewBanner = null;
    });

    final name = _revName.text.trim();
    final text = _revText.text.trim();
    final customPath = _revPhotoPath.text.trim();
    final hasLocalFile = !kIsWeb && customPath.isNotEmpty && File(customPath).existsSync();

    try {
      final req = http.MultipartRequest('POST', Uri.parse(kSubmitReviewUrl));
      req.fields['user_name'] = name;
      req.fields['rating'] = _selectedStars.toString();
      req.fields['review_text'] = text;
      if (_pickedPhotoBytes != null && _pickedPhoto != null) {
        req.files.add(
          http.MultipartFile.fromBytes(
            'photo_file',
            _pickedPhotoBytes!,
            filename: _pickedPhoto!.name.isNotEmpty ? _pickedPhoto!.name : 'review_photo.jpg',
          ),
        );
      } else if (hasLocalFile) {
        req.files.add(await http.MultipartFile.fromPath('photo_file', customPath));
      }
      await req.send().timeout(const Duration(seconds: 10));
    } catch (_) {}

    if (mounted) {
      setState(() {
        _reviews.insert(
          0,
          _ReviewItem(
            name: name,
            avatarFile: 'default_avatar.png',
            localAvatarPath: hasLocalFile ? customPath : null,
            avatarBytes: _pickedPhotoBytes,
            stars: _selectedStars,
            text: text,
          ),
        );
        _revName.clear();
        _revText.clear();
        _revPhotoPath.clear();
        _pickedPhoto = null;
        _pickedPhotoBytes = null;
        _selectedStars = 5;
        _submittingReview = false;
        _reviewBanner = 'Thank you! Your review has been added.';
      });
    }
  }

  Widget _buildReviewAvatar(_ReviewItem r) {
    if (r.avatarBytes != null) {
      return Image.memory(
        r.avatarBytes!,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
      );
    }
    if (!kIsWeb && r.localAvatarPath != null) {
      return Image.file(
        File(r.localAvatarPath!),
        width: 56,
        height: 56,
        fit: BoxFit.cover,
      );
    }
    return KsaImg(
      file: r.avatarFile,
      width: 56,
      height: 56,
      fit: BoxFit.cover,
      fallbackIcon: Icons.person,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
      children: [
        _centeredSection(
          Column(
            children: [
              const KsaImg(file: 'Home-About-Us.jpg', height: 220, width: double.infinity),
              const SizedBox(height: 14),
              const Text(
                'WHY should you choose US?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kDark),
              ),
              const SizedBox(height: 8),
              const Text(
                'Explore the best of Saudi Arabia with tailored itineraries crafted by local experts. We handle every detail, from seamless visas and flights to handpicked stays across Riyadh, AlUla, and the Red Sea. Enjoy authentic cultural experiences and hidden gems that go far beyond standard tourist routes.',
                textAlign: TextAlign.center,
                style: TextStyle(color: kMutedText, height: 1.55),
              ),
              const SizedBox(height: 14),
              const Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  _HighlightTile(icon: Icons.map, label: 'Top Saudi Destinations'),
                  _HighlightTile(icon: Icons.attach_money, label: 'Affordable Prices'),
                  _HighlightTile(icon: Icons.headset_mic, label: '24/7 Guide Services'),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                "CLIENTS' REVIEWS ABOUT US",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: kDark),
              ),
              const SizedBox(height: 12),
              ..._reviews.map(
                (r) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            r.stars,
                            (_) => const Icon(Icons.star, color: Colors.amber, size: 18),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(r.text, textAlign: TextAlign.center, style: const TextStyle(color: kMutedText)),
                        const SizedBox(height: 10),
                        Text(r.name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                        const Text('Traveller', style: TextStyle(color: kPurple, fontSize: 12)),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: _buildReviewAvatar(r),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                color: kLightBg,
                padding: const EdgeInsets.all(14),
                child: Form(
                  key: _revFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Leave Your Review',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kDark),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _revName,
                        decoration: const InputDecoration(
                          labelText: 'Your Name *',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _revPhotoPath,
                        decoration: const InputDecoration(
                          labelText: 'Profile photo file path (optional, uses default_avatar.png)',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          SizedBox(
                            width: 180,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: kDark,
                                side: const BorderSide(color: kDark),
                                shape: const RoundedRectangleBorder(),
                              ),
                              onPressed: () => _pickPhoto(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt, color: kPurple, size: 18),
                              label: const Text('Take Photo', overflow: TextOverflow.ellipsis),
                            ),
                          ),
                          SizedBox(
                            width: 210,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: kDark,
                                side: const BorderSide(color: kDark),
                                shape: const RoundedRectangleBorder(),
                              ),
                              onPressed: () => _pickPhoto(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library, color: kPurple, size: 18),
                              label: const Text('Select from Photos', overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ],
                      ),
                      if (_pickedPhotoBytes != null) ...[
                        const SizedBox(height: 10),
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(36),
                            child: Image.memory(
                              _pickedPhotoBytes!,
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: List.generate(5, (index) {
                          final val = index + 1;
                          return IconButton(
                            onPressed: () => setState(() => _selectedStars = val),
                            icon: Icon(
                              val <= _selectedStars ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _revText,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Your Review *',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      OdysseyBtn(
                        label: _submittingReview ? 'Submitting...' : 'Submit Review',
                        onPressed: _submittingReview ? () {} : _submitReview,
                      ),
                      if (_reviewBanner != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _reviewBanner!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HighlightTile extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HighlightTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 135, maxWidth: 220),
      child: Container(
        color: kLightBg,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          children: [
            Icon(icon, color: kPurple, size: 26),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: kMutedText),
            ),
          ],
        ),
      ),
    );
  }
}

class SiteFooterBlock extends StatelessWidget {
  final VoidCallback onOpenAsk;
  final VoidCallback onOpenAbout;

  const SiteFooterBlock({
    super.key,
    required this.onOpenAsk,
    required this.onOpenAbout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kDark,
      padding: const EdgeInsets.all(20),
      child: _centeredSection(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('CONTACT INFO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            const Text('+966-12-114-1916', style: TextStyle(color: Colors.white70)),
            const Text('+966-11-400-0000', style: TextStyle(color: Colors.white70)),
            const Text('abanssaudiodyssey@gmail.com', style: TextStyle(color: Colors.white70)),
            const Text('2596 العريجاء, An Nasim Al Gharbi, Riyadh 14231', style: TextStyle(color: Colors.white70)),
            const Divider(color: Colors.white24, height: 24),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: onOpenAsk,
                  child: const Text('Ask questions', style: TextStyle(color: Colors.white70)),
                ),
                TextButton(
                  onPressed: onOpenAbout,
                  child: const Text('About Us', style: TextStyle(color: Colors.white70)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'created by Aban Adam Syed Gavasker Hyder | all rights reserved!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
