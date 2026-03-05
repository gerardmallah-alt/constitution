import 'dart:math';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class DetailPage extends StatefulWidget {
  /// section = { "titre": "...", "articles": [ {numero, contenu_principal, alineas}, ... ] }
  final Map<String, dynamic> section;

  /// Pour scroller vers un article (optionnel)
  final String? initialArticleNumero;

  /// Si défini => n’afficher QUE cet article (utile depuis recherche globale)
  final String? onlyArticleNumero;

  const DetailPage({
    super.key,
    required this.section,
    this.initialArticleNumero,
    this.onlyArticleNumero,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  bool _dark = false;
  Map<String, int> _numeroToIndex = {};

  // ----------------------------
  // Helpers: recherche sans accents (pour la recherche interne)
  // ----------------------------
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

  // Pour afficher "Article 12" même si numero="12 bis" => heading = "12"
  String _headingNumber(String numero) {
    final m = RegExp(r'\d+').firstMatch(numero);
    return m?.group(0) ?? numero;
  }

  // Normalisation robuste pour matcher "1" avec "1er", "12" avec "12 bis", etc.
  String _normNumero(String n) {
    // Ex: "12 bis" -> "12bis", "1er" -> "1er", " 1 " -> "1"
    // Puis on permet match "1" == "1er" en réduisant aussi au premier bloc numérique
    final cleaned = n.toLowerCase().trim().replaceAll(RegExp(r'[^0-9a-z]'), '');
    final digits = RegExp(r'^\d+').firstMatch(cleaned)?.group(0);
    // Si on a des chiffres, on compare sur les chiffres (le plus stable)
    return digits ?? cleaned;
  }

  List<Map<String, dynamic>> get _articles {
    final raw = (widget.section['articles'] as List? ?? const []);
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  List<Map<String, dynamic>> _filteredBySearch(List<Map<String, dynamic>> list) {
    final q = _fold(_searchCtrl.text.trim());
    if (q.isEmpty) return list;

    return list.where((a) {
      final numero = (a['numero'] ?? '').toString();
      final contenu = (a['contenu_principal'] ?? '').toString();
      final alineas = (a['alineas'] as List? ?? const []).map((e) => e.toString()).join(' ');
      return _fold('$numero $contenu $alineas').contains(q);
    }).toList();
  }

  List<Map<String, dynamic>> _applyOnlyArticle(List<Map<String, dynamic>> list) {
    final only = widget.onlyArticleNumero?.trim();
    if (only == null || only.isEmpty) return list;

    final target = _normNumero(only);
    return list.where((a) {
      final n = (a['numero'] ?? '').toString();
      return _normNumero(n) == target;
    }).toList();
  }

  void _rebuildIndex(List<Map<String, dynamic>> visible) {
    final map = <String, int>{};
    for (var i = 0; i < visible.length; i++) {
      map[(visible[i]['numero'] ?? '').toString()] = i;
    }
    _numeroToIndex = map;
  }

  void _scrollToArticle(String numero) {
    // Essaye match exact, sinon match normalisé
    int? idx = _numeroToIndex[numero];

    if (idx == null) {
      final target = _normNumero(numero);
      final entry = _numeroToIndex.entries.firstWhere(
        (e) => _normNumero(e.key) == target,
        orElse: () => const MapEntry('', -1),
      );
      idx = entry.value >= 0 ? entry.value : null;
    }

    if (idx == null) return;

    final offset = max(0.0, idx * 210.0);
    _scrollCtrl.animateTo(
      offset,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final numero = widget.initialArticleNumero;
      if (numero != null && numero.trim().isNotEmpty) {
        // Reproduit exactement la même logique que build
        final searched = _filteredBySearch(_articles);
        final visible = _applyOnlyArticle(searched);
        _rebuildIndex(visible);
        _scrollToArticle(numero.trim());
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sectionTitle = (widget.section['titre'] ?? '').toString();

    final bg = _dark ? const Color(0xFF121212) : const Color(0xFFF5F5F0);
    final appbarBg = _dark ? const Color(0xFF121212) : const Color(0xFFF7F7F7);
    final text = _dark ? Colors.white.withOpacity(0.92) : Colors.black87;
    final hint = _dark ? Colors.white54 : Colors.black54;

    // Logique affichage :
    // 1) filtre par recherche interne
    // 2) si onlyArticleNumero => ne garder que cet article
    final searched = _filteredBySearch(_articles);
    final visible = _applyOnlyArticle(searched);

    _rebuildIndex(visible);

    final showSectionSearch = widget.onlyArticleNumero == null || widget.onlyArticleNumero!.trim().isEmpty;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: appbarBg,
        foregroundColor: text,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Contenu", style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: Icon(_dark ? Icons.dark_mode : Icons.dark_mode_outlined),
            onPressed: () => setState(() => _dark = !_dark),
          ),
        ],
      ),
      body: ListView(
        controller: _scrollCtrl,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 22),
        children: [
          // Barre "Retour 100% PDF Share"
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.arrow_back_ios, size: 16, color: Colors.deepPurple.shade300),
                const SizedBox(width: 4),
                Text("Retour",
                    style: TextStyle(color: Colors.deepPurple.shade300, fontWeight: FontWeight.w600)),
                const Spacer(),
                Icon(Icons.remove, color: hint),
                const SizedBox(width: 10),
                Text("100%", style: TextStyle(color: text, fontWeight: FontWeight.w700)),
                const SizedBox(width: 10),
                Icon(Icons.add, color: hint),
                const SizedBox(width: 16),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.picture_as_pdf),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Export PDF (à brancher)")),
                    );
                  },
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.share),
                  onPressed: () => Share.share(sectionTitle),
                ),
              ],
            ),
          ),

          // Recherche interne (uniquement si on affiche la section entière)
          if (showSectionSearch) ...[
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: _dark ? const Color(0xFF1E1E1E) : const Color(0xFFEFEFF2),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _dark ? const Color(0xFF2A2A2A) : const Color(0xFFD8D8DD)),
              ),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: text),
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search, color: hint),
                  hintText: "Rechercher dans cette section...",
                  hintStyle: TextStyle(color: hint),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
              ),
            ),
          ],

          const SizedBox(height: 14),

          Center(
            child: Text(
              sectionTitle.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(color: text, fontWeight: FontWeight.w800, fontSize: 14.5),
            ),
          ),

          const SizedBox(height: 16),

          if (visible.isEmpty) ...[
            const SizedBox(height: 20),
            Center(child: Text("Article introuvable", style: TextStyle(color: hint))),
          ],

          for (final a in visible) ...[
            const SizedBox(height: 10),
            Text(
              "Article ${_headingNumber((a['numero'] ?? '').toString())}",
              style: const TextStyle(
                color: Color(0xFFD32F2F),
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              (a['contenu_principal'] ?? '').toString(),
              textAlign: TextAlign.justify,
              style: TextStyle(color: text, fontSize: 16.5, height: 1.6),
            ),
            if ((a['alineas'] as List? ?? const []).isNotEmpty)
              for (final al in (a['alineas'] as List).map((e) => e.toString()))
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    al,
                    textAlign: TextAlign.justify,
                    style: TextStyle(color: text, fontSize: 16.5, height: 1.6),
                  ),
                ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}