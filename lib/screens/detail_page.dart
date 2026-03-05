import 'dart:math';
import 'package:flutter/material.dart';

class DetailPage extends StatefulWidget {
  /// Une section: { "titre": "...", "articles": [ ... ] }
  final Map<String, dynamic> section;

  /// Option: numéro d’article à ouvrir directement (ex: "1", "65", "Unique")
  final String? initialArticleNumero;

  const DetailPage({
    super.key,
    required this.section,
    this.initialArticleNumero,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final ValueNotifier<bool> _dark = ValueNotifier<bool>(false);

  // Index: numero -> position dans la liste filtrée (recalculé)
  Map<String, int> _numeroToIndex = {};

  // ----------------------------
  // Helpers: recherche sans accents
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

  String _cleanArticleText(String numero, String contenu) {
    // Dans ton JSON, contenu_principal contient parfois déjà "Article X : ..."
    final patterns = <RegExp>[
      RegExp(r'^Article\s+' + RegExp.escape(numero) + r'\s*:\s*', caseSensitive: false),
      // Cas "Article 1er :" même si numero="1"
      if (numero == "1") RegExp(r'^Article\s+1er\s*:\s*', caseSensitive: false),
    ];
    var out = contenu.trim();
    for (final p in patterns) {
      out = out.replaceFirst(p, '').trim();
    }
    return out;
  }

  List<Map<String, dynamic>> get _articles {
    final raw = (widget.section['articles'] as List? ?? const []);
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  List<Map<String, dynamic>> _filtered(List<Map<String, dynamic>> list) {
    final q = _fold(_searchCtrl.text.trim());
    if (q.isEmpty) return list;

    return list.where((a) {
      final numero = (a['numero'] ?? '').toString();
      final contenu = (a['contenu_principal'] ?? '').toString();
      final alineas = (a['alineas'] as List? ?? const []).map((e) => e.toString()).join(' ');
      return _fold('$numero $contenu $alineas').contains(q);
    }).toList();
  }

  void _rebuildIndex(List<Map<String, dynamic>> visible) {
    final map = <String, int>{};
    for (var i = 0; i < visible.length; i++) {
      map[(visible[i]['numero'] ?? '').toString()] = i;
    }
    _numeroToIndex = map;
  }

  /// Appelable pour défiler vers un article
  void scrollToArticle(String numero) {
    final idx = _numeroToIndex[numero];
    if (idx == null) return;

    // Estimation hauteur: on scroll approx (le layout final peut varier)
    // On préfère un "ensureVisible" avec GlobalKey en prod, mais ici on reste simple/performant.
    final offset = max(0.0, idx * 170.0);
    _scrollCtrl.animateTo(
      offset,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void initState() {
    super.initState();

    // Auto-scroll après premier rendu si initialArticleNumero fourni
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final numero = widget.initialArticleNumero;
      if (numero != null && numero.trim().isNotEmpty) {
        final visible = _filtered(_articles);
        _rebuildIndex(visible);
        scrollToArticle(numero.trim());
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    _dark.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sectionTitle = (widget.section['titre'] ?? '').toString();

    return ValueListenableBuilder<bool>(
      valueListenable: _dark,
      builder: (context, isDark, _) {
        final bg = isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F0);
        final appBarBg = isDark ? const Color(0xFF121212) : Colors.white;
        final text = isDark ? Colors.white.withOpacity(0.92) : Colors.black87;
        final hint = isDark ? Colors.white54 : Colors.black54;
        final searchBg = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF0F0F0);
        final border = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE0E0E0);

        final visible = _filtered(_articles);
        _rebuildIndex(visible);

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: appBarBg,
            foregroundColor: text,
            title: const Text("Contenu", style: TextStyle(fontWeight: FontWeight.w700)),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                tooltip: "Mode sombre",
                icon: Icon(isDark ? Icons.dark_mode : Icons.dark_mode_outlined),
                onPressed: () => _dark.value = !_dark.value,
              ),
            ],
          ),
          body: CustomScrollView(
            controller: _scrollCtrl,
            slivers: [
              // Sticky header (recherche + titre)
              SliverPersistentHeader(
                pinned: true,
                delegate: _StickyHeader(
                  minHeight: 120,
                  maxHeight: 120,
                  child: Container(
                    color: bg,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: searchBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: border),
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
                        const SizedBox(height: 12),
                        Text(
                          sectionTitle.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: text,
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Liste performante
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final a = visible[index];
                    final numero = (a['numero'] ?? '').toString();
                    final contenuRaw = (a['contenu_principal'] ?? '').toString();
                    final contenu = _cleanArticleText(numero, contenuRaw);
                    final alineas = (a['alineas'] as List? ?? const []).map((e) => e.toString()).toList();

                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Article $numero",
                            style: const TextStyle(
                              color: Color(0xFFD32F2F),
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            contenu,
                            textAlign: TextAlign.justify,
                            style: TextStyle(
                              color: text,
                              fontSize: 16.5,
                              height: 1.6,
                            ),
                          ),
                          if (alineas.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            ...alineas.map((al) => Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    al,
                                    textAlign: TextAlign.justify,
                                    style: TextStyle(
                                      color: text,
                                      fontSize: 16.5,
                                      height: 1.6,
                                    ),
                                  ),
                                )),
                          ],
                          const SizedBox(height: 6),
                        ],
                      ),
                    );
                  },
                  childCount: visible.length,
                ),
              ),
            ],
          ),
          floatingActionButton: visible.isEmpty
              ? null
              : FloatingActionButton.small(
                  onPressed: () => _scrollCtrl.animateTo(
                    0,
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOut,
                  ),
                  child: const Icon(Icons.arrow_upward),
                ),
        );
      },
    );
  }
}

// --------------------------------------------------
// Sticky header delegate
// --------------------------------------------------
class _StickyHeader extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _StickyHeader({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _StickyHeader oldDelegate) {
    return minHeight != oldDelegate.minHeight ||
        maxHeight != oldDelegate.maxHeight ||
        child != oldDelegate.child;
  }
}