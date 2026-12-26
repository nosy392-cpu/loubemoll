import 'dart:math';
import 'package:flutter/material.dart';

const night = Color(0xFF0B0D17);import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'account.dart';

const night = Color(0xFF0B0D17);
const blood = Color(0xFFA4161A);
const moon = Color(0xFFE8E6F0);

final lang = ValueNotifier<String>('fr');
String tr(String fr, String en) => lang.value == 'fr' ? fr : en;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://lcxvjzrgnbrbcwptpjnk.supabase.co',
    anonKey: 'sb_publishable_YjTFsFCecn8Qga5v_6sfKQ_fpP4cAWT',
  );
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: lang,
        builder: (_, __, ___) => MaterialApp(
          title: 'Loubémol',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: night,
            colorScheme: const ColorScheme.dark(
                primary: blood, surface: night, onSurface: moon),
          ),
          home: StreamBuilder(
            stream: db.auth.onAuthStateChange,
            builder: (_, __) =>
                db.auth.currentSession == null ? AuthPage() : Village(),
          ),
        ),
      );
}

class Place {
  const Place(this.fr, this.en, this.menuFr, this.menuEn, this.icon, this.x, this.y);
  final String fr, en, menuFr, menuEn;
  final IconData icon;
  final double x, y;
}

const places = [
  Place('Tour de l’horloge', 'Clock tower', 'Paramètres', 'Settings', Icons.schedule, .73, .33),
  Place('Bibliothèque', 'Library', 'Règles et rôles', 'Rules and roles', Icons.menu_book, .27, .42),
  Place('Feu de camp', 'Campfire', 'Jouer', 'Play', Icons.local_fire_department, .50, .60),
  Place('Ta maison', 'Your house', 'Profil', 'Profile', Icons.cottage, .24, .80),
  Place('Taverne', 'Tavern', 'Amis et invitations', 'Friends and invites', Icons.sports_bar, .75, .80),
];

class Village extends StatefulWidget {
  const Village({super.key});
  @override
  State<Village> createState() => _VillageState();
}

class _VillageState extends State<Village> with SingleTickerProviderStateMixin {
  late final anim =
      AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();

  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    return Scaffold(
      body: LayoutBuilder(builder: (_, c) {
        return Stack(children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: anim,
              builder: (_, __) => CustomPaint(painter: Sky(still ? 0 : anim.value)),
            ),
          ),
          const Positioned(
            top: 56,
            left: 24,
            child: Text('Loubémol',
                style: TextStyle(fontFamily: 'Cinzel', fontSize: 34, color: moon)),
          ),
          for (final p in places)
            Positioned(
              left: c.maxWidth * p.x - 75,
              top: c.maxHeight * p.y - 40,
              width: 150,
              child: Spot(p, anim, still),
            ),
        ]);
      }),
    );
  }
}

class Spot extends StatelessWidget {
  const Spot(this.place, this.anim, this.still, {super.key});
  final Place place;
  final Animation<double> anim;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final main = place.icon == Icons.local_fire_department;
    final size = main ? 84.0 : 60.0;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => place.icon == Icons.cottage
                    ? const ProfilePage()
                    : PlacePage(place))),
        child: Column(children: [
          AnimatedBuilder(
            animation: anim,
            builder: (_, child) {
              final glow = still ? .5 : (sin(anim.value * pi * 12 + place.x * 9) + 1) / 2;
              return Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: night,
                  border: Border.all(color: main ? blood : moon, width: main ? 3 : 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: (main ? blood : moon).withValues(alpha: .2 + glow * .35),
                      blurRadius: 12 + glow * 16,
                    ),
                  ],
                ),
                child: child,
              );
            },
            child: Icon(place.icon, size: size * .5, color: moon),
          ),
          const SizedBox(height: 8),
          Text(tr(place.fr, place.en),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontFamily: 'Cinzel',
                  fontSize: 14,
                  color: moon,
                  shadows: [Shadow(color: Colors.black, blurRadius: 6)])),
        ]),
      ),
    );
  }
}

class Sky extends CustomPainter {
  Sky(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [night, Color(0xFF23182F), night],
          ).createShader(Offset.zero & s));

    final random = Random(7);
    final star = Paint()..color = moon.withValues(alpha: .6);
    for (var i = 0; i < 60; i++) {
      canvas.drawCircle(Offset(random.nextDouble() * w, random.nextDouble() * h * .45),
          random.nextDouble() * 1.2 + .3, star);
    }

    final m = Offset(w * .72, h * .17);
    canvas.drawCircle(
        m,
        w * .2,
        Paint()
          ..color = blood.withValues(alpha: .45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30));
    canvas.drawCircle(m, w * .15, Paint()..color = moon);

    // Forêt de sapins
    final forest = Paint()..color = const Color(0xFF07080F);
    for (var x = -20.0; x < w + 20; x += 22) {
      final base = h * .34 + random.nextDouble() * 20;
      final top = base - 40 - random.nextDouble() * 45;
      canvas.drawPath(
          Path()
            ..moveTo(x, top)
            ..lineTo(x + 18, base)
            ..lineTo(x - 18, base)
            ..close(),
          forest);
    }
    canvas.drawRect(Rect.fromLTRB(0, h * .34, w, h), Paint()..color = const Color(0xFF10111D));

    // Chemins depuis le feu de camp
    final path = Paint()
      ..color = const Color(0xFF2A2435)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    final fire = Offset(w * .5, h * .6);
    for (final p in places) {
      canvas.drawLine(fire, Offset(w * p.x, h * p.y), path);
    }

    // Brume qui dérive
    final mist = Paint()
      ..color = moon.withValues(alpha: .07)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);
    for (var i = 0; i < 4; i++) {
      final x = ((t + i * .27) % 1) * (w * 2) - w * .5;
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(x, h * (.36 + i * .18)), width: w * .9, height: 60),
          mist);
    }
  }

  @override
  bool shouldRepaint(Sky old) => old.t != t;
}

class PlacePage extends StatelessWidget {
  const PlacePage(this.place, {super.key});
  final Place place;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: lang,
        builder: (_, value, __) => Scaffold(
          appBar: AppBar(
            backgroundColor: night,
            title: Text(tr(place.menuFr, place.menuEn),
                style: const TextStyle(fontFamily: 'Cinzel')),
          ),
          body: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(place.icon, size: 72, color: blood),
              const SizedBox(height: 16),
              if (place.icon == Icons.schedule)
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'fr', label: Text('Français')),
                    ButtonSegment(value: 'en', label: Text('English')),
                  ],
                  selected: {value},
                  onSelectionChanged: (v) => lang.value = v.first,
                )
              else
                Text(tr('Bientôt disponible', 'Coming soon')),
            ]),
          ),
        ),
      );
}
const blood = Color(0xFFA4161A);
const moon = Color(0xFFE8E6F0);

final lang = ValueNotifier<String>('fr');
String tr(String fr, String en) => lang.value == 'fr' ? fr : en;

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: lang,
        builder: (_, __, ___) => MaterialApp(
          title: 'Loubémol',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: night,
            colorScheme: const ColorScheme.dark(
                primary: blood, surface: night, onSurface: moon),
          ),
          home: const Village(),
        ),
      );
}

class Place {
  const Place(this.fr, this.en, this.menuFr, this.menuEn, this.icon, this.x, this.y);
  final String fr, en, menuFr, menuEn;
  final IconData icon;
  final double x, y;
}

const places = [
  Place('Tour de l’horloge', 'Clock tower', 'Paramètres', 'Settings', Icons.schedule, .73, .33),
  Place('Bibliothèque', 'Library', 'Règles et rôles', 'Rules and roles', Icons.menu_book, .27, .42),
  Place('Feu de camp', 'Campfire', 'Jouer', 'Play', Icons.local_fire_department, .50, .60),
  Place('Ta maison', 'Your house', 'Profil', 'Profile', Icons.cottage, .24, .80),
  Place('Taverne', 'Tavern', 'Amis et invitations', 'Friends and invites', Icons.sports_bar, .75, .80),
];

class Village extends StatefulWidget {
  const Village({super.key});
  @override
  State<Village> createState() => _VillageState();
}

class _VillageState extends State<Village> with SingleTickerProviderStateMixin {
  late final anim =
      AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();

  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    return Scaffold(
      body: LayoutBuilder(builder: (_, c) {
        return Stack(children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: anim,
              builder: (_, __) => CustomPaint(painter: Sky(still ? 0 : anim.value)),
            ),
          ),
          const Positioned(
            top: 56,
            left: 24,
            child: Text('Loubémol',
                style: TextStyle(fontFamily: 'Cinzel', fontSize: 34, color: moon)),
          ),
          for (final p in places)
            Positioned(
              left: c.maxWidth * p.x - 75,
              top: c.maxHeight * p.y - 40,
              width: 150,
              child: Spot(p, anim, still),
            ),
        ]);
      }),
    );
  }
}

class Spot extends StatelessWidget {
  const Spot(this.place, this.anim, this.still, {super.key});
  final Place place;
  final Animation<double> anim;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final main = place.icon == Icons.local_fire_department;
    final size = main ? 84.0 : 60.0;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => PlacePage(place))),
        child: Column(children: [
          AnimatedBuilder(
            animation: anim,
            builder: (_, child) {
              final glow = still ? .5 : (sin(anim.value * pi * 12 + place.x * 9) + 1) / 2;
              return Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: night,
                  border: Border.all(color: main ? blood : moon, width: main ? 3 : 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: (main ? blood : moon).withValues(alpha: .2 + glow * .35),
                      blurRadius: 12 + glow * 16,
                    ),
                  ],
                ),
                child: child,
              );
            },
            child: Icon(place.icon, size: size * .5, color: moon),
          ),
          const SizedBox(height: 8),
          Text(tr(place.fr, place.en),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontFamily: 'Cinzel',
                  fontSize: 14,
                  color: moon,
                  shadows: [Shadow(color: Colors.black, blurRadius: 6)])),
        ]),
      ),
    );
  }
}

class Sky extends CustomPainter {
  Sky(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [night, Color(0xFF23182F), night],
          ).createShader(Offset.zero & s));

    final random = Random(7);
    final star = Paint()..color = moon.withValues(alpha: .6);
    for (var i = 0; i < 60; i++) {
      canvas.drawCircle(Offset(random.nextDouble() * w, random.nextDouble() * h * .45),
          random.nextDouble() * 1.2 + .3, star);
    }

    final m = Offset(w * .72, h * .17);
    canvas.drawCircle(
        m,
        w * .2,
        Paint()
          ..color = blood.withValues(alpha: .45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30));
    canvas.drawCircle(m, w * .15, Paint()..color = moon);

    // Forêt de sapins
    final forest = Paint()..color = const Color(0xFF07080F);
    for (var x = -20.0; x < w + 20; x += 22) {
      final base = h * .34 + random.nextDouble() * 20;
      final top = base - 40 - random.nextDouble() * 45;
      canvas.drawPath(
          Path()
            ..moveTo(x, top)
            ..lineTo(x + 18, base)
            ..lineTo(x - 18, base)
            ..close(),
          forest);
    }
    canvas.drawRect(Rect.fromLTRB(0, h * .34, w, h), Paint()..color = const Color(0xFF10111D));

    // Chemins depuis le feu de camp
    final path = Paint()
      ..color = const Color(0xFF2A2435)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    final fire = Offset(w * .5, h * .6);
    for (final p in places) {
      canvas.drawLine(fire, Offset(w * p.x, h * p.y), path);
    }

    // Brume qui dérive
    final mist = Paint()
      ..color = moon.withValues(alpha: .07)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);
    for (var i = 0; i < 4; i++) {
      final x = ((t + i * .27) % 1) * (w * 2) - w * .5;
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(x, h * (.36 + i * .18)), width: w * .9, height: 60),
          mist);
    }
  }

  @override
  bool shouldRepaint(Sky old) => old.t != t;
}

class PlacePage extends StatelessWidget {
  const PlacePage(this.place, {super.key});
  final Place place;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: lang,
        builder: (_, value, __) => Scaffold(
          appBar: AppBar(
            backgroundColor: night,
            title: Text(tr(place.menuFr, place.menuEn),
                style: const TextStyle(fontFamily: 'Cinzel')),
          ),
          body: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(place.icon, size: 72, color: blood),
              const SizedBox(height: 16),
              if (place.icon == Icons.schedule)
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'fr', label: Text('Français')),
                    ButtonSegment(value: 'en', label: Text('English')),
                  ],
                  selected: {value},
                  onSelectionChanged: (v) => lang.value = v.first,
                )
              else
                Text(tr('Bientôt disponible', 'Coming soon')),
            ]),
          ),
        ),
      );
}
