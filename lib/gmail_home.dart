import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Previous Gmail-style screen (kept for reference, not used as home)
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
// Selected navigation menu
String selectedMenu = 'Inbox';

// Lets the search bar's menu button open the drawer
final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

// Selected bottom navigation tab
int bottomNavIndex = 0;

// Status variables
bool isStatusExpanded = false;
String currentStatus = 'Active';
Color statusColor = const Color(0xFF137B42);

// Drawer colors
final Color drawerColor = const Color(0xFFEDF1F7);
final Color textColor = const Color(0xFF202124);
final Color selectedBackground = const Color(0xFFFADBD8);
final Color selectedTextColor = const Color(0xFF8C1D18);

// Reusable Status Item
Widget statusItem({
required String title,
required Color color,
}) {
return ListTile(
contentPadding: const EdgeInsets.only(
left: 40,
right: 26,
),

leading: Icon(
Icons.circle,
color: color,
size: 18,
),

title: Text(
title,
style: TextStyle(
color: textColor,
fontSize: 15,
),
),

trailing: currentStatus == title
? const Icon(
Icons.check,
color: Colors.green,
)
: null,

onTap: () {
setState(() {
currentStatus = title;
statusColor = color;
isStatusExpanded = false;
});
},
);
}

// Reusable Drawer Menu Item
Widget drawerItem({
required IconData icon,
required String title,
String? count,
bool isNew = false,
}) {
bool isSelected = selectedMenu == title;

return Padding(
padding: const EdgeInsets.symmetric(
horizontal: 8,
vertical: 2,
),

child: ListTile(
selected: isSelected,
selectedTileColor: selectedBackground,
selectedColor: selectedTextColor,

iconColor: textColor,
textColor: textColor,

shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(30),
),

contentPadding: const EdgeInsets.symmetric(
horizontal: 18,
),

leading: Icon(
icon,
size: 23,
),

title: Text(
title,
style: TextStyle(
fontSize: 15,
fontWeight: isSelected
? FontWeight.w600
: FontWeight.w400,
),
),


// Count or New Badge
trailing: isNew
? Container(
padding: const EdgeInsets.symmetric(
horizontal: 7,
vertical: 3,
),
decoration: BoxDecoration(
color: Colors.blue[800],
borderRadius: BorderRadius.circular(5),
),
child: const Text(
'New',
style: TextStyle(
color: Colors.white,
fontSize: 12,
),
),
)
: count != null
? Text(
count,
style: TextStyle(
fontSize: 13,
fontWeight: isSelected
? FontWeight.bold
: FontWeight.normal,
),
)
: null,

onTap: () {
setState(() {
selectedMenu = title;
});

// Close Drawer
Navigator.pop(context);
},
),
);
}

@override
Widget build(BuildContext context) {
return Scaffold(
key: scaffoldKey,
backgroundColor: drawerColor,

// Compose Button
floatingActionButton: FloatingActionButton.extended(
backgroundColor: const Color(0xFFD3E3FD),
foregroundColor: const Color(0xFF001D35),
onPressed: () {},
icon: const Icon(Icons.edit_outlined),
label: const Text('Compose'),
),

// Gmail Navigation Drawer
drawer: Drawer(
width: MediaQuery.of(context).size.width * 0.75,
backgroundColor: drawerColor,

shape: const RoundedRectangleBorder(
borderRadius: BorderRadius.zero,
),

child: SafeArea(
child: ListView(
padding: EdgeInsets.zero,

children: [
// Gmail Header
Padding(
padding: const EdgeInsets.fromLTRB(
24,
30,
24,
24,
),

child: Row(
children: [
// Gmail Logo
SvgPicture.asset(
'assets/icons/gmail.svg',
width: 30,
height: 30,
),

const SizedBox(width: 8),

Text(
'Gmail',
style: TextStyle(
fontSize: 26,
fontWeight: FontWeight.w500,
color: textColor,
),
),
],
),
),

// Active Status Dropdown
ListTile(
contentPadding: const EdgeInsets.symmetric(
horizontal: 26,
),

leading: Icon(
Icons.circle,
color: statusColor,
size: 20,
),

title: Text(
currentStatus,
style: TextStyle(
color: textColor,
fontSize: 16,
),
),

// Animated Arrow Icon
trailing: AnimatedRotation(
turns: isStatusExpanded ? 0.5 : 0,
duration: const Duration(
milliseconds: 200,
),

child: Icon(
Icons.keyboard_arrow_down,
color: textColor,
),
),


// Open or Close Dropdown
onTap: () {
setState(() {
isStatusExpanded = !isStatusExpanded;
});
},
),

// Status Dropdown Options
if (isStatusExpanded) ...[
statusItem(
title: 'Active',
color: const Color(0xFF137B42),
),

statusItem(
title: 'Do not disturb',
color: Colors.red,
),

statusItem(
title: 'Away',
color: Colors.grey,
),
],

// Add a Status
ListTile(
contentPadding: const EdgeInsets.symmetric(
horizontal: 26,
),

leading: Icon(
Icons.edit_outlined,
color: textColor,
),

title: Text(
'Add a status',
style: TextStyle(
color: textColor,
),
),

onTap: () {},
),

const Divider(),

// All Inboxes
drawerItem(
icon: Icons.all_inbox_outlined,
title: 'All inboxes',
count: '99+',
),

const Divider(),

// Inbox
drawerItem(
icon: Icons.inbox_outlined,
title: 'Inbox',
count: '99+',
),

const Divider(),

// Starred
drawerItem(
icon: Icons.star_border,
title: 'Starred',
),

// Snoozed
drawerItem(
icon: Icons.access_time,
title: 'Snoozed',
),

// Important
drawerItem(
icon: Icons.label_important_outline,
title: 'Important',
count: '67',
),

// Sent
drawerItem(
icon: Icons.send_outlined,
title: 'Sent',
),

// Scheduled
drawerItem(
icon: Icons.schedule_send_outlined,
title: 'Scheduled',
),

// Outbox
drawerItem(
icon: Icons.outbox_outlined,
title: 'Outbox',
),

// Drafts
drawerItem(
icon: Icons.insert_drive_file_outlined,
title: 'Drafts',
),

// All Mail
drawerItem(
icon: Icons.all_inbox_outlined,
title: 'All mail',
),

// Spam
drawerItem(
icon: Icons.report_gmailerrorred_outlined,
title: 'Spam',
),

// Trash
drawerItem(
icon: Icons.delete_outline,
title: 'Trash',
),

// Manage Subscriptions
drawerItem(
icon: Icons.unsubscribe_outlined,
title: 'Manage subscriptions',
isNew: true,
),

const Divider(),

// Create New
drawerItem(
icon: Icons.add,
title: 'Create new',
),
],
),
),
),

      // Body
      body: CustomScrollView(
        slivers: [
          // Search Bar (hides when scrolling down, comes back when scrolling up)
          SliverAppBar(
            floating: true,
            snap: true,
            automaticallyImplyLeading: false,
            backgroundColor: drawerColor,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            toolbarHeight: 76,
            titleSpacing: 12,
            title: searchBar(),
          ),

          // Folder Label
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 8, 16, 10),
              child: Text(
                selectedMenu,
                style: const TextStyle(
                  fontSize: 14,
                  letterSpacing: 0.5,
                  color: Color(0xFF444746),
                ),
              ),
            ),
          ),

          // Email List
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 96),
            sliver: SliverList.builder(
              itemCount: emails.length,
              itemBuilder: (context, index) => emailCard(index),
            ),
          ),
        ],
      ),

      // Bottom Navigation
      bottomNavigationBar: NavigationBar(
        selectedIndex: bottomNavIndex,
        onDestinationSelected: (index) {
          setState(() {
            bottomNavIndex = index;
          });
        },
        height: 64,
        backgroundColor: drawerColor,
        indicatorColor: const Color(0xFFD3E3FD),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        destinations: const [
          NavigationDestination(
            icon: Badge(
              label: Text('99+'),
              backgroundColor: Color(0xFFB3261E),
              child: Icon(Icons.mail_outline),
            ),
            selectedIcon: Badge(
              label: Text('99+'),
              backgroundColor: Color(0xFFB3261E),
              child: Icon(Icons.mail),
            ),
            label: 'Mail',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.videocam_outlined),
            selectedIcon: Icon(Icons.videocam),
            label: 'Meet',
          ),
        ],
      ),
    );
  }

  // Search Bar
  Widget searchBar() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          // Menu button opens the drawer
          IconButton(
            icon: Icon(Icons.menu, color: textColor),
            onPressed: () => scaffoldKey.currentState?.openDrawer(),
          ),
          const SizedBox(width: 4),
          const Expanded(
            child: Text(
              'Search in mail',
              style: TextStyle(
                fontSize: 17,
                color: Color(0xFF444746),
              ),
            ),
          ),

          // Profile Picture
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFF0B57D0),
              child: Icon(Icons.person, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  // Sender Avatar
  Widget emailAvatar(Email email) {
    // Logo image (SVG or PNG) from assets
    final String? image = email.avatarImage;
    if (image != null) {
      return SizedBox(
        width: 44,
        height: 44,
        child: image.endsWith('.svg')
            ? SvgPicture.asset(image)
            : Image.asset(image),
      );
    }

    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: email.avatarColor,
        shape: email.avatarSquare ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: email.avatarSquare ? BorderRadius.circular(8) : null,
      ),
      child: email.avatarIcon != null
          ? Icon(email.avatarIcon, color: email.avatarForeground, size: 26)
          : Text(
              email.avatarText ?? email.sender[0],
              style: TextStyle(
                color: email.avatarForeground,
                fontSize: 20,
                fontWeight:
                    email.avatarSquare ? FontWeight.bold : FontWeight.w500,
              ),
            ),
    );
  }

  // Email Card
  Widget emailCard(int index) {
    final email = emails[index];
    final bool isFirst = index == 0;
    final bool isLast = index == emails.length - 1;

    // Unread emails use bold text
    final FontWeight weight =
        email.unread ? FontWeight.w700 : FontWeight.w400;

    final BorderRadius radius = BorderRadius.vertical(
      top: Radius.circular(isFirst ? 16 : 4),
      bottom: Radius.circular(isLast ? 16 : 4),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: Colors.white,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,

          // Tapping an email marks it as read
          onTap: () {
            setState(() {
              email.unread = false;
            });
          },

          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 6, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                emailAvatar(email),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sender, Time and Unread Dot
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                email.sender,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: weight,
                                  color: textColor,
                                ),
                              ),
                            ),
                            Text(
                              email.time,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: weight,
                                color: textColor,
                              ),
                            ),
                            if (email.unread) ...[
                              const SizedBox(width: 8),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF0B57D0),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),

                      // Subject
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Text(
                          email.subject,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: email.unread
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: textColor,
                          ),
                        ),
                      ),

                      // Preview and Star
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              email.preview,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Color(0xFF444746),
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              setState(() {
                                email.starred = !email.starred;
                              });
                            },
                            icon: Icon(
                              email.starred ? Icons.star : Icons.star_border,
                              color: email.starred
                                  ? const Color(0xFFF4B400)
                                  : const Color(0xFF747775),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Email Data Model
class Email {
  Email({
    required this.sender,
    required this.subject,
    required this.preview,
    required this.time,
    this.unread = false,
    this.starred = false,
    this.avatarImage,
    this.avatarText,
    this.avatarIcon,
    this.avatarColor = const Color(0xFFE3E3E3),
    this.avatarForeground = Colors.white,
    this.avatarSquare = false,
  });

  final String sender;
  final String subject;
  final String preview;
  final String time;
  bool unread;
  bool starred;

  // Avatar options
  final String? avatarImage;
  final String? avatarText;
  final IconData? avatarIcon;
  final Color avatarColor;
  final Color avatarForeground;
  final bool avatarSquare;
}

// Sample Emails
Email linkedInEmail({
  required String subject,
  required String preview,
  required String time,
  bool unread = true,
}) {
  return Email(
    sender: 'LinkedIn',
    subject: subject,
    preview: preview,
    time: time,
    unread: unread,
    avatarImage: 'assets/icons/linkedin.svg',
  );
}

Email researchGateEmail({
  required String subject,
  required String preview,
  required String time,
  bool unread = false,
}) {
  return Email(
    sender: 'ResearchGate',
    subject: subject,
    preview: preview,
    time: time,
    unread: unread,
    avatarText: 'R',
    avatarColor: const Color(0xFFFBBC04),
  );
}

final List<Email> emails = [
  linkedInEmail(
    subject: 'Someone at National Employment Agency viewed your profile',
    preview: "Human Resources we'd like you to meet",
    time: '5:10 PM',
  ),
  linkedInEmail(
    subject: "Your LinkedIn coworkers solved today's brain teaser",
    preview: '1 coworker at LinkedIn solved LinkedIn games.',
    time: '3:56 PM',
  ),
  Email(
    sender: 'ChatGPT',
    subject: 'What can ChatGPT do now?',
    preview: "Scope out what's changed since you last chatted",
    time: '2:21 PM',
    unread: true,
    avatarImage: 'assets/icons/chatgpt.png',
  ),
  researchGateEmail(
    subject: 'You have 1 more citation',
    preview: 'Your research was cited in a new publication.',
    time: '8:36 AM',
  ),
  researchGateEmail(
    subject: 'Congratulations, you reached a milestone',
    preview: 'You have a new achievement. View achievement',
    time: '8:11 AM',
  ),
  researchGateEmail(
    subject: 'A recent article cited your research',
    preview: 'A recent article cited your research. See who cited it',
    time: '8 Dec',
    unread: true,
  ),
  Email(
    sender: 'Journal of Alloys and Compounds',
    subject: 'Discover the Journal of AI-Driven Research',
    preview: 'Introducing the newest companion title of Journal of Alloys',
    time: '8 Dec',
    unread: true,
    avatarIcon: Icons.person,
    avatarForeground: const Color(0xFF9AA0A6),
  ),
  linkedInEmail(
    subject: 'A connection recently posted',
    preview: "I'm #hiring. Know anyone who might be interested?",
    time: '7 Dec',
  ),
  researchGateEmail(
    subject: "This week's research from your network",
    preview: 'See new publications from researchers you follow',
    time: '7 Dec',
    unread: true,
  ),
];
