# SSIS dans Docker (Windows containers) — guide

Objectif : tenter d'exécuter SSIS dans un conteneur Docker Windows. Ce dossier contient des modèles (Dockerfile, script PowerShell) pour construire une image Windows contenant SQL Server + SSIS.

Important — limitations
- SSIS est une technologie Windows et ne peut tourner que sur un conteneur Windows ou une VM Windows.
- Docker "Windows containers" fonctionne uniquement sur un hôte Windows (Windows Server 2019/2022, Windows 10/11 + Docker Desktop en mode Windows containers).
- Exécuter SSIS dans un conteneur peut rencontrer des limitations (services COM, permissions, registration d'Assembly). Il est souvent plus simple et plus fiable d'utiliser une VM Windows.
- Vous êtes responsable des licences Microsoft (SQL Server). Utilisez des images/versions Developer pour dev/test.

Prérequis
- Hôte Windows avec Docker Desktop (mode Windows containers) ou Windows Server avec Docker Engine.
- Téléchargements : placez les installateurs nécessaires dans un dossier `./ssis/windows/install/` dans le contexte de build. Exemples : installateur SQL Server Developer Media.
- Espace disque et mémoire suffisants.

Fichiers fournis
- `Dockerfile.windows` : template Dockerfile pour construire l'image.
- `install_ssis.ps1` : script PowerShell appelé depuis le Dockerfile pour lancer l'installation en mode silencieux (à adapter aux noms exacts des installateurs).

Étapes de construction (sur un hôte Windows)

1) Prépare le contexte de build :

```
mkdir -p ssis/windows/install
# Copier ici le binaire d'installation SQL Server (ex: SQLServer2019-SSEI-Dev.exe) et autres fichiers requis
cp C:\Downloads\SQLServer2019-SSEI-Dev.exe ssis\windows\install\
```

2) Construire l'image (depuis la racine du repo) :

```powershell
cd ssis/windows
docker build -f Dockerfile.windows -t ssis-image .
```

3) Lancer un conteneur :

```powershell
docker run -it --name ssis-test -p 1433:1433 ssis-image powershell
```

Notes pratiques
- Si le build échoue à cause d'un fichier manquant ou d'un timeout lors de l'installation, il faudra adapter `install_ssis.ps1` pour utiliser le bon nom d'installateur et options silencieuses.
- Certaines fonctionnalités (ex : Visual Studio/SSDT, catalog SSISDB) peuvent nécessiter des étapes supplémentaires (installation de SQL Server Management Tools, déployer SSISDB via T-SQL).

Alternative recommandée
- Si vous pouvez, préférez provisionner une VM Windows (locale ou cloud) et automatiser l'installation de SQL Server + SSIS via un script PowerShell ou l'extension Custom Script/VM Extension (Azure). C'est plus stable et supporté.

Prochaine étape que je peux implémenter pour vous
- Fournir un script PowerShell `provision_windows_vm.ps1` pour Azure qui crée une VM Windows et installe SQL Server + SSIS via Custom Script Extension.
- Ou adapter `install_ssis.ps1` pour votre binaire précis afin de rendre le Dockerfile buildable sur votre machine Windows; fournissez-moi le nom exact du binaire et je l'intègre.

Fichiers supplémentaires ajoutés
- `deploy_ssisdb.ps1` : script modèle pour créer SSISDB et déployer un fichier `.ispac` (à adapter selon vos outils de déploiement).

Comment utiliser après build
1) Construisez l'image sur un hôte Windows (mode Windows containers) en plaçant vos installateurs dans `ssis/windows/install/` :

```powershell
cd ssis/windows
docker build -f Dockerfile.windows -t ssis-image .
```

2) Lancez le conteneur :

```powershell
docker run -it --name ssis-test -p 1433:1433 ssis-image powershell
```

3) Depuis le conteneur, vous pouvez exécuter `deploy_ssisdb.ps1` pour créer le catalogue SSISDB et déployer un `.ispac` :

```powershell
cd C:\
.
\deploy_ssisdb.ps1 -SqlInstance "localhost" -SaPassword "Your_strong!Passw0rd" -IspacPath "C:\path\to\project.ispac"
```

Limitations finales
- L'automatisation complète dépendra des outils de déploiement que vous avez (ISDeploymentWizard, dtutil, Visual Studio/SSDT). Ce dépôt fournit des templates et scripts: il faudra les adapter au binaire exact et aux chemins de vos outils.


---
Rappel : je ne peux pas construire ou tester une image Windows ici (environnement Linux). Je fournis des templates et instructions à exécuter sur un hôte Windows.
