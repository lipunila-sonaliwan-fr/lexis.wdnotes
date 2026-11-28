&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : travaux en tâche de fond (lexique, compte des mots, liens, plan).
&&
&& Un fil d'exécution (paquet fil : interpréteur séparé, messages) calcule pendant que l'on
&& tape : la saisie ne s'arrête plus le temps de recompter les mots de tout le projet.
&&   « projet » : lexique (Termes, Familles), nombre de rétroliens de chaque note ;
&&   « note »   : mots, liens sortants et plan de la note courante.
&& Le programme principal envoie une demande, puis relève les réponses à chaque tic de la
&& minuterie (TACHES_RELEVER) ; seule la réponse à la dernière demande est appliquée. Une
&& seule demande « projet » à la fois : la suivante attend la réponse (lex_attente).
&& Sans le paquet fil (ou si le fil s'arrête), les calculs se font comme avant, directement.

&& Code du fil : boucle de travail, puis les modules de calcul (fonctions seulement).
fonction CODE_FIL_TRAVAIL()
  locale boucle = [[
&& fil de travail de wdnotes
locale projet_fil = nul
tantque vrai
  locale m = fil.recevoir(0.5)
  si m = nul
    boucler
  finsi
  si m.genre = "fin"
    sortir
  finsi
  essayer
    si m.genre = "projet"
      projet_fil = m.projet
      locale lx = CONSTRUIRE_LEXIQUE(projet_fil)
      locale termes = {}
      locale sigt = {}
      locale n = 0
      pour chaque x dans MOTS_TRIES(lx, m.filtre, vrai)
        locale fams = lx.motfamilles[x.mot]
        locale nf = FAMILLE_ISOLEE()
        si fams <> nul
          nf = joindre(fams, ", ")
        finsi
        inserer(termes, {x.mot, x.total, nf})
        inserer(sigt, x.mot + "=" + x.total + "=" + nf)
        n += 1
        si n >= 2000
          sortir
        finsi
      suivant
      locale fams_ = {}
      locale sigf = {}
      pour chaque f dans STATS_FAMILLES(lx)
        inserer(fams_, {f.nom, f.nbmots, f.occurrences})
        inserer(sigf, f.nom + "=" + f.nbmots + "=" + f.occurrences)
      suivant
      locale retro = {}
      pour chaque l dans LIENS(projet_fil)
        retro[l.vers] = sisinon(retro[l.vers] = nul, 1, retro[l.vers] + 1)
      suivant
      && lignes des grilles et leurs signatures préparées ici : le programme principal n'a
      && plus qu'à comparer et, si besoin, remplacer les lignes en un appel
      fil.envoyer({genre = "projet", gen = m.gen, filtre = m.filtre, lex = lx, termes = termes, ;
                   sig_termes = joindre(sigt, car(10)), familles = fams_, ;
                   sig_familles = joindre(sigf, car(10)), retro = retro})
    sinonsi m.genre = "note"
      locale sortants = nul
      si projet_fil <> nul et projet_fil.notes[m.id] <> nul
        projet_fil.notes[m.id].texte = m.texte
        sortants = #LIENS_SORTANTS(projet_fil, m.id)
      finsi
      fil.envoyer({genre = "note", gen = m.gen, id = m.id, mots = NB_MOTS(m.texte), sortants = sortants, ;
                   plan = PLAN_ITEMS(m.texte)})
    finsi
  capturer e
    fil.envoyer({genre = "erreur", message = e})
  finessayer
fintantque
]]
  locale parts = {boucle}
  locale dossier = systeme.dossierprogramme()
  pour chaque f dans {"texte.prg", "markdown.prg", "projet.prg", "lexique.prg"}
    inserer(parts, fichier.lire(fichier.joindre(dossier, f)))
  suivant
retourner joindre(parts, car(10))

&& Démarre le fil (une fois) ; faux si le paquet fil ou les sources manquent.
fonction FIL_TRAVAIL()
  globale fil_calcul
  si fil_calcul = nul
    fil_calcul = faux
    essayer
      fil_calcul = fil.demarrer(CODE_FIL_TRAVAIL())
    capturer e
      fil_calcul = faux
    finessayer
  finsi
  si fil_calcul <> faux
    locale actif_ = faux
    essayer
      actif_ = fil_calcul:actif()
    capturer e
    finessayer
    si non actif_
      fil_calcul = faux
    finsi
  finsi
retourner fil_calcul

&& Copie légère du projet pour le fil : arbre, titres et textes (avec le texte de l'éditeur
&& pour la note courante, même non enregistré).
fonction INSTANTANE_PROJET()
  locale notes = {}
  pour chaque id, n dans projet.notes
    notes[id] = {titre = n.titre, texte = n.texte, parent = n.parent, enfants = n.enfants}
  suivant
  si courant <> "" et notes[courant] <> nul
    notes[courant].texte = TEXTE_COURANT()
  finsi
retourner {racines = projet.racines, lexique = projet.lexique, notes = notes}

&& Demande « projet » (lexique, rétroliens) ; vrai si elle part en tâche de fond.
fonction TACHE_PROJET()
  globale lex_gen, lex_occupe, lex_attente
  locale f = FIL_TRAVAIL()
  si f = faux ou projet = nul
    retourner faux
  finsi
  si lex_occupe
    lex_attente = vrai
    retourner vrai
  finsi
  lex_gen = sisinon(lex_gen = nul, 1, lex_gen + 1)
  lex_occupe = vrai
  lex_attente = faux
  f:envoyer({genre = "projet", gen = lex_gen, projet = INSTANTANE_PROJET(), filtre = ftermes.valeur})
retourner vrai

&& Demande « note » (mots, liens sortants, plan) ; vrai si elle part en tâche de fond.
fonction TACHE_NOTE()
  globale note_gen
  locale f = FIL_TRAVAIL()
  si f = faux ou projet = nul ou courant = ""
    retourner faux
  finsi
  note_gen = sisinon(note_gen = nul, 1, note_gen + 1)
  f:envoyer({genre = "note", gen = note_gen, id = courant, texte = TEXTE_COURANT()})
  && le format et les étiquettes s'affichent tout de suite ; les comptes suivent
  INFOS_AFFICHER()
retourner vrai

&& Relève les réponses du fil (appelé par la minuterie).
procedure TACHES_RELEVER
  globale lex, lex_occupe, lex_attente, retro_comptes, info_note_fond, fil_calcul
  si fil_calcul = nul ou fil_calcul = faux
    retourner
  finsi
  locale m = nul
  essayer
    m = fil_calcul:recevoir(0)
  capturer e
    fil_calcul = faux
    lex_occupe = faux
    retourner
  finessayer
  tantque m <> nul
    faire cas
    cas m.genre = "projet"
      lex_occupe = faux
      si m.gen = lex_gen
        lex = m.lex
        retro_comptes = m.retro
        INFOS_AFFICHER()
        && liens sortants inconnus (demande « note » partie avant la première demande « projet »)
        si info_note_fond = nul ou info_note_fond.sortants = nul
          TACHE_NOTE()
        finsi
        si lexhote.visible
          LEXIQUE_AFFICHER(m)
        finsi
      finsi
      si lex_attente
        TACHE_PROJET()
      finsi
    cas m.genre = "note"
      si m.gen = note_gen et m.id = courant
        info_note_fond = {id = m.id, mots = m.mots, sortants = m.sortants}
        INFOS_AFFICHER()
        PLAN_APPLIQUER(m.plan)
      finsi
    cas m.genre = "erreur"
      lex_occupe = faux
      STATUT("Tâche de fond : " + m.message)
    fincas
    m = fil_calcul:recevoir(0)
  fintantque
retourner

&& Termes et Familles à partir d'une réponse « projet » ; les grilles ne sont remplies que si
&& leur contenu a changé.
procedure LEXIQUE_AFFICHER(m)
  globale termes_signature, familles_signature
  && filtre modifié entre la demande et la réponse : la liste est refaite ici
  si m.filtre <> ftermes.valeur
    TERMES_REMPLIR()
  sinonsi m.sig_termes <> termes_signature
    termes_signature = m.sig_termes
    GRILLE_REMPLACER(gtermes, m.termes)
  finsi
  si m.sig_familles <> familles_signature
    familles_signature = m.sig_familles
    GRILLE_REMPLACER(gfamilles, m.familles)
  finsi
  pour chaque d dans {lexdet.termes, lexdet.familles}
    si d.niveau > 0
      DETAIL_AFFICHER(d)
    finsi
  suivant
retourner

&& Remplace les lignes d'une grille : en un appel (grille:remplacerlignes, runtimes récents),
&& sinon ligne par ligne.
procedure GRILLE_REMPLACER(g, rangs_)
  essayer
    g:remplacerlignes(rangs_)
    retourner
  capturer e
  finessayer
  g:vider()
  pour chaque l dans rangs_
    g:ajouterligne(l[1], l[2], l[3])
  suivant
retourner

&& Arrêt du fil (fermeture).
procedure TACHES_ARRETER
  globale fil_calcul
  si fil_calcul <> nul et fil_calcul <> faux
    essayer
      fil_calcul:envoyer({genre = "fin"})
      fil_calcul:arreter()
    capturer e
    finessayer
  finsi
  fil_calcul = faux
retourner
