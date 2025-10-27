<#
  deploy_ssisdb.ps1
  Crée le catalogue SSISDB et déploie un package .ispac si fourni.

  Usage (dans le conteneur ou sur la machine où SQL Server est accessible):
    .\deploy_ssisdb.ps1 -SqlInstance "localhost" -SaPassword "Your_strong!Passw0rd" -IspacPath "C:\path\to\project.ispac"
#>

param(
  [string]$SqlInstance = "localhost",
  [string]$SaPassword = "Your_strong!Passw0rd",
  [string]$IspacPath = ""
)

Write-Host "Vérification et création du catalogue SSISDB si nécessaire..."

# Charger le module SqlServer si disponible
try {
  Import-Module SqlServer -ErrorAction Stop
} catch {
  Write-Host "Module SqlServer non trouvé. Vous pouvez l'installer via Install-Module SqlServer (nécessite internet).";
}

$createCatalog = @"
IF NOT EXISTS (SELECT * FROM sys.databases d WHERE name = 'SSISDB')
BEGIN
    DECLARE @res INT
    EXEC @res = msdb.dbo.rds_ssisdb_create_catalog @password = N'REPLACE_SA_PASSWORD'
END
"@

# Note: la procédure rds_ssisdb_create_catalog est spécifique aux environnements managés. Autre approche: exécuter create_catalog.sql depuis SSDT.
Write-Host "Remarque: la création du catalogue SSISDB peut nécessiter des scripts fournis par Microsoft (SSISDB catalog)."

if ($IspacPath -ne "") {
  if (-Not (Test-Path $IspacPath)) {
    Write-Error "Fichier .ispac introuvable: $IspacPath"
    Exit 1
  }
  Write-Host "Déploiement de $IspacPath ..."
  # Déployer via Integration Services Deployment utility (ispac) : utiliser dtutil ou ISDeploymentWizard via command line
  # Exemple (nécessite les outils de déploiement installés) :
  $deployCmd = "ISDeploymentWizard.exe /Silent /SourcePath:`"$IspacPath`" /DestinationServer:$SqlInstance /DestinationPath:`"/SSISDB/ProjectFolder/ProjectName`""
  Write-Host "Commande de déploiement (à adapter si vous avez ISDeploymentWizard): $deployCmd"
}

Write-Host "Script terminé. Adaptez ce script pour appeler les outils de déploiement appropriés (ISDeploymentWizard, dtutil ou PowerShell pour SSIS)."
