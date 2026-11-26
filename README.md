# CityTic

Jeu TIC-80 en Lua.

- `CityTic.tic` : la cartouche complete (code, dessins, map, sons).
- `lua/CityTic.lua` : le code du jeu en texte, facile a lire et a comparer.

## Sauvegarder sur GitHub

1. Dans TIC-80 : `save` (ou Ctrl+S).
2. Puis dans le dossier du projet :

       git add .
       git commit -m "ce que j'ai change"
       git push

Le `.lua` est mis a jour tout seul au moment du commit.

Pour mettre le `.lua` a jour sans commit : `python outils/tic2lua.py`

## Modifier le .lua dans un autre editeur

Remettre le code dans la cartouche, dans la console TIC-80 :

    load CityTic
    import code lua/CityTic.lua
    save

Faire cet import AVANT le commit. Sinon le commit est bloque quand la
cartouche a ete ajoutee et que son `.lua` est plus recent, pour ne pas
effacer tes changements.

Pour abandonner les changements du `.lua` : `python outils/tic2lua.py --force`

## Sur un autre ordinateur

Apres un `git clone`, activer la mise a jour automatique (Python requis) :

    git config core.hooksPath outils/hooks
