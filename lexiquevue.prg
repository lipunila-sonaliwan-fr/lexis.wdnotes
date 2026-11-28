&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : panneau de droite — Termes, Familles (lexique du projet) et Plan de la note.
&&
&& Exploration en trois clics, du général au détail : un terme (ou une famille) -> les notes
&& qui l'emploient -> les lignes de la note ; double-clic sur une ligne : la note s'ouvre à
&& cette ligne. ◂ Retour remonte d'un niveau. Un clic sur un en-tête de colonne trie.

procedure CONSTRUIRE_LEXIQUE_VUE(h)
  globale lexonglets, ftermes, gtermes, gfamilles, lplan, lex, lexdet
  lexonglets = h:ajouter(ui.onglets())
  lexonglets.ancrage = "centre"
  && Termes
  locale pterm = lexonglets:ajouterpage("Termes", "bordure")
  ftermes = pterm:ajouter(ui.saisie{indication = "Filtrer les termes…"})
  ftermes.ancrage = "haut"
  ftermes.surchangement = @TERMES_FILTRE
  locale st = pterm:ajouter(ui.separateur{vertical = faux, position = 0.45})
  st.ancrage = "centre"
  gtermes = st:ajouter(ui.grille())
  gtermes:ajoutercolonne{nom = "terme", titre = "Terme", largeur = 170}
  gtermes:ajoutercolonne{nom = "occ", titre = "Occ.", genre = "nombre", largeur = 60}
  gtermes:ajoutercolonne{nom = "fam", titre = "Famille", largeur = 120}
  gtermes.surselection = @TERME_CHOIX
  lexdet = {}
  lexdet.termes = DETAIL_LEXIQUE(st, "Cliquez un terme pour voir les notes qui l'utilisent.")
  && Familles
  locale pf = lexonglets:ajouterpage("Familles", "bordure")
  locale sf = pf:ajouter(ui.separateur{vertical = faux, position = 0.4})
  sf.ancrage = "centre"
  gfamilles = sf:ajouter(ui.grille())
  gfamilles:ajoutercolonne{nom = "famille", titre = "Famille", largeur = 160}
  gfamilles:ajoutercolonne{nom = "mots", titre = "Mots", genre = "nombre", largeur = 56}
  gfamilles:ajoutercolonne{nom = "occ", titre = "Occ.", genre = "nombre", largeur = 60}
  gfamilles.surselection = @FAMILLE_CHOIX
  lexdet.familles = DETAIL_LEXIQUE(sf, "Cliquez une famille pour voir les notes qui l'utilisent. Les familles viennent de la note lexique ◈.")
  && Plan de la note
  locale pp = lexonglets:ajouterpage("Plan", "bordure")
  lplan = pp:ajouter(ui.liste())
  lplan.ancrage = "centre"
  lplan.surselection = @PLAN_CHOIX
retourner

&& Détail (notes puis lignes) sous une grille : {lbl, grille, niveau, mots, libelle, note}.
fonction DETAIL_LEXIQUE(sep, aide)
  locale c = sep:ajouter(ui.conteneur("bordure"))
  locale haut_ = c:ajouter(ui.rangee())
  haut_.ancrage = "haut"
  haut_.marge = 2
  locale bret = OUTIL(haut_, "◂ Retour", @LEXIQUE_RETOUR, "Remonter d'un niveau (des lignes aux notes)")
  locale lbl = haut_:ajouter(ui.etiquette(aide))
  lbl.poids = 1
  lbl.couleur = "#6B7280"
  locale g = c:ajouter(ui.grille())
  g.ancrage = "centre"
  g:ajoutercolonne{nom = "quoi", titre = "Note", largeur = 150}
  g:ajoutercolonne{nom = "occ", titre = "Occ.", genre = "nombre", largeur = 50}
  g:ajoutercolonne{nom = "texte", titre = "Extrait", largeur = 420}
  g:ajoutercolonne{nom = "cle", titre = "", largeur = 1}
  g.surselection = @DETAIL_CHOIX
  g.surdoubleclic = @DETAIL_DOUBLE
retourner {lbl = lbl, grille = g, retour = bret, niveau = 0, mots = {}, libelle = "", note = "", aide = aide}

procedure LEXIQUE_RAFRAICHIR
  globale lex, familles_signature
  si projet = nul
    retourner
  finsi
  && en tâche de fond quand c'est possible (tachefond.prg) : la réponse remplit les grilles
  si TACHE_PROJET()
    retourner
  finsi
  lex = CONSTRUIRE_LEXIQUE(projet)
  TERMES_REMPLIR()
  locale lf = {}
  pour chaque f dans STATS_FAMILLES(lex)
    inserer(lf, {f.nom, f.nbmots, f.occurrences})
  suivant
  GRILLE_REMPLACER(gfamilles, lf)
  familles_signature = nul
  pour chaque d dans {lexdet.termes, lexdet.familles}
    si d.niveau > 0
      DETAIL_AFFICHER(d)
    finsi
  suivant
retourner

procedure TERMES_REMPLIR
  globale termes_signature
  locale rangs_ = {}
  pour chaque x dans MOTS_TRIES(lex, ftermes.valeur, vrai)
    locale fams = lex.motfamilles[x.mot]
    inserer(rangs_, {x.mot, x.total, sisinon(fams = nul, FAMILLE_ISOLEE(), joindre(fams, ", "))})
    si #rangs_ >= 2000
      sortir
    finsi
  suivant
  GRILLE_REMPLACER(gtermes, rangs_)
  && la prochaine réponse de la tâche de fond remplira de nouveau la grille
  termes_signature = nul
retourner

procedure TERMES_FILTRE(ev)
  si lex <> nul
    TERMES_REMPLIR()
  finsi
retourner

procedure TERME_CHOIX(ev)
  si ev.index = nul ou ev.index < 1
    retourner
  finsi
  locale m = gtermes:cellule(ev.index, "terme")
  si m = nul ou m = ""
    retourner
  finsi
  locale d = lexdet.termes
  d.niveau = 1
  d.mots = {m}
  d.libelle = "Terme « " + m + " »"
  DETAIL_AFFICHER(d)
retourner

procedure FAMILLE_CHOIX(ev)
  si ev.index = nul ou ev.index < 1
    retourner
  finsi
  locale nom = gfamilles:cellule(ev.index, "famille")
  pour chaque f dans lex.familles
    si f.nom = nom
      locale d = lexdet.familles
      d.niveau = 1
      d.mots = f.mots
      locale apercu = {}
      pour i = 1 a min(6, #f.mots)
        inserer(apercu, f.mots[i])
      suivant
      d.libelle = "Famille « " + nom + " » (" + joindre(apercu, ", ") + sisinon(#f.mots > 6, "…", "") + ")"
      DETAIL_AFFICHER(d)
      retourner
    finsi
  suivant
retourner

&& Niveau 1 : les notes qui emploient les mots ; niveau 2 : les lignes d'une note.
procedure DETAIL_AFFICHER(d)
  locale g = d.grille
  g:vider()
  si d.niveau = 1
    locale notes_ = NOTES_POUR(lex, d.mots)
    d.lbl.libelle = d.libelle + " — " + #notes_ + " note(s)"
    pour chaque x dans notes_
      si projet.notes[x.id] <> nul
        g:ajouterligne(projet.notes[x.id].titre, x.nb, UNE_LIGNE(EXTRAIT(projet.notes[x.id].texte, 120)), x.id)
      finsi
    suivant
  sinonsi d.niveau = 2
    si projet.notes[d.note] = nul
      d.niveau = 1
      DETAIL_AFFICHER(d)
      retourner
    finsi
    locale lgs = LIGNES_POUR(projet, d.note, d.mots)
    d.lbl.libelle = d.libelle + " — « " + projet.notes[d.note].titre + " » : " + #lgs + " ligne(s) ; double-clic : ouvrir"
    pour chaque x dans lgs
      g:ajouterligne("L" + x.ligne, x.nb, COUPER(UNE_LIGNE(x.texte), 200), chaine(x.ligne))
    suivant
  sinon
    d.lbl.libelle = d.aide
  finsi
retourner

fonction DETAIL_DE(ev)
  pour chaque d dans {lexdet.termes, lexdet.familles}
    si ev.id = d.grille ou ev.id = d.retour
      retourner d
    finsi
  suivant
retourner nul

procedure DETAIL_CHOIX(ev)
  locale d = DETAIL_DE(ev)
  si d = nul ou ev.index = nul ou ev.index < 1
    retourner
  finsi
  si d.niveau = 1
    d.note = d.grille:cellule(ev.index, "cle")
    d.niveau = 2
    DETAIL_AFFICHER(d)
  finsi
retourner

procedure DETAIL_DOUBLE(ev)
  locale d = DETAIL_DE(ev)
  si d = nul ou ev.index = nul ou ev.index < 1
    retourner
  finsi
  si d.niveau = 2
    locale ln = nombre(d.grille:cellule(ev.index, "cle"))
    ALLER_NOTE(d.note, "lexique")
    vues.valeur = 1
    ALLER_LIGNE(ln)
  sinonsi d.niveau = 1
    ALLER_NOTE(d.grille:cellule(ev.index, "cle"), "lexique")
  finsi
retourner

procedure LEXIQUE_RETOUR(ev)
  locale d = DETAIL_DE(ev)
  si d = nul
    retourner
  finsi
  d.niveau = max(0, d.niveau - 1)
  DETAIL_AFFICHER(d)
retourner
