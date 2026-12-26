import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main.dart';

SupabaseClient get db => Supabase.instance.client;

const avatars = ['🐺', '🦉', '🦇', '🐈‍⬛', '🕯️', '🔮', '🌙', '🗡️'];

void say(BuildContext c, String text) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(text)));

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final pseudo = TextEditingController();
  bool signup = false, busy = false;

  Future<void> submit() async {
    final name = pseudo.text.trim();
    if (signup && (name.length < 3 || name.length > 20)) {
      say(context, tr('Pseudo : 3 à 20 caractères', 'Nickname: 3 to 20 characters'));
      return;
    }
    setState(() => busy = true);
    try {
      if (signup) {
        final r = await db.auth.signUp(
            email: email.text.trim(), password: password.text, data: {'pseudo': name});
        if (r.session == null && mounted) {
          say(context, tr('Confirme ton e-mail', 'Confirm your email'));
        }
      } else {
        await db.auth.signInWithPassword(
            email: email.text.trim(), password: password.text);
      }
    } on AuthException catch (e) {
      if (mounted) {
        say(context, e.message.contains('Database')
            ? tr('Ce pseudo est déjà pris', 'Nickname already taken')
            : e.message);
      }
    } catch (_) {
      if (mounted) say(context, tr('Pas de connexion', 'No connection'));
    }
    if (mounted) setState(() => busy = false);
  }

  Widget field(TextEditingController c, String label,
          {bool hidden = false, TextInputType? type}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          obscureText: hidden,
          keyboardType: type,
          decoration: InputDecoration(
              labelText: label,
              filled: true,
              fillColor: night.withValues(alpha: .85),
              border: const OutlineInputBorder()),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: Sky(0))),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(children: [
                const Text('Loubémol',
                    style: TextStyle(fontFamily: 'Cinzel', fontSize: 40)),
                const SizedBox(height: 28),
                if (signup) field(pseudo, tr('Pseudo', 'Nickname')),
                field(email, 'E-mail', type: TextInputType.emailAddress),
                field(password, tr('Mot de passe', 'Password'), hidden: true),
                FilledButton(
                  onPressed: busy ? null : submit,
                  child: Text(signup
                      ? tr('Créer mon compte', 'Create account')
                      : tr('Se connecter', 'Sign in')),
                ),
                TextButton(
                  onPressed: () => setState(() => signup = !signup),
                  child: Text(signup
                      ? tr('J’ai déjà un compte', 'I have an account')
                      : tr('Créer un compte', 'Create an account')),
                ),
                TextButton(
                  onPressed: () => lang.value = lang.value == 'fr' ? 'en' : 'fr',
                  child: Text(tr('English', 'Français')),
                ),
              ]),
            ),
          ),
        ]),
      );
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<Map<String, dynamic>> profile = load();

  Future<Map<String, dynamic>> load() =>
      db.from('profiles').select().eq('id', db.auth.currentUser!.id).single();

  Future<void> choose(int i) async {
    try {
      await db.from('profiles').update({'avatar': i}).eq('id', db.auth.currentUser!.id);
      if (mounted) setState(() => profile = load());
    } catch (_) {
      if (mounted) say(context, tr('Échec, réessaie', 'Failed, try again'));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: night, title: Text(tr('Profil', 'Profile'))),
        body: FutureBuilder(
          future: profile,
          builder: (_, s) {
            if (s.hasError) {
              return Center(
                  child: TextButton(
                      onPressed: () => setState(() => profile = load()),
                      child: Text(tr('Erreur. Réessayer', 'Error. Retry'))));
            }
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            final p = s.data!;
            final xp = p['xp'] as int;
            return ListView(padding: const EdgeInsets.all(24), children: [
              Center(
                child: CircleAvatar(
                  radius: 56,
                  backgroundColor: moon,
                  child: CircleAvatar(
                      radius: 52,
                      backgroundColor: night,
                      child: Text(avatars[(p['avatar'] as int) % avatars.length],
                          style: const TextStyle(fontSize: 52))),
                ),
              ),
              const SizedBox(height: 12),
              Text('${p['pseudo']}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: 'Cinzel', fontSize: 26)),
              Text('${tr('Niveau', 'Level')} ${xp ~/ 100 + 1}',
                  textAlign: TextAlign.center),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: (xp % 100) / 100, color: blood, minHeight: 8),
              const SizedBox(height: 20),
              ListTile(title: Text(tr('Parties', 'Games')), trailing: Text('${p['games']}')),
              ListTile(title: Text(tr('Victoires', 'Wins')), trailing: Text('${p['wins']}')),
              Wrap(alignment: WrapAlignment.center, children: [
                for (var i = 0; i < avatars.length; i++)
                  IconButton(
                      onPressed: () => choose(i),
                      icon: Text(avatars[i], style: const TextStyle(fontSize: 28))),
              ]),
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: () async {
                  Navigator.popUntil(context, (r) => r.isFirst);
                  await db.auth.signOut();
                },
                child: Text(tr('Se déconnecter', 'Sign out')),
              ),
            ]);
          },
        ),
      );
}
