[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$GodotPath,
    [string]$ProjectDirectory = (Join-Path $PSScriptRoot '../game'),
    [string]$LogDirectory = (Join-Path ([IO.Path]::GetTempPath()) ('Lanterne_CI_'+[guid]::NewGuid().ToString('N')))
)
$ErrorActionPreference='Stop'
$engine=(Get-Item -LiteralPath $GodotPath -ErrorAction Stop).FullName
$project=(Get-Item -LiteralPath $ProjectDirectory -ErrorAction Stop).FullName
if (-not (Test-Path -LiteralPath (Join-Path $project 'project.godot') -PathType Leaf)) {throw 'Projet Godot absent'}
$logs=[IO.Directory]::CreateDirectory($LogDirectory).FullName
# Attendre la fin du processus natif avant de sélectionner la première ligne.
$versionOutput=@(& $engine --version)
$versionExitCode=$LASTEXITCODE
$version=([string]($versionOutput | Select-Object -First 1)).Trim()
if ($versionExitCode -ne 0 -or $version -ne '4.8.stable.official.6b1d9928d') {throw "Version Godot attendue : 4.8 stable 6b1d9928d ; reçu : $version"}
Write-Host "Version : $version"
function Invoke-Godot {
    param([string]$Name,[string[]]$Arguments,[string]$Marker,[int]$Minimum = 0)
    $log=Join-Path $logs ($Name+'.log')
    # Les journaux sont séparés et toute erreur moteur bloquante est un échec,
    # même si Godot renvoie exit 0 à cause de --quit-after.
    & $engine --headless --path $project @Arguments *> $log
    $code=$LASTEXITCODE
    $bad=Select-String -Quiet -LiteralPath $log -Pattern '^\s*(SCRIPT ERROR|ERROR|USER ERROR):|^\s*(SAULES_PAPIER|LANTERNE_A1)\s+ECHEC\b|^\s*FAIL\s'
    if ($code -ne 0 -or $bad) {
        Get-Content -LiteralPath $log -Tail 36 | ForEach-Object { Write-Host $_ }
        throw "Échec de $Name (Godot exit $code)"
    }
    if ($Minimum -gt 0) {
        $count=@(Select-String -LiteralPath $log -Pattern $Marker).Count
        if ($count -lt $Minimum) {
            Get-Content -LiteralPath $log -Tail 32 | ForEach-Object { Write-Host $_ }
            throw "Recette incomplète : $Name ($count/$Minimum contrôles au minimum)."
        }
        Write-Host "OK $Name : $count vérifications"
    } else {
        Write-Host "OK $Name"
    }
}

# La CI ne doit ni charger ni écrire de sauvegarde de joueur. Ces deux scènes
# ne persistent rien dans leurs recettes ; on n’exécute pas de script tiers.
Invoke-Godot -Name 'import' -Arguments @('--editor','--import')
Invoke-Godot -Name 'lancement' -Arguments @('--quit-after','180','--','--lanterne-no-profile')
Invoke-Godot -Name 'diorama' -Arguments @('--quit-after','950','res://Maquette.tscn','--','--recette-papier') -Marker '^\s*SAULES_PAPIER\s+OK\b' -Minimum 11
$a1='levels/a1/movement_lab.tscn'
if (Test-Path -LiteralPath (Join-Path $project $a1) -PathType Leaf) {
    Invoke-Godot -Name 'a1' -Arguments @('--quit-after','950',('res://'+$a1),'--','--recette-a1') -Marker '^\s*LANTERNE_A1\s+OK\b' -Minimum 13
}
else {
    Write-Host 'A1 : non présente sur ce SHA (recette non applicable).'
}
$b1='levels/b1/check_plot.gd'
if (Test-Path -LiteralPath (Join-Path $project $b1) -PathType Leaf) {
    Invoke-Godot -Name 'b1' -Arguments @('--quit-after','950','--script',('res://'+$b1)) -Marker '^\s*PASS\b' -Minimum 10
}
else {
    Write-Host 'B1 : non présente sur ce SHA (recette non applicable).'
}

$parcel='levels/home/check_first_evening.gd'
if (Test-Path -LiteralPath (Join-Path $project $parcel) -PathType Leaf) {
    Invoke-Godot -Name 'parcelle' -Arguments @('--quit-after','1700','--script',('res://'+$parcel)) -Marker '^\s*PASS\b' -Minimum 13
}
else {
    Write-Host 'Parcelle jouable : non presente sur ce SHA.'
}

$forage='levels/home/check_forage.gd'
if (Test-Path -LiteralPath (Join-Path $project $forage) -PathType Leaf) {
    Invoke-Godot -Name 'ramassage' -Arguments @('--quit-after','600','--script',('res://'+$forage)) -Marker '^\s*PASS\b' -Minimum 13
}

$craftTests = @(
    @{ Name = 'recette-hache'; Path = 'levels/home/craft/check_axe_recipe.gd'; Minimum = 8 }
    @{ Name = 'etabli'; Path = 'levels/home/craft/check_workbench.gd'; Minimum = 27 }
)
foreach ($test in $craftTests) {
    if (Test-Path -LiteralPath (Join-Path $project $test.Path) -PathType Leaf) {
        Invoke-Godot -Name $test.Name -Arguments @('--quit-after','900','--script',('res://'+$test.Path)) -Marker '^\s*PASS\b' -Minimum $test.Minimum
    }
}

$woodcutTests = @(
    @{ Name = 'arbre'; Path = 'levels/home/woodcut/check_tree_prop.gd'; Minimum = 12 }
    @{ Name = 'recolte'; Path = 'levels/home/woodcut/check_woodcut.gd'; Minimum = 13 }
)
foreach ($test in $woodcutTests) {
    if (Test-Path -LiteralPath (Join-Path $project $test.Path) -PathType Leaf) {
        Invoke-Godot -Name $test.Name -Arguments @('--quit-after','900','--script',('res://'+$test.Path)) -Marker '^\s*PASS\b' -Minimum $test.Minimum
    }
}


$cottageTests = @(
    @{ Name = 'foyer-decor'; Path = 'levels/home/interior/check_cottage_room.gd'; Minimum = 9 }
    @{ Name = 'foyer-trajet'; Path = 'levels/home/interior/check_cottage_transit.gd'; Minimum = 41 }
)
foreach ($test in $cottageTests) {
    Invoke-Godot -Name $test.Name -Arguments @('--quit-after','1800','--script',('res://'+$test.Path)) -Marker '^\s*PASS\b' -Minimum $test.Minimum
}

$river='levels/home/river/check_river_bank.gd'
if (Test-Path -LiteralPath (Join-Path $project $river) -PathType Leaf) {
    Invoke-Godot -Name 'berge-trajet' -Arguments @('--fixed-fps','60','--quit-after','5000','--script',('res://'+$river)) -Marker '^\s*PASS\b' -Minimum 75
    Invoke-Godot -Name 'peche-relance-apres-remontee' -Arguments @('--fixed-fps','60','--quit-after','12000','--script','res://levels/home/river/fishing/check_fishing_spot.gd') -Marker '^FIRST_FISHING 90/90$' -Minimum 1

}

$village = 'levels/village/check_village_quartiers.gd'
if (Test-Path -LiteralPath (Join-Path $project $village) -PathType Leaf) {
    Invoke-Godot -Name 'village-quatre-quartiers' -Arguments @('--fixed-fps','60','--quit-after','14000','--script',('res://'+$village)) -Marker '^LANTERNE_VILLAGE_QUARTIERS 17/17$' -Minimum 1
    Invoke-Godot -Name 'village-aller-retour' -Arguments @('--fixed-fps','60','--quit-after','14000','--script','res://levels/village/check_village_transit.gd') -Marker '^LANTERNE_VILLAGE_TRANSIT 19/19$' -Minimum 1
    Invoke-Godot -Name 'village-dix-allers-retours' -Arguments @('--fixed-fps','60','--quit-after','50000','--script','res://levels/village/check_village_serie.gd','--','--lanterne-no-profile') -Marker '^LANTERNE_VILLAGE_SERIE_OK 10/10$' -Minimum 1
}

# Exercer l'entrée manuelle, indépendante du scénario automatisé de la balise.
$manualPli = 'levels/village/residents/recette/essayer_pli.gd'
if (Test-Path -LiteralPath (Join-Path $project $manualPli) -PathType Leaf) {
    $manualTemp = [IO.Directory]::CreateDirectory((Join-Path $logs ('recette-pli-' + [guid]::NewGuid().ToString('N')))).FullName
    $previousTemp = $env:TEMP
    $env:TEMP = $manualTemp
    try {
        $baseArgs = @('--fixed-fps','60','--quit-after','2000','--script',('res://'+$manualPli),'--')
        foreach ($flag in @('--lanterne-no-profile','--lanterne-test-pli')) {
            $log = Join-Path $logs ("recette-pli-refus$flag.log")
            & $engine --headless --audio-driver Dummy --path $project @baseArgs $flag *> $log
            $code = $LASTEXITCODE
            $errors = @(Select-String -LiteralPath $log -Pattern '^\s*(SCRIPT ERROR|ERROR|USER ERROR):')
            if ($code -ne 2 -or $errors.Count -ne 1 -or $errors[0].Line -notmatch 'ERROR: Recette inactive : utiliser' -or
                @(Get-ChildItem -LiteralPath $manualTemp -Force).Count -ne 0) {
                Get-Content -LiteralPath $log -Tail 30 | ForEach-Object { Write-Host $_ }
                throw "Le mode test doit refuser $flag seul sans créer de profil."
            }
            Write-Host "OK recette pli : refus de $flag seul"
        }
        foreach ($trial in 1..2) {
            Invoke-Godot -Name "recette-pli-demarrage-$trial" -Arguments ($baseArgs[0..5] + @('--audio-driver','Dummy','--','--lanterne-test-pli','--lanterne-no-profile','--verifier')) -Marker '^LANTERNE_RECETTE_PLI_MANUELLE OK$' -Minimum 1
            $profiles = @(Get-ChildItem -LiteralPath $manualTemp -Force)
            if ($profiles.Count -ne $trial -or @($profiles | Where-Object { -not $_.PSIsContainer -or $_.Name -notlike 'lanterne-profile-test-manuel-*' }).Count -ne 0) {
                throw 'Chaque lancement de recette doit créer son propre profil temporaire.'
            }
        }
        Write-Host 'OK recette pli : deux profils temporaires distincts'
    }
    finally {
        $env:TEMP = $previousTemp
    }
}

$places = 'levels/village/residents/check_village_places.gd'
if (Test-Path -LiteralPath (Join-Path $project $places) -PathType Leaf) {
    Invoke-Godot -Name 'village-places-habitants' -Arguments @('--fixed-fps','60','--quit-after','2400','--script',('res://'+$places)) -Marker '^LANTERNE_PLACES 6/6$' -Minimum 1
}

$grip = 'actors/art/check_scout_fishing_grip.gd'
if (Test-Path -LiteralPath (Join-Path $project $grip) -PathType Leaf) {
    Invoke-Godot -Name 'prise-canne-eclaireur' -Arguments @('--fixed-fps','60','--quit-after','1800','--script',('res://'+$grip)) -Marker '^LANTERNE_PRISE 5/5' -Minimum 1
}

$riverArt = 'levels/home/river/art/check_berge_art.gd'
if (Test-Path -LiteralPath (Join-Path $project $riverArt) -PathType Leaf) {
    Invoke-Godot -Name 'berge-graphismes' -Arguments @('--quit-after','1800','--script',('res://'+$riverArt)) -Marker '^LANTERNE_BERGE_ART 11/11$' -Minimum 1
}

# Toutes les recettes de sauvegarde écrivent dans un dossier temporaire unique.
$profileRoot = Join-Path $logs ('lanterne-profile-test-' + [guid]::NewGuid().ToString('N'))
$null = [IO.Directory]::CreateDirectory($profileRoot)
$oldRoot = $env:LANTERNE_TEST_PROFILE_DIR
$oldMode = $env:LANTERNE_TEST_MODE
try {
    $env:LANTERNE_TEST_PROFILE_DIR = $profileRoot
    Invoke-Godot -Name 'format-profil' -Arguments @('--quit-after','900','--script','res://save/check_profile_format.gd') -Marker '^LANTERNE_FORMAT_PROFIL 18/18$' -Minimum 1
    Invoke-Godot -Name 'format-lanterne-v3' -Arguments @('--quit-after','900','--script','res://save/check_profile_v3.gd') -Marker '^LANTERNE_FORMAT_V3 17/17$' -Minimum 1
    Invoke-Godot -Name 'stockage-profil' -Arguments @('--quit-after','900','--script','res://save/check_profile_store.gd') -Marker '^LANTERNE_STOCKAGE_PROFIL 17/17$' -Minimum 1
    Invoke-Godot -Name 'deux-sessions' -Arguments @('--quit-after','900','--script','res://save/check_profile_race.gd') -Marker '^LANTERNE_CONCURRENCE 11/11$' -Minimum 1
    # Séparer le test de la partie de celui du stockage, même dans un dossier jetable.
    $env:LANTERNE_TEST_PROFILE_DIR = Join-Path $logs ('lanterne-profile-test-' + [guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($env:LANTERNE_TEST_PROFILE_DIR)
    foreach ($mode in @('write','read')) {
        $env:LANTERNE_TEST_MODE = $mode
        Invoke-Godot -Name ('reprise-' + $mode) -Arguments @('--quit-after','1800','--script','res://save/check_home_restart.gd') -Marker ('^LANTERNE_SAUVEGARDE_' + $mode.ToUpperInvariant() + ' 10/10$') -Minimum 1
    }
    Invoke-Godot -Name 'inventaire-sac-plein-peche' -Arguments @('--fixed-fps','60','--quit-after','12000','--script','res://levels/home/inventory/check_inventory_play.gd') -Marker '^LANTERNE_INVENTAIRE_JEU 39/39$' -Minimum 1

    Invoke-Godot -Name 'secours-dans-le-jeu' -Arguments @('--quit-after','1800','--script','res://save/check_home_recovery.gd') -Marker '^LANTERNE_SECOURS_JEU 19/19$' -Minimum 1

    Invoke-Godot -Name 'lanterne-transaction' -Arguments @('--quit-after','900','--script','res://levels/home/decoration/check_transaction.gd') -Marker '^LANTERNE_TRANSACTION 16/16$' -Minimum 1
    Invoke-Godot -Name 'lanterne-emplacement' -Arguments @('--quit-after','900','--script','res://levels/home/decoration/check_parcel_siting.gd') -Marker '^Parcelle / pose : 22/22$' -Minimum 1
    foreach ($mode in @('write','read','blocked')) {
        $expected = @{'write'='21/21';'read'='8/8';'blocked'='4/4'}[$mode]
        Invoke-Godot -Name ('lanterne-jeu-' + $mode) -Arguments @('--quit-after','900','--script','res://levels/home/decoration/check_live_lantern.gd','--',('--'+$mode)) -Marker ('^LANTERNE_POSE_JEU ' + $expected + '$') -Minimum 1
    }
    foreach ($mode in @('write','read')) {
        $expected = if ($mode -eq 'write') {'6/6'} else {'5/5'}
        Invoke-Godot -Name ('lanterne-stockage-' + $mode) -Arguments @('--quit-after','900','--script','res://save/check_lantern_restart.gd','--',('--'+$mode)) -Marker ('^LANTERNE_V3_RELANCE ' + $expected + '$') -Minimum 1
    }

    $env:LANTERNE_TEST_PROFILE_DIR = Join-Path $logs ('lanterne-profile-test-appentis-' + [guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($env:LANTERNE_TEST_PROFILE_DIR)
    foreach ($mode in @('write','read')) {
        $expected = if ($mode -eq 'write') {'12/12'} else {'6/6'}
        Invoke-Godot -Name ('appentis-' + $mode) -Arguments @('--quit-after','900','--script','res://levels/home/appentis/check_appentis.gd','--',('--'+$mode)) -Marker ('^LANTERNE_APPENTIS ' + $expected + '$') -Minimum 1
    }

    foreach ($mode in @('accept-pli','read-pli')) {
        Invoke-Godot -Name ('appentis-' + $mode) -Arguments @('--quit-after','900','--script','res://levels/home/appentis/check_appentis.gd','--',('--'+$mode)) -Marker '^LANTERNE_APPENTIS 3/3$' -Minimum 1
    }

    $env:LANTERNE_TEST_PROFILE_DIR = Join-Path $logs ('lanterne-profile-test-pli-' + [guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($env:LANTERNE_TEST_PROFILE_DIR)
    Invoke-Godot -Name 'format-pli-v5' -Arguments @('--quit-after','900','--script','res://save/check_profile_v5.gd') -Marker '^LANTERNE_FORMAT_V5 20/20$' -Minimum 1
    $env:LANTERNE_TEST_PROFILE_DIR = Join-Path $logs ('lanterne-profile-test-pli-relance-' + [guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($env:LANTERNE_TEST_PROFILE_DIR)
    foreach ($mode in @('confier','livrer','relire')) {
        $env:LANTERNE_TEST_MODE = $mode
        $expected = @{'confier'='6/6';'livrer'='10/10';'relire'='3/3'}[$mode]
        Invoke-Godot -Name ('pli-' + $mode) -Arguments @('--quit-after','1800','--script','res://save/check_home_pli_restart.gd') -Marker ('^LANTERNE_PLI_' + $mode + ' ' + $expected + '$') -Minimum 1
    }

    $env:LANTERNE_TEST_PROFILE_DIR = Join-Path $logs ('lanterne-profile-test-village-habite-' + [guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($env:LANTERNE_TEST_PROFILE_DIR)
    if (-not (Test-Path -LiteralPath (Join-Path $project 'levels/village/residents/_assets_prives') -PathType Container)) {
        Invoke-Godot -Name 'village-sans-modeles' -Arguments @('--fixed-fps','60','--quit-after','8000','--script','res://levels/village/residents/check_village_habite.gd','--','--sans-modeles') -Marker '^LANTERNE_SANS_MODELES 11/11$' -Minimum 1
    }
    Invoke-Godot -Name 'village-habite' -Arguments @('--fixed-fps','60','--quit-after','18000','--script','res://levels/village/residents/check_village_habite.gd') -Marker '^LANTERNE_CARTE_DIALOGUE 49/49$' -Minimum 1

    $env:LANTERNE_TEST_PROFILE_DIR = Join-Path $logs ('lanterne-profile-test-balise-retour-' + [guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($env:LANTERNE_TEST_PROFILE_DIR)
    Invoke-Godot -Name 'balise-retour' -Arguments @('--audio-driver','Dummy','--fixed-fps','60','--quit-after','18000','--script','res://levels/home/decoration/check_facade_balise.gd','--','--lanterne-no-profile') -Marker '^LANTERNE_BALISE_DIALOGUES_RETOUR 60/60$' -Minimum 1

    $env:LANTERNE_TEST_PROFILE_DIR = Join-Path $logs ('lanterne-profile-test-balise-reprise-' + [guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($env:LANTERNE_TEST_PROFILE_DIR)
    $baliseChecks = [ordered]@{'write'=12;'read'=6;'accept-pli'=3;'read-pli'=3;'deliver'=7;'read-delivered'=8}
    foreach ($mode in $baliseChecks.Keys) {
        $count = $baliseChecks[$mode]
        Invoke-Godot -Name ('balise-' + $mode) -Arguments @('--audio-driver','Dummy','--fixed-fps','60','--quit-after','1800','--script','res://levels/home/decoration/check_facade_balise_resume.gd','--','--lanterne-no-profile',('--' + $mode)) -Marker ('^LANTERNE_BALISE_COEXISTENCE ' + $count + '/' + $count + '$') -Minimum 1
    }

    $env:LANTERNE_TEST_PROFILE_DIR = Join-Path $logs ('lanterne-profile-test-peche-' + [guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($env:LANTERNE_TEST_PROFILE_DIR)
    foreach ($mode in @('write','read')) {
        $env:LANTERNE_TEST_MODE = $mode
        $expected = if ($mode -eq 'write') {'23/23'} else {'5/5'}
        Invoke-Godot -Name ('peche-artisanale-' + $mode) -Arguments @('--quit-after','1800','--script','res://levels/home/river/fishing/check_artisan_fishing.gd') -Marker ('^LANTERNE_PECHE_' + $mode + ' ' + $expected + '$') -Minimum 1
    }
}
finally {
    $env:LANTERNE_TEST_PROFILE_DIR = $oldRoot
    $env:LANTERNE_TEST_MODE = $oldMode
}
