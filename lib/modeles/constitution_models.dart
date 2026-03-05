class Section {
  final String titre;
  final List<Article> articles;
  Section({required this.titre, required this.articles});
}

class Article {
  final String numero;
  final String contenuPrincipal;
  final List<String> alineas;
  Article({required this.numero, required this.contenuPrincipal, required this.alineas});
}