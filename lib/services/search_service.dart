import '../models/constitution_models.dart';

class SearchService {
  // Supprime les accents et met en minuscule
  static String normalize(String text) {
    return text.toLowerCase()
        .replaceAll(RegExp(r'[àáâãäå]'), 'a')
        .replaceAll(RegExp(r'[èéêë]'), 'e')
        .replaceAll(RegExp(r'[ìíîï]'), 'i')
        .replaceAll(RegExp(r'[òóôõö]'), 'o')
        .replaceAll(RegExp(r'[ùúûü]'), 'u')
        .replaceAll(RegExp(r'[ç]'), 'c');
  }

  static List<SearchResult> performSearch(List<Section> sections, String query) {
    if (query.isEmpty || query.length < 2) return [];
    
    final normalizedQuery = normalize(query);
    final results = <SearchResult>[];

    for (var section in sections) {
      for (var article in section.articles) {
        final contentToSearch = normalize("${article.numero} ${article.contenuPrincipal} ${article.alineas.join(' ')}");
        
        if (contentToSearch.contains(normalizedQuery)) {
          results.add(SearchResult(
            section: section,
            article: article,
          ));
        }
      }
    }
    return results;
  }
}

class SearchResult {
  final Section section;
  final Article article;
  SearchResult({required this.section, required this.article});
}