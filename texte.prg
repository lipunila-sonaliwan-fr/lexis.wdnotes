&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& wdnotes : utilitaires de texte (caractères, lignes, recherche, nombres, XML).

&& Liste des caractères d'une chaîne (les analyseurs travaillent sur cette liste).
fonction CARS(s)
retourner caracteres(s)

&& Concaténation des caractères cs[d..f] (inclus).
fonction MORCEAU(cs, d, f)
  si f < d
    retourner ""
  finsi
  locale p = {}
  pour i = d a f
    inserer(p, cs[i])
  suivant
retourner joindre(p, "")

&& Vrai si le motif commence à la position i de cs (sans dépasser f).
fonction COMMENCE_A(cs, i, f, motif)
  locale m = #motif
  si i + m - 1 > f
    retourner faux
  finsi
  pour k = 1 a m
    si cs[i + k - 1] <> souschaine(motif, k, 1)
      retourner faux
    finsi
  suivant
retourner vrai

&& Position du motif dans cs à partir de i (sans dépasser f), 0 si absent.
fonction CHERCHE_CS(cs, motif, i, f)
  locale m1 = souschaine(motif, 1, 1)
  locale j = i
  tantque j <= f
    si cs[j] = m1 et COMMENCE_A(cs, j, f, motif)
      retourner j
    finsi
    j += 1
  fintantque
retourner 0

&& Position du motif dans la chaîne s à partir de depuis (1 = début), 0 si absent.
fonction TROUVER(s, motif, depuis)
  si depuis = nul ou depuis < 1
    depuis = 1
  finsi
  si depuis > #s
    retourner 0
  finsi
  locale p = position(motif, souschaine(s, depuis))
  si p = 0
    retourner 0
  finsi
retourner p + depuis - 1

&& Lignes d'un texte (fins de ligne Windows, Mac ou Unix).
fonction LIGNES(s)
  si s = nul ou s = ""
    retourner {""}
  finsi
  locale t = remplacertexte(remplacertexte(s, car(13) + car(10), car(10)), car(13), car(10))
retourner decouper(t, car(10))

fonction NL()
retourner car(10)

fonction ESTBLANC(s)
retourner s = nul ou rogner(remplacertexte(s, car(9), " ")) = ""

&& Nombre d'espaces au début d'une ligne.
fonction INDENT(s)
  locale n = 0
  locale l = #s
  tantque n < l et souschaine(s, n + 1, 1) = " "
    n += 1
  fintantque
retourner n

fonction ESTCHIFFRE(c)
retourner c >= "0" et c <= "9" et #c = 1

fonction ESTLETTRE(c)
retourner majuscule(c) <> minuscule(c)

fonction ESTALNUM(c)
retourner ESTLETTRE(c) ou ESTCHIFFRE(c)

fonction ESTESPACE(c)
retourner c = " " ou c = car(9) ou c = car(10)

&& Ponctuation ASCII (échappée par \ en Markdown).
fonction ESTPONCT(c)
retourner #c = 1 et position(c, "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~") > 0

&& Mots séparés par des espaces (ou tabulations), sans éléments vides.
fonction MOTS_ESPACES(s)
  locale r = {}
  pour chaque m dans decouper(remplacertexte(s, car(9), " "), " ")
    si m <> ""
      inserer(r, m)
    finsi
  suivant
retourner r

&& Minuscules sans accents : clef de tri et de comparaison.
fonction PLIER(s)
  locale t = minuscule(s)
  pour chaque p dans {{"à", "a"}, {"â", "a"}, {"ä", "a"}, {"á", "a"}, {"ç", "c"}, {"é", "e"}, {"è", "e"}, {"ê", "e"}, ;
                      {"ë", "e"}, {"î", "i"}, {"ï", "i"}, {"í", "i"}, {"ô", "o"}, {"ö", "o"}, {"ó", "o"}, {"ù", "u"}, ;
                      {"û", "u"}, {"ü", "u"}, {"ú", "u"}, {"ÿ", "y"}, {"ñ", "n"}, {"œ", "oe"}, {"æ", "ae"}}
    t = remplacertexte(t, p[1], p[2])
  suivant
retourner t

fonction EGAL_I(x, y)
retourner minuscule(rogner(x)) = minuscule(rogner(y))

&& Index (1..n) d'une valeur dans une liste, 0 si absente.
fonction INDICE(l, v)
  pour i = 1 a #l
    si l[i] = v
      retourner i
    finsi
  suivant
retourner 0

&& Retire la première occurrence d'une valeur d'une liste.
procedure ENLEVER(l, v)
  locale i = INDICE(l, v)
  si i > 0
    retirer(l, i)
  finsi
retourner

&& Copie profonde d'une valeur (tables imbriquées).
fonction COPIE_PROFONDE(v)
  si type(v) <> "table"
    retourner v
  finsi
  locale r = {}
  pour chaque k, x dans v
    r[k] = COPIE_PROFONDE(x)
  suivant
retourner r

&& Nombre d'un texte (virgule décimale, unités pt/mm/px ignorées), défaut sinon.
fonction NOMBRE_OU(v, defaut)
  si v = nul
    retourner defaut
  finsi
  si type(v) = "nombre"
    retourner v
  finsi
  locale s = rogner(minuscule(chaine(v)))
  pour chaque u dans {"pt", "mm", "px"}
    si finitpar(s, u)
      s = rogner(gauche(s, #s - 2))
    finsi
  suivant
  locale n = nombre(remplacertexte(s, ",", "."))
retourner sisinon(n = nul, defaut, n)

&& Nombre compact pour SVG, PDF, RTF (deux décimales au plus).
fonction NUM(x)
  locale r = arrondi(x, 2)
  si r = 0
    retourner "0"
  finsi
retourner chaine(r)

&& Échappement XML (texte et attributs SVG, HTML, ODT).
fonction XML(s)
retourner html(chaine(s))

&& Texte sans tabulation ni fin de ligne (cellules, lignes de détail).
fonction UNE_LIGNE(s)
retourner remplacertexte(remplacertexte(remplacertexte(chaine(s), car(9), " "), car(13), " "), car(10), " ")

&& Coupe un texte à n caractères au plus (avec « … »).
fonction COUPER(s, n)
  si #s <= n
    retourner s
  finsi
retourner rognerd(gauche(s, n - 1)) + "…"

&& Horodatage ISO local (création et modification des notes).
fonction HORODATAGE_ISO()
retourner systeme.date("%Y-%m-%dT%H:%M:%S")

fonction DATE_FR()
retourner systeme.date("%d/%m/%Y")
