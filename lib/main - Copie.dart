import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';


void main() => runApp(const ConstitutionApp());

class ConstitutionApp extends StatefulWidget {
  const ConstitutionApp({super.key});
  @override
  State<ConstitutionApp> createState() => _ConstitutionAppState();
}

class _ConstitutionAppState extends State<ConstitutionApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Constitution du Tchad',
      themeMode: _themeMode,
      theme: ThemeData(useMaterial3: true, brightness: Brightness.light),
      darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
      home: WelcomePage(
        onToggleTheme: _toggleTheme,
        isDark: _themeMode == ThemeMode.dark,
      ),
    );
  }
}

// --- PAGE DE PRÉSENTATION ---
class WelcomePage extends StatelessWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;

  const WelcomePage({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Impossible de lancer $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Container(
                constraints: BoxConstraints(
                  minHeight: screenHeight -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: const [
                        SizedBox(height: 30),
                        Text(
                          "REPUBLIQUE DU TCHAD",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        Text(
                          "Unité - Travail – Progrès",
                          style: TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),

                    Image.asset(
                      'assets/armoiries.png',
                      height: screenHeight * 0.22,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.account_balance, size: 100, color: Colors.amber),
                    ),

                    Column(
                      children: [
                        const Text(
                          "CONSTITUTION",
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF003366),
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          "Approuvée par référendum le 17 décembre 2023",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          "Révisée par la Loi constitutionnelle N° 001/PC/2025 du 03 octobre 2025",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          "Promulguée par Décret N°2558/PR/2025 du 08 octobre 2025",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 30),

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF003366),
                            foregroundColor: Colors.white,
                            elevation: 5,
                            minimumSize: const Size(260, 60),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HomePage(
                                onToggleTheme: onToggleTheme,
                                isDark: isDark,
                              ),
                            ),
                          ),
                          child: const Text(
                            "ACCÉDER AU TEXTE",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),

                        const SizedBox(height: 35),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(height: 4, width: 40, color: const Color(0xFF0000FF)),
                            Container(height: 4, width: 40, color: const Color(0xFFFFD700)),
                            Container(height: 4, width: 40, color: const Color(0xFFFF0000)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "Réalisé par l'Ingénieur Gérard Mallah",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF003366),
                          ),
                        ),
                        const SizedBox(height: 5),
                        GestureDetector(
                          onTap: () => _launchUrl('mailto:gerardmallah@gmail.com'),
                          child: const Text(
                            "gerardmallah@gmail.com",
                            style: TextStyle(fontSize: 11, color: Colors.blueGrey),
                          ),
                        ),
                        const SizedBox(height: 15),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ✅ Bouton theme (overlay) — ne casse pas la page d’accueil
            Positioned(
              top: 6,
              right: 6,
              child: Material(
                color: Colors.transparent,
                child: IconButton(
                  tooltip: isDark ? "Mode jour" : "Mode nuit",
                  onPressed: onToggleTheme,
                  icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- PAGE SOMMAIRE ---
class HomePage extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;

  const HomePage({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<dynamic> _data = [];
  bool _isLoading = true;
  String? _loadError;

  final TextEditingController _searchCtrl = TextEditingController();
  String _query = "";

  @override
void initState() {
  super.initState();
  _loadJson();
}


  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadJson() async {
    try {
      final String response = await rootBundle.loadString(
        'assets/constitution_tchad.json', // <-- adapte si besoin
      );
      final decoded = json.decode(response);

      if (decoded is! List) {
        throw Exception("Le JSON n'est pas une liste.");
      }

      setState(() {
        _data = decoded;
        _isLoading = false;
        _loadError = null;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _loadError = e.toString();
      });
    }
  }

  List<Map<String, dynamic>> _searchResults() {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return [];

    final results = <Map<String, dynamic>>[];

    for (final section in _data) {
      final String sectionTitle = (section['titre'] ?? '').toString();
      final List articles = (section['articles'] ?? []) as List;

      for (final art in articles) {
        final String num = (art['numero'] ?? '').toString();
        final String contenu = (art['contenu_principal'] ?? '').toString();
        final List alineas = (art['alineas'] ?? []) as List;

        final fullText = ([contenu, ...alineas.map((e) => e.toString())])
            .join(" ")
            .toLowerCase();

        final hit = sectionTitle.toLowerCase().contains(q) ||
            num.toLowerCase().contains(q) ||
            fullText.contains(q);

        if (hit) {
          final idx = fullText.indexOf(q);
          final start = idx < 0 ? 0 : (idx - 60).clamp(0, fullText.length);
          final end = idx < 0 ? fullText.length : (idx + 80).clamp(0, fullText.length);

          final snippet = fullText
              .substring(start, end)
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim();

          results.add({
            "sectionTitle": sectionTitle,
            "article": art,
            "articleNumero": num,
            "snippet": snippet,
          });
        }
      }
    }

    return results;
  }

  @override
  Widget build(BuildContext context) {
    final results = _searchResults();
    final bool inSearchMode = _query.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Sommaire"),
        actions: [
          IconButton(
            tooltip: widget.isDark ? "Mode jour" : "Mode nuit",
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : (_loadError != null)
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      "Erreur de chargement JSON:\n$_loadError\n\n"
                      "➡️ Vérifie pubspec.yaml + le fichier dans /assets.\n"
                      "➡️ Puis: flutter pub get",
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: "Recherche globale (ex: justice, sénat, article 93...)",
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchCtrl.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _query = "");
                                  },
                                ),
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: inSearchMode
                          ? (results.isEmpty
                              ? const Center(child: Text("Aucun résultat."))
                              : ListView.builder(
                                  itemCount: results.length,
                                  itemBuilder: (context, i) {
                                    final r = results[i];
                                    final String sectionTitle = r["sectionTitle"];
                                    final String numero = r["articleNumero"];
                                    final String snippet = r["snippet"];
                                    final Map article = r["article"];

                                    return Card(
                                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      child: ListTile(
                                        title: Text(
                                          "$sectionTitle — Article $numero",
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        subtitle: Text(
                                          "... $snippet ...",
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        trailing: const Icon(Icons.chevron_right),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => DetailPage(
                                                titre: sectionTitle,
                                                articles: [article],
                                                onToggleTheme: widget.onToggleTheme,
                                                isDark: widget.isDark,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ))
                          : ListView.builder(
                              itemCount: _data.length,
                              itemBuilder: (context, index) {
                                final item = _data[index];
                                final String titre = (item['titre'] ?? "").toString();
                                final List articles = (item['articles'] ?? []) as List;

                                return Card(
                                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  child: ListTile(
                                    titleAlignment: ListTileTitleAlignment.top,
                                    title: Text(
                                      titre,
                                      softWrap: true,
                                      maxLines: null,
                                      overflow: TextOverflow.visible,
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: Text("${articles.length} article(s)"),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DetailPage(
                                          titre: titre,
                                          articles: articles,
                                          onToggleTheme: widget.onToggleTheme,
                                          isDark: widget.isDark,
                                        ),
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

// --- PAGE DÉTAIL ---
class DetailPage extends StatelessWidget {
  final String titre;
  final List articles;
  final VoidCallback onToggleTheme;
  final bool isDark;

  const DetailPage({
    super.key,
    required this.titre,
    required this.articles,
    required this.onToggleTheme,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contenu"),
        actions: [
          IconButton(
            tooltip: isDark ? "Mode jour" : "Mode nuit",
            onPressed: onToggleTheme,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: _DetailBodyPro(titre: titre, articles: articles),
    );
  }
}

class _DetailBodyPro extends StatefulWidget {
  final String titre;
  final List articles;
  const _DetailBodyPro({required this.titre, required this.articles});

  @override
  State<_DetailBodyPro> createState() => _DetailBodyProState();
}

class _DetailBodyProState extends State<_DetailBodyPro> {
  final TextEditingController _ctrl = TextEditingController();
  String _query = "";
  double _fontScale = 1.0;

  bool get isPreambule => widget.titre.toUpperCase().trim() == "PREAMBULE";
@override
void initState() {
  super.initState();
  _loadZoom(); // ✅ le zoom se charge ici
}

  void _zoomIn() {
  setState(() {
    _fontScale = (_fontScale + 0.1).clamp(0.8, 1.6);
  });
  _saveZoom();
}

void _zoomOut() {
  setState(() {
    _fontScale = (_fontScale - 0.1).clamp(0.8, 1.6);
  });
  _saveZoom();
}

static const String _kZoomKey = "zoom_scale";

Future<void> _loadZoom() async {
  final prefs = await SharedPreferences.getInstance();
  setState(() {
    _fontScale = prefs.getDouble(_kZoomKey) ?? 1.0;
  });
}

Future<void> _saveZoom() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(_kZoomKey, _fontScale);
}


  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool _match(String s) {
    if (_query.trim().isEmpty) return true;
    return s.toLowerCase().contains(_query.trim().toLowerCase());
  }
Widget _highlight(String text, String query, TextStyle style) {
  final q = query.trim();
  if (q.isEmpty) {
    return Text(text, textAlign: TextAlign.justify, style: style);
  }

  final lower = text.toLowerCase();
  final qLower = q.toLowerCase();

  final spans = <TextSpan>[];
  int start = 0;

  while (true) {
    final index = lower.indexOf(qLower, start);
    if (index < 0) {
      spans.add(TextSpan(text: text.substring(start)));
      break;
    }

    if (index > start) {
      spans.add(TextSpan(text: text.substring(start, index)));
    }

    spans.add(
      TextSpan(
        text: text.substring(index, index + q.length),
        style: style.copyWith(
          backgroundColor: Colors.yellow.withOpacity(0.5),
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    start = index + q.length;
  }

  return RichText(
    textAlign: TextAlign.justify,
    text: TextSpan(style: style, children: spans),
  );
}
String _normalizeForPdf(String s) {
  return s
      .replaceAll('’', "'")
      .replaceAll('“', '"')
      .replaceAll('”', '"')
      .replaceAll('–', '-')
      .replaceAll('…', '...')
      .replaceAll('\u00A0', ' ');
}

  List _filteredArticles() {
    return widget.articles.where((art) {
      final contenu = (art['contenu_principal'] ?? '').toString();
      final num = (art['numero'] ?? '').toString();
      final alineas = (art['alineas'] ?? []) as List;

      if (_match(contenu) || _match(num)) return true;
      return alineas.any((a) => _match(a.toString()));
    }).toList();
  }
Future<Uint8List> _buildPdfBytes() async {
  // Charger les polices Unicode
  final regular = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
  );
  final bold = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
  );

  final baseStyle = pw.TextStyle(font: regular, fontSize: 12);
  final titleStyle = pw.TextStyle(font: bold, fontSize: 18);
  final articleStyle = pw.TextStyle(font: bold, fontSize: 13);

  final pdf = pw.Document();
  final filtered = _filteredArticles();
  final isPreambule = widget.titre.toUpperCase().trim() == "PREAMBULE";

  pdf.addPage(
    pw.MultiPage(
      build: (_) {
        final widgets = <pw.Widget>[];

        // Titre de section
        widgets.add(pw.Text(_normalizeForPdf(widget.titre), style: titleStyle));
        widgets.add(pw.SizedBox(height: 12));

        if (isPreambule && filtered.isNotEmpty) {
          final art = filtered.first;
          final contenu = _normalizeForPdf((art['contenu_principal'] ?? '').toString());
          final List alineas = (art['alineas'] ?? []) as List;

          widgets.add(pw.Text(contenu, style: baseStyle));
          widgets.add(pw.SizedBox(height: 8));

          for (final a in alineas) {
            widgets.add(pw.Text(_normalizeForPdf(a.toString()), style: baseStyle));
            widgets.add(pw.SizedBox(height: 6));
          }

          return widgets;
        }

        // Articles
        for (final art in filtered) {
          final num = (art['numero'] ?? '').toString();
          final contenu = _normalizeForPdf((art['contenu_principal'] ?? '').toString());
          final List alineas = (art['alineas'] ?? []) as List;

          widgets.add(pw.Text("Article $num", style: articleStyle));
          widgets.add(pw.SizedBox(height: 4));
          widgets.add(pw.Text(contenu, style: baseStyle));

          if (alineas.isNotEmpty) {
            widgets.add(pw.SizedBox(height: 6));
            for (final a in alineas) {
              widgets.add(pw.Bullet(text: _normalizeForPdf(a.toString())));
            }
          }

          widgets.add(pw.SizedBox(height: 12));
        }

        return widgets;
      },
    ),
  );

  return pdf.save();
}


Future<void> _previewPdf() async {
  final bytes = await _buildPdfBytes();
  await Printing.layoutPdf(
    onLayout: (_) async => bytes,
    name: "ConstitutionTchad_${_normalizeForPdf(widget.titre)}.pdf",
  );
}

Future<void> _sharePdf() async {
  final bytes = await _buildPdfBytes();
  await Printing.sharePdf(
    bytes: bytes,
    filename: "ConstitutionTchad_${_normalizeForPdf(widget.titre)}.pdf",
  );
}



  @override
  Widget build(BuildContext context) {
    final filtered = _filteredArticles();

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text("Retour"),
                  ),
                Row(
  children: [
    IconButton(onPressed: _zoomOut, icon: const Icon(Icons.remove)),
    Text("${(_fontScale * 100).round()}%"),
    IconButton(onPressed: _zoomIn, icon: const Icon(Icons.add)),
    const SizedBox(width: 8),
    IconButton(
      tooltip: "Exporter PDF",
      onPressed: _previewPdf,
      icon: const Icon(Icons.picture_as_pdf),
    ),
    IconButton(
      tooltip: "Partager",
      onPressed: _sharePdf,
      icon: const Icon(Icons.share),
    ),
  ],
),

                ],
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _ctrl,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: "Rechercher dans cette section…",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _ctrl.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _ctrl.clear();
                            setState(() => _query = "");
                          },
                        ),
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          color: Colors.grey.shade200,
          child: Text(widget.titre, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildContent(filtered),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildContent(List filtered) {
    if (filtered.isEmpty) {
      return const [Center(child: Text("Aucun résultat."))];
    }

    if (isPreambule) {
      final art = filtered.first;
      final String contenu = (art['contenu_principal'] ?? '').toString();
      final List alineas = (art['alineas'] ?? []) as List;

      final widgets = <Widget>[
      _highlight(
  contenu,
  _query,
  TextStyle(
    fontSize: 15.5 * _fontScale,
    height: 1.6,
    fontStyle: FontStyle.italic,
  ),
),

        const SizedBox(height: 12),
        for (final a in alineas)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
          child: _highlight(
  a.toString(),
  _query,
  TextStyle(fontSize: 15.5 * _fontScale, height: 1.6),
),

          ),
      ];
      return widgets;
    }

    final out = <Widget>[];
    for (final art in filtered) {
      final String numero = (art['numero'] ?? '').toString();
      final String contenu = (art['contenu_principal'] ?? '').toString();
      final List alineas = (art['alineas'] ?? []) as List;

      out.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Article $numero",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16 * _fontScale, color: const Color(0xFFC60C30)),
              ),
              const SizedBox(height: 6),
             _highlight(
  contenu,
  _query,
  TextStyle(fontSize: 15.5 * _fontScale, height: 1.6),
),

              if (alineas.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (final a in alineas)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text("• ${a.toString()}", style: TextStyle(fontSize: 15 * _fontScale, height: 1.6)),
                  ),
              ],
            ],
          ),
        ),
      );
    }
    return out;
  }
}
