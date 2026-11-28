&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : modèle du projet (arbre des notes, liens, formats, persistance).
&&
&& Un projet est un dossier, compatible avec wdnotes (version Nim/wdgui) :
&&   MonProjet/
&&     wdnotes.json        arbre, titres, formats, étiquettes, réglages
&&     notes/<id>.md       une note Markdown par fichier (lisible par tout éditeur)
&&     templates/*.json    modèles clonés (le modèle « Classique » est intégré)
&&
&& Projet : {dossier, titre, principale, lexique, modele, formatglobal, racines = {ids},
&&           notes = {[id] = note}, modeles = {modèle…}, compteur, idx}
&& Note   : {id, titre, parent ("" : racine), enfants = {ids}, format, etiquettes = {…},
&&           texte, cree, modifie}
&&
&& Format d'une note (la première réponse l'emporte) : son format propre, le format associé
&& à l'une de ses étiquettes, celui de son parent (en remontant l'arbre), le format global du
&& projet, enfin le format par défaut du modèle.

fonction NOUVEAU_PROJET(dossier, titre)
retourner {dossier = dossier, titre = titre, principale = "", lexique = "", modele = "Classique", formatglobal = "", ;
           racines = {}, notes = {}, modeles = {MODELE_INTEGRE()}, compteur = 0, idx = nul}

fonction FICHIER_PROJET()
retourner "wdnotes.json"

fonction EST_DOSSIER_PROJET(d)
retourner d <> nul et d <> "" et fichier.estfichier(fichier.joindre(d, FICHIER_PROJET()))

fonction NOTE(p, id)
  si id = nul ou id = ""
    retourner nul
  finsi
retourner p.notes[id]

&&
&& Modèles du projet
&&

fonction MODELE(p)
  pour chaque t dans p.modeles
    si t.nom = p.modele
      retourner t
    finsi
  suivant
retourner p.modeles[1]

fonction INDICE_MODELE(p, nom)
  pour i = 1 a #p.modeles
    si p.modeles[i].nom = nom
      retourner i
    finsi
  suivant
retourner 0

procedure FIXER_MODELE(p, t)
  locale i = INDICE_MODELE(p, t.nom)
  si i > 0
    p.modeles[i] = t
  sinon
    inserer(p.modeles, t)
  finsi
retourner

&&
&& Création
&&

fonction NOUVEL_ID(p)
  p.compteur += 1
  locale id = "n" + systeme.date("%y%m%d%H%M%S") + chaine(p.compteur)
  tantque p.notes[id] <> nul
    p.compteur += 1
    id = "n" + systeme.date("%y%m%d%H%M%S") + chaine(p.compteur)
  fintantque
retourner id

fonction FRERES(p, id)
  locale n = p.notes[id]
  si n.parent = ""
    retourner p.racines
  finsi
retourner p.notes[n.parent].enfants

fonction ENFANTS_DE(p, parent)
  si parent = nul ou parent = ""
    retourner p.racines
  finsi
retourner p.notes[parent].enfants

&& Ajoute une note après « apres » (ou à la fin) parmi les enfants de parent ; son id.
fonction AJOUTER_NOTE(p, titre, parent, apres, txt)
  locale id = NOUVEL_ID(p)
  si parent = nul
    parent = ""
  finsi
  locale maintenant_ = HORODATAGE_ISO()
  locale n = {id = id, titre = titre, parent = parent, enfants = {}, format = "", etiquettes = {}, ;
              texte = sisinon(txt = nul ou txt = "", "# " + titre + car(10) + car(10), txt), ;
              cree = maintenant_, modifie = maintenant_}
  p.notes[id] = n
  locale s = ENFANTS_DE(p, parent)
  locale k = sisinon(apres = nul ou apres = "", 0, INDICE(s, apres))
  si k > 0
    inserer(s, id, k + 1)
  sinon
    inserer(s, id)
  finsi
  p.idx = nul
retourner id

&&
&& Parcours
&&

fonction DESCENDANTS(p, id)
  locale r = {}
  pour chaque c dans p.notes[id].enfants
    inserer(r, c)
    pour chaque d dans DESCENDANTS(p, c)
      inserer(r, d)
    suivant
  suivant
retourner r

fonction PREORDRE(p)
  locale r = {}
  pour chaque rid dans p.racines
    inserer(r, rid)
    pour chaque d dans DESCENDANTS(p, rid)
      inserer(r, d)
    suivant
  suivant
retourner r

fonction PROFONDEUR(p, id)
  locale n = 0
  locale cour = p.notes[id].parent
  tantque cour <> ""
    n += 1
    cour = p.notes[cour].parent
  fintantque
retourner n

fonction EST_ANCETRE(p, anc, id)
  locale cour = p.notes[id].parent
  tantque cour <> ""
    si cour = anc
      retourner vrai
    finsi
    cour = p.notes[cour].parent
  fintantque
retourner faux

&& Ids de la racine jusqu'à la note.
fonction CHAINE_IDS(p, id)
  locale r = {}
  locale cour = id
  tantque cour <> ""
    inserer(r, cour, 1)
    cour = p.notes[cour].parent
  fintantque
retourner r

&&
&& Réorganisation
&&

fonction MONTER_NOTE(p, id)
  locale s = FRERES(p, id)
  locale k = INDICE(s, id)
  si k <= 1
    retourner faux
  finsi
  s[k] = s[k - 1]
  s[k - 1] = id
retourner vrai

fonction DESCENDRE_NOTE(p, id)
  locale s = FRERES(p, id)
  locale k = INDICE(s, id)
  si k = 0 ou k >= #s
    retourner faux
  finsi
  s[k] = s[k + 1]
  s[k + 1] = id
retourner vrai

&& Change le parent d'une note (index 0 : à la fin).
fonction DEPLACER_NOTE(p, id, parent, index)
  si id = parent ou (parent <> "" et EST_ANCETRE(p, id, parent))
    retourner faux
  finsi
  locale n = p.notes[id]
  ENLEVER(FRERES(p, id), id)
  n.parent = parent
  locale t = ENFANTS_DE(p, parent)
  si index = nul ou index < 1 ou index > #t
    inserer(t, id)
  sinon
    inserer(t, id, index)
  finsi
retourner vrai

&& La note devient la dernière enfant de sa sœur précédente.
fonction INDENTER_NOTE(p, id)
  locale s = FRERES(p, id)
  locale k = INDICE(s, id)
  si k <= 1
    retourner faux
  finsi
retourner DEPLACER_NOTE(p, id, s[k - 1], 0)

&& La note remonte d'un niveau, juste après son ancien parent.
fonction DESINDENTER_NOTE(p, id)
  locale parent = p.notes[id].parent
  si parent = ""
    retourner faux
  finsi
  locale gp = p.notes[parent].parent
  locale s = ENFANTS_DE(p, gp)
retourner DEPLACER_NOTE(p, id, gp, INDICE(s, parent) + 1)

&& Supprime une note et ses sous-notes (fichiers compris).
procedure SUPPRIMER_NOTE(p, id)
  locale n = p.notes[id]
  si n = nul
    retourner
  finsi
  pour chaque c dans copier(n.enfants)
    SUPPRIMER_NOTE(p, c)
  suivant
  si n.parent = "" ou p.notes[n.parent] <> nul
    ENLEVER(ENFANTS_DE(p, n.parent), id)
  finsi
  si p.dossier <> ""
    locale f = fichier.joindre(p.dossier, "notes", id + ".md")
    si fichier.existe(f)
      fichier.supprimer(f)
    finsi
  finsi
  p.notes[id] = nul
  si p.principale = id
    p.principale = ""
  finsi
  si p.lexique = id
    p.lexique = ""
  finsi
  p.idx = nul
retourner

&&
&& Liens
&&

&& Index des titres (minuscules) -> id, recalculé après un changement de titre.
fonction INDEX_TITRES(p)
  si p.idx = nul
    locale x = {}
    pour chaque id, n dans p.notes
      locale k = minuscule(rogner(n.titre))
      si x[k] = nul
        x[k] = id
      finsi
    suivant
    p.idx = x
  finsi
retourner p.idx

fonction TROUVER_PAR_TITRE(p, cible)
  locale t = rogner(cible)
  si p.notes[t] <> nul
    retourner t
  finsi
  locale index_ = INDEX_TITRES(p)
  locale id = index_[minuscule(t)]
retourner sisinon(id = nul, "", id)

&& Paires {de, a} des liens [[…]] entre notes, sans doublon.
fonction LIENS(p)
  locale r = {}
  locale vus = {}
  pour chaque id dans PREORDRE(p)
    pour chaque c dans CIBLES_WIKI(p.notes[id].texte)
      locale vers = TROUVER_PAR_TITRE(p, c)
      locale k = id + ">" + vers
      si vers <> "" et vers <> id et vus[k] = nul
        vus[k] = vrai
        inserer(r, {de = id, vers = vers})
      finsi
    suivant
  suivant
retourner r

fonction RETROLIENS(p, id)
  locale r = {}
  pour chaque l dans LIENS(p)
    si l.vers = id et INDICE(r, l.de) = 0
      inserer(r, l.de)
    finsi
  suivant
retourner r

fonction LIENS_SORTANTS(p, id)
  locale r = {}
  pour chaque c dans CIBLES_WIKI(p.notes[id].texte)
    locale vers = TROUVER_PAR_TITRE(p, c)
    si vers <> "" et INDICE(r, vers) = 0
      inserer(r, vers)
    finsi
  suivant
retourner r

&& Liens [[…]] vers des notes absentes : {de, cible}.
fonction LIENS_ORPHELINS(p)
  locale r = {}
  pour chaque id dans PREORDRE(p)
    pour chaque c dans CIBLES_WIKI(p.notes[id].texte)
      si TROUVER_PAR_TITRE(p, c) = ""
        inserer(r, {de = id, cible = c})
      finsi
    suivant
  suivant
retourner r

&& Renomme une note ; les liens [[ancien]] et [[ancien|…]] des autres notes suivent, et le
&& titre « # … » de la note aussi. Renvoie la liste des notes dont le texte a changé.
fonction RENOMMER_NOTE(p, id, nouveau, majliens)
  locale n = p.notes[id]
  locale ancien = n.titre
  locale changees = {}
  n.titre = nouveau
  p.idx = nul
  && titre de niveau 1 en tête du texte
  locale lgs = LIGNES(n.texte)
  pour i = 1 a #lgs
    si ESTBLANC(lgs[i])
      boucler
    finsi
    si NIVEAU_TITRE(lgs[i]) = 1
      locale sa = SEPARER_ATTRS(rogner(lgs[i]))
      locale t = rogner(souschaine(rogner(sa.corps), 2))
      si t <> nouveau
        lgs[i] = "# " + nouveau + sisinon(sa.trouve, " {" + sa.attrs + "}", "")
        n.texte = joindre(lgs, car(10))
        inserer(changees, id)
      finsi
    finsi
    sortir
  suivant
  si majliens = faux ou ancien = nouveau
    retourner changees
  finsi
  pour chaque oid, o dans p.notes
    locale t = o.texte
    locale avant = t
    t = remplacertexte(t, "[[" + ancien + "]]", "[[" + nouveau + "]]")
    t = remplacertexte(t, "[[" + ancien + "|", "[[" + nouveau + "|")
    si t <> avant
      o.texte = t
      o.modifie = HORODATAGE_ISO()
      si INDICE(changees, oid) = 0
        inserer(changees, oid)
      finsi
    finsi
  suivant
retourner changees

&&
&& Formats
&&

fonction FORMAT_ETIQUETTE(p, n)
  locale t = MODELE(p)
  pour chaque l dans n.etiquettes
    locale k = TROUVER_ETIQUETTE(t, l)
    si k > 0 et t.etiquettes[k].format <> "" et TROUVER_FORMAT(t, t.etiquettes[k].format) > 0
      retourner t.etiquettes[k].format
    finsi
  suivant
retourner ""

fonction FORMAT_EFFECTIF(p, id)
  locale t = MODELE(p)
  locale cour = id
  tantque cour <> ""
    locale n = p.notes[cour]
    si n.format <> "" et TROUVER_FORMAT(t, n.format) > 0
      retourner n.format
    finsi
    locale lf = FORMAT_ETIQUETTE(p, n)
    si lf <> ""
      retourner lf
    finsi
    cour = n.parent
  fintantque
  si p.formatglobal <> "" et TROUVER_FORMAT(t, p.formatglobal) > 0
    retourner p.formatglobal
  finsi
retourner t.formatdefaut

&& Origine du format, en clair : « propre », « étiquette », « hérité de « X » », « projet ».
fonction ORIGINE_FORMAT(p, id)
  locale n = p.notes[id]
  si n.format <> "" et TROUVER_FORMAT(MODELE(p), n.format) > 0
    retourner "propre"
  finsi
  si FORMAT_ETIQUETTE(p, n) <> ""
    retourner "étiquette"
  finsi
  si n.parent <> ""
    retourner "hérité de « " + p.notes[n.parent].titre + " »"
  finsi
  si p.formatglobal <> ""
    retourner "format global du projet"
  finsi
retourner "défaut du modèle"

fonction POLITIQUES()
retourner {"Note seule (les enfants héritent)", "Forcer sur tous les descendants", "Descendants sans format", ;
           "Descendants portant l'étiquette…", "Descendants sans format portant l'étiquette…"}

&& Applique un format à une note (id) ou au projet (id = "") puis aux descendants selon la
&& politique (1 à 5, voir POLITIQUES) ; renvoie le nombre de notes modifiées.
fonction APPLIQUER_FORMAT(p, id, nomformat, politique, etiquette)
  locale nb = 0
  locale cibles = {}
  si id = ""
    p.formatglobal = nomformat
    cibles = PREORDRE(p)
  sinon
    p.notes[id].format = nomformat
    nb = 1
    cibles = DESCENDANTS(p, id)
  finsi
  pour chaque d dans cibles
    locale n = p.notes[d]
    locale porte = faux
    si etiquette <> nul et etiquette <> ""
      pour chaque l dans n.etiquettes
        si EGAL_I(l, etiquette)
          porte = vrai
        finsi
      suivant
    finsi
    locale faire_ = faux
    faire cas
    cas politique = 2
      faire_ = vrai
    cas politique = 3
      faire_ = n.format = ""
    cas politique = 4
      faire_ = porte
    cas politique = 5
      faire_ = porte et n.format = ""
    fincas
    si faire_
      n.format = nomformat
      nb += 1
    finsi
  suivant
retourner nb

procedure RETIRER_FORMAT(p, id, recursif)
  p.notes[id].format = ""
  si recursif
    pour chaque d dans DESCENDANTS(p, id)
      p.notes[d].format = ""
    suivant
  finsi
retourner

fonction COULEUR_ETIQUETTE(p, id)
  locale t = MODELE(p)
  pour chaque l dans p.notes[id].etiquettes
    locale k = TROUVER_ETIQUETTE(t, l)
    si k > 0 et t.etiquettes[k].couleur <> ""
      retourner t.etiquettes[k].couleur
    finsi
  suivant
retourner ""

&& Toutes les étiquettes : celles du modèle puis celles posées sur les notes.
fonction TOUTES_ETIQUETTES(p)
  locale r = {}
  pour chaque l dans MODELE(p).etiquettes
    inserer(r, l.nom)
  suivant
  pour chaque id dans PREORDRE(p)
    pour chaque l dans p.notes[id].etiquettes
      locale vu = faux
      pour chaque x dans r
        si EGAL_I(x, l)
          vu = vrai
        finsi
      suivant
      si non vu
        inserer(r, l)
      finsi
    suivant
  suivant
retourner r

&&
&& Persistance
&&

procedure ENREGISTRER_NOTE(p, id)
  si p.dossier = ""
    retourner
  finsi
  fichier.creerdossier(fichier.joindre(p.dossier, "notes"))
  fichier.ecrire(fichier.joindre(p.dossier, "notes", id + ".md"), p.notes[id].texte)
retourner

procedure ENREGISTRER_PROJET(p, avecnotes)
  fichier.creerdossier(p.dossier)
  locale notes_ = {}
  pour chaque id dans PREORDRE(p)
    locale n = p.notes[id]
    locale nj = {}
    nj["id"] = n.id
    nj["title"] = n.titre
    nj["format"] = n.format
    nj["labels"] = copier(n.etiquettes)
    nj["created"] = n.cree
    nj["modified"] = n.modifie
    nj["children"] = copier(n.enfants)
    inserer(notes_, nj)
  suivant
  locale j = {}
  j["wdnotes"] = 1
  j["title"] = p.titre
  j["mainNote"] = p.principale
  j["lexiconNote"] = p.lexique
  j["template"] = p.modele
  j["globalFormat"] = p.formatglobal
  j["roots"] = copier(p.racines)
  j["notes"] = notes_
  locale txt = json.encoder(j, vrai)
  && listes vides : [] (et non {}) pour les autres programmes qui lisent le projet
  pour chaque k dans {"labels", "children", "roots", "notes"}
    txt = remplacertexte(txt, '"' + k + '": {}', '"' + k + '": []')
  suivant
  fichier.ecrire(fichier.joindre(p.dossier, FICHIER_PROJET()), txt)
  si avecnotes
    pour chaque id, n dans p.notes
      ENREGISTRER_NOTE(p, id)
    suivant
  finsi
  pour chaque t dans p.modeles
    si non t.integre
      ENREGISTRER_MODELE(t, fichier.joindre(p.dossier, "templates"))
    finsi
  suivant
retourner

fonction CHARGER_PROJET(dossier)
  locale j = json.lire(fichier.joindre(dossier, FICHIER_PROJET()))
  locale p = NOUVEAU_PROJET(dossier, sisinon(j.title = nul, fichier.nom(dossier), j.title))
  p.principale = sisinon(j.mainnote = nul, "", j.mainnote)
  p.lexique = sisinon(j.lexiconnote = nul, "", j.lexiconnote)
  p.modele = sisinon(j.template = nul, "Classique", j.template)
  p.formatglobal = sisinon(j.globalformat = nul, "", j.globalformat)
  pour chaque t dans CHARGER_MODELES(fichier.joindre(dossier, "templates"))
    si t.nom = "Classique"
      t.nom = "Classique (copie)"
    finsi
    inserer(p.modeles, t)
  suivant
  si type(j.notes) = "table"
    pour chaque nj dans j.notes
      locale id = chaine(nj.id)
      locale n = {id = id, titre = sisinon(nj.title = nul, id, chaine(nj.title)), parent = "", enfants = {}, ;
                  format = sisinon(nj.format = nul, "", nj.format), etiquettes = {}, texte = "", ;
                  cree = sisinon(nj.created = nul, "", nj.created), modifie = sisinon(nj.modified = nul, "", nj.modified)}
      si type(nj.labels) = "table"
        pour chaque l dans nj.labels
          inserer(n.etiquettes, chaine(l))
        suivant
      finsi
      si type(nj.children) = "table"
        pour chaque c dans nj.children
          inserer(n.enfants, chaine(c))
        suivant
      finsi
      locale f = fichier.joindre(dossier, "notes", id + ".md")
      si fichier.existe(f)
        n.texte = fichier.lire(f)
      finsi
      p.notes[id] = n
    suivant
  finsi
  si type(j.roots) = "table"
    pour chaque r dans j.roots
      si p.notes[chaine(r)] <> nul
        inserer(p.racines, chaine(r))
      finsi
    suivant
  finsi
  && parents ; enfants absents retirés
  pour chaque id, n dans p.notes
    locale gardes = {}
    pour chaque c dans n.enfants
      si p.notes[c] <> nul
        inserer(gardes, c)
        p.notes[c].parent = id
      finsi
    suivant
    n.enfants = gardes
  suivant
  && notes orphelines et fichiers .md inconnus : rattachés à la racine
  locale places = {}
  pour chaque id dans PREORDRE(p)
    places[id] = vrai
  suivant
  pour chaque id, n dans p.notes
    si places[id] = nul et n.parent = ""
      inserer(p.racines, id)
    finsi
  suivant
  locale dn = fichier.joindre(dossier, "notes")
  si fichier.estdossier(dn)
    pour chaque nom dans fichier.liste(dn)
      si minuscule(fichier.extension(nom)) = ".md"
        locale id = gauche(nom, #nom - 3)
        si p.notes[id] = nul
          locale txt = fichier.lire(fichier.joindre(dn, nom))
          locale titre = TITRE_DU_TEXTE(txt)
          p.notes[id] = {id = id, titre = sisinon(titre = nul, id, titre), parent = "", enfants = {}, format = "", ;
                         etiquettes = {}, texte = txt, cree = "", modifie = ""}
          inserer(p.racines, id)
        finsi
      finsi
    suivant
  finsi
retourner p

&& Projet neuf : note principale ★ et note lexique ◈.
fonction CREER_PROJET(dossier)
  locale titre = fichier.nom(dossier)
  locale p = NOUVEAU_PROJET(dossier, titre)
  locale mid = AJOUTER_NOTE(p, titre, "", "", "# " + titre + car(10) + car(10) + ;
    "Bienvenue ! Cette note est la **note principale** du projet : le document commence par elle." + car(10) + car(10) + ;
    "Ajoutez des notes avec **＋** (même niveau) et **↳** (sous-note), reliez-les avec [[Lexique]] ;" + car(10) + ;
    "relisez-les mises en page dans l'onglet **◉ Consultation**." + car(10))
  locale lid = AJOUTER_NOTE(p, "Lexique", "", mid, "# Lexique" + car(10) + car(10) + "## Exemple" + car(10) + "mot, autre" + car(10))
  p.principale = mid
  p.lexique = lid
  ENREGISTRER_PROJET(p, vrai)
retourner p

&&
&& Recherche
&&

&& {id, ligne, texte} pour chaque ligne qui contient la requête (sans tenir compte de la casse
&& ni des accents).
fonction RECHERCHER_NOTES(p, req)
  locale r = {}
  locale q = PLIER(rogner(req))
  si q = ""
    retourner r
  finsi
  pour chaque id dans PREORDRE(p)
    locale lgs = LIGNES(p.notes[id].texte)
    pour i = 1 a #lgs
      si q $ PLIER(lgs[i])
        inserer(r, {id = id, ligne = i, texte = rogner(lgs[i])})
      finsi
    suivant
  suivant
retourner r

&& Notes dont le titre, le texte ou les étiquettes contiennent le filtre.
fonction FILTRER_NOTES(p, filtre)
  locale q = PLIER(rogner(filtre))
  locale r = {}
  pour chaque id dans PREORDRE(p)
    locale n = p.notes[id]
    locale ok = q $ PLIER(n.titre) ou q $ PLIER(n.texte)
    pour chaque l dans n.etiquettes
      si q $ PLIER(l)
        ok = vrai
      finsi
    suivant
    si ok
      r[id] = vrai
    finsi
  suivant
retourner r

&& Statistiques du projet : {notes, mots, liens, orphelins, etiquettes}.
fonction STATISTIQUES(p)
  locale mots = 0
  pour chaque id, n dans p.notes
    mots += NB_MOTS(n.texte)
  suivant
retourner {notes = #PREORDRE(p), mots = mots, liens = #LIENS(p), orphelins = #LIENS_ORPHELINS(p), etiquettes = #TOUTES_ETIQUETTES(p)}

fonction NB_MOTS(txt)
  locale nb = 0
  pour chaque l dans LIGNES(txt)
    nb += #MOTS_ESPACES(l)
  suivant
retourner nb
