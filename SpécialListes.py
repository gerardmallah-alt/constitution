import pdfplumber
import json
import re

def extraire_propre(pdf_path, json_output):
    titres = []
    current_titre = None
    current_article = None

    regex_titre = re.compile(r"^\s*(TITRE\s+[IVXLC0-9]+|PREAMBULE|PRÉAMBULE)", re.IGNORECASE)
    regex_article = re.compile(r"^\s*(ARTICLE|Art\.?)\s+([0-9]+|1er)", re.IGNORECASE)

    with pdfplumber.open(pdf_path) as pdf:
        for page in pdf.pages:
            text = page.extract_text()
            if not text: continue
            
            for line in text.split('\n'):
                clean_line = line.strip()
                if "...." in clean_line or clean_line.isnumeric(): continue

                if regex_titre.match(clean_line):
                    current_titre = {"titre": clean_line, "articles": []}
                    titres.append(current_titre)
                    current_article = None
                    continue

                match_art = regex_article.match(clean_line)
                if match_art:
                    current_article = {
                        "numero": match_art.group(2),
                        "contenu_principal": clean_line,
                        "alineas": [] # On va stocker les tirets ici
                    }
                    if current_titre: current_titre["articles"].append(current_article)
                    continue

                if current_article:
                    # SI LA LIGNE COMMENCE PAR UN TIRET
                    if clean_line.startswith('-'):
                        current_article["alineas"].append(clean_line.replace('-', '').strip())
                    else:
                        # Sinon on l'ajoute au texte principal
                        current_article["contenu_principal"] += " " + clean_line

    # NETTOYAGE FINAL : Si un article a des alinéas dans son "contenu_principal"
    # on essaie de les séparer proprement.
    for t in titres:
        for a in t['articles']:
            if " : -" in a['contenu_principal']:
                parties = a['contenu_principal'].split(" ; -")
                # La première partie reste le début de l'article
                a['contenu_principal'] = parties[0].split(" : -")[0] + " :"
                # Le reste devient des alinéas
                premiere_liste = parties[0].split(" : -")[1]
                a['alineas'].insert(0, premiere_liste)
                for p in parties[1:]:
                    a['alineas'].append(p.strip())

    with open(json_output, 'w', encoding='utf-8') as f:
        json.dump(titres, f, ensure_ascii=False, indent=4)