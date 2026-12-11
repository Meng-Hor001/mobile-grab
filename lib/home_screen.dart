import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

// Brand colors
const Color kGreen = Color(0xFF00704A);
const Color kGreenDark = Color(0xFF005A3C);
const Color kTextDark = Color(0xFF1C1C1C);
const Color kTextGrey = Color(0xFF6B6B6B);
const Color kBorder = Color(0xFFDADADA);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Req 6: bottom navigation hides when scrolling up the content, shows when scrolling down
  bool showBottomNav = true;

  // Req 1: page indicator for the horizontal services list
  final ScrollController servicesController = ScrollController();
  double servicesProgress = 0;

  @override
  void initState() {
    super.initState();
    servicesController.addListener(() {
      final position = servicesController.position;
      if (position.maxScrollExtent <= 0) return;
      setState(() {
        servicesProgress =
            (position.pixels / position.maxScrollExtent).clamp(0.0, 1.0);
      });
    });
  }

  @override
  void dispose() {
    servicesController.dispose();
    super.dispose();
  }

  // Only react to vertical scrolling of the main page
  bool onUserScroll(UserScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;

    if (notification.direction == ScrollDirection.reverse && showBottomNav) {
      setState(() => showBottomNav = false);
    } else if (notification.direction == ScrollDirection.forward &&
        !showBottomNav) {
      setState(() => showBottomNav = true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.of(context).padding.top;
    final double bottomInset = MediaQuery.of(context).padding.bottom;
    const double navHeight = 68;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        extendBody: true,

        body: Stack(
          children: [
            Column(
              children: [
                // Green strip behind the status bar so it stays green
                // even when the search bar is hidden
                Container(height: topInset, color: kGreen),

                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: NotificationListener<UserScrollNotification>(
                      onNotification: onUserScroll,

                      // Req 3: whole screen scrolls up and down
                      child: CustomScrollView(
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        slivers: [
                          // Req 4: search bar hides when scrolling up, returns when scrolling down
                          SliverAppBar(
                            floating: true,
                            snap: true,
                            automaticallyImplyLeading: false,
                            backgroundColor: kGreen,
                            surfaceTintColor: Colors.transparent,
                            scrolledUnderElevation: 0,
                            toolbarHeight: 72,
                            titleSpacing: 16,
                            title: searchHeader(),
                          ),

                          SliverToBoxAdapter(child: servicesSection()),
                          SliverToBoxAdapter(child: quickCards()),
                          SliverToBoxAdapter(child: requestNowSection()),
                          SliverToBoxAdapter(child: adCardsGrid()),

                          // Space so the last cards are not hidden by the bottom nav
                          SliverToBoxAdapter(
                            child: SizedBox(height: navHeight + bottomInset + 24),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Req 7: bag button stays in one place on the screen
            Positioned(
              right: 12,
              bottom: navHeight + bottomInset + 16,
              child: bagButton(),
            ),
          ],
        ),

        // Req 6: bottom navigation (visible, does not switch screens)
        bottomNavigationBar: AnimatedSlide(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          offset: showBottomNav ? Offset.zero : const Offset(0, 1),
          child: bottomNav(navHeight),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Search header
  // ---------------------------------------------------------------------------
  Widget searchHeader() {
    return Row(
      children: [
        // Scan button
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 10),

        // Search field
        Expanded(
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.search, color: kTextDark, size: 24),
                SizedBox(width: 8),
                Text(
                  'Search places',
                  style: TextStyle(fontSize: 17, color: Color(0xFF8A8A8A)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Reward points coin
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFFFC107),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFFFE082), width: 2),
          ),
          child: const Icon(Icons.stars_rounded, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 10),

        // Profile
        const CircleAvatar(
          radius: 20,
          backgroundColor: Color(0xFFB0BEC5),
          child: Icon(Icons.person, color: Colors.white, size: 26),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Req 1: services (2 rows, scroll right and back left)
  // ---------------------------------------------------------------------------
  Widget servicesSection() {
    // Split services into columns of 2 (top row + bottom row)
    final int columns = (services.length / 2).ceil();

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          SizedBox(
            height: 236,
            child: ListView.builder(
              controller: servicesController,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              itemCount: columns,
              itemBuilder: (context, col) {
                final top = services[col * 2];
                final bottom =
                    col * 2 + 1 < services.length ? services[col * 2 + 1] : null;
                return SizedBox(
                  width: 82,
                  child: Column(
                    children: [
                      serviceItem(top),
                      const SizedBox(height: 8),
                      if (bottom != null) serviceItem(bottom),
                    ],
                  ),
                );
              },
            ),
          ),

          // Scroll indicator
          const SizedBox(height: 6),
          SizedBox(
            width: 36,
            height: 4,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9D9D9),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Positioned(
                  left: servicesProgress * 18,
                  child: Container(
                    width: 18,
                    height: 4,
                    decoration: BoxDecoration(
                      color: kTextDark,
                      borderRadius: BorderRadius.circular(2),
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

  Widget serviceItem(Service service) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {},
      child: SizedBox(
        height: 110,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: service.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(service.icon, color: service.color, size: 34),
            ),
            const SizedBox(height: 8),
            Text(
              service.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, color: kTextDark),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // View ABA PAY / Schedule ride cards
  // ---------------------------------------------------------------------------
  Widget quickCards() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: quickCard(
              caption: 'View',
              title: 'ABA PAY',
              trailing: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFF0B4F6C),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.account_balance_wallet,
                    color: Colors.white, size: 16),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: quickCard(
              caption: 'Schedule',
              title: 'Ride to airport',
              trailing: const Icon(Icons.calendar_month,
                  color: Color(0xFF2BA58A), size: 28),
            ),
          ),
        ],
      ),
    );
  }

  Widget quickCard({
    required String caption,
    required String title,
    required Widget trailing,
  }) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(caption,
                    style: const TextStyle(fontSize: 14, color: kTextGrey)),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: kTextDark,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Req 2: Request Now (scroll horizontally)
  // ---------------------------------------------------------------------------
  Widget requestNowSection() {
    final double cardWidth = MediaQuery.of(context).size.width * 0.82;

    return SizedBox(
      height: 360,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        itemCount: promos.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) =>
            promoCard(promos[index], cardWidth),
      ),
    );
  }

  Widget promoCard(Promo promo, double width) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(
            children: [
              Text(
                promo.section,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: kTextDark,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: Color(0xFF9E9E9E),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.chevron_right,
                    color: Colors.white, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Banner
          Container(
            height: 230,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: promo.colors,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  bottom: -10,
                  child: Icon(promo.icon,
                      size: 150, color: Colors.white.withValues(alpha: 0.25)),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        promo.headline,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final point in promo.points)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle,
                                  color: Color(0xFFCCFF66), size: 16),
                              const SizedBox(width: 6),
                              Text(
                                point,
                                style: const TextStyle(
                                  color: Color(0xFFCCFF66),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Caption
          Text(
            promo.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: kTextDark,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Req 5: ad cards (original 2 + 2 more underneath)
  // ---------------------------------------------------------------------------
  Widget adCardsGrid() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: ads.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemBuilder: (context, index) => adCard(ads[index]),
      ),
    );
  }

  Widget adCard(AdItem ad) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image area
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  color: ad.color.withValues(alpha: 0.12),
                  child: Icon(ad.icon, size: 80, color: ad.color),
                ),
                if (ad.sponsored)
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF424242),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Ad',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Orange promo strip
          Container(height: 5, color: const Color(0xFFFF7A1A)),

          // Text
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ad.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: kTextDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ad.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: kTextGrey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Req 7: floating bag button
  // ---------------------------------------------------------------------------
  Widget bagButton() {
    return Material(
      color: Colors.white,
      elevation: 4,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {},
        child: SizedBox(
          width: 60,
          height: 60,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.shopping_bag_outlined,
                  size: 32, color: Color(0xFF424242)),
              Positioned(
                top: 14,
                right: 14,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE53935),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Req 6: bottom navigation (display only, Home always selected)
  // ---------------------------------------------------------------------------
  Widget bottomNav(double height) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEAEAEA))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              navItem(Icons.home_rounded, 'Home', selected: true),
              navItem(Icons.explore_outlined, 'Moments', dot: true),
              navItem(Icons.account_balance_wallet_outlined, 'Payment'),
              navItem(Icons.receipt_long_outlined, 'Activity'),
              navItem(Icons.chat_outlined, 'Messages', badge: '2'),
            ],
          ),
        ),
      ),
    );
  }

  Widget navItem(
    IconData icon,
    String label, {
    bool selected = false,
    bool dot = false,
    String? badge,
  }) {
    final Color color = selected ? kGreen : const Color(0xFF757575);

    Widget iconWidget = Icon(icon, color: color, size: 28);
    if (badge != null) {
      iconWidget = Badge(
        label: Text(badge),
        backgroundColor: const Color(0xFFE53935),
        child: iconWidget,
      );
    } else if (dot) {
      iconWidget = Badge(
        smallSize: 8,
        backgroundColor: const Color(0xFFE53935),
        child: iconWidget,
      );
    }

    // No onTap: the bar is shown but does not switch screens
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          iconWidget,
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: color,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Data
// -----------------------------------------------------------------------------
class Service {
  const Service(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

// Ordered column by column: [top, bottom], [top, bottom], ...
const List<Service> services = [
  Service('Food', Icons.rice_bowl, Color(0xFFF57C00)),
  Service('Transport', Icons.airport_shuttle, Color(0xFF2E7D32)),
  Service('Express', Icons.inventory_2, Color(0xFFE65100)),
  Service('Mall', Icons.local_mall, Color(0xFF6D4C41)),
  Service('Mart', Icons.shopping_basket, Color(0xFF43A047)),
  Service('GoNow', Icons.place, Color(0xFFE53935)),
  Service('Nham24', Icons.ramen_dining, Color(0xFF00ACC1)),
  Service('Ride later', Icons.event, Color(0xFFD81B60)),
  Service('Car', Icons.directions_car, Color(0xFF388E3C)),
  Service('TukTuk', Icons.electric_rickshaw, Color(0xFF2E7D32)),
  Service('Bike', Icons.two_wheeler, Color(0xFF00897B)),
  Service('Gifts', Icons.card_giftcard, Color(0xFFFBC02D)),
  Service('Hotels', Icons.hotel, Color(0xFF5E35B1)),
  Service('Pharmacy', Icons.local_pharmacy, Color(0xFFC62828)),
  Service('Pay bills', Icons.receipt_long, Color(0xFF1E88E5)),
  Service('More', Icons.apps, Color(0xFF616161)),
];

class Promo {
  const Promo({
    required this.section,
    required this.headline,
    required this.points,
    required this.caption,
    required this.icon,
    required this.colors,
  });
  final String section;
  final String headline;
  final List<String> points;
  final String caption;
  final IconData icon;
  final List<Color> colors;
}

const List<Promo> promos = [
  Promo(
    section: 'Request Now',
    headline: 'Install\nFood Locker\nFor Free',
    points: [
      'Minimizes driveway congestion',
      'Reduces management touchpoints',
      'Boosts tenant satisfaction',
    ],
    caption: 'Get a free Food Locker at your building',
    icon: Icons.lock_outline,
    colors: [kGreen, kGreenDark],
  ),
  Promo(
    section: 'Order Again',
    headline: '22% OFF\nToday only',
    points: ['Selected restaurants', 'Free delivery over \$10'],
    caption: 'Only 2 days left to grab the deal',
    icon: Icons.local_offer_outlined,
    colors: [Color(0xFF26A69A), Color(0xFF00796B)],
  ),
  Promo(
    section: 'Ride Deals',
    headline: 'Ride &\nSave 30%',
    points: ['Car & TukTuk rides', 'Valid all weekend'],
    caption: 'Save on your next 3 rides',
    icon: Icons.electric_rickshaw,
    colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
  ),
  Promo(
    section: 'Mart',
    headline: 'Fresh\nGroceries\nin 30 min',
    points: ['Fruits & vegetables', 'Daily essentials'],
    caption: 'Shop fresh groceries near you',
    icon: Icons.shopping_basket_outlined,
    colors: [Color(0xFFFB8C00), Color(0xFFEF6C00)],
  ),
];

class AdItem {
  const AdItem(this.title, this.subtitle, this.icon, this.color,
      {this.sponsored = false});
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool sponsored;
}

const List<AdItem> ads = [
  // Original 2 cards
  AdItem('Best Seafood in Town', 'Seafood · 25 min', Icons.set_meal,
      Color(0xFF1565C0),
      sponsored: true),
  AdItem('Fresh Sugarcane Juice', 'Drinks · 15 min', Icons.local_drink,
      Color(0xFF7CB342)),
  // 2 more cards underneath
  AdItem('Pizza House', 'Pizza · 30 min', Icons.local_pizza, Color(0xFFE53935),
      sponsored: true),
  AdItem('Morning Coffee', 'Coffee · 10 min', Icons.coffee,
      Color(0xFF6D4C41)),
];
