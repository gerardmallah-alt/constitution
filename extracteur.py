import pdfplumber
import json
import re

def extraire_constitution_formattee(pdf_path, json_output):
    titres = []
    current_titre = None
    current_article = None
    
    # Regex améliorées
    # Détecte TITRE I, TITRE 1, PREAMBULE, mais ignore les lignes du sommaire avec des points
    regex_titre = re.compile(r"^\s*(TITRE\s+[IVXLC0-9]+|PREAMBULE|PRÉAMBULE)(?!.*\.\.\.)", re.IGNORECASE)
    regex_article = re.compile(r"^\s*(ARTICLE|Art\.?)\s+([0-9]+|1er)", re.IGNORECASE)
    # Détecte les tirets (courts, longs) et les puces
    regex_liste = re.compile(r"^[\s•\-\—\*]+") 

    print("🚀 Extraction du PDF en cours...")

    with pdfplumber.open(pdf_path) as pdf:
        for page in pdf.pages:
            text = page.extract_text()
            if not text: continue
            
            for line in text.split('\n'):
                clean_line = line.strip()
                
                # 1. Nettoyage strict : ignorer sommaire, numéros de page et lignes vides
                if not clean_line or "...." in clean_line or clean_line.isnumeric():
                    continue

                # 2. Détection des Titres
                if regex_titre.match(clean_line):
                    # Si on détecte un titre déjà existant (doublon PDF), on l'ignore
                    if any(t['titre'] == clean_line for t in titres):
                        continue
                        
                    current_titre = {"titre": clean_line, "articles": []}
                    titres.append(current_titre)
                    current_article = None
                    continue

                # 3. Détection des Articles
                match_art = regex_article.match(clean_line)
                if match_art:
                    current_article = {
                        "numero": match_art.group(2),
                        "contenu_principal": clean_line,
                        "alineas": []
                    }
                    if current_titre:
                        current_titre["articles"].append(current_article)
                    else:
                        # Cas où un article arrive avant le premier titre (rare)
                        current_titre = {"titre": "INTRODUCTION", "articles": [current_article]}
                        titres.append(current_titre)
                    continue

                # 4. Remplissage des articles et alinéas
                if current_article:
                    # Si la ligne commence par un tiret ou une puce
                    if regex_liste.match(clean_line):
                        alinéa_propre = regex_liste.sub("", clean_line).strip()
                        current_article["alineas"].append(alinéa_propre)
                    else:
                        # Sinon on ajoute au texte principal
                        current_article["contenu_principal"] += " " + clean_line

    # 5. Post-traitement : Nettoyage final des contenus
    for t in titres:
        for a in t['articles']:
            # Nettoie les doubles espaces créés par la concaténation
            a['contenu_principal'] = re.sub(r'\s+', ' ', a['contenu_principal']).strip()
            # Nettoie les alinéas
            a['alineas'] = [re.sub(r'\s+', ' ', al).strip() for al in a['alineas'] if al.strip()]

    # Sauvegarde avec encodage UTF-8 propre
    with open(json_output, 'w', encoding='utf-8') as f:
        json.dump(titres, f, ensure_ascii=False, indent=4)
    
    print(f"✅ Succès ! {len(titres)} titres et tous leurs articles ont été extraits dans {json_output}")

# Lancer l'extraction
extraire_constitution_formattee("constitution.pdf", "assets/constitution_tchad.json")