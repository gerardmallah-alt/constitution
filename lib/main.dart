import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'detail_page.dart' as dp;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ConstitutionApp());
}

class ConstitutionApp extends StatefulWidget {
  const ConstitutionApp({super.key});

  @override
  State<ConstitutionApp> createState() => _ConstitutionAppState();
}

class _ConstitutionAppState extends State<ConstitutionApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: const Color(0xFF003366),
        scaffoldBackgroundColor: Colors.white,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF003366),
      ),
      home: WelcomePage(onThemeToggle: _toggleTheme, themeMode: _themeMode),
    );
  }
}

// ------------------------------------------------------------
// PAGE D'ACCUEIL
// ------------------------------------------------------------
class WelcomePage extends StatelessWidget {
  final VoidCallback onThemeToggle;
  final ThemeMode themeMode;

  const WelcomePage({super.key, required this.onThemeToggle, required this.themeMode});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: Icon(themeMode == ThemeMode.light ? Icons.nightlight_round : Icons.wb_sunny),
                onPressed: onThemeToggle,
              ),
            ),
            const Text(
              "REPUBLIQUE DU TCHAD",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5),
            ),
            const Text(
              "Unité - Travail - Progrès",
              style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.grey),
            ),
            const Spacer(),
            Image.asset(
              'assets/armoiries.png',
              height: 220,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.account_balance, size: 150, color: Color(0xFF003366)),
            ),
            const Spacer(),
            const Text(
              "CONSTITUTION",
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                color: Color(0xFF003366),
                letterSpacing: 2,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              child: Column(
                children: [
                  Text(
                    "Approuvée par référendum le 17 décembre 2023",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    "Révisée par la Loi constitutionnelle N° 001/PC/2025 du 03 octobre 2025",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Promulguée par Décret N°2558/PR/2025 du 08 octobre 2025",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF003366),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 5,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MainListPage()),
                  ),
                  child: const Text(
                    "ACCÉDER AU TEXTE",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Container(height: 3, width: 80, color: Colors.red),
            const SizedBox(height: 10),
            const Text(
              "Réalisé par l'Ingénieur Gérard Mallah",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF003366)),
            ),
            const Text("gerardmallah@gmail.com", style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// PAGE PLAN + RECHERCHE GLOBALE INSTANTANÉE
// ------------------------------------------------------------
class MainListPage extends StatefulWidget {
  const MainListPage({super.key});
  @override
  State<MainListPage> createState() => _MainListPageState();
}

class _MainListPageState extends State<MainListPage> {
  List sections = [];
  final TextEditingController _globalSearchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _globalSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final String response = await rootBundle.loadString('assets/constitution_tchad.json');
    setState(() => sections = json.decode(response));
  }

  // Recherche insensible accents/casse
  String _fold(String s) {
    final lower = s.toLowerCase();
    return lower
        .replaceAll('à', 'a')
        .replaceAll('â', 'a')
        .replaceAll('ä', 'a')
        .replaceAll('á', 'a')
        .replaceAll('ã', 'a')
        .replaceAll('å', 'a')
        .replaceAll('ç', 'c')
        .replaceAll('è', 'e')
        .replaceAll('é', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('ë', 'e')
        .replaceAll('ì', 'i')
        .replaceAll('í', 'i')
        .replaceAll('î', 'i')
        .replaceAll('ï', 'i')
        .replaceAll('ñ', 'n')
        .replaceAll('ò', 'o')
        .replaceAll('ó', 'o')
        .replaceAll('ô', 'o')
        .replaceAll('õ', 'o')
        .replaceAll('ö', 'o')
        .replaceAll('ù', 'u')
        .replaceAll('ú', 'u')
        .replaceAll('û', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ý', 'y')
        .replaceAll('ÿ', 'y')
        .replaceAll('œ', 'oe')
        .replaceAll('æ', 'ae');
  }

  List<Map<String, dynamic>> _searchAllInstant(String query) {
    final q = _fold(query.trim());
    if (q.isEmpty) return [];

    final results = <Map<String, dynamic>>[];

    for (final s in sections) {
      final section = Map<String, dynamic>.from(s as Map);
      final titre = (section['titre'] ?? '').toString();
      final articles = (section['articles'] as List? ?? const []);

      for (final a in articles) {
        final art = Map<String, dynamic>.from(a as Map);
        final numero = (art['numero'] ?? '').toString();
        final contenu = (art['contenu_principal'] ?? '').toString();
        final alineas = (art['alineas'] as List? ?? const []).map((e) => e.toString()).join(' ');

        final hay = _fold("$titre $numero $contenu $alineas");
        if (hay.contains(q)) {
          results.add({
            "sectionTitle": titre,
            "numero": numero,
            "snippet": contenu.length > 160 ? "${contenu.substring(0, 160)}..." : contenu,
            "sectionObj": section,
          });

          if (results.length >= 80) return results; // perf
        }
      }
    }
    return results;
  }

  @override
  Widget build(BuildContext context) {
    final q = _globalSearchCtrl.text.trim();
    final hasQuery = q.isNotEmpty;
    final results = hasQuery ? _searchAllInstant(q) : const <Map<String, dynamic>>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Plan de la Constitution"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFEFEFF2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFD8D8DD)),
              ),
              child: TextField(
                controller: _globalSearchCtrl,
                onChanged: (_) => setState(() {}), // ✅ instantané
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: "Rechercher dans toute la Constitution...",
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  suffixIcon: hasQuery
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _globalSearchCtrl.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),

          Expanded(
            child: hasQuery
                ? (results.isEmpty
                    ? const Center(child: Text("Aucun résultat"))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: results.length,
                        itemBuilder: (context, i) {
                          final r = results[i];
                          return Card(
                            elevation: 0.5,
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: Colors.grey.shade200),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ListTile(
                              title: Text("Article ${r['numero']}"),
                              subtitle: Text(
                                "${r['sectionTitle']}\n${r['snippet']}",
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              // ✅ clic résultat -> afficher seulement l’article
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => dp.DetailPage(
                                    section: Map<String, dynamic>.from(r['sectionObj']),
                                    onlyArticleNumero: r['numero'].toString(),
                                    initialArticleNumero: r['numero'].toString(),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: sections.length,
                    itemBuilder: (context, i) {
                      final section = Map<String, dynamic>.from(sections[i] as Map);
                      return Card(
                        elevation: 0.5,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: Colors.grey.shade200),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          leading: Text(
                            "${i + 1}",
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF003366)),
                          ),
                          title: Text(
                            section['titre'].toString(),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          // ✅ clic titre -> ouvre directement le détail du titre (tous ses articles)
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => dp.DetailPage(section: section),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}