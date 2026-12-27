# Prochains tests

Liste des points que la documentation officielle et la vidéo ne permettent pas de vérifier. Chaque ligne indique quoi tester et quelle page mettre à jour ensuite. Ce fichier n'est pas destiné à la navigation du site.

Mise à jour : 27 décembre 2026. **Aucun test n'a encore été exécuté pour ce guide.**

## Reste à vérifier

| Point | À vérifier | Page à compléter |
|---|---|---|
| Installation Windows 11 x64 | `install.ps1` officiel, sans administrateur, dossier `%LOCALAPPDATA%\Programs\Blood Browser`, entrée PATH | Installation Windows |
| Signature et confiance | Binaire non signé, comportement SmartScreen, contrôle SHA-256 | Installation, Sécurité |
| `version` | Sortie exacte, code de retour | Premiers tests |
| `doctor` | Sortie exacte, éventuelles alertes | Premiers tests |
| `html`, `text`, `markdown` | Résultats sur `example.com` et sur la documentation officielle | Premiers tests |
| `screenshot`, `pdf` | Fichiers produits, signature PNG/PDF, tailles | Premiers tests |
| Durées | Temps par commande, réseau inclus, sans extrapolation | Premiers tests |
| Désinstallation | Dossier supprimé, entrée PATH retirée, code de retour | Désinstallation |
| Réinstallation | Mise à jour par réinstallation, comportement de l'ancien fichier | Désinstallation |
| SmartScreen et ExecutionPolicy | Messages réels sur Windows 11, contournement documenté | Dépannage |
| CPU sans AVX2 | Message d'erreur réel, comportement | Dépannage |
| Limites observées | Pages non rendues, lenteur, erreurs réseau | Limites |
| Chiffres de l'éditeur | Ne pas reproduire les 933 pages ; seulement constater ce que nos tests mesurent | Comprendre les résultats |

## Méthode

Pour passer un guide de l'état `Guide français` à `Test partiel`, puis `Testé` :

1. **Essai à froid** sur une VM Windows 11 x64 propre : suivre le guide, relever date, version de Blood Browser, modèle de machine, système, durée, captures.
2. **Essai à chaud** après redémarrage, sur la même VM : refaire le parcours complet et comparer.
3. Le workflow GitHub Actions sert de **pré-test reproductible** sur `windows-latest` (installation, commandes, désinstallation). Il ne remplace pas un essai Windows 11 grand public (pas de SmartScreen, version de serveur).
4. Consigner les limites et les points non vérifiés. Un résultat absent n'est pas un succès.

## Après les tests

1. Corriger les pages concernées.
2. Mettre à jour `tests/vm/resultats/` et la date en tête du guide.
3. Mettre à jour l'entrée du registre du Lab : `statut`, date de test, lien du rapport.
4. Relancer la construction et la vérification du site, republier et vérifier les URL.
