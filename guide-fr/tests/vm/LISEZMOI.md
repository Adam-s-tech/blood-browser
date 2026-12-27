# Kit de test — Blood Browser CLI Windows x64 (VM jetable)

Ce kit sert à valider, dans une **VM Windows 11 x64 jetable**, le parcours « découverte sans WSL » destiné au futur guide français.

## Ce que fait le script

1. Télécharge depuis GitHub les fichiers de la release officielle épinglée (par défaut **v0.1.8**) : `install.ps1`, `SHA256SUMS`, `NOTICES.txt`, `blood-browser-windows-x64.exe`.
2. Vérifie les empreintes SHA-256.
3. Lance l'installateur officiel en mode utilisateur (aucun droit administrateur, installation dans `%LOCALAPPDATA%\Programs\Blood Browser`), avec ajout au PATH utilisateur.
4. Exécute : `version`, `doctor`, `html`, `text`, `markdown`, `screenshot`, `pdf` sur `https://example.com` uniquement.
5. Teste la désinstallation (suppression du dossier d'installation et de l'entrée PATH utilisateur).
6. Rédige un rapport Markdown, un JSON, conserve les sorties et produit une archive ZIP à renvoyer.

## Prérequis

- **VM Windows 11 x64** avec Internet (VirtualBox, VMware, Hyper-V, ou runner GitHub Actions `windows-latest`).
- CPU exposant **AVX2** (x86-64-v3).
- Environnement **jetable** : aucun compte, aucun mot de passe, aucune donnée sensible, aucun site bancaire ou privé.
- Le binaire Blood Browser est **expérimental, non signé et sans audit de sécurité**. C'est précisément pour cela qu'on ne le teste pas sur ta machine de travail.

## Utilisation dans la VM

1. Copie le dossier `guide-fr/tests/vm` dans la VM (par exemple sur le Bureau), ou clone le dépôt dans la VM.
2. Ouvre **Windows PowerShell 64 bits** dans ce dossier.
3. Lance :

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\test-blood-browser.ps1 -Version v0.1.8
```

4. Tape `OUI` à la demande de confirmation.
5. À la fin, récupère l'archive affichée :
   `resultats\resultats-test-v0.1.8-<horodatage>.zip`.

Si l'exécution de scripts est bloquée, la commande ci-dessus utilise `-ExecutionPolicy Bypass` uniquement pour ce processus. En cas de doute, relis le script avant de l'exécuter.

## Renvoi des résultats

Transfère l'archive ZIP dans l'espace de travail (ou donne son chemin) : elle contient le rapport, les logs, la capture PNG, le PDF et les sorties texte. Le guide ne sera rédigé qu'après dépouillement.

## Après le test

Par défaut, le script désinstalle le binaire à la fin et vérifie que le dossier et l'entrée PATH ont bien disparu. Pour inspecter le binaire avant désinstallation, ajouter `-KeepInstalled` à la commande. La VM peut ensuite être détruite.

## Option GitHub Actions

Le workflow [`.github/workflows/test-blood-browser-windows.yml`](../../../.github/workflows/test-blood-browser-windows.yml) exécute ce script sur un runner `windows-latest` avec l'option `-NonInteractive` et publie les résultats en artefact. Ce runner est un environnement jetable, mais ce n'est pas un Windows 11 grand public (pas de SmartScreen) : il valide le CLI, pas l'expérience de bureau complète.
