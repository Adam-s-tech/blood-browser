# Rapport de pré-test — Blood Browser v0.1.8 sur Windows Server 2025

**Date :** 27 décembre 2026, 11 h 55 UTC
**Statut du guide :** brouillon — pré-test CI réussi, essai Windows 11 grand public à venir
**Run GitHub Actions :** [52104730104](https://github.com/Adam-s-tech/blood-browser/actions/runs/52104730104)
**Commit testé :** `95121b4e44b655e5b5602cb50f1dd325881eff7e`
**Version testée :** Blood Browser `v0.1.8`

## Objet

Vérifier dans un environnement Windows jetable que le parcours « découverte sans WSL » fonctionne : téléchargement des fichiers de la release officielle, contrôle SHA-256, installation officielle dans le profil utilisateur, commandes de base sur une page publique neutre, puis désinstallation et retrait du PATH.

Ce rapport décrit aussi ce qui n'a pas été vérifié. Un test réussi sur un runner de serveur n'est pas un test réussi sur un poste Windows 11 grand public.

## Environnement de mesure

| Élément | Valeur |
|---|---|
| Exécution | GitHub Actions, runner `windows-latest` (`ImageOS` : `win25-vs2026`, `ImageVersion` : `20261213.340.1`) |
| Machine | Microsoft Corporation, Virtual Machine |
| Système | Microsoft Windows Server 2025 Datacenter 10.0.26100 (build 26100) |
| Processeur | AMD EPYC 9V74 80-Core, 4 cœurs logiques exposés |
| PowerShell du kit | Windows PowerShell 5.1.26100.34029 |
| PowerShell du job | pwsh 7.6.11 (GitHub Actions) |
| Binaire | `blood-browser-windows-x64.exe`, 38 873 600 octets |
| SHA-256 du binaire | `a557d211058331d17897813bd953c7cca36f8ec24d6a19f123c7b2a7d816cfb2` |
| Page de test | `https://example.com` uniquement |
| Source | Release officielle `v0.1.8` du dépôt `context-dot-dev/blood-browser` |

Les empreintes du binaire, de `NOTICES.txt` et de `install.ps1` correspondent au fichier `SHA256SUMS` de la release. L'installation officielle (`install.ps1 -FromDirectory ... -AddToPath`) s'est terminée avec le code 0 en 0,9 s environ, sans droits administrateur, dans `%LOCALAPPDATA%\Programs\Blood Browser`.

## Résultats

| Test | Commande | Code | Durée (ms) | Statut | Détail |
|---|---|---:|---:|---|---|
| version | `blood-browser version` | 0 | 10 | PASS | sortie `blood-browser 0.1.8` |
| doctor | `blood-browser doctor` | 0 | 34 | PASS | 147 fichiers de police système, 172 racines de confiance |
| html | `blood-browser html https://example.com` | 0 | 96 | PASS | sortie non vide (1 990 caractères) |
| text | `blood-browser text https://example.com` | 0 | 87 | PASS | sortie non vide (929 caractères) |
| markdown | `blood-browser markdown https://example.com` | 0 | 82 | PASS | sortie non vide (970 caractères) |
| screenshot | `blood-browser screenshot https://example.com -o ...png` | 0 | 2 499 | PASS | PNG de 91 791 octets, signature valide |
| pdf | `blood-browser pdf https://example.com -o ...pdf` | 0 | 101 | PASS | PDF de 32 634 octets, signature valide |
| désinstallation | suppression du dossier et de l'entrée PATH utilisateur | — | — | PASS | dossier supprimé, entrée PATH retirée |

**Verdict : PASS.**

Les durées incluent le réseau et ne constituent pas un benchmark. Le `doctor` signale « Windows native CLI: single-process experimental build ». L'artefact complet (rapport, journal, sorties, PNG, PDF, logs d'installation) est attaché au run GitHub Actions pendant 30 jours ; son contenu est reproductible par le workflow.

## Incident de parcours

Le premier essai (run `52104567198`) a échoué sur `text` et `markdown` : le script exigeait la chaîne « Example Domain » dans le texte extrait, alors que la page `example.com` a changé de contenu et n'affiche plus ce titre dans son corps de texte (il reste dans le titre HTML). Les commandes elles-mêmes fonctionnaient (code 0, sortie correcte). L'assertion a été assouplie dans le commit `95121b4` : sortie non vide d'au moins 100 caractères et présence du mot « documentation ».

## Ce qui n'a pas été vérifié

- **Windows 11 grand public** : ce runner est un Windows Server 2025. SmartScreen, Defender, l'interface utilisateur et l'expérience d'un poste de travail réel n'ont pas été testés.
- **ExecutionPolicy** réelle d'un poste Windows 11 ; le kit est lancé ici avec `-ExecutionPolicy Bypass`.
- **CPU sans AVX2** et message d'erreur associé.
- **Réinstallation / mise à jour** au-dessus d'une version existante.
- Pages complexes, applications web lourdes, sites bloquant les robots, vidéo/audio.
- Les chiffres de performance de l'éditeur (933 pages, 34× moins de RAM, etc.) : non reproduits ici.
- MCP, WSL2, Docker, CDP et WebDriver : hors périmètre de ce guide Windows natif.
- Sécurité : le binaire est expérimental, non signé et sans audit.

## Rejouer

```powershell
# Onglet Actions du dépôt : Test Blood Browser (Windows) > Run workflow
# Version : v0.1.8 | Libellé : manuel
# Ou localement dans une VM Windows 11 x64 jetable :
powershell -NoProfile -ExecutionPolicy Bypass -File .\guide-fr\tests\vm\test-blood-browser.ps1 -Version v0.1.8
```

Le test ne doit jamais être exécuté sur une machine contenant des comptes, des mots de passe ou des données sensibles.
