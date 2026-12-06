import 'package:flutter/material.dart';

void main() => runApp(const CrowApp());

class CrowApp extends StatefulWidget {
  const CrowApp({super.key});

  @override
  State<CrowApp> createState() => _CrowAppState();
}

class _CrowAppState extends State<CrowApp> {
  ThemeMode _themeMode = ThemeMode.system;
  ColorScheme _scheme(Brightness brightness) => ColorScheme.fromSeed(
        seedColor: const Color(0xFF202020),
        brightness: brightness,
      );

  void setTheme(ThemeMode mode) => setState(() => _themeMode = mode);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CROW',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: _scheme(Brightness.light),
        scaffoldBackgroundColor: const Color(0xFFF7F7F7),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F7F7),
          foregroundColor: Color(0xFF111111),
          surfaceTintColor: Colors.transparent,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: _scheme(Brightness.dark),
        scaffoldBackgroundColor: const Color(0xFF101010),
      ),
      home: CrowShell(onThemeChanged: setTheme),
    );
  }
}

class CrowShell extends StatefulWidget {
  const CrowShell({super.key, required this.onThemeChanged});
  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  State<CrowShell> createState() => _CrowShellState();
}

class _CrowShellState extends State<CrowShell> {
  int _index = 0;
  final List<CrowPost> _posts = [
    CrowPost(
      author: 'CROW',
      handle: '@crow',
      time: 'Welcome',
      text: 'A new place to connect. Share what matters, find your people, and stay in control of your experience.',
      likes: 24,
      comments: 6,
    ),
    CrowPost(
      author: 'Maya Chen',
      handle: '@mayac',
      time: '12 min',
      text: 'What is one small thing that made your day better?',
      likes: 18,
      comments: 9,
    ),
  ];

  void _addPost(String text) {
    setState(() {
      _posts.insert(
        0,
        CrowPost(
          author: 'You',
          handle: '@you',
          time: 'now',
          text: text,
          likes: 0,
          comments: 0,
        ),
      );
      _index = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(posts: _posts, onCreatePost: _addPost),
      const DiscoverPage(),
      const MessagesPage(),
      const CrowAiPage(),
      SettingsPage(onThemeChanged: widget.onThemeChanged),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('CROW', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4)),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => _notice(context, 'Notifications will appear here.'),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: _index == 0
          ? FloatingActionButton(
              onPressed: () => _compose(context, _addPost),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Chats'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'CROW AI'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

class CrowPost {
  CrowPost({required this.author, required this.handle, required this.time, required this.text, required this.likes, required this.comments});
  final String author, handle, time, text;
  int likes, comments;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.posts, required this.onCreatePost});
  final List<CrowPost> posts;
  final ValueChanged<String> onCreatePost;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
      children: [
        _composer(context, widget.onCreatePost),
        const SizedBox(height: 18),
        const Text('Your feed', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        for (final post in widget.posts)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PostCard(post: post, onChanged: () => setState(() {})),
          ),
      ],
    );
  }
}

Widget _composer(BuildContext context, ValueChanged<String> onCreate) {
  return InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap: () => _compose(context, onCreate),
    child: Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircleAvatar(child: Icon(Icons.person_outline)),
            const SizedBox(width: 12),
            Expanded(child: Text('What would you like to share?', style: TextStyle(color: Theme.of(context).hintColor))),
            const Icon(Icons.image_outlined),
          ],
        ),
      ),
    ),
  );
}

class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post, required this.onChanged});
  final CrowPost post;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const CircleAvatar(child: Icon(Icons.person_outline)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(post.author, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('${post.handle} · ${post.time}', style: Theme.of(context).textTheme.bodySmall),
            ])),
            const Icon(Icons.more_horiz),
          ]),
          const SizedBox(height: 14),
          Text(post.text, style: const TextStyle(fontSize: 15, height: 1.4)),
          const SizedBox(height: 14),
          Row(children: [
            _ActionIcon(icon: Icons.favorite_border, label: '${post.likes}', onTap: () { post.likes++; onChanged(); }),
            const SizedBox(width: 22),
            _ActionIcon(icon: Icons.mode_comment_outlined, label: '${post.comments}', onTap: () => _notice(context, 'Comments will be connected to the CROW backend.')),
            const SizedBox(width: 22),
            _ActionIcon(icon: Icons.share_outlined, label: 'Share', onTap: () => _notice(context, 'Sharing will be enabled with platform integration.')),
            const Spacer(),
            const Icon(Icons.bookmark_border, size: 20),
          ]),
        ]),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Row(children: [Icon(icon, size: 19), const SizedBox(width: 5), Text(label, style: Theme.of(context).textTheme.bodySmall)]),
  );
}

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Discover', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    const SearchBar(hintText: 'Search people, posts and communities', leading: Icon(Icons.search)),
    const SizedBox(height: 20),
    const Text('Explore CROW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
    const SizedBox(height: 10),
    for (final item in [
      ('Communities', 'Find people who share your interests.', Icons.groups_outlined),
      ('Creators', 'Discover voices and creative work.', Icons.person_search_outlined),
      ('Trending discussions', 'See what people are talking about.', Icons.trending_up),
    ])
      Card(elevation: 0, child: ListTile(leading: Icon(item.$3), title: Text(item.$1), subtitle: Text(item.$2), trailing: const Icon(Icons.chevron_right), onTap: () => _notice(context, '${item.$1} will be connected to discovery services.'))),
  ]);
}

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Messages', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    const SearchBar(hintText: 'Search conversations', leading: Icon(Icons.search)),
    const SizedBox(height: 14),
    const Center(child: Padding(padding: EdgeInsets.only(top: 70), child: Column(children: [
      Icon(Icons.chat_bubble_outline, size: 48),
      SizedBox(height: 12),
      Text('Your conversations will appear here.', style: TextStyle(fontWeight: FontWeight.w600)),
      SizedBox(height: 6),
      Text('Private and group messaging are part of the CROW build.'),
    ]))),
  ]);
}

class CrowAiPage extends StatefulWidget {
  const CrowAiPage({super.key});
  @override
  State<CrowAiPage> createState() => _CrowAiPageState();
}

class _CrowAiPageState extends State<CrowAiPage> {
  final _controller = TextEditingController();
  final List<String> _messages = ['CROW: I am CROW. Your AI assistant will be connected here.'];
  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add('You: $text');
      _messages.add('CROW: The AI service has not been connected yet. This chat interface is ready for integration.');
      _controller.clear();
    });
  }
  @override
  Widget build(BuildContext context) => Column(children: [
    const Padding(padding: EdgeInsets.all(16), child: Row(children: [
      Icon(Icons.auto_awesome, size: 25),
      SizedBox(width: 10),
      Text('CROW AI', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    ])),
    Expanded(child: ListView(padding: const EdgeInsets.all(16), children: [
      for (final message in _messages)
        Align(
          alignment: message.startsWith('You:') ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 310),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: message.startsWith('You:') ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(message.replaceFirst(RegExp(r'^(You|CROW): '), '')),
          ),
        ),
    ])),
    SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Row(children: [
        Expanded(child: TextField(controller: _controller, minLines: 1, maxLines: 4, decoration: const InputDecoration(hintText: 'Message CROW...', border: OutlineInputBorder(), isDense: true))),
        const SizedBox(width: 8),
        IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
      ]),
    )),
  ]);
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.onThemeChanged});
  final ValueChanged<ThemeMode> onThemeChanged;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Settings', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    const ListTile(leading: CircleAvatar(child: Icon(Icons.person)), title: Text('Your profile'), subtitle: Text('Profile setup will be connected to account services.')),
    const Divider(),
    const Text('Appearance', style: TextStyle(fontWeight: FontWeight.bold)),
    ListTile(leading: const Icon(Icons.brightness_auto), title: const Text('System default'), onTap: () => onThemeChanged(ThemeMode.system)),
    ListTile(leading: const Icon(Icons.light_mode_outlined), title: const Text('Light'), onTap: () => onThemeChanged(ThemeMode.light)),
    ListTile(leading: const Icon(Icons.dark_mode_outlined), title: const Text('Dark'), onTap: () => onThemeChanged(ThemeMode.dark)),
    const Divider(),
    const ListTile(leading: Icon(Icons.shield_outlined), title: Text('Privacy and security'), subtitle: Text('Security controls and account protection.')),
    const ListTile(leading: Icon(Icons.notifications_outlined), title: Text('Notifications')),
    const ListTile(leading: Icon(Icons.help_outline), title: Text('Help and support')),
    const ListTile(leading: Icon(Icons.info_outline), title: Text('About CROW · Version 0.1.0')),
  ]);
}

Future<void> _compose(BuildContext context, ValueChanged<String> onCreate) async {
  final controller = TextEditingController();
  final result = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(16, 18, 16, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Create a post', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        TextField(controller: controller, autofocus: true, minLines: 4, maxLines: 8, decoration: const InputDecoration(hintText: 'What is happening?', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Post'))),
      ]),
    ),
  );
  if (result != null && result.isNotEmpty) onCreate(result);
  controller.dispose();
}

void _notice(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
