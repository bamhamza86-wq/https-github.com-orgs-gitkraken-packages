<#
  install_ssis.ps1
  Script d'installation silencieuse pour SQL Server + SSIS à utiliser à l'intérieur du Dockerfile Windows

  IMPORTANT:
  - Ce script est seulement un modèle. Il suppose que vous avez copié les installateurs dans C:\install\
  - Lancer sur un hôte Windows/container Windows.
  - Adaptez les noms de fichiers et les options selon l'installateur que vous avez.
#>

Param(
  [string]$SaPassword = "Your_strong!Passw0rd",
  [string]$InstanceName = "MSSQLSERVER"
)

Write-Host "Dossier d'installation: C:\install"
if (-Not (Test-Path -Path C:\install)) {
    Write-Error "Le dossier C:\install n'existe pas. Placez les installateurs dans le contexte de build sous ./install/"
    Exit 1
}

# Exemple d'installation silencieuse de SQL Server (modèle). Remplacez Setup.exe par le binaire exact.
$sqlSetup = Get-ChildItem -Path C:\install -Filter "*setup*.exe" -Recurse | Select-Object -First 1
if ($null -eq $sqlSetup) {
    Write-Host "Aucun installateur SQL Server trouvé dans C:\install. Vous devez fournir le fichier d'installation.";
} else {
    Write-Host "Found SQL installer: $($sqlSetup.FullName)"
    $arguments = "/Q /ACTION=Install /FEATURES=SQLENGINE,IS /INSTANCENAME=$InstanceName /SQLSYSADMINACCOUNTS=BuiltIn\Administrators /SAPWD=$SaPassword /IAcceptSQLServerLicenseTerms"
    Write-Host "Lancement du setup SQL Server en silencieux..."
    & $sqlSetup.FullName $arguments
    Write-Host "Setup SQL Server terminé (retour code: $LASTEXITCODE)"
}

# Après l'installation, vérifier le service (si présent)
Write-Host "Vérifications post-installation..."
try {
    Get-Service -Name MSSQL`$* -ErrorAction SilentlyContinue | Format-Table -AutoSize
} catch {
    Write-Host "Impossible de lister les services MSSQL (peut être normal en fonction de l'install)."
}

Write-Host "Fin du script d'installation. Adaptez ce script aux installateurs et options spécifiques que vous utilisez."
