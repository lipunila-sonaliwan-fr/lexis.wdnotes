![](wdnotes.png)
# Guide de prise en main de wdnotes (édition Lexis+)

## Introduction

Ce guide vous fait construire, en une heure environ, un **carnet de recettes familiales** avec wdnotes. Chaque étape ajoute une fonction ; à la fin, vous les aurez toutes utilisées. Aucune connaissance préalable n'est nécessaire.

wdnotes sert à prendre des notes. Une note est un court texte écrit en **Markdown** : quelques signes suffisent pour la mise en forme (`#` pour un titre, `**` pour du gras). Les notes sont rangées en **arbre**, comme des dossiers et des sous-dossiers, et se citent les unes les autres par des **liens**.

Cette édition est écrite en **Lexis+** (wdlexis+). Elle reprend le format des projets de la version wdgui (un projet s'ouvre indifféremment dans l'une ou l'autre) et adopte l'apparence des autres applications Lexis+ : barre d'outils compacte, fil d'Ariane, panneau de gauche à onglets qu'on peut masquer ou détacher, barre d'état sombre. La consultation et le PDF partagent désormais **le même moteur de mise en page** : ce que vous voyez à l'écran est exactement ce qui sera imprimé.

À la fin du guide, vous saurez :

- créer un projet et organiser ses notes en chapitres et sous-chapitres ;
- écrire et mettre en forme une recette sans connaître le Markdown à l'avance ;
- relier les recettes, naviguer de l'une à l'autre et revenir en arrière ;
- relire le carnet mis en page, comme un livre ;
- voir les liens sous forme de graphe, et en créer à la souris ;
- analyser le vocabulaire (quels ingrédients reviennent le plus) ;
- régler polices, couleurs et marges, puis exporter le carnet en PDF, en site HTML, pour Word ou pour LibreOffice.

**Le fil rouge.** Vous allez créer le projet « Recettes de famille » : trois chapitres (Entrées, Plats, Desserts), quelques recettes, une note « Ingrédients de base » à laquelle les recettes renvoient, et une note lexique qui classe les ingrédients par famille.

> Conseil : au premier lancement, wdnotes ouvre le projet de démonstration « Jardin partagé des Sables ». Vous pouvez tout y essayer sans risque avant de commencer. **Fichier › Ouvrir la démonstration** le rouvre à tout moment.

## Découvrir l'écran

La fenêtre est organisée comme celle des autres applications Lexis+ : vous choisissez la note à gauche, vous travaillez au centre, l'analyse du texte est à droite.

```
+-- (1) Fichier Note Édition Affichage Outils Aide -------------+
| (2) << | + Note | Enregistrer | Rechercher | ◀ ▶ | Consulter  |
+-------------+-----------------------------------+-------------+
| (3) Notes   | (4) Conception | Consultation |   | (5) Termes  |
|     Chercher|     Graphe | Formats              |     Familles|
|     Favoris |                                   |     Plan    |
|     Récents |  barre Markdown, bandeau,         |             |
|     Fiche   |  éditeur à onglets                |             |
+-------------+-----------------------------------+-------------+
| (6) message · format, mots, liens · Ln, Col · projet          |
+---------------------------------------------------------------+
```

| Zone | À quoi elle sert |
| --- | --- |
| (1) Menu | Fichier (projets, exports), Note (gestion de l'arbre), Édition (annuler, rechercher, insérer), Affichage (vues, panneaux, police, thème), Outils (statistiques, vérifications), Aide |
| (2) Barre d'outils | **<<** masque ou rouvre le panneau de gauche, **⧉** l'ouvre dans une fenêtre à part (pratique sur un second écran) ; création de notes ; enregistrement ; recherche dans tout le projet ; **◀ ▶** note précédente / suivante ; **☆** favori ; consultation et PDF ; à droite, le **fil d'Ariane** de la note : chaque élément est cliquable |
| (3) Panneau de gauche | cinq onglets : **Notes** (l'arbre et sa case de filtre), **Chercher** (résultats de la recherche), **Favoris**, **Récents** et **Fiche** (résumé de la note : format, étiquettes, mots, dates, liens sortants et entrants) |
| (4) Zone centrale | quatre vues : ✎ Conception (écrire), ◉ Consultation (relire), ⬡ Graphe (liens), ¶ Formats (mise en forme) |
| (5) Panneau de droite | **Termes** (mots les plus fréquents), **Familles** (mots classés par thème), **Plan** (titres de la note ouverte) |
| (6) Barre d'état | messages, format de la note, nombre de mots et de liens, position du curseur, projet ouvert |

Les séparations entre les panneaux se déplacent à la souris ; wdnotes retient leur position, le thème, la taille de police, les favoris et le dernier projet ouvert d'une session à l'autre.

## Étape 1 — Lancer wdnotes et créer le projet

Un projet wdnotes est un simple dossier sur votre disque.

**Lancer le programme.**

```
wdlexis+ exemples/wdnotes/principal.prg
```

Pour ouvrir directement un projet, donnez son dossier : `wdlexis+ exemples/wdnotes/principal.prg ~/Documents/MonCarnet`. Sans argument, wdnotes rouvre le dernier projet utilisé, ou la démonstration.

**Créer votre projet.**

1. Menu **Fichier › Nouveau projet…**
2. Choisissez l'emplacement (par exemple vos Documents) et tapez le nom `RecettesDeFamille`.
3. Validez. wdnotes crée le dossier et deux notes de départ :
   - « RecettesDeFamille », la **note principale** (★ dans l'arbre), première page du carnet ;
   - « Lexique », la **note lexique** (◈), utilisée à l'étape 8.
4. Le titre de la fenêtre devient « wdnotes — RecettesDeFamille ».

**Le contenu du dossier.**

| Élément | Contenu |
| --- | --- |
| `wdnotes.json` | l'arbre des notes, leurs titres, étiquettes et formats, les réglages du projet |
| `notes/` | une note par fichier `.md`, en texte brut, lisible par n'importe quel éditeur |
| `templates/` | vos modèles de mise en forme (étape 10) |
| `images/` | les images insérées depuis wdnotes (étape 4) |

**Enregistrer.** L'enregistrement est **automatique** : une vingtaine de secondes après la dernière frappe, en changeant de note ou de vue, et à la fermeture. Pour enregistrer tout de suite : **Ctrl+S**, le bouton **Enregistrer** ou **Fichier › Enregistrer**.

**Rouvrir plus tard.** **Fichier › Ouvrir un projet…**, puis choisissez le fichier `wdnotes.json` du dossier.

## Étape 2 — Construire l'arbre des notes

Voici l'arbre à obtenir :

```
RecettesDeFamille  ★
├── Entrées
│   └── Velouté de potiron
├── Plats
│   ├── Gratin dauphinois
│   └── Poulet basquaise
└── Desserts
    ├── Tarte aux pommes de mamie
    └── Crème brûlée
Ingrédients de base
Lexique  ◈
```

**Créer une note.** Une note se crée toujours à partir de la note sélectionnée :

| Commande | Où la trouver | Résultat |
| --- | --- | --- |
| Nouvelle note | **+ Note** (barre d'outils), **+** sous l'arbre, **Ctrl+N** | une note **au même niveau**, juste après la note sélectionnée |
| Nouvelle sous-note | **↳ Sous-note**, **↳** sous l'arbre, **Ctrl+Maj+N** | une note **à l'intérieur** de la note sélectionnée |

Une petite fenêtre demande le titre. La note s'ouvre aussitôt dans l'éditeur, le curseur prêt sous le titre.

**Pas à pas.**

1. Sélectionnez « RecettesDeFamille », puis **↳** : créez « Entrées ».
2. « Entrées » sélectionnée, **+** : créez « Plats », puis encore **+** pour « Desserts ».
3. Sélectionnez « Entrées », **↳**, et créez « Velouté de potiron ».
4. Faites de même pour les recettes des « Plats » et des « Desserts ».
5. Sélectionnez « Lexique », **+**, et créez « Ingrédients de base ».

**Réorganiser.** La rangée de boutons sous l'arbre agit sur la note sélectionnée :

| Bouton | Effet |
| --- | --- |
| ↑ / ↓ (Alt+↑ / Alt+↓) | monte ou descend la note parmi ses sœurs |
| → | **indente** : la note devient l'enfant de la note qui la précède |
| ← | **désindente** : la note remonte d'un niveau, juste après son ancien parent |
| ⇥ | **déplacer vers…** : choisir le nouveau parent dans la liste de toutes les notes |
| ✎ (F2) | renommer ; les liens qui la citent suivent |
| ✕ | supprimer, après confirmation, avec ses sous-notes |

Une note emporte toujours ses sous-notes. Essayez : montez « Ingrédients de base » juste sous la note principale avec **↑**, puis redescendez-la avec **↓**.

**Le menu contextuel.** Un **clic droit** sur une note de l'arbre ouvre toutes ses commandes : Renommer…, Déplacer vers…, Étiquettes…, Format…, Consulter, Favori, Définir comme note principale ★ ou note lexique ◈, Supprimer… Ce sont les mêmes que celles du menu **Note**.

La fenêtre **Déplacer vers…** liste toutes les notes, indentées, avec une case de filtre : tapez quelques lettres, choisissez le nouveau parent ou « (racine du projet) ».

**Retrouver une note.**

- La case **Filtrer les notes…** au-dessus de l'arbre ne garde que les notes dont le titre, le texte ou les étiquettes contiennent ce que vous tapez, avec leurs parents. Tapez « pomme » : seule la branche de la tarte reste visible.
- Le **fil d'Ariane**, à droite de la barre d'outils, montre le chemin de la note ouverte (RecettesDeFamille › Desserts › Tarte…) ; cliquez sur un élément pour y aller.
- **◀** et **▶** (Alt+← / Alt+→) parcourent l'historique des notes ouvertes, comme dans un navigateur.
- **☆** (ou Ctrl+D hors de l'éditeur) ajoute la note aux **Favoris** ; l'onglet **Récents** garde les dernières notes ouvertes.

Un **double-clic** sur une note l'affiche mise en page, dans la vue Consultation.

## Étape 3 — Écrire une recette

Vous écrivez dans la vue **✎ Conception**. L'éditeur colore les signes Markdown pour faire ressortir la structure, sans les cacher. Chaque note ouverte prend un **onglet** dans l'éditeur : vous passez de l'une à l'autre sans repasser par l'arbre.

Ouvrez « Tarte aux pommes de mamie ». Le **bandeau** sous la barre Markdown rappelle le titre, le chemin, les étiquettes et le format de la note.

**Le Markdown en 30 secondes.** Inutile de l'apprendre : la barre Markdown insère les signes pour vous.

| Vous tapez | Vous obtenez | Bouton |
| --- | --- | --- |
| `# Titre` | titre de niveau 1 (`##` niveau 2, `###` niveau 3) | H1 H2 H3 |
| `**mot**` | **gras** | G (Ctrl+B) |
| `*mot*` | *italique* | I (Ctrl+I) |
| `~~mot~~` | ~~barré~~ | S |
| `` `mot` `` | `code` (chasse fixe) | \</> |
| `> texte` | citation en retrait | ❝ |
| `- texte` | liste à puces | • |
| `1. texte` | liste numérotée | 1. |
| `- [ ] texte` | case à cocher (`- [x]` cochée) | ☐ |
| `---` | filet horizontal | — |

**Sélectionnez** d'abord le texte, puis cliquez sur le bouton. Sans sélection, le bouton insère un exemple déjà sélectionné : tapez par-dessus. Les boutons de titre, de liste et de citation agissent sur toutes les lignes sélectionnées.

**Pas à pas.** Tapez la recette suivante dans la note :

```markdown
# Tarte aux pommes de mamie

La tarte du dimanche, transmise par mamie Odette. **Préparation : 20 min**, cuisson : 35 min.

## Ingrédients

- 1 pâte brisée
- 6 pommes golden
- 50 g de beurre
- 3 cuillères de sucre

## Préparation

1. Préchauffer le four à 200 °C.
2. Éplucher les pommes et les couper en lamelles fines.
3. Disposer les lamelles en rosace sur la pâte.
4. Parsemer de beurre et de sucre, enfourner 35 minutes.

> « Le secret, c'est de ne pas être pressé. » — Mamie

## Pour la prochaine fois

- [x] Tester avec des pommes reinettes
- [ ] Ajouter un peu de cannelle
```

**L'éditeur vous aide.**

- **Tableau** : le bouton **Table** insère un tableau prêt à remplir. Les cellules sont séparées par `|` ; la deuxième ligne (`|---|:---:|---:|`) règle l'alignement (`:---:` centré, `---:` à droite).
- **Bloc de code** : le bouton **\`\`\`** encadre les lignes sélectionnées, affichées telles quelles.
- **Annuler** : Ctrl+Z ; **rétablir** : Ctrl+Y. **Ctrl+D** duplique la ligne courante. **Ctrl+L** va à une ligne donnée.
- **Rechercher / remplacer dans la note** : bouton **⌕ Remplacer** ou **Ctrl+R** ; **F3** et **Maj+F3** passent à l'occurrence suivante ou précédente.
- **Taille du texte** : Ctrl++ et Ctrl+- ; Ctrl+0 revient à la taille par défaut. **Affichage › Minicarte** ajoute un aperçu de toute la note dans la marge.
- **Plan** : l'onglet **Plan** du panneau de droite liste les titres de la note ; un clic y amène le curseur.

**Le titre suit le texte.** Le premier titre `# …` de la note **est** son titre. Si vous écrivez `# Tarte aux pommes d'Odette`, l'arbre, le fil d'Ariane et les liens des autres notes se mettent à jour dès l'enregistrement.

Rédigez de même au moins deux autres recettes, par exemple « Gratin dauphinois » et « Velouté de potiron » : elles serviront aux étapes suivantes.

## Étape 4 — Relier les notes

Un lien vers une note s'écrit avec son titre entre doubles crochets : `[[Ingrédients de base]]`.

**Insérer un lien sans rien retenir.**

1. Dans la tarte, placez le curseur après « 1 pâte brisée ».
2. Cliquez sur **\[\[Note\]\]** dans la barre Markdown (ou **Ctrl+K**).
3. Une fenêtre liste toutes les notes, indentées comme dans l'arbre. Tapez « ingr » dans le filtre, choisissez « Ingrédients de base », puis **Choisir** (ou double-clic).
4. Le texte devient `- 1 pâte brisée (voir [[Ingrédients de base]])`.

**La complétion.** Vous pouvez aussi taper vous-même `[[` : l'éditeur propose aussitôt les titres des notes ; continuez à taper pour réduire la liste, puis **Entrée**.

Pour afficher un autre texte que le titre, **sélectionnez ce texte**, puis Ctrl+K : on obtient `[[Ingrédients de base|la pâte maison]]`.

Dans la note principale, écrivez par exemple : `Commencez par les [[Entrées]], puis les [[Plats]] et finissez par les [[Desserts]].`

**Les autres liens.**

| Bouton | Ce qui est inséré | Usage |
| --- | --- | --- |
| Lien | `[texte du lien](https://)` | une page web |
| Image | `![légende](images/photo.png)` | une photo : choisissez le fichier, wdnotes le **copie dans le dossier `images/`** du projet, qui reste ainsi complet et transportable |

Une image seule sur sa ligne devient une **figure** centrée. Sa largeur se règle par une instruction : `![Le plat](images/tarte.jpg){largeur: 60%}`.

**Les rétroliens.** wdnotes connaît aussi les liens dans l'autre sens. La barre d'état indique, pour la note ouverte, ses liens sortants et entrants ; l'onglet **Fiche** les liste, cliquables. En consultation, chaque note se termine par une ligne « Référencée par : » dont les titres, cliquables, mènent aux notes qui la citent.

**Citer d'abord, rédiger ensuite.** Écrivez un lien vers une note qui n'existe pas encore, par exemple `[[Pâte brisée maison]]` dans « Ingrédients de base ». En consultation, ce lien est signalé comme absent ; cliquez dessus : wdnotes propose de créer la note comme sous-note de la note courante. **Outils › Liens vers des notes absentes** les recense tous.

**Renommer sans casser les liens.** Sélectionnez « Ingrédients de base », **F2**, tapez « Ingrédients et bases ». Toutes les notes qui citaient l'ancien titre sont corrigées, et le titre `#` de la note aussi. Remettez ensuite l'ancien nom : la suite du guide l'utilise.

**Rechercher dans tout le carnet.** **Ctrl+F** place le curseur dans la case de recherche de la barre d'outils. Tapez « beurre » : l'onglet **Chercher** du panneau de gauche affiche chaque ligne trouvée (« Titre · L12 · texte »). Choisissez un résultat : la note s'ouvre et la ligne est sélectionnée.

## Étape 5 — Étiqueter les recettes

Une étiquette est un mot-clé attaché à une note (« végétarien », « brouillon »). Une note peut en porter plusieurs ; elles servent à repérer, filtrer, colorer et mettre en forme des groupes de notes.

**Poser des étiquettes.**

1. Sélectionnez « Velouté de potiron ».
2. Clic droit › **Étiquettes…** (ou **Note › Étiquettes…**).
3. La fenêtre rappelle les étiquettes déclarées dans le modèle. Tapez `végétarien, important` et validez : les étiquettes sont séparées par des virgules.
4. Étiquetez aussi « Gratin dauphinois » (`végétarien`) et « Crème brûlée » (`brouillon`).

Pour retirer une étiquette, rouvrez la fenêtre et effacez-la.

**Où les voit-on ?**

- dans l'**arbre** : « Velouté de potiron  #végétarien #important » ;
- dans le **bandeau** de l'éditeur et dans la **Fiche** ;
- en **consultation**, sous forme de pastilles colorées sous le titre ;
- dans le **graphe**, où la boîte de la note prend la couleur de sa première étiquette colorée.

**Filtrer par étiquette.** Tapez `#végétarien` (ou simplement `végétarien`) dans **Filtrer les notes…**.

Une étiquette peut être n'importe quel mot. Pour lui donner une **couleur** et un **format**, déclarez-la dans le modèle (étape 10.5).

## Étape 6 — Relire le carnet en consultation

La vue **◉ Consultation** montre les notes telles qu'elles seront imprimées : plus de signes Markdown, de vraies pages avec les polices, couleurs, marges, en-têtes et pieds de page du format. C'est le **même moteur** que l'export PDF : les coupures de page sont identiques.

**Ouvrir la consultation.** Onglet ◉ Consultation, bouton **◉ Consulter**, **Ctrl+E** ou double-clic sur une note de l'arbre. La vue s'ouvre sur la page qui contient le curseur de l'éditeur : vous relisez le passage que vous venez d'écrire.

**Choisir ce qu'on affiche.** La liste **Afficher** propose trois portées :

| Portée | Ce qui s'affiche | Quand l'utiliser |
| --- | --- | --- |
| Document du projet | tout le carnet : la note principale ★, puis les autres dans l'ordre de l'arbre (la note lexique est exclue) | relire l'ensemble |
| Note courante | seulement la note sélectionnée | aperçu pendant la rédaction |
| Note courante et ses sous-notes | la note et sa branche | relire un chapitre, par exemple « Desserts » |

En portée « Document du projet », la vue se place sur la note sélectionnée dans l'arbre.

**Naviguer.**

- La **molette** ou l'**ascenseur** à droite font défiler les pages ; **−** et **+** changent le zoom, **⤢ Ajuster** met les pages à la largeur de la vue.
- Un clic sur un lien `[[note]]` amène à cette note ; un lien web s'ouvre dans votre navigateur ; un lien vers une note absente propose de la créer.
- **⟳ Actualiser** (F5) recalcule la mise en page, **✎ Éditer** revient à la conception, **⇩ PDF** exporte ces mêmes pages.

**Aller-retour rapide.** Passer de la conception à la consultation ne refait que ce qui a changé : les notes non modifiées ne sont ni réanalysées ni redécoupées, et si rien n'a changé les pages s'affichent aussitôt. **⟳ Actualiser** (F5) recalcule tout, par exemple après avoir remplacé une image sur le disque.

**À observer.** La tarte apparaît avec son titre en couleur, les ingrédients à puces, les étapes numérotées, la citation avec un trait à gauche, les cases cochées ou non. Les tableaux longs se poursuivent sur la page suivante en répétant leur ligne d'en-tête.

La consultation se met à jour chaque fois que vous y revenez : écrivez, puis Ctrl+E.

## Étape 7 — Explorer le graphe des liens

La vue **⬡ Graphe** dessine le carnet comme une carte : chaque note est une boîte, chaque lien `[[…]]` une flèche.

**Lire le graphe.**

| Élément | Signification |
| --- | --- |
| Couleur d'une boîte | couleur de l'étiquette de la note, sinon celle de sa branche |
| Jauge et pastille chiffrée | nombre de liens de la note : « Ingrédients de base », très citée, a la jauge la plus remplie |
| Pastille ★ | la note principale |
| Sous-titre | étiquettes de la note, ou son format |
| Flèche pleine | un lien `[[…]]`, de la note qui cite vers la note citée |
| Trait en pointillés | la hiérarchie de l'arbre (parent → enfant) |

Sous le graphe, une ligne résume : nombre de notes, de liens et de notes sans aucun lien.

**Se déplacer.**

- **Molette** : zoom ; **glisser le fond** : déplacer la carte ; **glisser une boîte** : la repositionner (la position est gardée).
- **+**, **−**, **⤢ Ajuster** ; **⟳ Recalculer** refait la disposition automatique.
- La case **Hiérarchie (pointillés)** montre ou masque les liens parent-enfant.

**Interroger une note.** Cliquez sur une boîte : la fiche à droite du graphe affiche son titre, son format, ses liens sortants (→) et entrants (←), ses étiquettes et un extrait. **Double-cliquez** pour l'ouvrir dans l'éditeur.

**Créer un lien à la souris.** Glissez depuis la pastille au bord d'une boîte jusqu'à une autre boîte : wdnotes ajoute « Voir aussi : \[\[…\]\] » à la fin de la note de départ. Pour retirer un lien, modifiez le texte de la note.

**À quoi ça sert ?** Une recette sans flèche n'est citée nulle part et ne cite rien : il lui manque peut-être un renvoi. **Outils › Notes sans aucun lien** les liste.

## Étape 8 — Analyser le vocabulaire

Le panneau de droite compte les mots du carnet. Il répond à des questions comme « dans quelles recettes est-ce que j'utilise du beurre, et à quelle ligne ? ». Il se met à jour après chaque pause de frappe ; **Outils › Actualiser le lexique** le force.

Le lexique, le plan et les comptes de la barre d'état sont recalculés **en tâche de fond** pendant que vous écrivez : ils suivent le texte, même non enregistré, sans ralentir la saisie.

**L'onglet Termes.** Chaque mot du carnet, avec son nombre d'occurrences, du plus fréquent au moins fréquent. Les mots de moins de trois lettres et les mots vides (le, de, avec, pour…) sont ignorés. **Filtrer les termes…** réduit la liste.

L'exploration va du général au détail :

1. **Cliquez sur un terme**, par exemple « pommes » : la liste du bas affiche les **notes** qui l'emploient, avec le nombre d'occurrences.
2. **Cliquez sur une note** : la liste affiche les **lignes** concernées (L7, occurrences, texte).
3. **Double-cliquez sur une ligne** : la note s'ouvre, cette ligne sélectionnée.

**◂ Retour** remonte d'un niveau.

**La note lexique et l'onglet Familles.** Une famille regroupe des mots de même nature. Vous les déclarez dans la note lexique ◈ : un titre de niveau 2 par famille, puis les mots séparés par des virgules.

Ouvrez « Lexique » et remplacez son contenu par :

```markdown
# Lexique

## Fruits et légumes
pommes, pomme, potiron, terre, oignon, poivrons, tomates

## Produits laitiers
beurre, crème, lait, fromage, œufs

## Épicerie
sucre, farine, sel, poivre, cannelle, vanille

## Ustensiles
four, moule, casserole, plat, fouet
```

Une famille contient des **mots simples** : « pommes de terre » s'écrit `pommes, terre`. Mettez au besoin le singulier et le pluriel.

Enregistrez (Ctrl+S), puis ouvrez **Familles** : chaque famille apparaît avec son nombre de mots et le total de leurs occurrences. Les mots qui n'appartiennent à aucune famille sont rangés dans **« isolé »** : parcourez-la pour repérer les ingrédients oubliés. Les familles s'explorent comme les termes : famille, puis note, puis ligne.

Pour désigner une autre note comme note lexique : clic droit › **Définir comme note lexique ◈**.

## Étape 9 — Personnaliser un passage avec { }

wdnotes ajoute au Markdown des **instructions entre accolades**, placées à la fin d'une ligne, qui changent l'apparence de cette ligne. Elles sont colorées dans l'éditeur et invisibles en consultation.

**Une instruction sur une ligne.**

```markdown
# Tarte aux pommes de mamie {color: #8b4513; align: center}

La tarte du dimanche, transmise par mamie Odette. {italique; taille: 13}
```

Le titre devient brun et centré, l'introduction passe en italique un peu plus grande. Les instructions se séparent par des points-virgules ; une clé seule (`italique`) vaut « oui ».

**Les clés disponibles** (noms anglais ou français) :

| Clé (alias) | Effet | Exemple |
| --- | --- | --- |
| `color` (couleur) | couleur du texte | `{couleur: rouge}`, `{color: #a33}` |
| `bg` (fond) | couleur de fond | `{fond: #fff3a3}` |
| `font` (police) | Serif, Sans, Mono | `{police: Sans}` |
| `size` (taille) | taille en points, ou relative | `{taille: 14}`, `{size: +2}`, `{size: 120%}` |
| `bold`, `italic`, `underline`, `strike`, `upper` (gras, italique, souligne, barre, majuscules) | style du texte | `{gras; majuscules}` |
| `align` (alignement) | gauche, centre, droite, justifie | `{align: centre}` |
| `before`, `after` (avant, apres) | espace avant et après, en points | `{avant: 12}` |
| `indent` (retrait), `line` (interligne) | retrait gauche, interligne | `{retrait: 20; interligne: 1.6}` |
| `frame` (cadre), `border` (bordure) | cadre (left, box, bottom, top) et sa couleur | `{cadre: box; bordure: #c9a227}` |
| `prefix` (prefixe) | texte ajouté au début | `{prefixe: "Astuce : "}` |
| `break` (saut) | commence une nouvelle page | `{saut}` |
| `width` (largeur) | largeur d'une image | `{largeur: 60%}` |

Les couleurs acceptent `#rgb`, `#rrggbb` et des noms courants : rouge, bleu, vert, marine, or, gris…

**Les balises du modèle.** Plutôt que de répéter des instructions, utilisez une balise du modèle, précédée d'un point. Le modèle intégré en fournit huit :

| Balise | Rendu | Sorte |
| --- | --- | --- |
| `.alerte` | encadré rouge, préfixe d'avertissement | bloc |
| `.astuce` | encadré vert | bloc |
| `.encadre` | cadre complet | bloc |
| `.centre` | texte centré | bloc |
| `.signature` | à droite, en italique | bloc |
| `.surligne` | fond jaune | en ligne |
| `.petit` | texte plus petit | en ligne |
| `.rouge` | texte rouge | en ligne |

```markdown
Ne jamais ouvrir le four pendant les 20 premières minutes. {.alerte}

Une boule de glace vanille et c'est parfait. {.astuce}

Servir [tiède]{.surligne}, jamais [brûlant]{.rouge}.

**200 °C**{couleur: rouge} pendant 35 minutes.

::: encadre
Variante normande : une cuillère de calvados
sur les pommes avant la cuisson.
:::

Mamie Odette {.signature}
```

- `[texte]{.balise}` met en forme un passage ; un élément gras, italique ou un lien peut aussi être suivi de `{…}`.
- `::: balise` … `:::` s'applique à **plusieurs paragraphes**.
- Une ligne qui ne contient **que** des accolades, comme `{ taille: 9 }`, met en forme le paragraphe qui la précède.

**Sans rien taper.**

| Bouton | Action |
| --- | --- |
| ::: Bloc | choisir une balise de bloc : les lignes sélectionnées sont entourées par `::: balise` et `:::` |
| \[ \]{.} | choisir une balise en ligne : le texte sélectionné devient `[texte]{.balise}` |
| { } | choisir une balise, ou saisir vos propres instructions, ajoutées à la fin de la ligne |
| Saut | insère `\pagebreak` : la suite commence sur une nouvelle page, en consultation comme à l'export |

Aide-mémoire intégré : **Aide › Syntaxe Markdown étendue**.

## Étape 10 — Formats, étiquettes et modèles

Les instructions `{ }` règlent un passage ; les **formats** règlent l'apparence de notes entières. Tout se passe dans la vue **¶ Formats** (Ctrl+T).

| Notion | Contenu | Exemple |
| --- | --- | --- |
| Modèle | un ensemble de formats, d'étiquettes et de balises personnalisées ; un projet utilise un modèle | « Carnet de cuisine » |
| Format | la page (papier, marges, en-tête, pied de page, fond) et l'apparence de chaque balise | « Standard », « Dessert » |
| Étiquette | un nom, une couleur et, au besoin, un format associé | « végétarien » en vert |

### 10.1 Cloner le modèle intégré

Le modèle intégré « Classique » est **en lecture seule**. Pour le modifier, on en fait une copie :

1. Ligne **Modèle** : **Cloner…**
2. Nommez la copie « Carnet de cuisine ». Elle est créée, sélectionnée et utilisée par le projet.

Si vous tentez de modifier « Classique », wdnotes propose lui-même ce clonage. **Renommer…** et **Supprimer** ne concernent que vos copies ; **Exporter…** enregistre le modèle dans un fichier `.json`, **Importer…** reprend celui d'un autre projet.

### 10.2 Régler le format Standard

Dans la liste **Format**, choisissez « Standard » : c'est le format de base dont héritent les autres.

**La page.**

| Champ | Valeur pour le carnet |
| --- | --- |
| Papier, Orientation | A5, Portrait |
| Marges haut, bas, gauche, droite | 15, 15, 18, 15 (mm) |
| En-tête | `{project} — {title}` |
| Pied de page | `{page} / {pages}` |
| Fond | vide (blanc) ; **Couleur du fond…** ouvre la palette |

`{project}`, `{title}`, `{page}`, `{pages}` et `{date}` sont remplacés à la mise en page. Cliquez sur **Appliquer la page**.

**Les balises.** La grille contient une ligne par balise Markdown (`body`, `title`, `h1` à `h6`, `p`, `quote`, `li`, `task`, `codeblock`, `code`, `strong`, `em`, `strike`, `link`, `wikilink`, `table`, `th`, `td`, `hr`, `image`, `header`, `footer`), puis les balises personnalisées. Les colonnes reprennent les clés de l'étape 9 (Police, Taille, G, I, S, Couleur, Fond, Align., Avant, Après, Retrait, Cadre, Bordure, Préfixe) et **Autres { }** pour le reste (`line: 1.5; upper`). Cliquez dans une cellule pour la modifier.

Exemple : des sous-titres de couleur chaude.

1. Sélectionnez la ligne `h2`.
2. **Couleur…** : choisissez un brun orangé ; la cellule prend sa valeur (par exemple `#b5541c`).
3. **Police…** règle d'un coup police, taille, gras et italique.
4. Revenez en Consultation : tous les `##` du carnet ont changé.

**Une balise à vous.** **Nouvelle balise…** › `temps` › balise en ligne. Couleur `#b5541c`, G coché. Écrivez désormais `[35 min]{.temps}`. **Supprimer la balise** la retire du modèle.

### 10.3 Créer un format pour les desserts

1. Ligne **Format** : **Nouveau…** › « Dessert ». Ses cellules vides **héritent** du format Standard : ne réglez que les différences.
2. Fond : `#fff8f0`, puis **Appliquer la page**.
3. Ligne `title` : Couleur `#a0522d`, Taille `24`.

**Dupliquer…** copie le format affiché ; **Par défaut** en fait le format de base du modèle ; **Supprimer** le retire (les notes qui l'utilisaient héritent de nouveau).

### 10.4 Appliquer un format

1. Sélectionnez « Desserts », puis clic droit › **Format…** (ou **Cible = note courante**). La cible et son format actuel s'affichent.
2. Format « Dessert », politique **Note seule (les enfants héritent)**.
3. **✔ Appliquer le format**. La barre d'état indique le nombre de notes modifiées.

La tarte et la crème brûlée **héritent** du format de leur parent ; toute nouvelle recette sous « Desserts » aura le fond crème.

| Politique | Effet |
| --- | --- |
| Note seule (les enfants héritent) | seule la cible reçoit le format |
| Forcer sur tous les descendants | la cible et tous ses descendants, en écrasant leurs formats propres |
| Descendants sans format | seuls les descendants sans format propre |
| Descendants portant l'étiquette… | seuls les descendants qui portent l'étiquette choisie |
| Descendants sans format portant l'étiquette… | les deux conditions à la fois |

**Retirer (hériter)** efface le format propre de la cible. **Cible = projet (global)**, ou **Affichage › Mise en forme globale…**, donne un format à tout le projet.

### 10.5 Étiquettes avec couleur et format

1. Cadre « Étiquettes » : **Nouvelle étiquette…** › `végétarien`.
2. **Couleur…** : un vert (`#2e7d32`). **Format associé…** : choisissez un format, par exemple un format « Végétarien » au titre vert.
3. Les notes étiquetées « végétarien » prennent ce format, sauf si elles ont le leur.

**Comment wdnotes choisit le format d'une note** — la première réponse dans cet ordre :

1. le format propre de la note ;
2. le format associé à l'une de ses étiquettes ;
3. le format de son parent, en remontant l'arbre ;
4. le format global du projet ;
5. le format par défaut du modèle.

Le bandeau de l'éditeur et la Fiche indiquent toujours le format retenu et son origine. Vos modèles sont dans `templates/` : copiez le `.json` dans un autre projet pour y retrouver votre mise en forme.

## Étape 11 — Exporter et partager le carnet

Un export produit le **document du projet** tel qu'il apparaît en consultation : note principale d'abord, puis les notes dans l'ordre de l'arbre (sans la note lexique), avec formats, étiquettes, balises et instructions.

| Commande (menu Fichier) | Résultat | Pour quoi faire |
| --- | --- | --- |
| Exporter en PDF… (ou **⇩ PDF**) | un `.pdf` paginé, aux formats de page de chaque note, en-têtes et pieds numérotés, **liens cliquables** et **signets** | imprimer, envoyer par courriel |
| Exporter la note et ses sous-notes en PDF… | la même chose pour une branche seulement | imprimer un chapitre |
| Exporter en HTML/CSS/JS… | un **dossier** : `index.html`, `style.css`, `script.js` et `images/` ; sommaire latéral, recherche avec surlignage, thème sombre, impression soignée | publier le carnet, le lire dans un navigateur |
| Exporter en RTF… | un `.rtf` avec styles, tableaux, liens et numéros de page | Word, TextEdit, WordPad |
| Exporter pour LibreOffice (.fodt)… | un document OpenDocument en un seul fichier | le retravailler dans Writer |
| Exporter en Markdown (un fichier)… | toutes les notes réunies dans un seul `.md` | archiver, reprendre ailleurs |

**Pas à pas : imprimer le livret.**

1. Vérifiez la note principale ★ : c'est la première page.
2. **Fichier › Exporter en PDF…** › `Recettes de famille.pdf`.
3. Ouvrez le fichier : les pages sont celles de la consultation, les desserts ont leur fond crème, le pied affiche « 3 / 12 ».
4. Dans le lecteur PDF, les signets listent les recettes ; les liens `[[…]]` mènent à la bonne page.

Pour que **chaque recette commence sur une nouvelle page**, ajoutez `break: true` dans **Autres { }** de la ligne `title` du format Standard.

**Les polices.** Le PDF et la consultation utilisent les polices embarquées de Lexis+ : Serif devient Lora, Sans devient Poppins, Mono une police à chasse fixe. Les accents, « guillemets », œ et tirets sont gérés. Les autres exports transmettent le nom de la police au logiciel qui ouvre le fichier.

**Sans ouvrir l'interface.** Les mêmes exports et analyses se lancent depuis un terminal :

```
wdlexis+ exemples/wdnotes/principal.prg RecettesDeFamille export pdf  recettes.pdf
wdlexis+ exemples/wdnotes/principal.prg RecettesDeFamille export html site_recettes
wdlexis+ exemples/wdnotes/principal.prg RecettesDeFamille export fodt desserts.fodt "Desserts"
wdlexis+ exemples/wdnotes/principal.prg RecettesDeFamille stats
wdlexis+ exemples/wdnotes/principal.prg RecettesDeFamille mots 20
wdlexis+ exemples/wdnotes/principal.prg RecettesDeFamille familles
wdlexis+ exemples/wdnotes/principal.prg RecettesDeFamille liens
wdlexis+ exemples/wdnotes/principal.prg RecettesDeFamille orphelins
```

Formats d'export : `pdf`, `html`, `rtf`, `fodt`, `md`. Un titre de note en dernier argument limite l'export à cette note et à ses sous-notes. `aide` affiche l'usage.

## Outils, aide et confort

- **Outils › Statistiques du projet** : nombre de notes, de mots, de liens, de notes isolées et d'étiquettes.
- **Outils › Vérifier le projet** : titres en double, notes presque vides, formats inconnus, liens vers des notes absentes, absence de note principale ; chaque ligne mène à la note concernée.
- **Outils › Ouvrir le dossier du projet** : dans le gestionnaire de fichiers.
- **Affichage › Thème sombre / clair** ; **Affichage › Panneau de gauche** et **Lexique et plan** : afficher, masquer, détacher.
- **Aide** : ce guide, la syntaxe, les raccourcis et l'architecture s'affichent dans wdnotes, mis en page par son propre moteur.

## Aide-mémoire et dépannage

**Raccourcis clavier** (Cmd remplace Ctrl sur Mac) :

| Raccourci | Action |
| --- | --- |
| Ctrl+S | enregistrer (l'enregistrement est aussi automatique) |
| Ctrl+N / Ctrl+Maj+N | nouvelle note / nouvelle sous-note |
| F2 | renommer la note (les liens suivent) |
| Ctrl+K | insérer un lien vers une note |
| Ctrl+B / Ctrl+I | gras / italique |
| Ctrl+F | rechercher dans toutes les notes |
| Ctrl+R, F3, Maj+F3 | rechercher / remplacer dans la note, suivant, précédent |
| Ctrl+E ou F5 | consulter |
| Ctrl+G / Ctrl+T | graphe / formats |
| Ctrl+D | dupliquer la ligne (éditeur) ; ailleurs : favori |
| Alt+← / Alt+→ | note précédente / suivante |
| Alt+↑ / Alt+↓ | monter / descendre la note dans l'arbre |
| Ctrl+Z / Ctrl+Y | annuler / rétablir |
| Ctrl+L | aller à la ligne |
| Ctrl++ / Ctrl+- / Ctrl+0 | taille de la police de l'éditeur |

**Souris.**

| Où | Geste | Effet |
| --- | --- | --- |
| Arbre | clic / double-clic / clic droit | ouvrir / consulter / commandes |
| Fil d'Ariane | clic | aller à un parent |
| Consultation | molette / clic sur un lien | défiler / suivre le lien |
| Graphe | molette / glisser / clic / double-clic / glisser depuis une pastille | zoom / déplacer / fiche / ouvrir / créer un lien |
| Lexique | clic / double-clic / ◂ Retour | descendre / ouvrir la ligne / remonter |

**La syntaxe en un coup d'œil.**

```markdown
# Titre {color: #8b4513; align: center}
## Sous-titre
**gras**  *italique*  ~~barré~~  `code`
- puce          1. numéro          - [ ] tâche
> citation
[[Titre de note]]   [[Titre de note|texte affiché]]   [lien](https://…)
![légende](images/photo.png){largeur: 60%}
Paragraphe {.alerte}        [passage]{.surligne}
::: encadre
plusieurs paragraphes
:::
{ taille: 9 }               ← met en forme le paragraphe précédent
\pagebreak                  ← saut de page
```

**Questions fréquentes.**

- **Ai-je perdu une modification ?** Non : l'enregistrement est automatique. En cas de doute, Ctrl+S ; Ctrl+Z remonte loin dans l'historique de chaque note.
- **Mon lien `[[…]]` n'est pas cliquable.** Le titre ne correspond à aucune note (faute de frappe, accent) : il est signalé comme absent. Cliquez dessus pour créer la note, ou corrigez-le avec Ctrl+K.
- **Je ne peux pas modifier la grille des formats.** Le projet utilise « Classique », en lecture seule : **Cloner…** (étape 10.1).
- **Une note n'a pas le format attendu.** Le bandeau de l'éditeur indique le format retenu et son origine (étape 10.5).
- **Un mot manque dans une famille.** Le lexique compte des mots simples : ajoutez singulier et pluriel.
- **Le panneau de gauche a disparu.** Bouton **<<** / **>>** de la barre d'outils, ou **Affichage › Panneau de gauche**. S'il est dans une fenêtre à part, fermez celle-ci pour le remettre en place.
- **Modifier une note hors de wdnotes ?** Chaque note est un fichier `.md` de `notes/` ; éditez-le wdnotes fermé.
- **Ouvrir un projet créé avec la version wdgui ?** Directement : le format est le même, dans les deux sens.

**Pour aller plus loin.** La démonstration « Jardin partagé des Sables » montre toutes ces fonctions en place. `LISEZMOI.md` présente l'application et ses évolutions, `ARCHITECTURE.md` l'organisation du code.

### Encore une chose !
Un p'tit geste qui peut - grandement - nous aider... \[La caféïne c'est important pour une équipe de neuro-atypiques : TSA, TDAH, TAG, HPI et/ou THPI (membres de **mensa.fr** et de **triplenine.org**).\]

[![Buy Me a Coffee](buymeacoffe-fre.png)](https://buymeacoffee.com/sonaliwan.fr)
