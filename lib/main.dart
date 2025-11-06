import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const CancelWizardApp());

class CancelWizardApp extends StatelessWidget {
  const CancelWizardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cancel Wizard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFF0D001A),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white70),
          titleLarge: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
        ),
      ),
      home: const EnchantedHome(),
    );
  }
}

class EnchantedHome extends StatefulWidget {
  const EnchantedHome({super.key});
  @override
  State<EnchantedHome> createState() => _EnchantedHomeState();
}

class _EnchantedHomeState extends State<EnchantedHome> with TickerProviderStateMixin {
  late AnimationController _sparkleController;
  late Animation<double> _sparkleAnimation;

  final List<Map<String, dynamic>> spells = [
    {
      'name': 'Netflix',
      'icon': 'Movies',
      'incantation': 'Accio Freedom!',
      'gif': 'assets/gifs/netflix_cancel.gif',
      'cancelUrl': 'https://www.netflix.com/cancelplan',
    },
    {
      'name': 'Spotify',
      'icon': 'Music',
      'incantation': 'Silencio Premium!',
      'gif': 'assets/gifs/spotify_cancel.gif',
      'cancelUrl': 'https://www.spotify.com/account/subscription/',
    },
    {
      'name': 'Disney+',
      'icon': 'Castle',
      'incantation': 'Expelliarmus Subscription!',
      'gif': 'assets/gifs/disney_cancel.gif',
      'cancelUrl': 'https://www.disneyplus.com/',
    },
    {
      'name': 'Hulu',
      'icon': 'Television',
      'incantation': 'Lumos Off!',
      'gif': 'assets/gifs/hulu_cancel.gif',
      'cancelUrl': 'https://secure.hulu.com/account',
    },
  ];

  @override
  void initState() {
    super.initState();
    _sparkleController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
    _sparkleAnimation = Tween<double>(begin: 0, end: 1).animate(_sparkleController);
  }

  @override
  void dispose() {
    _sparkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text('Cancel Wizard', style: TextStyle(fontSize: 24)),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Colors.deepPurple, Colors.indigo]),
          ),
        ),
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1A0033), Color(0xFF0D001A)],
              ),
            ),
          ),
          ...List.generate(8, (i) => SparkleParticle(animation: _sparkleAnimation, index: i)),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const Text('Tap to See Cancellation Spell', style: TextStyle(fontSize: 18, color: Colors.amber, fontStyle: FontStyle.italic)),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.builder(
                    itemCount: spells.length,
                    itemBuilder: (context, i) {
                      final spell = spells[i];
                      return _buildSpellCard(spell);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpellCard(Map<String, dynamic> spell) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: GestureDetector(
        onTap: () => _showCancellationGuide(context, spell),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF4A148C), Color(0xFF7B1FA2)]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.amber, width: 1.5),
            boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.3), blurRadius: 10)],
          ),
          child: Row(
            children: [
              Text(spell['icon'], style: const TextStyle(fontSize: 36)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(spell['name'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.amber)),
                    Text(spell['incantation'], style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              const Icon(Icons.auto_fix_high, color: Colors.amber),
            ],
          ),
        ),
      ),
    );
  }

  void _showCancellationGuide(BuildContext context, Map<String, dynamic> spell) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A0033),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Text(spell['icon'], style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 8),
            Text('${spell['name']} Cancellation Spell', style: const TextStyle(color: Colors.amber)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                spell['gif'],
                width: 280,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Text('GIF not found', style: TextStyle(color: Colors.red)),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Follow the steps above, then tap below to finish:', style: TextStyle(color: Colors.white70)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.open_in_browser, color: Colors.deepPurple),
            label: const Text('Open Site'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            onPressed: () async {
              Navigator.pop(context);
              if (await canLaunchUrl(Uri.parse(spell['cancelUrl']))) {
                await launchUrl(Uri.parse(spell['cancelUrl']), mode: LaunchMode.externalApplication);
                _showSuccess(spell['name']);
              }
            },
          ),
        ],
      ),
    );
  }

  void _showSuccess(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name banished!'),
        backgroundColor: Colors.amber,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}

class SparkleParticle extends StatelessWidget {
  final Animation<double> animation;
  final int index;
  const SparkleParticle({super.key, required this.animation, required this.index});

  @override
  Widget build(BuildContext context) {
    final random = (index * 0.7) % 1.0;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final opacity = (animation.value + random) % 1.0 > 0.7 ? 1.0 : 0.0;
        return Positioned(
          left: (index * 50) % 300,
          top: (animation.value * 600 + index * 100) % 800,
          child: Opacity(opacity: opacity, child: const Icon(Icons.auto_awesome, color: Colors.amber, size: 16)),
        );
      },
    );
  }
}