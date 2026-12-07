import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String crowSupabaseUrl = 'https://kvenhdsmxiothffoehlq.supabase.co';
const String crowSupabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (crowSupabaseKey.isNotEmpty && crowSupabaseKey != 'PASTE_YOUR_SUPABASE_PUBLISHABLE_KEY') {
    await Supabase.initialize(url: crowSupabaseUrl, publishableKey: crowSupabaseKey);
  }
  runApp(const CrowApp());
}

class CrowApp extends StatelessWidget {
  const CrowApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'CROW',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF202020)),
      scaffoldBackgroundColor: const Color(0xFFE8E9ED),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFE8E9ED), foregroundColor: Colors.black),
      cardTheme: CardThemeData(color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
    ),
    home: crowSupabaseKey.isEmpty || crowSupabaseKey == 'PASTE_YOUR_SUPABASE_PUBLISHABLE_KEY'
      ? const SetupRequiredPage()
      : const AuthGate(),
  );
}

class SetupRequiredPage extends StatelessWidget {
  const SetupRequiredPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(mainAxisSize: MainAxisSize.min, children: const [
        Icon(Icons.flutter_dash, size: 64),
        SizedBox(height: 16),
        Text('CROW needs its Supabase publishable key', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        SizedBox(height: 10),
        Text('The app source is connected to your CROW Supabase project. Add the GitHub Actions secret SUPABASE_PUBLISHABLE_KEY, then rebuild the APK.', textAlign: TextAlign.center),
      ]),
    )),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    final client = Supabase.instance.client;
    return StreamBuilder<AuthState>(
      stream: client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = client.auth.currentSession;
        if (session == null) return const AuthPage();
        return const CrowHomePage();
      },
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _error;
  Future<void> _submit() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || !email.contains('@') || password.length < 6) {
      setState(() => _error = 'Enter a valid email and a password of at least 6 characters.');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      final auth = Supabase.instance.client.auth;
      if (_register) {
        final result = await auth.signUp(email: email, password: password);
        if (result.session == null && mounted) {
          setState(() => _error = 'Account created. Check your email to confirm it, then sign in.');
        }
      } else {
        await auth.signInWithPassword(email: email, password: password);
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not connect. Check your internet and try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
  @override
  void dispose() { _email.dispose(); _password.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.flutter_dash, size: 66),
          const SizedBox(height: 10),
          const Text('CROW', textAlign: TextAlign.center, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 3)),
          const SizedBox(height: 6),
          Text(_register ? 'Create your account' : 'Sign in to your account', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 28),
          TextField(controller: _email, keyboardType: TextInputType.emailAddress, autocorrect: false, decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.email_outlined), border: OutlineInputBorder())),
          const SizedBox(height: 14),
          TextField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outline), border: OutlineInputBorder())),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 18),
          FilledButton(onPressed: _busy ? null : _submit, child: Padding(padding: const EdgeInsets.all(12), child: Text(_busy ? 'Please wait…' : (_register ? 'Create account' : 'Sign in')))),
          TextButton(onPressed: _busy ? null : () => setState(() { _register = !_register; _error = null; }), child: Text(_register ? 'Already have an account? Sign in' : 'New to CROW? Create an account')),
          const SizedBox(height: 14),
          const Text('By continuing, you agree to use CROW responsibly.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 12)),
        ],
      )),
    ))),
  );
}

class CrowHomePage extends StatelessWidget {
  const CrowHomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('CROW', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)), actions: [
        IconButton(onPressed: () async => Supabase.instance.client.auth.signOut(), icon: const Icon(Icons.logout), tooltip: 'Sign out')
      ]),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Welcome to CROW', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Signed in as ${user?.email ?? 'CROW member'}'),
          const SizedBox(height: 8),
          const Text('Your account is authenticated with the CROW Supabase project.'),
        ]))),
        const SizedBox(height: 12),
        const Card(child: ListTile(leading: Icon(Icons.home_outlined), title: Text('Home'), subtitle: Text('Your social feed will be connected next.'))),
        const Card(child: ListTile(leading: Icon(Icons.explore_outlined), title: Text('Discover'), subtitle: Text('Find people and communities.'))),
        const Card(child: ListTile(leading: Icon(Icons.chat_bubble_outline), title: Text('Chats'), subtitle: Text('Messaging will be added next.'))),
        const Card(child: ListTile(leading: Icon(Icons.auto_awesome_outlined), title: Text('CROW AI'), subtitle: Text('AI services will be connected through a secure server.'))),
      ]),
    );
  }
}
