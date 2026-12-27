# Blood Browser, guide français

Guide français indépendant pour installer et tester **Blood Browser** sur Windows : un navigateur headless (« sans fenêtre ») écrit de zéro dans le langage Blood, tenant dans un fichier unique, sans moteur Chromium.

- Dépôt : [Adam-s-tech/blood-browser](https://github.com/Adam-s-tech/blood-browser) — le guide français vit dans le dossier [`guide-fr/`](.) de ce fork de veille
- Page de synthèse sur le Lab : `lab.adamai.fr/guides/blood-browser/` *(à publier)*
- Fork de veille : [Adam-s-tech/blood-browser](https://github.com/Adam-s-tech/blood-browser)
- Projet d'origine : [context-dot-dev/blood-browser](https://github.com/context-dot-dev/blood-browser)
- Vidéo de veille : [Blood Browser GitHub: The New 26MB Browser CPU AI Crawls 933 Pages in 3.8s!](https://www.youtube.com/watch?v=U0uTDktajlE)

> Projet indépendant. Ce guide n'est ni officiel, ni approuvé par Context.dev, éditeur de Blood Browser.

## Périmètre

- **Windows x64 uniquement**, avec le CLI natif expérimental (sans WSL).
- Public : tech curieux et non-développeurs accompagnés, pas spécialistes de la ligne de commande.
- **Hors périmètre** : MCP, WSL2, Docker, agents IA, CDP/WebDriver — à traiter dans un second guide.

## Contenu prévu

| Page | Sujet |
|---|---|
| Introduction | Ce que Blood Browser fait, ce qu'il ne faut pas en attendre |
| Installation Windows | Télécharger, vérifier, installer sans administrateur |
| Premiers tests | `version`, `doctor`, `html`, `text`, `markdown`, `screenshot`, `pdf` |
| Comprendre les résultats | Ce que l'on mesure, ce que l'on ne mesure pas |
| Limites et sécurité | Pré-alpha, pas d'audit, binaire non signé, pages à éviter |
| Dépannage et FAQ | SmartScreen, AVX2, ExecutionPolicy, erreurs courantes |
| Désinstallation | Retirer le binaire et l'entrée PATH |
| Crédits et licence | Filiation, AGPL-3.0, obligations |

## État

**Brouillon.** Le guide est en cours de rédaction et aucun test complet n'est encore publié. Le kit de test et le workflow GitHub Actions sont prêts ; les résultats seront datés, versionnés et versés dans `tests/vm/resultats/` ou en artefact.

États du Lab visés : `Guide français` une fois le texte écrit, `Test partiel` après installation et désinstallation vérifiées, `Testé` après deux passages complets (à froid puis à chaud).

## Tester dans un environnement jetable

- **VM Windows 11 x64** : voir [tests/vm/LISEZMOI.md](tests/vm/LISEZMOI.md).
- **Runner GitHub Actions jetable** : onglet Actions du dépôt → **Test Blood Browser (Windows)** → *Run workflow*. Le rapport est publié en artefact et dans le résumé du job.

Le binaire testé est expérimental et non signé. Ne jamais l'exécuter sur une machine contenant des données sensibles.

## Licence et crédits

Les contenus du guide français (ce dossier `guide-fr/` : textes, scripts, workflow) sont publiés sous **AGPL-3.0-or-later**, pour rester cohérent avec le guide Jarvis du Lab. Le texte intégral est dans [LICENSE](LICENSE) ; les filiations, sources et marques sont dans [CREDITS.md](CREDITS.md).

Le dépôt à la racine reste le fork du projet officiel **Blood Browser**, sous licence **MIT**, appartenant à ses auteurs (Context.dev). Le guide est indépendant et n'est ni officiel, ni approuvé par Context.dev.
