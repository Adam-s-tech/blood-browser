# Prochains tests

Liste des points que la documentation officielle et la vidéo ne permettent pas de vérifier. Chaque ligne indique quoi tester et quelle page mettre à jour ensuite. Ce fichier n'est pas destiné à la navigation du site.

Mise à jour : 27 décembre 2026.

**Pré-test CI réussi** le 27 décembre 2026 sur GitHub Actions `windows-latest` (Windows Server 2025) avec Blood Browser v0.1.8 : voir [le rapport daté](tests/rapports/2026-12-27-windows-server-2025.md) et [le run](https://github.com/Adam-s-tech/blood-browser/actions/runs/52104730104).

## Vérifiés par le pré-test CI (Windows Server 2025, runner jetable)

| Point | Résultat |
|---|---|
| Téléchargement de la release officielle v0.1.8 | OK, 4 fichiers téléchargés |
| Empreintes SHA-256 | OK pour l'exécutable, `NOTICES.txt` et `install.ps1` |
| Installation officielle | `install.ps1 -FromDirectory ... -AddToPath`, code 0, sans administrateur, en 0,9 s environ |
| Emplacement | `%LOCALAPPDATA%\Programs\Blood Browser\blood-browser.exe`, 38 873 600 octets |
| Entrée PATH utilisateur | Ajoutée puis retirée lors du test |
| `version` | `blood-browser 0.1.8`, code 0 |
| `doctor` | code 0 ; CLI natif Windows expérimental, 147 polices, 172 racines de confiance |
| `html`, `text`, `markdown` | OK sur `https://example.com`, sorties non vides |
| `screenshot`, `pdf` | OK sur `https://example.com`, signatures PNG/PDF valides |
| Désinstallation | OK : dossier supprimé, entrée PATH retirée |

## Reste à vérifier — Windows 11 grand public (VM)

| Point | À vérifier | Page à compléter |
|---|---|---|
| Installation Windows 11 x64 | `install.ps1` officiel, sans administrateur, dossier et entrée PATH | Installation Windows |
| Signature et confiance | Binaire non signé, comportement réel SmartScreen et Defender | Installation, Sécurité |
| ExecutionPolicy | Message réel sur un Windows 11 par défaut et procédure recommandée | Dépannage |
| CPU sans AVX2 | Message d'erreur réel, comportement | Dépannage |
| Réinstallation / mise à jour | Remplacement de l'exécutable existant, conservation ou non des réglages | Désinstallation |
| Commandes et sorties | Refaire le parcours du guide avec captures d'écran | Premiers tests |
| Limites observées | Pages non rendues, lenteur, erreurs réseau | Limites |
| Chiffres de l'éditeur | Ne pas reproduire les 933 pages ; constater seulement ce que nos tests mesurent | Comprendre les résultats |

## Méthode

Pour passer un guide de l'état `Guide français` à `Test partiel`, puis `Testé` :

1. **Essai à froid** sur une VM Windows 11 x64 propre : suivre le guide, relever date, version de Blood Browser, modèle de machine, système, durée, captures.
2. **Essai à chaud** après redémarrage, sur la même VM : refaire le parcours complet et comparer.
3. Le workflow GitHub Actions est un **pré-test reproductible** sur `windows-latest` (installation, commandes, désinstallation). Il ne remplace pas un essai Windows 11 grand public.
4. Consigner les limites et les points non vérifiés. Un résultat absent n'est pas un succès.

## Après les tests

1. Rédiger les pages du guide et corriger selon les observations.
2. Ajouter les captures et résultats dans `tests/rapports/`.
3. Mettre à jour l'entrée du registre du Lab : `statut`, date de test, lien du rapport.
4. Relancer la construction et la vérification du site, republier et vérifier les URL.
