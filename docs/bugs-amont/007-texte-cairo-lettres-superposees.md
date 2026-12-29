# 007 – Texte Cairo dessiné avec des lettres superposées

- **Revue du 28/12/2026** : **Sans suite**, faute de cas reproductible. Le défaut n'est pas revenu depuis J06 à notre connaissance.
- **État** : notes d'analyse, **pas de rapport à envoyer** : il manque un cas minimal reproductible.
- **Projet visé, si un cas est trouvé** : pharo-project/pharo (Athens-Cairo) ou pharo-graphics/Roassal.
- **Contournement** : `EbiosRMRadarDessin class>>police:` garde un objet police par taille. Effet non prouvé.

## Symptôme

Lors de l'export PNG d'un radar, le titre « Dangerosité de 100 parties prenantes » a été dessiné avec « D » et « a » superposés, puis « 1 », « 0 », « 0 » superposés ; le texte entier était plus étroit. Vu dans 13 sessions, toujours au cinquième export d'une même session, quand le radar exporté en dernier avait été construit avant les quatre autres.

## Ce qui est établi

- Les positions des caractères calculées par Cairo pour ce libellé (`CairoFontMetricsProvider>>glyphsOf:`) sont fausses au moment du défaut : recalculées juste après, elles sont fausses de la même façon. La police mise à l'échelle par Cairo garde donc de mauvaises mesures pour certains caractères.
- Pharo ne change pas la taille de la police FreeType pendant ce temps : aucun appel à `FT2Face>>setPixelWidth:height:` relevé pendant la séquence.
- Épingler en mémoire les tableaux de caractères avant le dessin ne change rien.
- Le défaut dépend de l'état exact de la mémoire : toute modification du script d'essai, et même l'ajout d'une mesure, le fait disparaître. Recharger l'ancien code dans l'image ne le reproduit plus.

## Piste

`CairoScaledFont class>>fromFreetypeFont:` copie la face FreeType et garde la police Cairo dans `CairoBackendCache`, un dictionnaire à clés faibles. Quand la police Pharo est collectée, la face copiée peut être libérée alors que Cairo la référence encore dans ses propres caches. Une nouvelle face allouée à la même adresse hériterait alors d'un état périmé. Non vérifié.

## Essais sans résultat

- 300 créations de polices avec ramasse-miettes forcé, mesures comparées : aucun écart.
- 400 rendus de texte à plusieurs échelles avec polices recréées : images identiques.

## Pour reprendre

Script de la séquence fautive : construire `EbiosRMExemplesRadar aleatoire: 100 graine: 6`, exporter les quatre autres exemples, puis celui-ci (scripts `j6g7.st` et `j6k3.st` de la session du 15/12/2026, non conservés dans le dépôt). Si le défaut revient en usage, garder l'image Pharo telle quelle pour l'analyser.
