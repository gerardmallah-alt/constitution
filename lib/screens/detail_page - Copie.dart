class DetailPage extends StatelessWidget {
  final String titre;
  final List articles;
  const DetailPage({super.key, required this.titre, required this.articles});

  bool get isPreambule =>
      titre.toUpperCase().trim() == "PREAMBULE";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contenu"),
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // 🔹 Bouton retour au sommaire (en haut, compact)
          Container(
            width: double.infinity,
            color: Colors.grey.shade100,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text("Retour au sommaire"),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF003366),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ),
          ),

          // 🔹 Titre de section (PREAMBULE / TITRE I / TITRE II…)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            color: Colors.grey.shade200,
            child: Text(
              titre,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF003366),
              ),
            ),
          ),

          // 🔹 Contenu
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: articles.map((art) {
                  final String numero =
                      (art['numero'] ?? '').toString();
                  final String contenu =
                      (art['contenu_principal'] ?? '').toString();
                  final List alineas =
                      (art['alineas'] ?? []) as List;

                  // 🟦 CAS DU PRÉAMBULE
                  if (isPreambule) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Text(
                        contenu,
                        textAlign: TextAlign.justify,
                        style: const TextStyle(
                          fontSize: 15.5,
                          height: 1.6,
                          fontStyle: FontStyle.italic,
                          color: Colors.black87,
                        ),
                      ),
                    );
                  }

                  // 🟥 CAS DES ARTICLES
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Titre Article (compact)
                        Text(
                          "Article $numero",
                          style: const TextStyle(
                            color: Color(0xFFC60C30),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 6),

                        // Contenu principal (justifié)
                        Text(
                          contenu,
                          textAlign: TextAlign.justify,
                          style: const TextStyle(
                            fontSize: 15.5,
                            height: 1.6,
                            color: Colors.black87,
                          ),
                        ),

                        // Alinéas éventuels
                        if (alineas.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          ...alineas.map(
                            (a) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                "• ${a.toString()}",
                                textAlign: TextAlign.justify,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.6,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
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


  bool get isPreambule => widget.titre.toUpperCase().trim() == "PREAMBULE";

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool _match(String s) {
    if (_query.trim().isEmpty) return true;
    return s.toLowerCase().contains(_query.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.articles.where((art) {
      final contenu = (art['contenu_principal'] ?? '').toString();
      final num = (art['numero'] ?? '').toString();
      if (_match(contenu) || _match(num)) return true;

      final alineas = (art['alineas'] ?? []) as List;
      return alineas.any((a) => _match(a.toString()));
    }).toList();

    return Column(
      children: [
        // Bouton retour + barre de recherche compacte
        Container(
          width: double.infinity,
          color: Colors.grey.shade100,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text("Retour au sommaire"),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF003366),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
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
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ],
          ),
        ),

        // Titre de section
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          color: Colors.grey.shade200,
          child: Text(
            widget.titre,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF003366),
            ),
          ),
        ),

        // Contenu
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: filtered.isEmpty
                  ? [
                      const Padding(
                        padding: EdgeInsets.only(top: 30),
                        child: Center(
                          child: Text(
                            "Aucun résultat.",
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                      )
                    ]
                  : filtered.map((art) {
                      final String numero = (art['numero'] ?? '').toString();
                      final String contenu =
                          (art['contenu_principal'] ?? '').toString();
                      final List alineas = (art['alineas'] ?? []) as List;

                      if (isPreambule) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Text(
                            contenu,
                            textAlign: TextAlign.justify,
                            style: const TextStyle(
                              fontSize: 15.5,
                              height: 1.6,
                              fontStyle: FontStyle.italic,
                              color: Colors.black87,
                            ),
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Article $numero",
                              style: const TextStyle(
                                color: Color(0xFFC60C30),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              contenu,
                              textAlign: TextAlign.justify,
                              style: const TextStyle(
                                fontSize: 15.5,
                                height: 1.6,
                                color: Colors.black87,
                              ),
                            ),
                            if (alineas.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              ...alineas.map(
                                (a) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Text(
                                    "• ${a.toString()}",
                                    textAlign: TextAlign.justify,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      height: 1.6,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
