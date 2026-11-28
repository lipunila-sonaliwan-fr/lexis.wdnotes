&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : exports HTML/CSS/JS, RTF, LibreOffice (.fodt) et Markdown.
&&
&& Tous les exports lisent le document mis en forme (rendu.prg) : formats, étiquettes,
&& balises et instructions { … } y sont respectés. Le PDF est produit par pages.prg (mêmes
&& pages que la consultation).

&& Exporte selon le genre (pdf, html, rtf, fodt, md) ; renvoie le chemin écrit.
fonction EXPORTER(p, genre, chemin, racine_id)
  locale doc = nul
  si racine_id = nul ou racine_id = ""
    doc = CONSTRUIRE_DOC_PROJET(p, faux)
  sinon
    doc = CONSTRUIRE_DOC(p, racine_id, vrai, faux)
  finsi
  faire cas
  cas genre = "pdf"
    chemin = AVEC_EXTENSION(chemin, ".pdf")
    EXPORTER_PDF(doc, chemin)
  cas genre = "html"
    EXPORTER_HTML(p, doc, chemin)
    chemin = fichier.joindre(chemin, "index.html")
  cas genre = "rtf"
    chemin = AVEC_EXTENSION(chemin, ".rtf")
    fichier.ecrire(chemin, RTF(doc))
  cas genre = "fodt"
    chemin = AVEC_EXTENSION(chemin, ".fodt")
    fichier.ecrire(chemin, FODT(doc))
  cas genre = "md"
    chemin = AVEC_EXTENSION(chemin, ".md")
    fichier.ecrire(chemin, MARKDOWN_UNIQUE(p, doc))
  autrement
    erreur "export inconnu : " + genre
  fincas
retourner chemin

fonction AVEC_EXTENSION(chemin, ext)
  si minuscule(fichier.extension(chemin)) <> ext
    retourner chemin + ext
  finsi
retourner chemin

&&
&& HTML/CSS/JS : un dossier index.html, style.css, script.js
&&

fonction CSS_TEXTE(st)
  locale r = {"font-family:" + FAMILLE_CSS(st.font), "font-size:" + NUM(st.size) + "pt"}
  si st.bold
    inserer(r, "font-weight:bold")
  finsi
  si st.italic
    inserer(r, "font-style:italic")
  finsi
  locale deco = {}
  si st.underline
    inserer(deco, "underline")
  finsi
  si st.strike
    inserer(deco, "line-through")
  finsi
  si #deco > 0
    inserer(r, "text-decoration:" + joindre(deco, " "))
  finsi
  si st.color <> ""
    inserer(r, "color:" + st.color)
  finsi
  si st.bg <> ""
    inserer(r, "background:" + st.bg)
  finsi
retourner r

fonction CSS_BLOC(st)
  locale r = CSS_TEXTE(st)
  inserer(r, "text-align:" + st.align)
  inserer(r, "margin:" + NUM(st.before) + "pt 0 " + NUM(st.after) + "pt " + NUM(st.indent) + "pt")
  inserer(r, "line-height:" + NUM(st.line))
  locale bc = sisinon(st.border <> "", st.border, "#cccccc")
  faire cas
  cas st.frame = "left"
    inserer(r, "border-left:2.5pt solid " + bc)
    inserer(r, "padding:3pt 6pt")
  cas st.frame = "box"
    inserer(r, "border:0.8pt solid " + bc)
    inserer(r, "padding:4pt 6pt")
  cas st.frame = "bottom"
    inserer(r, "border-bottom:1.2pt solid " + bc)
    inserer(r, "padding-bottom:3pt")
  cas st.frame = "top"
    inserer(r, "border-top:1.2pt solid " + bc)
    inserer(r, "padding-top:3pt")
  autrement
    si st.bg <> ""
      inserer(r, "padding:3pt 6pt")
    finsi
  fincas
retourner joindre(r, ";")

&& Propriétés d'un passage qui diffèrent de celles du bloc.
fonction CSS_DIFF(st, st0)
  locale r = {}
  si st.font <> st0.font
    inserer(r, "font-family:" + FAMILLE_CSS(st.font))
  finsi
  si st.size <> st0.size
    inserer(r, "font-size:" + NUM(st.size) + "pt")
  finsi
  si st.bold <> st0.bold
    inserer(r, "font-weight:" + sisinon(st.bold, "bold", "normal"))
  finsi
  si st.italic <> st0.italic
    inserer(r, "font-style:" + sisinon(st.italic, "italic", "normal"))
  finsi
  si st.underline <> st0.underline ou st.strike <> st0.strike
    locale deco = {}
    si st.underline
      inserer(deco, "underline")
    finsi
    si st.strike
      inserer(deco, "line-through")
    finsi
    inserer(r, "text-decoration:" + sisinon(#deco = 0, "none", joindre(deco, " ")))
  finsi
  si st.color <> st0.color et st.color <> ""
    inserer(r, "color:" + st.color)
  finsi
  si st.bg <> st0.bg et st.bg <> ""
    inserer(r, "background:" + st.bg)
  finsi
retourner joindre(r, ";")

fonction HTML_RUNS(runs, st0)
  locale out = {}
  pour chaque r dans runs
    locale t = remplacertexte(XML(r.texte), car(10), "<br>")
    locale diff = CSS_DIFF(r.st, st0)
    si diff <> ""
      t = '<span style="' + diff + '">' + t + '</span>'
    finsi
    faire cas
    cas commencepar(r.lien, "note:")
      t = '<a class="wiki" href="#note-' + XML(souschaine(r.lien, 6)) + '">' + t + '</a>'
    cas commencepar(r.lien, "absente:")
      t = '<span class="absente" title="Note absente">' + t + '</span>'
    cas r.lien <> ""
      t = '<a href="' + XML(r.lien) + '" target="_blank" rel="noopener">' + t + '</a>'
    fincas
    inserer(out, t)
  suivant
retourner joindre(out, "")

procedure HTML_BLOC(out, b)
  locale st = b.st
  locale g = b.genre
  faire cas
  cas g = "pagebreak"
    inserer(out, '<div class="saut"></div>')
  cas g = "hr"
    inserer(out, '<hr style="border:0;border-top:0.8pt solid ' + sisinon(st.border <> "", st.border, "#bbbbbb") + ;
                 ';margin:' + NUM(st.before) + 'pt 0 ' + NUM(st.after) + 'pt ' + NUM(st.indent) + 'pt">')
  cas g = "image"
    si b.src <> nul et fichier.estfichier(b.src)
      locale nom = fichier.nom(b.src)
      fichier.creerdossier(fichier.joindre(dossier_html, "images"))
      fichier.copier(b.src, fichier.joindre(dossier_html, "images", nom))
      inserer(out, '<figure style="text-align:' + sisinon(st.align = "justify", "center", st.align) + ';margin:' + NUM(st.before + 4) + 'pt 0 ' + NUM(st.after + 4) + 'pt">' + ;
                   '<img src="images/' + XML(nom) + '" alt="' + XML(b.alt) + '" style="max-width:' + sisinon(b.echelle > 0, NUM(b.echelle * 100) + '%', '100%') + '">' + ;
                   sisinon(b.alt <> "", '<figcaption style="' + joindre(CSS_TEXTE(st), ";") + '">' + XML(b.alt) + '</figcaption>', "") + '</figure>')
    sinon
      inserer(out, '<p style="' + CSS_BLOC(st) + '">[image : ' + XML(b.alt) + ']</p>')
    finsi
  cas g = "title"
    inserer(out, '<h1 class="titre" style="' + CSS_BLOC(st) + '">' + HTML_RUNS(b.runs, st) + '</h1>')
  cas g = "heading"
    locale h = "h" + min(b.niveau + 1, 6)
    inserer(out, '<' + h + ' style="' + CSS_BLOC(st) + '">' + HTML_RUNS(b.runs, st) + '</' + h + '>')
  cas g = "li"
    inserer(out, '<p class="li" style="' + CSS_BLOC(st) + ';padding-left:16pt"><span class="puce">' + XML(b.marque) + '</span>' + ;
                 HTML_RUNS(b.runs, st) + '</p>')
  cas g = "code"
    locale cs = copier(st)
    si cs.bg = "" et cs.frame = ""
      cs.bg = "#f4f5f7"
    finsi
    cs.align = "left"
    inserer(out, '<pre style="' + CSS_BLOC(cs) + '">' + XML(TEXTE_RUNS(b.runs)) + '</pre>')
  cas g = "table"
    locale bc = sisinon(st.border <> "", st.border, "#c8ccd2")
    inserer(out, '<table style="' + joindre(CSS_TEXTE(st), ";") + ';margin:' + NUM(st.before) + 'pt 0 ' + NUM(st.after) + 'pt ' + ;
                 NUM(st.indent) + 'pt">')
    pour r = 1 a #b.rangees
      locale cs = sisinon(r = 1, b.stth, b.sttd)
      locale balise = sisinon(r = 1, "th", "td")
      locale cells = {}
      pour c = 1 a #b.rangees[r]
        locale al = sisinon(c <= #b.aligns, b.aligns[c], "left")
        inserer(cells, '<' + balise + ' style="border:0.6pt solid ' + bc + ';text-align:' + al + sisinon(cs.bg <> "", ";background:" + cs.bg, "") + ;
                       sisinon(cs.color <> "", ";color:" + cs.color, "") + sisinon(cs.bold, ";font-weight:bold", "") + '">' + ;
                       HTML_RUNS(b.rangees[r][c], cs) + '</' + balise + '>')
      suivant
      inserer(out, '<tr>' + joindre(cells, "") + '</tr>')
    suivant
    inserer(out, '</table>')
  autrement
    inserer(out, '<p style="' + CSS_BLOC(st) + '">' + HTML_RUNS(b.runs, st) + '</p>')
  fincas
retourner

procedure EXPORTER_HTML(p, doc, dossier)
  globale dossier_html
  dossier_html = dossier
  fichier.creerdossier(dossier)
  locale out = {}
  locale nav = {}
  locale numsec = 0
  pour chaque sec dans doc.sections
    numsec += 1
    locale pg = sec.page
    locale k = MM()
    locale fond = sisinon(pg.fond <> "", ";background:" + pg.fond, "")
    inserer(nav, '<a href="#note-' + XML(sec.id) + '" class="niv' + min(sec.profondeur, 4) + '" data-texte="' + ;
                 XML(PLIER(sec.titre + " " + joindre(sec.etiquettes, " "))) + '">' + XML(sec.titre) + '</a>')
    inserer(out, '<section class="feuille" id="note-' + XML(sec.id) + '" style="max-width:' + NUM(pg.largeur) + 'mm;padding:' + ;
                 NUM(pg.haut * 0.6) + 'mm ' + NUM(pg.droite) + 'mm ' + NUM(pg.bas * 0.6) + 'mm ' + NUM(pg.gauche) + 'mm' + fond + '">')
    si pg.entete <> ""
      inserer(out, '<div class="entete" style="' + joindre(CSS_TEXTE(pg.stentete), ";") + ';text-align:' + pg.stentete.align + '">' + ;
                   XML(REMPLIR_CHAMPS(pg.entete, doc.projet, sec.titre, numsec, #doc.sections, doc.date)) + '</div>')
    finsi
    si #sec.etiquettes > 0
      locale chips = {}
      pour chaque l dans sec.etiquettes
        inserer(chips, '<span class="etiquette" style="background:' + sisinon(sec.couleur <> "", sec.couleur, "#6b7a8f") + '">' + XML(l) + '</span>')
      suivant
      inserer(out, '<div class="etiquettes">' + joindre(chips, "") + '</div>')
    finsi
    pour chaque b dans sec.blocs
      HTML_BLOC(out, b)
    suivant
    si pg.pied <> ""
      inserer(out, '<div class="pied" style="' + joindre(CSS_TEXTE(pg.stpied), ";") + ';text-align:' + pg.stpied.align + '">' + ;
                   XML(REMPLIR_CHAMPS(pg.pied, doc.projet, sec.titre, numsec, #doc.sections, doc.date)) + '</div>')
    finsi
    inserer(out, '</section>')
  suivant
  locale pg1 = sisinon(#doc.sections > 0, doc.sections[1].page, RESOUDRE_PAGE(MODELE(p), ""))
  locale page_html = '<!DOCTYPE html>' + car(10) + '<html lang="fr"><head><meta charset="utf-8">' + ;
    '<meta name="viewport" content="width=device-width, initial-scale=1">' + ;
    '<meta name="generator" content="wdnotes (Lexis+)"><title>' + XML(doc.titre) + '</title>' + ;
    '<link rel="stylesheet" href="style.css"></head><body>' + car(10) + ;
    '<header class="barre"><button id="menu" title="Sommaire">☰</button><span class="projet">' + XML(doc.projet) + '</span>' + ;
    '<input id="recherche" type="search" placeholder="Rechercher dans le carnet…" autocomplete="off">' + ;
    '<span id="compte"></span><button id="theme" title="Thème clair / sombre">◐</button>' + ;
    '<button id="imprimer" title="Imprimer">⎙</button></header>' + car(10) + ;
    '<nav id="sommaire"><div class="titrenav">Sommaire</div>' + joindre(nav, car(10)) + '</nav>' + car(10) + ;
    '<main id="contenu">' + car(10) + joindre(out, car(10)) + car(10) + '</main>' + car(10) + ;
    '<footer class="credit">' + XML(doc.projet) + ' · ' + XML(doc.date) + ' · publié avec wdnotes (Lexis+)</footer>' + car(10) + ;
    '<script src="script.js"></script></body></html>' + car(10)
  fichier.ecrire(fichier.joindre(dossier, "index.html"), page_html)
  fichier.ecrire(fichier.joindre(dossier, "style.css"), CSS_SITE(pg1))
  fichier.ecrire(fichier.joindre(dossier, "script.js"), JS_SITE())
retourner

fonction CSS_SITE(pg)
  locale l = {}
  inserer(l, ':root{--fond:#e9ebee;--barre:#1f2937;--nav:#f8fafc;--texte:#1f2937;--accent:#0f7b6c;--bord:#d3d7de}')
  inserer(l, 'body.sombre{--fond:#15171a;--barre:#0b0f17;--nav:#1d2127;--texte:#e5e7eb;--bord:#2c323b}')
  inserer(l, '*{box-sizing:border-box}html{scroll-behavior:smooth}')
  inserer(l, 'body{margin:0;background:var(--fond);color:var(--texte);font-family:"Poppins","Segoe UI",Arial,sans-serif}')
  inserer(l, '.barre{position:fixed;top:0;left:0;right:0;height:46px;display:flex;align-items:center;gap:10px;padding:0 12px;background:var(--barre);color:#fff;z-index:5}')
  inserer(l, '.barre .projet{font-weight:600;letter-spacing:.2px;flex:0 0 auto}')
  inserer(l, '.barre input{flex:1;max-width:420px;margin-left:auto;padding:6px 10px;border-radius:6px;border:0;background:#2b3442;color:#fff}')
  inserer(l, '.barre button{background:none;border:0;color:#fff;font-size:18px;cursor:pointer;padding:4px 8px;border-radius:6px}')
  inserer(l, '.barre button:hover{background:#374151}#compte{font-size:12px;color:#9ca3af;min-width:70px}')
  inserer(l, 'nav{position:fixed;top:46px;bottom:0;left:0;width:270px;overflow:auto;padding:12px 8px;background:var(--nav);border-right:1px solid var(--bord)}')
  inserer(l, 'nav .titrenav{font-size:11px;text-transform:uppercase;letter-spacing:1px;color:#6b7280;margin:4px 8px 8px}')
  inserer(l, 'nav a{display:block;padding:5px 8px;border-radius:6px;color:var(--texte);text-decoration:none;font-size:13.5px}')
  inserer(l, 'nav a:hover{background:rgba(15,123,108,.10)}nav a.actif{background:rgba(15,123,108,.16);color:var(--accent);font-weight:600}')
  inserer(l, 'nav a.niv1{padding-left:22px}nav a.niv2{padding-left:36px}nav a.niv3,nav a.niv4{padding-left:50px}nav a.cache{display:none}')
  inserer(l, 'main{margin:46px 0 0 270px;padding:28px 24px 40px}')
  inserer(l, 'body.fermee nav{display:none}body.fermee main{margin-left:0}')
  inserer(l, '.feuille{margin:0 auto 28px;background:#fff;color:#222;box-shadow:0 2px 10px rgba(0,0,0,.18);border-radius:3px;overflow-wrap:break-word}')
  inserer(l, 'body.sombre .feuille{filter:invert(.88) hue-rotate(180deg)}.feuille.cache{display:none}')
  inserer(l, '.feuille .entete{border-bottom:.4pt solid #ddd;margin-bottom:14pt;padding-bottom:3pt}.feuille .pied{margin-top:18pt}')
  inserer(l, '.feuille a{color:inherit}.feuille a.wiki{text-decoration-color:currentColor}.absente{text-decoration:underline dotted;cursor:help}')
  inserer(l, '.etiquettes{margin-bottom:6pt}.etiquette{display:inline-block;color:#fff;font:bold 7.5pt Poppins,Arial,sans-serif;padding:2pt 7pt;border-radius:7pt;margin-right:4pt}')
  inserer(l, '.feuille p.li{position:relative}.feuille .puce{position:absolute;margin-left:-14pt}')
  inserer(l, '.feuille pre{white-space:pre-wrap}.feuille table{border-collapse:collapse;width:calc(100% - 0pt)}.feuille th,.feuille td{padding:3pt 5pt;vertical-align:top}')
  inserer(l, '.feuille h1,.feuille h2,.feuille h3,.feuille h4,.feuille h5,.feuille h6{font-weight:inherit}')
  inserer(l, 'mark{background:#ffe066;color:inherit}.saut{border-top:1px dashed #ccc;margin:12pt 0}')
  inserer(l, '.credit{margin-left:270px;text-align:center;font-size:12px;color:#8a8f98;padding:0 0 24px}body.fermee .credit{margin-left:0}')
  inserer(l, '@media (max-width:900px){nav{display:none}main,.credit{margin-left:0}body.ouverte nav{display:block;width:80%}}')
  inserer(l, '@page{size:' + NUM(pg.largeur) + 'mm ' + NUM(pg.hauteur) + 'mm;margin:' + NUM(pg.haut) + 'mm ' + NUM(pg.droite) + 'mm ' + ;
             NUM(pg.bas) + 'mm ' + NUM(pg.gauche) + 'mm}')
  inserer(l, '@media print{.barre,nav,.credit{display:none}main{margin:0;padding:0}.feuille{box-shadow:none;margin:0;padding:0!important;max-width:none!important;filter:none!important}' + ;
             '.feuille .entete,.feuille .pied{display:none}.saut{page-break-after:always;border:0}}')
retourner joindre(l, car(10)) + car(10)

fonction JS_SITE()
retourner [[// wdnotes (Lexis+) : sommaire actif, recherche, thème, impression.
(function () {
  var corps = document.body;
  try { if (localStorage.getItem("wdnotes-theme") === "sombre") corps.classList.add("sombre"); } catch (e) {}
  document.getElementById("theme").onclick = function () {
    corps.classList.toggle("sombre");
    try { localStorage.setItem("wdnotes-theme", corps.classList.contains("sombre") ? "sombre" : "clair"); } catch (e) {}
  };
  document.getElementById("imprimer").onclick = function () { window.print(); };
  document.getElementById("menu").onclick = function () {
    corps.classList.toggle(window.innerWidth < 900 ? "ouverte" : "fermee");
  };
  var liens = Array.prototype.slice.call(document.querySelectorAll("nav a"));
  var feuilles = Array.prototype.slice.call(document.querySelectorAll(".feuille"));
  function plier(s) { return s.toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, ""); }
  var textes = feuilles.map(function (f) { return plier(f.textContent); });
  var champ = document.getElementById("recherche"), compte = document.getElementById("compte");
  function effacerMarques() {
    document.querySelectorAll("mark").forEach(function (m) { m.replaceWith(document.createTextNode(m.textContent)); });
    feuilles.forEach(function (f) { f.normalize(); });
  }
  function marquer(racine_id, q) {
    var w = document.createTreeWalker(racine_id, NodeFilter.SHOW_TEXT, null), n, l = [];
    while ((n = w.nextNode())) l.push(n);
    l.forEach(function (t) {
      var p = plier(t.nodeValue).indexOf(q);
      if (p < 0 || !q) return;
      var r = document.createRange(); r.setStart(t, p); r.setEnd(t, p + q.length);
      var m = document.createElement("mark"); r.surroundContents(m);
    });
  }
  champ.addEventListener("input", function () {
    var q = plier(champ.value.trim()), n = 0;
    effacerMarques();
    feuilles.forEach(function (f, i) {
      var ok = !q || textes[i].indexOf(q) >= 0;
      f.classList.toggle("cache", !ok);
      liens[i] && liens[i].classList.toggle("cache", !ok);
      if (ok && q) { n++; marquer(f, q); }
    });
    compte.textContent = q ? n + " note" + (n > 1 ? "s" : "") : "";
  });
  if ("IntersectionObserver" in window) {
    var obs = new IntersectionObserver(function (entrees) {
      entrees.forEach(function (e) {
        if (!e.isIntersecting) return;
        liens.forEach(function (a) { a.classList.toggle("actif", a.getAttribute("href") === "#" + e.target.id); });
      });
    }, { rootMargin: "-50px 0px -70% 0px" });
    feuilles.forEach(function (f) { obs.observe(f); });
  }
})();
]]

&&
&& RTF (Word, LibreOffice, WordPad, TextEdit)
&&

fonction RTF_TEXTE(s)
  locale out = {}
  locale n = #s
  pour i = 1 a n
    locale c = souschaine(s, i, 1)
    locale cp = code(c)
    faire cas
    cas c = "\\"
      inserer(out, "\\\\")
    cas c = "{"
      inserer(out, "\\{")
    cas c = "}"
      inserer(out, "\\}")
    cas cp = 10
      inserer(out, "\\line ")
    cas cp = 9
      inserer(out, "\\tab ")
    cas cp < 128
      inserer(out, c)
    cas cp <= 65535
      inserer(out, "\\u" + sisinon(cp > 32767, cp - 65536, cp) + "?")
    autrement
      locale x = cp - 65536
      inserer(out, "\\u" + (55296 + entier(x / 1024) - 65536) + "?\\u" + (56320 + x % 1024 - 65536) + "?")
    fincas
  suivant
retourner joindre(out, "")

fonction TW(points)
retourner chaine(arrondi(points * 20))

fonction TWMM(millim)
retourner chaine(arrondi(millim * 56.6929))

fonction RTF_POLICE(lv, font)
  locale nom = FAMILLE_BUREAU(font)
  locale i = INDICE(lv.polices, nom)
  si i = 0
    inserer(lv.polices, nom)
    i = #lv.polices
  finsi
retourner i - 1

fonction RTF_COULEUR(lv, c)
  si c = nul ou c = ""
    retourner 0
  finsi
  locale i = INDICE(lv.couleurs, c)
  si i = 0
    inserer(lv.couleurs, c)
    i = #lv.couleurs
  finsi
retourner i

fonction RTF_CAR(lv, st)
  locale r = "\\f" + RTF_POLICE(lv, st.font) + "\\fs" + arrondi(st.size * 2)
  si st.bold
    r = r + "\\b"
  finsi
  si st.italic
    r = r + "\\i"
  finsi
  si st.underline
    r = r + "\\ul"
  finsi
  si st.strike
    r = r + "\\strike"
  finsi
  si st.color <> ""
    r = r + "\\cf" + RTF_COULEUR(lv, st.color)
  finsi
  si st.bg <> ""
    r = r + "\\chcbpat" + RTF_COULEUR(lv, st.bg) + "\\chshdng10000"
  finsi
retourner r + " "

fonction RTF_PARA(lv, st, retraitpremier)
  locale q = "\\ql"
  faire cas
  cas st.align = "center"
    q = "\\qc"
  cas st.align = "right"
    q = "\\qr"
  cas st.align = "justify"
    q = "\\qj"
  fincas
  locale r = "\\pard\\plain" + q + "\\sb" + TW(st.before) + "\\sa" + TW(st.after) + "\\li" + TW(st.indent)
  si retraitpremier <> 0
    r = r + "\\fi" + TW(retraitpremier)
  finsi
  r = r + "\\sl" + TW(st.size * st.line) + "\\slmult0"
  si st.brk
    r = r + "\\pagebb"
  finsi
  si st.bg <> ""
    r = r + "\\cbpat" + RTF_COULEUR(lv, st.bg) + "\\shading10000"
  finsi
  locale bc = RTF_COULEUR(lv, sisinon(st.border <> "", st.border, "#cccccc"))
  faire cas
  cas st.frame = "left"
    r = r + "\\brdrl\\brdrs\\brdrw40\\brsp80\\brdrcf" + bc
  cas st.frame = "box"
    r = r + "\\box\\brdrs\\brdrw10\\brsp60\\brdrcf" + bc
  cas st.frame = "bottom"
    r = r + "\\brdrb\\brdrs\\brdrw20\\brsp40\\brdrcf" + bc
  cas st.frame = "top"
    r = r + "\\brdrt\\brdrs\\brdrw20\\brsp40\\brdrcf" + bc
  fincas
retourner r + " "

fonction RTF_RUNS(lv, runs)
  locale out = {}
  pour chaque r dans runs
    locale corps = "{" + RTF_CAR(lv, r.st) + RTF_TEXTE(r.texte) + "}"
    si r.lien <> "" et non commencepar(r.lien, "absente:")
      locale cible = sisinon(commencepar(r.lien, "note:"), '\\\\l "' + souschaine(r.lien, 6) + '"', '"' + r.lien + '"')
      inserer(out, "{\\field{\\*\\fldinst{HYPERLINK " + cible + "}}{\\fldrslt " + corps + "}}")
    sinon
      inserer(out, corps)
    finsi
  suivant
retourner joindre(out, "")

fonction HEX2(s)
  locale v = 0
  pour i = 1 a #s
    v = v * 16 + position(minuscule(souschaine(s, i, 1)), "0123456789abcdef") - 1
  suivant
retourner v

fonction RTF(doc)
  locale lv = {polices = {}, couleurs = {}}
  RTF_POLICE(lv, "Serif")
  locale pg = sisinon(#doc.sections > 0, doc.sections[1].page, RESOUDRE_PAGE(MODELE_INTEGRE(), "Standard"))
  locale largeur_texte = (pg.largeur - pg.gauche - pg.droite) * MM()
  locale corps = {}
  pour chaque sec dans doc.sections
    inserer(corps, "{\\*\\bkmkstart " + sec.id + "}{\\*\\bkmkend " + sec.id + "}")
    pour chaque b dans sec.blocs
      locale st = b.st
      faire cas
      cas b.genre = "pagebreak"
        inserer(corps, "\\page")
      cas b.genre = "hr"
        inserer(corps, "\\pard\\sb" + TW(st.before) + "\\sa" + TW(st.after) + "\\brdrb\\brdrs\\brdrw10\\brdrcf" + ;
                       RTF_COULEUR(lv, sisinon(st.border <> "", st.border, "#bbbbbb")) + "\\fs4 \\par")
      cas b.genre = "table"
        RTF_TABLEAU(lv, corps, b, largeur_texte)
      cas b.genre = "code"
        locale cs = copier(st)
        si cs.bg = "" et cs.frame = ""
          cs.bg = "#f4f5f7"
        finsi
        cs.align = "left"
        locale lgs = decouper(TEXTE_RUNS(b.runs), car(10))
        pour k = 1 a #lgs
          locale ps = copier(cs)
          si k > 1
            ps.before = 0
          finsi
          si k < #lgs
            ps.after = 0
          finsi
          inserer(corps, RTF_PARA(lv, ps, 0) + "{" + RTF_CAR(lv, cs) + RTF_TEXTE(lgs[k]) + "}\\par")
        suivant
      cas b.genre = "image"
        inserer(corps, RTF_PARA(lv, st, 0) + "{" + RTF_CAR(lv, st) + RTF_TEXTE("[image : " + sisinon(b.alt <> "", b.alt, "") + "]") + "}\\par")
      cas b.genre = "li"
        inserer(corps, RTF_PARA(lv, st, -14) + "{" + RTF_CAR(lv, st) + RTF_TEXTE(sisinon(b.marque <> "", b.marque, " ")) + "}\\tab " + ;
                       RTF_RUNS(lv, b.runs) + "\\par")
      autrement
        inserer(corps, RTF_PARA(lv, st, 0) + RTF_RUNS(lv, b.runs) + "\\par")
      fincas
    suivant
  suivant
  locale tete = {}
  pour chaque e dans {{"header", pg.entete, pg.stentete}, {"footer", pg.pied, pg.stpied}}
    si e[2] <> ""
      locale brut = RTF_TEXTE(REMPLIR_CHAMPS(remplacertexte(remplacertexte(e[2], "{page}", "@@PAGE@@"), "{pages}", "@@PAGES@@"), ;
                                             doc.projet, doc.titre, "", "", doc.date))
      brut = remplacertexte(brut, "@@PAGES@@", "{\\field{\\*\\fldinst NUMPAGES}{\\fldrslt 1}}")
      brut = remplacertexte(brut, "@@PAGE@@", "{\\field{\\*\\fldinst PAGE}{\\fldrslt 1}}")
      inserer(tete, "{\\" + e[1] + " " + RTF_PARA(lv, e[3], 0) + "{" + RTF_CAR(lv, e[3]) + brut + "}\\par}")
    finsi
  suivant
  locale ft = {"{\\fonttbl"}
  pour i = 1 a #lv.polices
    locale nom = lv.polices[i]
    locale fam = "\\froman"
    si "mono" $ minuscule(nom)
      fam = "\\fmodern"
    sinonsi "sans" $ minuscule(nom)
      fam = "\\fswiss"
    finsi
    inserer(ft, "{\\f" + (i - 1) + fam + "\\fcharset0 " + nom + ";}")
  suivant
  inserer(ft, "}")
  locale ct = {"{\\colortbl;"}
  pour chaque c dans lv.couleurs
    locale h = remplacertexte(c, "#", "")
    si #h <> 6
      h = "000000"
    finsi
    inserer(ct, "\\red" + HEX2(gauche(h, 2)) + "\\green" + HEX2(souschaine(h, 3, 2)) + "\\blue" + HEX2(droite(h, 2)) + ";")
  suivant
  inserer(ct, "}")
  locale en_tete = "{\\rtf1\\ansi\\ansicpg1252\\deff0\\uc1" + car(10) + joindre(ft, "") + car(10) + joindre(ct, "") + car(10) + ;
    "{\\info{\\title " + RTF_TEXTE(doc.titre) + "}{\\subject " + RTF_TEXTE(doc.projet) + "}{\\doccomm wdnotes (Lexis+)}}" + car(10) + ;
    "\\paperw" + TWMM(pg.largeur) + "\\paperh" + TWMM(pg.hauteur) + "\\margl" + TWMM(pg.gauche) + "\\margr" + TWMM(pg.droite) + ;
    "\\margt" + TWMM(pg.haut) + "\\margb" + TWMM(pg.bas) + "\\headery" + TWMM(pg.haut * 0.45) + "\\footery" + TWMM(pg.bas * 0.4) + ;
    sisinon(pg.paysage, "\\landscape", "") + car(10)
retourner en_tete + joindre(tete, car(10)) + car(10) + joindre(corps, car(10)) + car(10) + "}" + car(10)

procedure RTF_TABLEAU(lv, corps, b, largeur_texte)
  locale nbcol = 0
  pour chaque r dans b.rangees
    nbcol = max(nbcol, #r)
  suivant
  si nbcol = 0
    retourner
  finsi
  locale bc = RTF_COULEUR(lv, sisinon(b.st.border <> "", b.st.border, "#c8ccd2"))
  locale cw = (largeur_texte - b.st.indent) / nbcol
  pour r = 1 a #b.rangees
    locale cs = sisinon(r = 1, b.stth, b.sttd)
    locale def = "\\trowd\\trgaph108\\trleft" + TW(b.st.indent) + sisinon(r = 1, "\\trhdr", "")
    pour k = 1 a nbcol
      def = def + "\\clbrdrt\\brdrs\\brdrw10\\brdrcf" + bc + "\\clbrdrl\\brdrs\\brdrw10\\brdrcf" + bc + ;
            "\\clbrdrb\\brdrs\\brdrw10\\brdrcf" + bc + "\\clbrdrr\\brdrs\\brdrw10\\brdrcf" + bc
      si cs.bg <> ""
        def = def + "\\clcbpat" + RTF_COULEUR(lv, cs.bg)
      finsi
      def = def + "\\cellx" + TW(b.st.indent + cw * k)
    suivant
    inserer(corps, def)
    pour k = 1 a nbcol
      locale al = sisinon(k <= #b.aligns, b.aligns[k], "left")
      locale q = sisinon(al = "center", "\\qc", sisinon(al = "right", "\\qr", "\\ql"))
      inserer(corps, "\\pard\\intbl" + q + " " + sisinon(k <= #b.rangees[r], RTF_RUNS(lv, b.rangees[r][k]), "") + "\\cell")
    suivant
    inserer(corps, "\\row")
  suivant
  inserer(corps, "\\pard\\sa" + TW(b.st.after) + "\\par")
retourner

&&
&& LibreOffice : OpenDocument « à plat » (.fodt), un seul fichier XML
&&

fonction PT(v)
retourner NUM(v) + "pt"

fonction ODT_PROPS_TEXTE(lv, st)
  locale fam = FAMILLE_BUREAU(st.font)
  lv.polices[fam] = vrai
  locale r = '<style:text-properties style:font-name="' + XML(fam) + '" fo:font-size="' + PT(st.size) + '" fo:font-weight="' + ;
             sisinon(st.bold, "bold", "normal") + '" fo:font-style="' + sisinon(st.italic, "italic", "normal") + '"'
  si st.underline
    r = r + ' style:text-underline-style="solid" style:text-underline-width="auto" style:text-underline-color="font-color"'
  finsi
  si st.strike
    r = r + ' style:text-line-through-style="solid"'
  finsi
  si st.color <> ""
    r = r + ' fo:color="' + st.color + '"'
  finsi
  si st.bg <> ""
    r = r + ' fo:background-color="' + st.bg + '"'
  finsi
retourner r + '/>'

fonction ODT_PARA(lv, st, margeg, retrait, avecfond)
  locale al = "start"
  faire cas
  cas st.align = "center"
    al = "center"
  cas st.align = "right"
    al = "end"
  cas st.align = "justify"
    al = "justify"
  fincas
  locale pp = '<style:paragraph-properties fo:margin-left="' + PT(sisinon(margeg >= 0, margeg, st.indent)) + '" fo:margin-top="' + ;
              PT(st.before) + '" fo:margin-bottom="' + PT(st.after) + '" fo:text-indent="' + PT(retrait) + '" fo:line-height="' + ;
              arrondi(st.line * 100) + '%" fo:text-align="' + al + '"'
  si st.brk
    pp = pp + ' fo:break-before="page"'
  finsi
  si avecfond et st.bg <> ""
    pp = pp + ' fo:background-color="' + st.bg + '"'
  finsi
  locale bc = sisinon(st.border <> "", st.border, "#cccccc")
  faire cas
  cas st.frame = "left"
    pp = pp + ' fo:border-left="2.5pt solid ' + bc + '" fo:padding-left="6pt"'
  cas st.frame = "box"
    pp = pp + ' fo:border="0.8pt solid ' + bc + '" fo:padding="4pt"'
  cas st.frame = "bottom"
    pp = pp + ' fo:border-bottom="1.2pt solid ' + bc + '" fo:padding-bottom="3pt"'
  cas st.frame = "top"
    pp = pp + ' fo:border-top="1.2pt solid ' + bc + '" fo:padding-top="3pt"'
  autrement
    si avecfond et st.bg <> ""
      pp = pp + ' fo:padding="3pt"'
    finsi
  fincas
  pp = pp + '><style:tab-stops/></style:paragraph-properties>'
  locale cle = pp + ODT_PROPS_TEXTE(lv, st)
  locale nom = lv.para[cle]
  si nom = nul
    lv.nbpara += 1
    nom = "P" + lv.nbpara
    lv.para[cle] = nom
    inserer(lv.ordrepara, cle)
  finsi
retourner nom

fonction ODT_NOM_TEXTE(lv, st)
  locale cle = ODT_PROPS_TEXTE(lv, st)
  locale nom = lv.texte[cle]
  si nom = nul
    lv.nbtexte += 1
    nom = "T" + lv.nbtexte
    lv.texte[cle] = nom
    inserer(lv.ordretexte, cle)
  finsi
retourner nom

fonction ODT_SPANS(lv, runs, st0)
  locale out = {}
  pour chaque r dans runs
    locale parts = {}
    pour chaque bout dans decouper(r.texte, car(10))
      inserer(parts, remplacertexte(XML(bout), "  ", ' <text:s text:c="1"/>'))
    suivant
    locale t = joindre(parts, "<text:line-break/>")
    si non STYLE_EGAL(r.st, st0)
      t = '<text:span text:style-name="' + ODT_NOM_TEXTE(lv, r.st) + '">' + t + '</text:span>'
    finsi
    faire cas
    cas commencepar(r.lien, "note:")
      t = '<text:a xlink:type="simple" xlink:href="#' + XML(souschaine(r.lien, 6)) + '">' + t + '</text:a>'
    cas r.lien <> "" et non commencepar(r.lien, "absente:")
      t = '<text:a xlink:type="simple" xlink:href="' + XML(r.lien) + '">' + t + '</text:a>'
    fincas
    inserer(out, t)
  suivant
retourner joindre(out, "")

fonction ODT_CHAMPS(txt, doc)
  locale s = XML(REMPLIR_CHAMPS(remplacertexte(remplacertexte(txt, "{page}", "@@PAGE@@"), "{pages}", "@@PAGES@@"), doc.projet, doc.titre, "", "", doc.date))
  s = remplacertexte(s, "@@PAGES@@", "<text:page-count>1</text:page-count>")
retourner remplacertexte(s, "@@PAGE@@", '<text:page-number text:select-page="current">1</text:page-number>')

fonction FODT(doc)
  locale lv = {para = {}, texte = {}, ordrepara = {}, ordretexte = {}, nbpara = 0, nbtexte = 0, polices = {}}
  locale corps = {}
  locale styles_tableaux = {}
  locale nbtab = 0
  locale pg = sisinon(#doc.sections > 0, doc.sections[1].page, RESOUDRE_PAGE(MODELE_INTEGRE(), "Standard"))
  locale largeur_texte = (pg.largeur - pg.gauche - pg.droite) * MM()
  pour chaque sec dans doc.sections
    locale premier = vrai
    pour chaque b dans sec.blocs
      locale signet = sisinon(premier, '<text:bookmark text:name="' + XML(sec.id) + '"/>', "")
      premier = faux
      locale st = b.st
      locale g = b.genre
      faire cas
      cas g = "pagebreak"
        locale ps = STYLE_DEFAUT()
        ps.brk = vrai
        ps.size = 2
        inserer(corps, '<text:p text:style-name="' + ODT_PARA(lv, ps, -1, 0, vrai) + '"/>')
      cas g = "hr"
        locale hs = copier(st)
        hs.frame = "bottom"
        hs.size = 3
        hs.line = 1
        inserer(corps, '<text:p text:style-name="' + ODT_PARA(lv, hs, -1, 0, vrai) + '">' + signet + '</text:p>')
      cas g = "title" ou g = "heading"
        locale niv = sisinon(g = "title", b.niveau + 1, min(b.niveau + 1, 10))
        inserer(corps, '<text:h text:outline-level="' + niv + '" text:style-name="' + ODT_PARA(lv, st, -1, 0, vrai) + '">' + signet + ;
                       ODT_SPANS(lv, b.runs, st) + '</text:h>')
      cas g = "image"
        inserer(corps, '<text:p text:style-name="' + ODT_PARA(lv, st, -1, 0, vrai) + '">' + signet + XML("[image : " + b.alt + "]") + '</text:p>')
      cas g = "li"
        inserer(corps, '<text:p text:style-name="' + ODT_PARA(lv, st, st.indent + 14, -14, vrai) + '">' + signet + XML(b.marque) + ;
                       '<text:tab/>' + ODT_SPANS(lv, b.runs, st) + '</text:p>')
      cas g = "code"
        locale cs = copier(st)
        si cs.bg = "" et cs.frame = ""
          cs.bg = "#f4f5f7"
        finsi
        cs.align = "left"
        locale lgs = decouper(TEXTE_RUNS(b.runs), car(10))
        pour k = 1 a #lgs
          locale ps = copier(cs)
          si k > 1
            ps.before = 0
          finsi
          si k < #lgs
            ps.after = 0
          finsi
          inserer(corps, '<text:p text:style-name="' + ODT_PARA(lv, ps, -1, 0, vrai) + '">' + sisinon(k = 1, signet, "") + ;
                         ODT_SPANS(lv, {{texte = lgs[k], st = cs, lien = ""}}, cs) + '</text:p>')
        suivant
      cas g = "table"
        nbtab += 1
        locale nbcol = 0
        pour chaque r dans b.rangees
          nbcol = max(nbcol, #r)
        suivant
        si nbcol > 0
          locale tn = "Tbl" + nbtab
          locale bc = sisinon(st.border <> "", st.border, "#c8ccd2")
          inserer(styles_tableaux, '<style:style style:name="' + tn + '" style:family="table"><style:table-properties style:width="' + ;
                  PT(largeur_texte - st.indent) + '" fo:margin-left="' + PT(st.indent) + '" fo:margin-bottom="' + PT(st.after) + ;
                  '" table:align="margins"/></style:style>')
          pour chaque x dans {{"H", b.stth}, {"D", b.sttd}}
            inserer(styles_tableaux, '<style:style style:name="' + tn + x[1] + '" style:family="table-cell"><style:table-cell-properties fo:padding="3pt" ' + ;
                    'fo:border="0.6pt solid ' + bc + '"' + sisinon(x[2].bg <> "", ' fo:background-color="' + x[2].bg + '"', "") + '/></style:style>')
          suivant
          si signet <> ""
            inserer(corps, '<text:p>' + signet + '</text:p>')
          finsi
          inserer(corps, '<table:table table:name="' + tn + '" table:style-name="' + tn + '"><table:table-column table:number-columns-repeated="' + nbcol + '"/>')
          pour r = 1 a #b.rangees
            locale lr = {}
            si r = 1
              inserer(lr, "<table:table-header-rows>")
            finsi
            inserer(lr, "<table:table-row>")
            pour k = 1 a nbcol
              locale cs = copier(sisinon(r = 1, b.stth, b.sttd))
              cs.align = sisinon(k <= #b.aligns, b.aligns[k], "left")
              cs.before = 0
              cs.after = 0
              cs.indent = 0
              cs.frame = ""
              inserer(lr, '<table:table-cell table:style-name="' + tn + sisinon(r = 1, "H", "D") + '" office:value-type="string"><text:p text:style-name="' + ;
                          ODT_PARA(lv, cs, 0, 0, faux) + '">' + sisinon(k <= #b.rangees[r], ODT_SPANS(lv, b.rangees[r][k], cs), "") + '</text:p></table:table-cell>')
            suivant
            inserer(lr, "</table:table-row>")
            si r = 1
              inserer(lr, "</table:table-header-rows>")
            finsi
            inserer(corps, joindre(lr, ""))
          suivant
          inserer(corps, "</table:table>")
        finsi
      autrement
        inserer(corps, '<text:p text:style-name="' + ODT_PARA(lv, st, -1, 0, vrai) + '">' + signet + ODT_SPANS(lv, b.runs, st) + '</text:p>')
      fincas
    suivant
  suivant
  locale hd = ODT_PARA(lv, pg.stentete, -1, 0, vrai)
  locale fp = ODT_PARA(lv, pg.stpied, -1, 0, vrai)
  locale auto = {}
  pour chaque cle dans lv.ordrepara
    inserer(auto, '<style:style style:name="' + lv.para[cle] + '" style:family="paragraph" style:parent-style-name="Standard">' + cle + '</style:style>')
  suivant
  pour chaque cle dans lv.ordretexte
    inserer(auto, '<style:style style:name="' + lv.texte[cle] + '" style:family="text">' + cle + '</style:style>')
  suivant
  pour chaque s dans styles_tableaux
    inserer(auto, s)
  suivant
  inserer(auto, '<style:page-layout style:name="pm1"><style:page-layout-properties fo:page-width="' + NUM(pg.largeur) + 'mm" fo:page-height="' + ;
          NUM(pg.hauteur) + 'mm" style:print-orientation="' + sisinon(pg.paysage, "landscape", "portrait") + '" fo:margin-top="' + NUM(pg.haut * 0.55) + ;
          'mm" fo:margin-bottom="' + NUM(pg.bas * 0.55) + 'mm" fo:margin-left="' + NUM(pg.gauche) + 'mm" fo:margin-right="' + NUM(pg.droite) + 'mm"' + ;
          sisinon(pg.fond <> "", ' fo:background-color="' + pg.fond + '"', "") + '/><style:header-style><style:header-footer-properties fo:min-height="0mm" fo:margin-bottom="' + ;
          NUM(pg.haut * 0.45) + 'mm"/></style:header-style><style:footer-style><style:header-footer-properties fo:min-height="0mm" fo:margin-top="' + ;
          NUM(pg.bas * 0.45) + 'mm"/></style:footer-style></style:page-layout>')
  locale polices = {}
  pour chaque f, v dans lv.polices
    locale gen = "roman"
    si "mono" $ minuscule(f)
      gen = "modern"
    sinonsi "sans" $ minuscule(f)
      gen = "swiss"
    finsi
    inserer(polices, '<style:font-face style:name="' + XML(f) + '" svg:font-family="' + "'" + XML(f) + "'" + '" style:font-family-generic="' + gen + '"/>')
  suivant
  locale maitre = '<office:master-styles><style:master-page style:name="Standard" style:page-layout-name="pm1">'
  si pg.entete <> ""
    maitre = maitre + '<style:header><text:p text:style-name="' + hd + '">' + ODT_CHAMPS(pg.entete, doc) + '</text:p></style:header>'
  finsi
  si pg.pied <> ""
    maitre = maitre + '<style:footer><text:p text:style-name="' + fp + '">' + ODT_CHAMPS(pg.pied, doc) + '</text:p></style:footer>'
  finsi
  maitre = maitre + '</style:master-page></office:master-styles>'
  locale nl_ = car(10)
retourner '<?xml version="1.0" encoding="UTF-8"?>' + nl_ + ;
  '<office:document xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:style="urn:oasis:names:tc:opendocument:xmlns:style:1.0" ' + ;
  'xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0" xmlns:table="urn:oasis:names:tc:opendocument:xmlns:table:1.0" ' + ;
  'xmlns:fo="urn:oasis:names:tc:opendocument:xmlns:xsl-fo-compatible:1.0" xmlns:svg="urn:oasis:names:tc:opendocument:xmlns:svg-compatible:1.0" ' + ;
  'xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:meta="urn:oasis:names:tc:opendocument:xmlns:meta:1.0" ' + ;
  'office:version="1.3" office:mimetype="application/vnd.oasis.opendocument.text">' + nl_ + ;
  '<office:meta><dc:title>' + XML(doc.titre) + '</dc:title><dc:subject>' + XML(doc.projet) + '</dc:subject><meta:generator>wdnotes (Lexis+)</meta:generator></office:meta>' + nl_ + ;
  '<office:font-face-decls>' + joindre(polices, "") + '</office:font-face-decls>' + nl_ + ;
  '<office:styles><style:style style:name="Standard" style:family="paragraph"/></office:styles>' + nl_ + ;
  '<office:automatic-styles>' + nl_ + joindre(auto, nl_) + nl_ + '</office:automatic-styles>' + nl_ + maitre + nl_ + ;
  '<office:body><office:text>' + nl_ + joindre(corps, nl_) + nl_ + '</office:text></office:body>' + nl_ + '</office:document>' + nl_

&&
&& Markdown : toutes les notes du document en un seul fichier
&&

fonction MARKDOWN_UNIQUE(p, doc)
  locale out = {}
  pour chaque sec dans doc.sections
    locale txt = rognerd(p.notes[sec.id].texte)
    && décale les titres selon la profondeur pour garder la hiérarchie dans un seul fichier
    si sec.profondeur > 0
      locale lgs = LIGNES(txt)
      locale encode = faux
      pour i = 1 a #lgs
        si CLOTURE(lgs[i]).ok
          encode = non encode
        sinonsi non encode et NIVEAU_TITRE(lgs[i]) > 0
          locale niv = NIVEAU_TITRE(lgs[i])
          lgs[i] = repliquer("#", min(niv + sec.profondeur, 6) - niv) + lgs[i]
        finsi
      suivant
      txt = joindre(lgs, car(10))
    finsi
    inserer(out, '<a id="' + sec.id + '"></a>' + car(10) + car(10) + txt)
  suivant
retourner joindre(out, car(10) + car(10) + "---" + car(10) + car(10)) + car(10)
