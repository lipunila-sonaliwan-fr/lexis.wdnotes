&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : onglet ⬡ Graphe — les notes et leurs liens.
&&
&& Chaque note est une boîte : sa couleur est celle de son étiquette (sinon de sa branche),
&& la jauge mesure le nombre de liens, la pastille ★ marque la note principale. Les liens
&& [[…]] sont des flèches pleines, la hiérarchie de l'arbre des pointillés (masquables).
&& Glisser une boîte : la déplacer ; glisser le fond : la vue ; molette : zoom. Clic : la
&& fiche à droite ; double-clic : ouvrir la note. Glisser depuis la pastille du bord d'une
&& boîte vers une autre : crée le lien [[…]] dans la note de départ.
&& Disposition par forces (paquet document : document.disposer), déterministe.

fonction PALETTE_BRANCHES()
retourner {"#3b6ea5", "#c9a227", "#0f7b6c", "#7a2e2e", "#7b3fa0", "#e3740f", "#2d6cdf"}

procedure CONSTRUIRE_GRAPHE(page)
  globale diag, gfiche, ghier, lblgraphe, graphe_pos
  locale b = page:ajouter(ui.rangee())
  b.ancrage = "haut"
  b.marge = 3
  b.espacement = 2
  ghier = b:ajouter(ui.cases("Hiérarchie (pointillés)"))
  ghier:cocher(1, vrai)
  ghier.surchangement = @GRAPHE_HIER
  ESPACE_BARRE(b)
  OUTIL(b, "⟳ Recalculer", @GRAPHE_RECALCULER, "Refaire la disposition automatique")
  OUTIL(b, "−", @GRAPHE_MOINS, "Zoom arrière")
  OUTIL(b, "+", @GRAPHE_PLUS, "Zoom avant")
  OUTIL(b, "⤢ Ajuster", @GRAPHE_AJUSTER, "Tout faire tenir dans la vue")
  ESPACE_BARRE(b)
  lblgraphe = b:ajouter(ui.etiquette(""))
  lblgraphe.couleur = "#6B7280"
  locale sp = page:ajouter(ui.separateur{vertical = vrai, position = 0.72})
  sp.ancrage = "centre"
  diag = sp:ajouter(ui.diagramme{modifiable = vrai})
  diag.surselection = @GRAPHE_CHOIX
  diag.surdoubleclic = @GRAPHE_DOUBLE
  diag.surchangement = @GRAPHE_ACTION
  gfiche = sp:ajouter(ui.markdown("Cliquez une note du graphe."))
  gfiche.surselection = @GRAPHE_LIEN_FICHE
  graphe_pos = {}
retourner

&& Construit le graphe ; recalculer : nouvelle disposition (sinon positions gardées).
procedure GRAPHE_CONSTRUIRE(recalculer)
  globale graphe_pos, graphe_ids, graphe_ajuste
  si projet = nul
    retourner
  finsi
  locale avec_hier = ghier:coche(1)
  locale ordre = {}
  pour chaque id dans PREORDRE(projet)
    si id <> projet.lexique
      inserer(ordre, id)
    finsi
  suivant
  graphe_ids = {}
  pour chaque id dans ordre
    graphe_ids[id] = vrai
  suivant
  locale lns = LIENS(projet)
  locale degre = {}
  pour chaque id dans ordre
    degre[id] = 0
  suivant
  pour chaque l dans lns
    si graphe_ids[l.de] <> nul et graphe_ids[l.vers] <> nul
      degre[l.de] += 1
      degre[l.vers] += 1
    finsi
  suivant
  locale dmax = 1
  pour chaque id dans ordre
    dmax = max(dmax, degre[id])
  suivant
  && disposition par forces : liens (poids 1) et hiérarchie (0,6)
  si recalculer ou nbelements(graphe_pos) = 0 ou NOUVELLES_NOTES(ordre)
    locale nds = {}
    pour chaque id dans ordre
      locale x = {id = id, taille = 1 + degre[id]}
      si non recalculer et graphe_pos[id] <> nul
        x.x = graphe_pos[id].x
        x.y = graphe_pos[id].y
      finsi
      inserer(nds, x)
    suivant
    locale ls = {}
    pour chaque l dans lns
      si graphe_ids[l.de] <> nul et graphe_ids[l.vers] <> nul
        inserer(ls, {a = l.de, b = l.vers, poids = 1})
      finsi
    suivant
    pour chaque id dans ordre
      locale par = projet.notes[id].parent
      si par <> "" et graphe_ids[par] <> nul
        inserer(ls, {a = par, b = id, poids = 0.6})
      finsi
    suivant
    locale pos = document.disposer(nds, ls, {largeur = 900 + 40 * #ordre, hauteur = 620 + 25 * #ordre, iterations = 350})
    graphe_pos = {}
    pour chaque id dans ordre
      si pos[id] <> nul
        graphe_pos[id] = {x = pos[id].x, y = pos[id].y}
      finsi
    suivant
  finsi
  diag:vider()
  locale pal = PALETTE_BRANCHES()
  pour chaque id dans ordre
    locale n = projet.notes[id]
    locale c = COULEUR_ETIQUETTE(projet, id)
    si c = ""
      locale racine_id = CHAINE_IDS(projet, id)[1]
      c = pal[(max(INDICE(projet.racines, racine_id), 1) - 1) % #pal + 1]
    finsi
    locale sous = sisinon(#n.etiquettes > 0, "#" + joindre(n.etiquettes, " #"), "¶ " + FORMAT_EFFECTIF(projet, id))
    locale gp = graphe_pos[id]
    diag:noeud{id = id, titre = COUPER(n.titre, 30), soustitre = sous, forme = "boite", couleur = c, ;
               pastille = sisinon(id = projet.principale, "★", sisinon(degre[id] > 0, chaine(degre[id]), "")), ;
               jauge = degre[id] / dmax, x = sisinon(gp = nul, nul, gp.x), y = sisinon(gp = nul, nul, gp.y)}
  suivant
  pour chaque l dans lns
    si graphe_ids[l.de] <> nul et graphe_ids[l.vers] <> nul
      diag:lien{de = l.de, a = l.vers, fleche = vrai, couleur = "#0f7b6c", epaisseur = 1.6}
    finsi
  suivant
  si avec_hier
    pour chaque id dans ordre
      locale par = projet.notes[id].parent
      si par <> "" et graphe_ids[par] <> nul
        diag:lien{id = "h:" + id, de = par, a = id, fleche = faux, pointille = vrai, couleur = "#9aa3ae", epaisseur = 1}
      finsi
    suivant
  finsi
  si recalculer ou graphe_ajuste = nul
    diag:ajuster(45)
    graphe_ajuste = vrai
  finsi
  locale orph = 0
  pour chaque id dans ordre
    si degre[id] = 0
      orph += 1
    finsi
  suivant
  lblgraphe.libelle = #ordre + " notes · " + #lns + " liens · " + orph + " note(s) sans lien"
  si courant <> ""
    GRAPHE_SELECTION(courant)
  finsi
retourner

fonction NOUVELLES_NOTES(ordre)
  pour chaque id dans ordre
    si graphe_pos[id] = nul
      retourner vrai
    finsi
  suivant
retourner faux

procedure GRAPHE_SELECTION(id)
  essayer
    diag:selectionner(id)
  capturer e
  finessayer
  GRAPHE_FICHE(id)
retourner

procedure GRAPHE_FICHE(id)
  locale n = projet.notes[id]
  si n = nul
    retourner
  finsi
  locale sortants = LIENS_SORTANTS(projet, id)
  locale entrants = RETROLIENS(projet, id)
  locale md = {"## " + n.titre, "", "¶ **" + FORMAT_EFFECTIF(projet, id) + "** (" + ORIGINE_FORMAT(projet, id) + ")"}
  si #n.etiquettes > 0
    inserer(md, "")
    inserer(md, "#" + joindre(n.etiquettes, " #"))
  finsi
  inserer(md, "")
  inserer(md, "→ " + #sortants + " lien(s) sortant(s) · ← " + #entrants + " entrant(s)")
  inserer(md, "")
  inserer(md, "> " + EXTRAIT(n.texte, 260))
  inserer(md, "")
  inserer(md, "[✎ Éditer la note](wdn-ed:" + id + ")  ·  [◉ Consulter la note](wdn-co:" + id + ")")
  si #sortants > 0
    inserer(md, "")
    inserer(md, "**Cite** : " + LISTE_LIENS(sortants))
  finsi
  si #entrants > 0
    inserer(md, "")
    inserer(md, "**Citée par** : " + LISTE_LIENS(entrants))
  finsi
  gfiche.valeur = joindre(md, car(10))
retourner

fonction LISTE_LIENS(ids)
  locale r = {}
  pour chaque x dans ids
    inserer(r, "[" + projet.notes[x].titre + "](wdn-g:" + x + ")")
  suivant
retourner joindre(r, ", ")

procedure GRAPHE_CHOIX(ev)
  locale id = ev.texte
  si id <> nul et projet.notes[id] <> nul
    GRAPHE_FICHE(id)
  finsi
retourner

procedure GRAPHE_DOUBLE(ev)
  locale id = ev.texte
  si id <> nul et projet.notes[id] <> nul
    ALLER_NOTE(id, "graphe")
    vues.valeur = 1
  finsi
retourner

procedure GRAPHE_LIEN_FICHE(ev)
  locale u = ev.texte
  faire cas
  cas commencepar(u, "wdn-ed:")
    ALLER_NOTE(souschaine(u, 8), "graphe")
    vues.valeur = 1
  cas commencepar(u, "wdn-co:")
    ALLER_NOTE(souschaine(u, 8), "graphe")
    vues.valeur = 2
  cas commencepar(u, "wdn-g:")
    GRAPHE_SELECTION(souschaine(u, 7))
  fincas
retourner

&& Actions à la souris : déplacement (position gardée), nouveau lien (écrit dans la note).
procedure GRAPHE_ACTION(ev)
  locale x = diag:action()
  faire cas
  cas x.action = "deplace"
    pour chaque nd dans diag:noeuds()
      graphe_pos[nd.id] = {x = nd.x, y = nd.y}
    suivant
  cas x.action = "lien"
    si projet.notes[x.de] <> nul et projet.notes[x.a] <> nul et x.de <> x.a
      AJOUTER_LIEN_ECRIT(x.de, x.a)
    sinon
      GRAPHE_CONSTRUIRE(faux)
    finsi
  cas x.action = "supprimer"
    STATUT("Pour retirer un lien, modifiez le texte de la note (les liens sont écrits [[…]]).")
  fincas
retourner

procedure AJOUTER_LIEN_ECRIT(de, vers)
  SYNCHRONISER()
  locale n = projet.notes[de]
  locale cible = projet.notes[vers].titre
  locale lgs = LIGNES(rognerd(n.texte))
  locale derniere = lgs[#lgs]
  si commencepar(derniere, "Voir aussi :")
    lgs[#lgs] = rognerd(derniere) + ", [[" + cible + "]]"
  sinon
    inserer(lgs, "")
    inserer(lgs, "Voir aussi : [[" + cible + "]]")
  finsi
  n.texte = joindre(lgs, car(10)) + car(10)
  n.modifie = HORODATAGE_ISO()
  RECHARGER_EDITEURS({de})
  MARQUER_SALE()
  GRAPHE_CONSTRUIRE(faux)
  GRAPHE_FICHE(de)
  STATUT("Lien ajouté dans « " + n.titre + " » : [[" + cible + "]]")
retourner

procedure GRAPHE_HIER(ev)
  GRAPHE_CONSTRUIRE(faux)
retourner

procedure GRAPHE_RECALCULER(ev)
  GRAPHE_CONSTRUIRE(vrai)
retourner

procedure GRAPHE_PLUS(ev)
  diag:zoom(1.2)
retourner

procedure GRAPHE_MOINS(ev)
  diag:zoom(1 / 1.2)
retourner

procedure GRAPHE_AJUSTER(ev)
  diag:ajuster(45)
retourner
