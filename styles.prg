&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : styles, formats, étiquettes et modèles.
&&
&& Un modèle regroupe des formats, des étiquettes et des balises personnalisées. Un format
&& définit la page (papier, orientation, marges, en-tête, pied, fond) et la typographie de
&& chaque balise Markdown (body, title, h1…h6, p, quote, li, task, codeblock, code, strong,
&& em, strike, link, wikilink, table, th, td, hr, image, header, footer) et des balises
&& personnalisées. Les propriétés sont les clés des instructions { … } :
&&   font size bold italic underline strike upper color bg align before after indent line
&&   border frame prefix break   (alias français : police taille gras italique…)
&&
&& Modèle  : {nom, integre, formatdefaut, formats = {format…}, etiquettes = {{nom, couleur,
&&            format}…}, balises = {{nom, enligne, props}…}}
&& Format  : {nom, page = props, tags = {[balise] = props}}
&& props   : table de clés normalisées (en minuscules, par crochets) -> texte.
&& Style   : {font, size, bold, italic, underline, strike, upper, color, bg, align, before,
&&            after, indent, line, border, frame, prefix, brk}

fonction BALISES_STD()
retourner {"body", "title", "h1", "h2", "h3", "h4", "h5", "h6", "p", "quote", "li", "task", "codeblock", "code", ;
           "strong", "em", "strike", "link", "wikilink", "table", "th", "td", "hr", "image", "header", "footer"}

fonction CLES_STYLE()
retourner {"font", "size", "bold", "italic", "underline", "strike", "upper", "color", "bg", "align", "before", ;
           "after", "indent", "line", "border", "frame", "prefix", "break"}

fonction CLES_PAGE()
retourner {"paper", "orientation", "margin-top", "margin-bottom", "margin-left", "margin-right", "header", "footer", "background"}

fonction PAPIERS()
retourner {"A4", "A5", "A3", "Letter", "Legal"}

fonction NORMCLE(k)
  locale c = minuscule(rogner(k))
  faire cas
  cas c = "police" ou c = "font-family" ou c = "famille"
    retourner "font"
  cas c = "taille" ou c = "font-size" ou c = "corps"
    retourner "size"
  cas c = "gras"
    retourner "bold"
  cas c = "italique"
    retourner "italic"
  cas c = "souligne" ou c = "souligné"
    retourner "underline"
  cas c = "barre" ou c = "barré"
    retourner "strike"
  cas c = "majuscules" ou c = "uppercase" ou c = "caps"
    retourner "upper"
  cas c = "couleur" ou c = "colour"
    retourner "color"
  cas c = "fond" ou c = "background-color"
    retourner "bg"
  cas c = "alignement" ou c = "text-align"
    retourner "align"
  cas c = "avant" ou c = "space-before"
    retourner "before"
  cas c = "apres" ou c = "après" ou c = "space-after"
    retourner "after"
  cas c = "retrait"
    retourner "indent"
  cas c = "interligne" ou c = "line-height"
    retourner "line"
  cas c = "bordure" ou c = "border-color"
    retourner "border"
  cas c = "cadre" ou c = "border-mode"
    retourner "frame"
  cas c = "prefixe" ou c = "préfixe"
    retourner "prefix"
  cas c = "saut" ou c = "page-break" ou c = "page-break-before"
    retourner "break"
  fincas
retourner c

fonction NORMALIGN(v)
  locale x = minuscule(rogner(v))
  faire cas
  cas x = "centre" ou x = "center" ou x = "centré" ou x = "c"
    retourner "center"
  cas x = "droite" ou x = "right" ou x = "r"
    retourner "right"
  cas x = "justifie" ou x = "justifié" ou x = "justify" ou x = "j"
    retourner "justify"
  fincas
retourner "left"

fonction VRAI_TEXTE(v)
  locale x = minuscule(rogner(chaine(v)))
retourner x = "true" ou x = "1" ou x = "oui" ou x = "yes" ou x = "on" ou x = "vrai" ou x = "x"

fonction COULEURS_NOMMEES()
  globale cache_couleurs
  si cache_couleurs = nul
    cache_couleurs = {}
    pour chaque p dans {{"rouge", "#d13438"}, {"red", "#d13438"}, {"bleu", "#1f5fbf"}, {"blue", "#1f5fbf"}, ;
                        {"vert", "#2e7d32"}, {"green", "#2e7d32"}, {"noir", "#000000"}, {"black", "#000000"}, ;
                        {"blanc", "#ffffff"}, {"white", "#ffffff"}, {"gris", "#777777"}, {"gray", "#777777"}, ;
                        {"grey", "#777777"}, {"orange", "#e3740f"}, {"jaune", "#f2c200"}, {"yellow", "#f2c200"}, ;
                        {"violet", "#7b3fa0"}, {"purple", "#7b3fa0"}, {"rose", "#d63384"}, {"pink", "#d63384"}, ;
                        {"marine", "#1f3a5f"}, {"navy", "#1f3a5f"}, {"or", "#c9a227"}, {"gold", "#c9a227"}, ;
                        {"brun", "#7a4b2a"}, {"brown", "#7a4b2a"}, {"aucun", ""}, {"none", ""}, {"transparent", ""}}
      cache_couleurs[p[1]] = p[2]
    suivant
  finsi
retourner cache_couleurs

fonction NORMCOULEUR(v)
  locale x = minuscule(rogner(chaine(v)))
  locale nommees = COULEURS_NOMMEES()
  si aclef(nommees, x)
    retourner nommees[x]
  finsi
  si commencepar(x, "#")
    si #x = 4
      locale r = souschaine(x, 2, 1)
      locale g = souschaine(x, 3, 1)
      locale b = souschaine(x, 4, 1)
      retourner "#" + r + r + g + g + b + b
    finsi
    retourner x
  finsi
  si #x = 6 et EST_HEXA(x)
    retourner "#" + x
  finsi
retourner x

fonction EST_HEXA(s)
  pour i = 1 a #s
    si position(souschaine(s, i, 1), "0123456789abcdef") = 0
      retourner faux
    finsi
  suivant
retourner vrai

fonction STYLE_DEFAUT()
retourner {font = "Serif", size = 11, bold = faux, italic = faux, underline = faux, strike = faux, upper = faux, ;
           color = "#222222", bg = "", align = "left", before = 0, after = 0, indent = 0, line = 1.4, ;
           border = "", frame = "", prefix = "", brk = faux}

procedure APPLIQUER_PROP(st, cle, val)
  locale k = NORMCLE(cle)
  locale v = rogner(chaine(val))
  faire cas
  cas k = "font"
    st.font = v
  cas k = "size"
    si finitpar(v, "%")
      st.size = st.size * NOMBRE_OU(gauche(v, #v - 1), 100) / 100
    sinonsi (commencepar(v, "+") ou commencepar(v, "-")) et #v > 1
      st.size = max(4, st.size + NOMBRE_OU(v, 0))
    sinon
      st.size = max(4, NOMBRE_OU(v, st.size))
    finsi
  cas k = "bold"
    st.bold = VRAI_TEXTE(v)
  cas k = "italic"
    st.italic = VRAI_TEXTE(v)
  cas k = "underline"
    st.underline = VRAI_TEXTE(v)
  cas k = "strike"
    st.strike = VRAI_TEXTE(v)
  cas k = "upper"
    st.upper = VRAI_TEXTE(v)
  cas k = "color"
    st.color = NORMCOULEUR(v)
  cas k = "bg"
    st.bg = NORMCOULEUR(v)
  cas k = "align"
    st.align = NORMALIGN(v)
  cas k = "before"
    st.before = NOMBRE_OU(v, st.before)
  cas k = "after"
    st.after = NOMBRE_OU(v, st.after)
  cas k = "indent"
    st.indent = NOMBRE_OU(v, st.indent)
  cas k = "line"
    st.line = NOMBRE_OU(v, st.line)
  cas k = "border"
    locale c = NORMCOULEUR(v)
    st.border = c
    si st.frame = "" et c <> ""
      st.frame = "left"
    finsi
  cas k = "frame"
    locale f = minuscule(v)
    faire cas
    cas f = "gauche" ou f = "left"
      st.frame = "left"
    cas f = "boite" ou f = "boîte" ou f = "box" ou f = "cadre" ou f = "all"
      st.frame = "box"
    cas f = "dessous" ou f = "bottom" ou f = "souligne"
      st.frame = "bottom"
    cas f = "dessus" ou f = "top"
      st.frame = "top"
    autrement
      st.frame = ""
    fincas
  cas k = "prefix"
    st.prefix = chaine(val)
  cas k = "break"
    st.brk = VRAI_TEXTE(v)
  fincas
retourner

&& props : table clé -> valeur (format, balise).
procedure APPLIQUER_PROPS(st, pr)
  si pr = nul
    retourner
  finsi
  pour chaque k, v dans pr
    APPLIQUER_PROP(st, k, v)
  suivant
retourner

&& paires : liste de {clé, valeur} (instructions { … }).
procedure APPLIQUER_PAIRES(st, paires)
  pour chaque p dans paires
    APPLIQUER_PROP(st, p[1], p[2])
  suivant
retourner

fonction STYLE_EGAL(x, y)
retourner x.font = y.font et x.size = y.size et x.bold = y.bold et x.italic = y.italic et x.underline = y.underline et ;
          x.strike = y.strike et x.upper = y.upper et x.color = y.color et x.bg = y.bg

&& Table de propriétés à partir de paires (clés normalisées).
fonction PROPS(paires)
  locale p = {}
  pour chaque x dans paires
    p[NORMCLE(x[1])] = x[2]
  suivant
retourner p

&&
&& Modèles
&&

fonction TROUVER_FORMAT(t, nom)
  pour i = 1 a #t.formats
    si EGAL_I(t.formats[i].nom, nom)
      retourner i
    finsi
  suivant
retourner 0

fonction TROUVER_ETIQUETTE(t, nom)
  pour i = 1 a #t.etiquettes
    si EGAL_I(t.etiquettes[i].nom, nom)
      retourner i
    finsi
  suivant
retourner 0

fonction TROUVER_BALISE(t, nom)
  pour i = 1 a #t.balises
    si EGAL_I(t.balises[i].nom, nom)
      retourner i
    finsi
  suivant
retourner 0

fonction NOMS_FORMATS(t)
  locale r = {}
  pour chaque f dans t.formats
    inserer(r, f.nom)
  suivant
retourner r

fonction TOUTES_BALISES(t)
  locale r = BALISES_STD()
  pour chaque b dans t.balises
    inserer(r, b.nom)
  suivant
retourner r

fonction PROPS_BALISE(f, balise)
  si f = nul ou f.tags = nul
    retourner nul
  finsi
retourner f.tags[balise]

&& Style d'une balise : base -> format par défaut (body, balise) -> format (body, balise)
&& -> balises du modèle -> propriétés écrites dans la note.
fonction RESOUDRE_STYLE(t, nomformat, balise, attrs, st0, enligne)
  locale st = copier(st0)
  locale di = TROUVER_FORMAT(t, t.formatdefaut)
  locale fi = TROUVER_FORMAT(t, nomformat)
  locale fd = sisinon(di > 0, t.formats[di], nul)
  locale ff = sisinon(fi > 0 et fi <> di, t.formats[fi], nul)
  si non enligne
    APPLIQUER_PROPS(st, PROPS_BALISE(fd, "body"))
    APPLIQUER_PROPS(st, PROPS_BALISE(ff, "body"))
  finsi
  si balise <> "" et balise <> "body"
    APPLIQUER_PROPS(st, PROPS_BALISE(fd, balise))
    APPLIQUER_PROPS(st, PROPS_BALISE(ff, balise))
  finsi
  si attrs <> nul
    pour chaque c dans attrs.classes
      locale ci = TROUVER_BALISE(t, c)
      si ci > 0
        APPLIQUER_PROPS(st, t.balises[ci].props)
      finsi
      APPLIQUER_PROPS(st, PROPS_BALISE(fd, c))
      APPLIQUER_PROPS(st, PROPS_BALISE(ff, c))
    suivant
    APPLIQUER_PAIRES(st, attrs.props)
  finsi
retourner st

fonction TAILLE_PAPIER(papier)
  locale p = minuscule(papier)
  faire cas
  cas p = "a5"
    retourner {148, 210}
  cas p = "a3"
    retourner {297, 420}
  cas p = "letter" ou p = "lettre"
    retourner {215.9, 279.4}
  cas p = "legal"
    retourner {215.9, 355.6}
  fincas
retourner {210, 297}

&& Mise en page d'un format (en mm) : {papier, paysage, largeur, hauteur, haut, bas, gauche,
&& droite, entete, pied, fond, stentete, stpied}.
fonction RESOUDRE_PAGE(t, nomformat)
  locale p = {}
  locale di = TROUVER_FORMAT(t, t.formatdefaut)
  locale fi = TROUVER_FORMAT(t, nomformat)
  si di > 0
    pour chaque k, v dans t.formats[di].page
      p[k] = v
    suivant
  finsi
  si fi > 0 et fi <> di
    pour chaque k, v dans t.formats[fi].page
      p[k] = v
    suivant
  finsi
  locale r = {}
  r.papier = sisinon(p["paper"] = nul ou p["paper"] = "", "A4", p["paper"])
  locale ori = minuscule(sisinon(p["orientation"] = nul, "portrait", p["orientation"]))
  r.paysage = ori = "landscape" ou ori = "paysage"
  locale dim = TAILLE_PAPIER(r.papier)
  r.largeur = sisinon(r.paysage, dim[2], dim[1])
  r.hauteur = sisinon(r.paysage, dim[1], dim[2])
  r.haut = NOMBRE_OU(p["margin-top"], 25)
  r.bas = NOMBRE_OU(p["margin-bottom"], 22)
  r.gauche = NOMBRE_OU(p["margin-left"], 25)
  r.droite = NOMBRE_OU(p["margin-right"], 22)
  r.entete = sisinon(p["header"] = nul, "", p["header"])
  r.pied = sisinon(p["footer"] = nul, "", p["footer"])
  r.fond = NORMCOULEUR(sisinon(p["background"] = nul, "", p["background"]))
  locale corps = RESOUDRE_STYLE(t, nomformat, "body", nul, STYLE_DEFAUT(), faux)
  r.stentete = RESOUDRE_STYLE(t, nomformat, "header", nul, corps, vrai)
  r.stpied = RESOUDRE_STYLE(t, nomformat, "footer", nul, corps, vrai)
retourner r

fonction MEME_PAGE(x, y)
retourner x.largeur = y.largeur et x.hauteur = y.hauteur et x.haut = y.haut et x.bas = y.bas et x.gauche = y.gauche et ;
          x.droite = y.droite et x.entete = y.entete et x.pied = y.pied et x.fond = y.fond

fonction REMPLIR_CHAMPS(s, nomprojet, titre, page, pages, ladate)
  locale r = s
  pour chaque p dans {{"{project}", nomprojet}, {"{projet}", nomprojet}, {"{title}", titre}, {"{titre}", titre}, ;
                      {"{page}", chaine(page)}, {"{pages}", chaine(pages)}, {"{date}", ladate}}
    r = remplacertexte(r, p[1], p[2])
  suivant
retourner r

&&
&& Modèle intégré « Classique » (serif élégant, marine et or) — en lecture seule
&&

fonction NOUVEAU_FORMAT(nom, page, tags)
  locale f = {nom = nom, page = PROPS(page), tags = {}}
  pour chaque x dans tags
    f.tags[x[1]] = PROPS(x[2])
  suivant
retourner f

fonction MODELE_INTEGRE()
  locale t = {nom = "Classique", integre = vrai, formatdefaut = "Standard", formats = {}, etiquettes = {}, balises = {}}
  inserer(t.formats, NOUVEAU_FORMAT("Standard", ;
    {{"paper", "A4"}, {"orientation", "portrait"}, {"margin-top", "25"}, {"margin-bottom", "22"}, {"margin-left", "25"}, ;
     {"margin-right", "22"}, {"header", "{project} — {title}"}, {"footer", "{page} / {pages}"}, {"background", ""}}, ;
    {{"body", {{"font", "Serif"}, {"size", "11"}, {"color", "#2b2b2b"}, {"line", "1.45"}, {"align", "justify"}, {"after", "6"}}}, ;
     {"title", {{"font", "Serif"}, {"size", "26"}, {"color", "#1f3a5f"}, {"after", "14"}, {"before", "6"}, {"frame", "bottom"}, ;
                {"border", "#c9a227"}, {"align", "left"}}}, ;
     {"h1", {{"font", "Sans"}, {"size", "19"}, {"bold", "true"}, {"color", "#1f3a5f"}, {"before", "16"}, {"after", "8"}, {"align", "left"}}}, ;
     {"h2", {{"font", "Sans"}, {"size", "15.5"}, {"bold", "true"}, {"color", "#2d5b88"}, {"before", "14"}, {"after", "6"}, {"align", "left"}}}, ;
     {"h3", {{"font", "Sans"}, {"size", "13"}, {"bold", "true"}, {"italic", "true"}, {"color", "#3b6ea5"}, {"before", "10"}, ;
             {"after", "4"}, {"align", "left"}}}, ;
     {"h4", {{"font", "Sans"}, {"size", "12"}, {"bold", "true"}, {"color", "#444444"}, {"align", "left"}}}, ;
     {"h5", {{"font", "Sans"}, {"size", "11"}, {"bold", "true"}, {"upper", "true"}, {"color", "#555555"}}}, ;
     {"h6", {{"font", "Sans"}, {"size", "10"}, {"italic", "true"}, {"color", "#666666"}}}, ;
     {"quote", {{"italic", "true"}, {"color", "#4a4a4a"}, {"bg", "#f7f4ec"}, {"border", "#c9a227"}, {"frame", "left"}, ;
                {"indent", "14"}, {"before", "4"}, {"after", "8"}}}, ;
     {"li", {{"indent", "16"}, {"after", "2"}, {"align", "left"}}}, ;
     {"task", {{"indent", "16"}, {"after", "2"}, {"align", "left"}}}, ;
     {"codeblock", {{"font", "Mono"}, {"size", "9.5"}, {"color", "#2b2b2b"}, {"bg", "#f4f5f7"}, {"frame", "box"}, ;
                    {"border", "#dde1e6"}, {"align", "left"}, {"line", "1.3"}, {"before", "4"}, {"after", "8"}}}, ;
     {"code", {{"font", "Mono"}, {"size", "-1"}, {"color", "#a33a3a"}, {"bg", "#f4f5f7"}}}, ;
     {"strong", {{"bold", "true"}}}, ;
     {"em", {{"italic", "true"}}}, ;
     {"strike", {{"strike", "true"}, {"color", "#888888"}}}, ;
     {"link", {{"color", "#2d6cdf"}, {"underline", "true"}}}, ;
     {"wikilink", {{"color", "#0f7b6c"}, {"underline", "true"}}}, ;
     {"table", {{"border", "#c8ccd2"}, {"size", "10"}, {"after", "10"}, {"align", "left"}}}, ;
     {"th", {{"bold", "true"}, {"bg", "#1f3a5f"}, {"color", "#ffffff"}}}, ;
     {"hr", {{"border", "#c9a227"}, {"before", "8"}, {"after", "8"}}}, ;
     {"image", {{"italic", "true"}, {"color", "#777777"}}}, ;
     {"header", {{"font", "Sans"}, {"size", "8.5"}, {"color", "#8a8f98"}, {"align", "right"}}}, ;
     {"footer", {{"font", "Sans"}, {"size", "8.5"}, {"color", "#8a8f98"}, {"align", "center"}}}}))
  inserer(t.formats, NOUVEAU_FORMAT("Chapitre", {{"header", "{title}"}}, ;
    {{"title", {{"size", "30"}, {"break", "true"}, {"before", "40"}, {"after", "24"}, {"color", "#7a2e2e"}, {"border", "#7a2e2e"}}}, ;
     {"h1", {{"color", "#7a2e2e"}}}, {"h2", {{"color", "#a0443c"}}}}))
  inserer(t.formats, NOUVEAU_FORMAT("Annexe", {{"header", "Annexe — {title}"}, {"margin-left", "20"}, {"margin-right", "20"}}, ;
    {{"body", {{"font", "Sans"}, {"size", "10"}, {"color", "#444444"}, {"align", "left"}}}, ;
     {"title", {{"font", "Sans"}, {"size", "20"}, {"color", "#6b7a8f"}, {"border", "#6b7a8f"}}}, ;
     {"h1", {{"size", "15"}, {"color", "#6b7a8f"}}}, {"h2", {{"size", "13"}, {"color", "#6b7a8f"}}}}))
  inserer(t.formats, NOUVEAU_FORMAT("Mémo", {{"background", "#fffbea"}, {"header", "Mémo — {title}"}, {"margin-top", "18"}, ;
                                             {"margin-bottom", "18"}}, ;
    {{"body", {{"font", "Sans"}, {"size", "10.5"}, {"align", "left"}, {"line", "1.35"}}}, ;
     {"title", {{"font", "Sans"}, {"size", "18"}, {"color", "#8a5a00"}, {"border", "#e3a21a"}}}, ;
     {"h1", {{"color", "#8a5a00"}}}, {"h2", {{"color", "#8a5a00"}}}}))
  inserer(t.etiquettes, {nom = "important", couleur = "#d13438", format = ""})
  inserer(t.etiquettes, {nom = "brouillon", couleur = "#e3a21a", format = "Mémo"})
  inserer(t.etiquettes, {nom = "annexe", couleur = "#6b7a8f", format = "Annexe"})
  inserer(t.etiquettes, {nom = "chapitre", couleur = "#7a2e2e", format = "Chapitre"})
  inserer(t.etiquettes, {nom = "référence", couleur = "#0f7b6c", format = ""})
  inserer(t.balises, {nom = "alerte", enligne = faux, props = PROPS({{"bg", "#fdecea"}, {"border", "#d13438"}, {"frame", "left"}, ;
                      {"color", "#7a1c1c"}, {"prefix", "Attention — "}, {"indent", "10"}})})
  inserer(t.balises, {nom = "astuce", enligne = faux, props = PROPS({{"bg", "#e9f5ea"}, {"border", "#2e7d32"}, {"frame", "left"}, ;
                      {"color", "#1f4d22"}, {"prefix", "Astuce — "}, {"indent", "10"}})})
  inserer(t.balises, {nom = "encadre", enligne = faux, props = PROPS({{"bg", "#f3f6fa"}, {"border", "#1f3a5f"}, {"frame", "box"}, ;
                      {"indent", "8"}})})
  inserer(t.balises, {nom = "centre", enligne = faux, props = PROPS({{"align", "center"}})})
  inserer(t.balises, {nom = "signature", enligne = faux, props = PROPS({{"align", "right"}, {"italic", "true"}})})
  inserer(t.balises, {nom = "surligne", enligne = vrai, props = PROPS({{"bg", "#fff3a3"}})})
  inserer(t.balises, {nom = "petit", enligne = vrai, props = PROPS({{"size", "85%"}})})
  inserer(t.balises, {nom = "rouge", enligne = vrai, props = PROPS({{"color", "#d13438"}})})
retourner t

fonction CLONER_MODELE(t, nom)
  locale c = COPIE_PROFONDE(t)
  c.nom = nom
  c.integre = faux
retourner c

&&
&& JSON (compatible avec les modèles de wdnotes : templates/*.json)
&&

fonction PROPS_VERS_JSON(p)
  locale r = {}
  && ordre lisible : les clés connues d'abord
  pour chaque k dans CLES_STYLE()
    si p[k] <> nul
      r[k] = chaine(p[k])
    finsi
  suivant
  pour chaque k dans CLES_PAGE()
    si p[k] <> nul
      r[k] = chaine(p[k])
    finsi
  suivant
  pour chaque k, v dans p
    si r[k] = nul
      r[k] = chaine(v)
    finsi
  suivant
retourner r

&& Les clés lues par json.decoder sont en majuscules : normalisées ici.
fonction PROPS_DEPUIS_JSON(o)
  locale p = {}
  si type(o) = "table"
    pour chaque k, v dans o
      p[NORMCLE(minuscule(k))] = chaine(v)
    suivant
  finsi
retourner p

fonction MODELE_VERS_TEXTE(t)
  locale j = {}
  j["name"] = t.nom
  j["defaultFormat"] = t.formatdefaut
  locale fs = {}
  pour chaque f dans t.formats
    locale tags = {}
    pour chaque k, v dans f.tags
      tags[k] = PROPS_VERS_JSON(v)
    suivant
    locale fj = {}
    fj["name"] = f.nom
    fj["page"] = PROPS_VERS_JSON(f.page)
    fj["tags"] = tags
    inserer(fs, fj)
  suivant
  j["formats"] = fs
  locale ls = {}
  pour chaque l dans t.etiquettes
    locale lj = {}
    lj["name"] = l.nom
    lj["color"] = l.couleur
    lj["format"] = l.format
    inserer(ls, lj)
  suivant
  j["labels"] = ls
  locale cs = {}
  pour chaque c dans t.balises
    locale cj = {}
    cj["name"] = c.nom
    cj["inline"] = c.enligne
    cj["props"] = PROPS_VERS_JSON(c.props)
    inserer(cs, cj)
  suivant
  j["customTags"] = cs
  locale txt = json.encoder(j, vrai)
  pour chaque k dans {"formats", "labels", "customTags"}
    txt = remplacertexte(txt, '"' + k + '": {}', '"' + k + '": []')
  suivant
retourner txt

fonction MODELE_DEPUIS_JSON(o)
  locale t = {nom = sisinon(o.name = nul, "Modèle", o.name), integre = faux, formatdefaut = sisinon(o.defaultformat = nul, "Standard", o.defaultformat), ;
              formats = {}, etiquettes = {}, balises = {}}
  si type(o.formats) = "table"
    pour chaque f dans o.formats
      locale fo = {nom = chaine(f.name), page = PROPS_DEPUIS_JSON(f.page), tags = {}}
      si type(f.tags) = "table"
        pour chaque k, v dans f.tags
          fo.tags[minuscule(k)] = PROPS_DEPUIS_JSON(v)
        suivant
      finsi
      inserer(t.formats, fo)
    suivant
  finsi
  si type(o.labels) = "table"
    pour chaque l dans o.labels
      inserer(t.etiquettes, {nom = chaine(l.name), couleur = sisinon(l.color = nul, "", l.color), format = sisinon(l.format = nul, "", l.format)})
    suivant
  finsi
  si type(o.customtags) = "table"
    pour chaque c dans o.customtags
      inserer(t.balises, {nom = minuscule(chaine(c.name)), enligne = c.inline = vrai, props = PROPS_DEPUIS_JSON(c.props)})
    suivant
  finsi
  si TROUVER_FORMAT(t, t.formatdefaut) = 0 et #t.formats > 0
    t.formatdefaut = t.formats[1].nom
  finsi
retourner t

fonction NOM_FICHIER_SUR(s)
  locale r = {}
  pour i = 1 a #s
    locale c = souschaine(s, i, 1)
    si ESTALNUM(c) ou c = "-" ou c = "_"
      inserer(r, c)
    sinonsi c = " "
      inserer(r, "_")
    finsi
  suivant
  locale n = joindre(r, "")
retourner sisinon(n = "", "modele", n)

procedure ENREGISTRER_MODELE(t, dossier)
  fichier.creerdossier(dossier)
  fichier.ecrire(fichier.joindre(dossier, NOM_FICHIER_SUR(t.nom) + ".json"), MODELE_VERS_TEXTE(t))
retourner

fonction CHARGER_MODELES(dossier)
  locale r = {}
  si non fichier.estdossier(dossier)
    retourner r
  finsi
  locale noms = {}
  pour chaque n dans fichier.liste(dossier)
    si minuscule(fichier.extension(n)) = ".json"
      inserer(noms, n)
    finsi
  suivant
  trier(noms)
  pour chaque n dans noms
    essayer
      inserer(r, MODELE_DEPUIS_JSON(json.lire(fichier.joindre(dossier, n))))
    capturer e
    finessayer
  suivant
retourner r

&&
&& Polices
&&

&& Famille réellement dessinée (aperçu, PDF) : Lora (serif), Poppins (sans), Mono.
fonction FAMILLE_RENDU(font)
  globale cache_familles
  si cache_familles = nul
    cache_familles = {}
  finsi
  locale cle = sisinon(font = nul, "", font)
  locale r = cache_familles[cle]
  si r = nul
    r = FAMILLE_RENDU_CALCUL(cle)
    cache_familles[cle] = r
  finsi
retourner r

fonction FAMILLE_RENDU_CALCUL(font)
  locale f = minuscule(font)
  si "mono" $ f ou "courier" $ f ou "code" $ f ou "consol" $ f
    retourner "Mono"
  finsi
  si f = "" ou f = "serif" ou "lora" $ f ou "times" $ f ou "georgia" $ f ou "garamond" $ f ou "palatino" $ f ou ;
     ("serif" $ f et non ("sans" $ f))
    retourner "Lora"
  finsi
retourner "Poppins"

&& Familles CSS (export HTML).
fonction FAMILLE_CSS(font)
  && guillemets simples : la valeur va dans un attribut style="…"
  locale f = minuscule(sisinon(font = nul, "", font))
  faire cas
  cas f = "serif" ou f = ""
    retourner "'Lora', 'Iowan Old Style', 'Palatino Linotype', Palatino, Georgia, serif"
  cas f = "sans" ou f = "sans-serif"
    retourner "'Poppins', 'Inter', 'Segoe UI', 'Helvetica Neue', Arial, sans-serif"
  cas f = "mono" ou f = "monospace"
    retourner "'JetBrains Mono', 'DejaVu Sans Mono', Consolas, 'Courier New', monospace"
  fincas
retourner "'" + remplacertexte(font, "'", "") + "', serif"

&& Familles bureautiques (RTF, LibreOffice).
fonction FAMILLE_BUREAU(font)
  locale f = minuscule(sisinon(font = nul, "", font))
  faire cas
  cas f = "serif" ou f = ""
    retourner "Liberation Serif"
  cas f = "sans" ou f = "sans-serif"
    retourner "Liberation Sans"
  cas f = "mono" ou f = "monospace"
    retourner "Liberation Mono"
  fincas
retourner font
