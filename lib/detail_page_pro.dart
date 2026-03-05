import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// =======================
/// Modèles (dans 1 seul fichier pour garder le projet à 2 fichiers)
/// =======================
class ConstitutionArticle {
  final String numero;
  final String contenuPrincipal;
  final List<String> alineas;

  const ConstitutionArticle({
    required this.numero,
    required this.contenuPrincipal,
    required this.alineas,
  });

  factory ConstitutionArticle.fromJson(Map<String, dynamic> json) {
    return ConstitutionArticle(
      numero: (json['numero'] ?? '').toString(),
      contenuPrincipal: (json['contenu_principal'] ?? '').toString(),
      alineas: (json['alineas'] as List? ?? const []).map((e) => e.toString()).toList(),
    );
  }

  String fullText() => ([contenuPrincipal, ...alineas]).join(' ');
}

class ConstitutionSection {
  final String titre;
  final List<ConstitutionArticle> articles;

  const ConstitutionSection({required this.titre, required this.articles});

  factory ConstitutionSection.fromJson(Map<String, dynamic> json) {
    final arts = (json['articles'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => ConstitutionArticle.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return ConstitutionSection(
      titre: (json['titre'] ?? '').toString(),
      articles: arts,
    );
  }
}

/// =======================
/// Page Détail (pro)
/// =======================
class DetailPage extends StatefulWidget {
  final String titre;
  final List<ConstitutionArticle> articles;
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
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  static const String _kZoomKey = "zoom_scale";
  final TextEditingController _ctrl = TextEditingController();
  String _query = "";
  double _fontScale = 1.0;

  bool get _isPreambule => widget.titre.toUpperCase().trim() == "PREAMBULE";

  @override
  void initState() {
    super.initState();
    _loadZoom();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _loadZoom() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _fontScale = prefs.getDouble(_kZoomKey) ?? 1.0);
  }

  Future<void> _saveZoom() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kZoomKey, _fontScale);
  }

  void _zoomIn() {
    setState(() => _fontScale = (_fontScale + 0.08).clamp(0.85, 1.55));
    _saveZoom();
  }

  void _zoomOut() {
    setState(() => _fontScale = (_fontScale - 0.08).clamp(0.85, 1.55));
    _saveZoom();
  }

  void _zoomReset() {
    setState(() => _fontScale = 1.0);
    _saveZoom();
  }

  bool _match(String s) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return s.toLowerCase().contains(q);
  }

  List<ConstitutionArticle> _filteredArticles() {
    return widget.articles.where((art) {
      if (_match(art.numero)) return true;
      if (_match(art.contenuPrincipal)) return true;
      return art.alineas.any(_match);
    }).toList();
  }

  // Highlight simple et stable
  Widget _highlight(String text, TextStyle style) {
    final q = _query.trim();
    if (q.isEmpty) {
      return Text(text, textAlign: TextAlign.justify, style: style);
    }

    final lower = text.toLowerCase();
    final qLower = q.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final idx = lower.indexOf(qLower, start);
      if (idx < 0) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: text.substring(start, idx)));
      }
      spans.add(TextSpan(
        text: text.substring(idx, idx + q.length),
        style: style.copyWith(
          fontWeight: FontWeight.w800,
          backgroundColor: Colors.yellow.withOpacity(0.45),
        ),
      ));
      start = idx + q.length;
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

  Future<pw.Font> _safeLoadPdfFont(String assetPath, {pw.Font? fallback}) async {
    try {
      final data = await rootBundle.load(assetPath);
      return pw.Font.ttf(data);
    } catch (_) {
      return fallback ?? pw.Font.helvetica();
    }
  }

  Future<Uint8List> _buildPdfBytes(List<ConstitutionArticle> filtered) async {
    final regular = await _safeLoadPdfFont('assets/fonts/Roboto-Regular.ttf');
    final bold = await _safeLoadPdfFont('assets/fonts/Roboto-Bold.ttf', fallback: pw.Font.helveticaBold());

    final baseStyle = pw.TextStyle(font: regular, fontSize: 12);
    final titleStyle = pw.TextStyle(font: bold, fontSize: 18);
    final articleStyle = pw.TextStyle(font: bold, fontSize: 13);

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.symmetric(horizontal: 28, vertical: 28),
        build: (_) {
          final widgets = <pw.Widget>[];

          widgets.add(pw.Text(_normalizeForPdf(widget.titre), style: titleStyle));
          widgets.add(pw.SizedBox(height: 12));

          if (_isPreambule && filtered.isNotEmpty) {
            final art = filtered.first;
            widgets.add(pw.Text(_normalizeForPdf(art.contenuPrincipal), style: baseStyle));
            widgets.add(pw.SizedBox(height: 8));
            for (final a in art.alineas) {
              widgets.add(pw.Text(_normalizeForPdf(a), style: baseStyle));
              widgets.add(pw.SizedBox(height: 6));
            }
            return widgets;
          }

          for (final art in filtered) {
            widgets.add(pw.Text("Article ${_normalizeForPdf(art.numero)}", style: articleStyle));
            widgets.add(pw.SizedBox(height: 4));
            widgets.add(pw.Text(_normalizeForPdf(art.contenuPrincipal), style: baseStyle));

            if (art.alineas.isNotEmpty) {
              widgets.add(pw.SizedBox(height: 6));
              for (final a in art.alineas) {
                widgets.add(pw.Bullet(text: _normalizeForPdf(a), style: baseStyle));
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
    final filtered = _filteredArticles();
    final bytes = await _buildPdfBytes(filtered);
    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: "ConstitutionTchad_${_normalizeForPdf(widget.titre)}.pdf",
    );
  }

  Future<void> _sharePdf() async {
    final filtered = _filteredArticles();
    final bytes = await _buildPdfBytes(filtered);
    await Printing.sharePdf(
      bytes: bytes,
      filename: "ConstitutionTchad_${_normalizeForPdf(widget.titre)}.pdf",
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filteredArticles();

    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    );

    final baseTextStyle = theme.textTheme.bodyLarge?.copyWith(
          fontSize: 15.5 * _fontScale,
          height: 1.65,
        ) ??
        TextStyle(fontSize: 15.5 * _fontScale, height: 1.65);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Contenu"),
        actions: [
          IconButton(
            tooltip: widget.isDark ? "Mode jour" : "Mode nuit",
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          PopupMenuButton<String>(
            tooltip: "Options",
            onSelected: (v) {
              switch (v) {
                case "zoom_in":
                  _zoomIn();
                  break;
                case "zoom_out":
                  _zoomOut();
                  break;
                case "zoom_reset":
                  _zoomReset();
                  break;
                case "pdf":
                  _previewPdf();
                  break;
                case "share":
                  _sharePdf();
                  break;
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: "zoom_in", child: Text("Agrandir le texte")),
              PopupMenuItem(value: "zoom_out", child: Text("Réduire le texte")),
              PopupMenuItem(value: "zoom_reset", child: Text("Réinitialiser le zoom")),
              PopupMenuDivider(),
              PopupMenuItem(value: "pdf", child: Text("Exporter en PDF")),
              PopupMenuItem(value: "share", child: Text("Partager le PDF")),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche + résumé
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: Column(
              children: [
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
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.titre,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Chip(
                      label: Text(
                        "${filtered.length}/${widget.articles.length}",
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 0),

          // Contenu
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text("Aucun résultat."))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                    itemCount: _isPreambule ? 1 : filtered.length,
                    itemBuilder: (context, i) {
                      final art = _isPreambule ? filtered.first : filtered[i];

                      if (_isPreambule) {
                        return Card(
                          elevation: 0,
                          color: theme.colorScheme.surface,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: _highlight(
                              art.contenuPrincipal,
                              baseTextStyle.copyWith(fontStyle: FontStyle.italic),
                            ),
                          ),
                        );
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 0,
                        color: theme.colorScheme.surface,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Article ${art.numero}",
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _highlight(art.contenuPrincipal, baseTextStyle),
                              if (art.alineas.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                ...art.alineas.map(
                                  (a) => Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(top: 7),
                                          child: Icon(Icons.circle, size: 6, color: theme.colorScheme.primary),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(child: _highlight(a, baseTextStyle)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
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