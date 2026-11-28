&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : onglet ✎ Conception — éditeur Markdown à onglets (une note par onglet),
&& barre Markdown, plan de la note, recherche et remplacement.
&&
&& L'éditeur travaille directement sur les fichiers notes/<id>.md du projet : coloration
&& Markdown, numéros de ligne, minicarte, annuler / rétablir, complétion des titres de notes
&& (liens [[…]]). Le premier « # Titre » d'une note est son titre : le changer renomme la note
&& (et met à jour les liens des autres notes) à l'enregistrement.

fonction SPECS_BARRE_MD()
retourner {{"H1", "h1", "Titre 1  (# )"}, {"H2", "h2", "Titre 2  (## )"}, {"H3", "h3", "Titre 3  (### )"}, "|", ;
           {"G", "bold", "Gras **texte**  (Ctrl+B)"}, {"I", "italic", "Italique *texte*  (Ctrl+I)"}, ;
           {"S", "strike", "Barré ~~texte~~"}, {"</>", "code", "Code `texte`"}, "|", ;
           {"❝", "quote", "Citation (> )"}, {"•", "ul", "Liste à puces (- )"}, {"1.", "ol", "Liste numérotée (1. )"}, ;
           {"☐", "task", "Tâche (- [ ] )"}, "|", ;
           {"Lien", "url", "Lien web [texte](adresse)"}, {"[[Note]]", "note", "Lien vers une note (Ctrl+K)"}, ;
           {"Image", "image", "Image ![légende](fichier) — copiée dans le dossier images/ du projet"}, ;
           {"Table", "table", "Tableau"}, {"```", "fence", "Bloc de code"}, {"—", "hr", "Filet horizontal"}, ;
           {"Saut", "break", "Saut de page (\\pagebreak)"}, "|", ;
           {"::: Bloc", "div", "Bloc stylé par une balise du modèle (::: balise … :::)"}, ;
           {"[ ]{.}", "span", "Passage stylé par une balise en ligne ([texte]{.balise})"}, ;
           {"{ }", "attrs", "Ajouter des instructions { … } à la ligne"}}

procedure CONSTRUIRE_CONCEPTION(page)
  globale ed, bandeau, boutons_md
  locale haut_ = page:ajouter(ui.colonne())
  haut_.ancrage = "haut"
  haut_.marge = 0
  haut_.espacement = 0
  locale bmd = haut_:ajouter(ui.rangee())
  bmd.marge = 3
  bmd.espacement = 1
  boutons_md = {}
  pour chaque sp dans SPECS_BARRE_MD()
    si sp = "|"
      ESPACE_BARRE(bmd)
    sinon
      locale b = OUTIL(bmd, sp[1], @BOUTON_MD, sp[3])
      inserer(boutons_md, {ctl = b, action = sp[2]})
    finsi
  suivant
  ESPACE_BARRE(bmd)
  OUTIL(bmd, "⌕ Remplacer", @CMD_REMPLACER, "Rechercher et remplacer dans la note (Ctrl+R) ; F3 / Maj+F3 : suivant / précédent")
  bandeau = haut_:ajouter(ui.etiquette(""))
  bandeau.couleur = "#6B7280"
  ed = page:ajouter(ui.editeur{minicarte = reglages.minicarte = vrai, numeros = "simples"})
  ed.ancrage = "centre"
  ed.surselection = @SIGNAL_ED
  ed.surchangement = @MODIF_ED
  ed:accueil({"wdnotes", "Choisissez une note dans l'arbre, ou créez-en une (Ctrl+N)."})
  si reglages.taille <> nul et reglages.taille > 0
    ed:taillepolice(reglages.taille)
  finsi
retourner

procedure BOUTON_MD(ev)
  pour chaque b dans boutons_md
    si ev.id = b.ctl
      MD_ACTION(b.action)
      retourner
    finsi
  suivant
retourner

fonction CHEMIN_NOTE(id)
retourner fichier.joindre(projet.dossier, "notes", id + ".md")

fonction TITRE_ONGLET(id)
retourner COUPER(projet.notes[id].titre, 28)

&& Ouvre (ou active) la note dans un onglet de l'éditeur.
procedure OUVRIR_DANS_EDITEUR(id)
  globale maj_ui
  locale uid = note_uid[id]
  maj_ui = vrai
  si uid = nul
    locale chemin = CHEMIN_NOTE(id)
    && le texte du projet fait foi (une note neuve n'a pas encore de fichier)
    si non fichier.existe(chemin) ou fichier.lire(chemin) <> projet.notes[id].texte
      ENREGISTRER_NOTE(projet, id)
    finsi
    essayer
      uid = ed:ouvrir(chemin)
    capturer e
      maj_ui = faux
      STATUT("Impossible d'ouvrir la note : " + e)
      retourner
    finessayer
    ed:titre(TITRE_ONGLET(id), uid)
    ed:langage("markdown", uid)
    uid_note[uid] = id
    note_uid[id] = uid
    LIMITER_ONGLETS(id)
  sinon
    ed:activer(uid)
  finsi
  maj_ui = faux
retourner

&& Au-delà de 12 onglets, ferme les plus anciens (déjà enregistrés).
procedure LIMITER_ONGLETS(garder)
  locale docs = ed:documents()
  si #docs <= 12
    retourner
  finsi
  SYNCHRONISER()
  pour chaque d dans docs
    si #ed:documents() <= 12
      sortir
    finsi
    locale id = uid_note[d.uid]
    si id <> garder et id <> courant
      FERMER_NOTE_EDITEUR(id)
    finsi
  suivant
retourner

procedure FERMER_NOTE_EDITEUR(id)
  globale maj_ui
  locale uid = note_uid[id]
  si uid <> nul
    maj_ui = vrai
    essayer
      ed:fermer(uid)
    capturer e
    finessayer
    maj_ui = faux
    uid_note[uid] = nul
    note_uid[id] = nul
  finsi
retourner

procedure FERMER_DOCUMENTS
  pour chaque uid, id dans copier(uid_note)
    FERMER_NOTE_EDITEUR(id)
  suivant
retourner

&& Texte des éditeurs -> projet ; un titre « # … » changé renomme la note.
procedure SYNCHRONISER
  si projet = nul
    retourner
  finsi
  locale titres = faux
  pour chaque uid, id dans copier(uid_note)
    locale n = projet.notes[id]
    si n = nul
      boucler
    finsi
    locale txt = nul
    essayer
      txt = ed:texte(uid)
    capturer e
      txt = nul
    finessayer
    si txt <> nul et txt <> n.texte
      n.texte = txt
      n.modifie = HORODATAGE_ISO()
      MARQUER_SALE()
      locale t = TITRE_DU_TEXTE(txt)
      si t <> nul et t <> "" et t <> n.titre
        locale ch = RENOMMER_NOTE(projet, id, t, vrai)
        ENLEVER(ch, id)
        RECHARGER_EDITEURS(ch)
        ed:titre(TITRE_ONGLET(id), uid)
        titres = vrai
      finsi
    finsi
  suivant
  si titres
    ARBRE_NOTES()
    TRACER_ARIANE()
    NOMS_COMPLETION()
    BANDEAU_NOTE()
  finsi
retourner

&& Notes dont le texte a changé par programme (renommage) : éditeurs remis à jour.
procedure RECHARGER_EDITEURS(ids)
  globale maj_ui
  pour chaque id dans ids
    locale uid = note_uid[id]
    si uid <> nul et projet.notes[id] <> nul
      maj_ui = vrai
      ed:fixertexte(projet.notes[id].texte, uid)
      maj_ui = faux
    finsi
  suivant
retourner

&& Complétion de l'éditeur : les titres des notes (liens [[…]]).
procedure NOMS_COMPLETION
  locale l = {}
  pour chaque id dans PREORDRE(projet)
    inserer(l, projet.notes[id].titre + car(9) + "note")
  suivant
  essayer
    ed:noms(l)
  capturer e
  finessayer
retourner

procedure BANDEAU_NOTE
  locale n = NOTE_COURANTE()
  si n = nul
    bandeau.libelle = ""
    retourner
  finsi
  locale t = "  " + n.titre + "   ·   ¶ " + FORMAT_EFFECTIF(projet, courant) + " (" + ORIGINE_FORMAT(projet, courant) + ")"
  si #n.etiquettes > 0
    t = t + "   ·   #" + joindre(n.etiquettes, "  #")
  finsi
  bandeau.libelle = t
  locale c = COULEUR_ETIQUETTE(projet, courant)
  bandeau.couleur = sisinon(c <> "", c, "#6B7280")
retourner

&&
&& Signaux de l'éditeur
&&

procedure SIGNAL_ED(ev)
  globale ligne_curseur, note_curseur
  locale s = ev.texte
  faire cas
  cas commencepar(s, "pos:")
    locale c = ed:curseur()
    lblpos.libelle = "Ln " + c.ligne + ", Col " + c.colonne
    && mémorisé pour ouvrir la consultation sur la page du curseur
    ligne_curseur = c.ligne
    note_curseur = courant
  cas commencepar(s, "doc:")
    si maj_ui
      retourner
    finsi
    locale id = uid_note[nombre(souschaine(s, 5))]
    si id <> nul et id <> courant
      ALLER_NOTE(id, "editeur")
    finsi
  cas commencepar(s, "cmd:close:")
    locale uid = nombre(souschaine(s, 11))
    SYNCHRONISER()
    locale id = uid_note[uid]
    si id <> nul
      FERMER_NOTE_EDITEUR(id)
    sinon
      ed:fermer(uid)
    finsi
  cas s = "cmd:findnext"
    CHERCHER_SUIVANT(faux)
  cas s = "cmd:findprev"
    CHERCHER_SUIVANT(vrai)
  cas s = "cmd:goto"
    locale l = ui.demander("Aller à la ligne :", "")
    si l <> nul et nombre(l) <> nul
      ALLER_LIGNE(nombre(l))
    finsi
  cas s = "cmd:fontbigger" ou s = "cmd:fontsmaller" ou s = "cmd:fontreset"
    locale t = sisinon(reglages.taille = nul ou reglages.taille = 0, 14, reglages.taille)
    faire cas
    cas s = "cmd:fontbigger"
      t = min(t + 1, 32)
    cas s = "cmd:fontsmaller"
      t = max(t - 1, 9)
    autrement
      t = 14
    fincas
    reglages.taille = t
    ed:taillepolice(t)
  fincas
retourner

procedure MODIF_ED(ev)
  globale derniere_frappe, a_rafraichir, lex_a_rafraichir
  si maj_ui
    retourner
  finsi
  derniere_frappe = systeme.horloge()
  a_rafraichir = vrai
  lex_a_rafraichir = vrai
  MARQUER_SALE()
retourner

&& Après une pause de frappe : barre d'état et plan de la note.
procedure APRES_FRAPPE
  && avec le fil de travail : compte des mots, liens sortants et plan calculés en tâche de fond
  si TACHE_NOTE()
    retourner
  finsi
  INFOS_NOTE()
  PLAN_NOTE()
retourner

procedure ALLER_LIGNE(n)
  essayer
    ed:aller(n, 1)
    ed:focus()
  capturer e
  finessayer
retourner

fonction TEXTE_COURANT()
  si courant <> "" et note_uid[courant] <> nul
    retourner ed:texte(note_uid[courant])
  finsi
  locale n = NOTE_COURANTE()
retourner sisinon(n = nul, "", n.texte)

&&
&& Barre Markdown
&&

procedure MD_ACTION(action)
  si courant = "" ou note_uid[courant] = nul
    STATUT("Ouvrez d'abord une note dans l'éditeur.")
    retourner
  finsi
  vues.valeur = 1
  faire cas
  cas action = "h1" ou action = "h2" ou action = "h3" ou action = "quote" ou action = "ul" ou action = "ol" ou action = "task"
    PREFIXER_LIGNES(action)
  cas action = "bold"
    ENTOURER("**", "**", "texte")
  cas action = "italic"
    ENTOURER("*", "*", "texte")
  cas action = "strike"
    ENTOURER("~~", "~~", "texte")
  cas action = "code"
    ENTOURER("`", "`", "code")
  cas action = "url"
    locale sel = ed:selection()
    ed:inserer("[" + sisinon(sel <> "", sel, "texte du lien") + "](https://)")
  cas action = "note"
    INSERER_LIEN_NOTE()
  cas action = "image"
    INSERER_IMAGE()
  cas action = "table"
    ed:inserer(car(10) + "| Colonne 1 | Colonne 2 | Colonne 3 |" + car(10) + "|---|:---:|---:|" + car(10) + ;
               "| texte | texte | texte |" + car(10))
  cas action = "fence"
    ENCADRER_LIGNES("```", "```", "code")
  cas action = "hr"
    ed:inserer(car(10) + "---" + car(10))
  cas action = "break"
    ed:inserer(car(10) + "\\pagebreak" + car(10))
  cas action = "div"
    locale nom = CHOISIR_BALISE(faux, faux)
    si nom <> nul
      ENCADRER_LIGNES("::: " + nom, ":::", "Paragraphe mis en forme par la balise « " + nom + " ».")
    finsi
  cas action = "span"
    locale nom = CHOISIR_BALISE(vrai, faux)
    si nom <> nul
      locale sel = ed:selection()
      ed:inserer("[" + sisinon(sel <> "", sel, "texte") + "]{." + nom + "}")
    finsi
  cas action = "attrs"
    INSTRUCTIONS_LIGNE()
  fincas
  MODIF_ED(nul)
retourner

procedure ENTOURER(m1, m2, exemple)
  locale sel = ed:selection()
  si sel = ""
    ed:inserer(m1 + exemple + m2)
  sinonsi #sel > #m1 + #m2 et commencepar(sel, m1) et finitpar(sel, m2)
    ed:inserer(souschaine(sel, #m1 + 1, #sel - #m1 - #m2))
  sinon
    ed:inserer(m1 + sel + m2)
  finsi
retourner

&& Lignes concernées par la sélection : {debut, fin, lignes, curseur}.
fonction LIGNES_SELECTION()
  locale lgs = LIGNES(ed:texte())
  locale c = ed:curseur()
  locale sel = ed:selection()
  locale nb = sisinon(sel = "", 1, #decouper(sel, car(10)))
  locale d = c.ligne
  locale f = c.ligne
  si nb > 1
    locale premiere = rogner(decouper(sel, car(10))[1])
    si c.ligne - nb + 1 >= 1 et position(premiere, lgs[c.ligne - nb + 1]) > 0
      d = c.ligne - nb + 1
    sinon
      f = min(#lgs, c.ligne + nb - 1)
    finsi
  finsi
retourner {debut = d, fin = f, lignes = lgs, curseur = c}

procedure REMPLACER_TEXTE(lgs, c)
  ed:fixertexte(joindre(lgs, car(10)))
  ed:aller(c.ligne, c.colonne)
retourner

&& Contenu d'une ligne sans sa marque de liste, de tâche, de citation ou de titre.
fonction CONTENU_LIGNE(l)
  locale niv = NIVEAU_TITRE(l)
  si niv > 0
    retourner rogner(souschaine(rognerg(l), niv + 1))
  finsi
  si EST_CITATION(l)
    locale t = souschaine(rognerg(l), 2)
    retourner sisinon(commencepar(t, " "), souschaine(t, 2), t)
  finsi
  locale mk = MARQUE_LISTE(l)
  si mk.ok
    locale t = souschaine(l, mk.largeur + 1)
    si commencepar(t, "[ ] ") ou commencepar(minuscule(t), "[x] ")
      t = souschaine(t, 5)
    finsi
    retourner t
  finsi
retourner rognerg(l)

fonction BASCULER_PREFIXE(l, genre, rang)
  locale corps = CONTENU_LIGNE(l)
  locale mk = MARQUE_LISTE(l)
  locale t = souschaine(l, mk.largeur + 1)
  locale est_tache = mk.ok et (commencepar(t, "[ ] ") ou commencepar(minuscule(t), "[x] "))
  faire cas
  cas genre = "h1" ou genre = "h2" ou genre = "h3"
    locale n = nombre(droite(genre, 1))
    si NIVEAU_TITRE(l) = n
      retourner corps
    finsi
    retourner repliquer("#", n) + " " + corps
  cas genre = "quote"
    si EST_CITATION(l)
      retourner corps
    finsi
    retourner "> " + l
  cas genre = "ul"
    si mk.ok et non mk.ordonnee et non est_tache
      retourner corps
    finsi
    retourner "- " + corps
  cas genre = "ol"
    si mk.ok et mk.ordonnee
      retourner corps
    finsi
    retourner chaine(rang) + ". " + corps
  cas genre = "task"
    si est_tache
      retourner corps
    finsi
    retourner "- [ ] " + corps
  fincas
retourner l

procedure PREFIXER_LIGNES(genre)
  locale ls = LIGNES_SELECTION()
  pour i = ls.debut a ls.fin
    ls.lignes[i] = BASCULER_PREFIXE(ls.lignes[i], genre, i - ls.debut + 1)
  suivant
  REMPLACER_TEXTE(ls.lignes, ls.curseur)
retourner

procedure ENCADRER_LIGNES(ouvrant, marque_fin, exemple)
  locale sel = ed:selection()
  si sel = ""
    ed:inserer(car(10) + ouvrant + car(10) + exemple + car(10) + marque_fin + car(10))
    retourner
  finsi
  locale ls = LIGNES_SELECTION()
  inserer(ls.lignes, marque_fin, ls.fin + 1)
  inserer(ls.lignes, ouvrant, ls.debut)
  REMPLACER_TEXTE(ls.lignes, ls.curseur)
retourner

procedure INSERER_LIEN_NOTE
  locale sel = ed:selection()
  locale libs = {}
  locale ids = {}
  pour chaque id dans PREORDRE(projet)
    si id <> courant
      inserer(libs, repliquer("    ", PROFONDEUR(projet, id)) + projet.notes[id].titre)
      inserer(ids, id)
    finsi
  suivant
  locale k = CHOISIR("Lien vers une note", "Choisissez la note à relier :", libs)
  si k > 0
    locale t = projet.notes[ids[k]].titre
    ed:inserer("[[" + t + sisinon(sel <> "" et sel <> t, "|" + sel, "") + "]]")
    INFOS_NOTE()
  finsi
retourner

procedure INSERER_IMAGE
  locale f = ui.ouvrirfichier{titre = "Choisir une image", filtre = "Images|*.png;*.jpg;*.jpeg;*.gif;*.bmp;*.svg"}
  si f = nul
    retourner
  finsi
  locale nom = fichier.nom(f)
  locale rel = "images/" + nom
  locale dest = fichier.joindre(projet.dossier, "images", nom)
  si fichier.absolu(f) <> fichier.absolu(dest)
    fichier.creerdossier(fichier.joindre(projet.dossier, "images"))
    fichier.copier(f, dest)
  finsi
  locale sel = ed:selection()
  locale leg = sisinon(sel <> "", sel, gauche(nom, #nom - #fichier.extension(nom)))
  ed:inserer(car(10) + "![" + leg + "](" + rel + "){largeur: 80%}" + car(10))
  STATUT("Image copiée dans le projet : " + rel)
retourner

&& Balises du modèle : en ligne (enligne = vrai), de bloc (faux) ; avec « Instructions libres… ».
fonction CHOISIR_BALISE(enligne, libres)
  locale t = MODELE(projet)
  locale noms = {}
  pour chaque b dans t.balises
    si libres ou b.enligne = enligne
      inserer(noms, b.nom)
    finsi
  suivant
  si libres
    inserer(noms, "Instructions libres…")
  finsi
  locale k = CHOISIR(sisinon(enligne, "Balise en ligne", "Balise de bloc"), "Balises du modèle « " + t.nom + " » :", noms)
  si k = 0
    retourner nul
  finsi
retourner noms[k]

procedure INSTRUCTIONS_LIGNE
  locale nom = CHOISIR_BALISE(faux, vrai)
  si nom = nul
    retourner
  finsi
  locale ajout = "." + nom
  si nom = "Instructions libres…"
    ajout = ui.demander("Instructions à ajouter à la ligne (ex. color: #a33; size: 14; align: center) :", "")
    si ajout = nul ou rogner(ajout) = ""
      retourner
    finsi
  finsi
  locale ls = LIGNES_SELECTION()
  locale l = ls.lignes[ls.curseur.ligne]
  locale sa = SEPARER_ATTRS(l)
  si sa.trouve
    ls.lignes[ls.curseur.ligne] = sa.corps + " {" + rogner(sa.attrs) + "; " + ajout + "}"
  sinon
    ls.lignes[ls.curseur.ligne] = rognerd(l) + " {" + ajout + "}"
  finsi
  REMPLACER_TEXTE(ls.lignes, ls.curseur)
retourner

&&
&& Rechercher / remplacer dans la note
&&

procedure CMD_REMPLACER(ev)
  REMPLACER_DANS_NOTE()
retourner

procedure REMPLACER_DANS_NOTE
  globale derniere_recherche
  si courant = "" ou note_uid[courant] = nul
    retourner
  finsi
  vues.valeur = 1
  locale sel = ed:selection()
  locale r = ui.rechercher{texte = sisinon(sel <> "" et position(car(10), sel) = 0, sel, ;
                           sisinon(derniere_recherche = nul, "", derniere_recherche.texte)), remplacer = vrai}
  si r = nul
    retourner
  finsi
  derniere_recherche = r
  locale opts = {casse = r.casse, motentier = r.motentier, arriere = r.arriere}
  faire cas
  cas r.action = "remplacer"
    ed:remplacer(r.texte, r.remplacement, opts)
  cas r.action = "toutremplacer"
    locale n = ed:remplacertout(r.texte, r.remplacement, opts)
    STATUT(n + " remplacement(s).")
  autrement
    si non ed:chercher(r.texte, opts)
      STATUT("« " + r.texte + " » introuvable dans la note.")
    finsi
  fincas
retourner

procedure CHERCHER_SUIVANT(arriere)
  si derniere_recherche = nul
    REMPLACER_DANS_NOTE()
    retourner
  finsi
  locale opts = {casse = derniere_recherche.casse, motentier = derniere_recherche.motentier, arriere = arriere}
  si non ed:chercher(derniere_recherche.texte, opts)
    STATUT("« " + derniere_recherche.texte + " » : plus d'occurrence.")
  finsi
retourner

&&
&& Plan de la note (titres) : panneau de droite, onglet Plan
&&

procedure PLAN_NOTE
  && calcul en tâche de fond quand le fil de travail est disponible (tachefond.prg)
  si TACHE_NOTE()
    retourner
  finsi
  PLAN_APPLIQUER(PLAN_ITEMS(TEXTE_COURANT()))
retourner

&& Remplit l'onglet Plan, seulement si les titres ont changé (pas de travail d'interface
&& pendant la frappe d'un paragraphe).
procedure PLAN_APPLIQUER(items)
  globale plan_lignes, plan_signature
  locale parts = {}
  pour chaque it dans items
    inserer(parts, it.ligne + ":" + it.libelle)
  suivant
  locale sig = joindre(parts, car(10))
  si sig = plan_signature et plan_lignes <> nul
    retourner
  finsi
  plan_signature = sig
  lplan:vider()
  plan_lignes = {}
  pour chaque it dans items
    lplan:ajouter(it.libelle)
    inserer(plan_lignes, it.ligne)
  suivant
retourner

procedure PLAN_CHOIX(ev)
  si ev.index >= 1 et ev.index <= #plan_lignes
    vues.valeur = 1
    ALLER_LIGNE(plan_lignes[ev.index])
  finsi
retourner
