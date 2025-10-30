#========================================================installer automatico dei NuGet base in PowerShell=============
#questo script cerca nella cartella "profiles" tutti i file .txt
#ogni file txt rappresenta un profilo di pacchetti da installare
#se c'è un solo profilo, lo seleziona direttamente
#se ci sono più profili, mostra l'elenco e chiede all'utente di sceglierne uno
#poi mostra i pacchetti che verranno installati e chiede conferma prima di procedere, in caso positivo li installa e termina lo script

#se l'utente non conferma e c'è più di un profilo, torna alla scelta del profilo
#se l'utente non conferma e c'è un solo profilo, termina lo script

#per installare i pacchetti, lo script usa il comando "dotnet add package <nome_pacchetto>"
#NOTA BENE: assicurarsi di eseguire lo script nella cartella del progetto .NET dove si desidera installare i pacchetti


#TODO: accorgersi da solo se nella cartella c'è un .cproj, se non c'è chiedere la cartella dove è situato e far cd :)

#=============================funzione per leggere tutti i profili disponibili e restituirli come array===================
function Get-Profiles {
    $files = Get-ChildItem -Path "profiles" -Filter "*.txt"
    #============================se non ci sono profili============================
    #if files.count == 0
    if ($files.Count -eq 0) {
        Write-Host 'nessun profilo trovato nella cartella "profiles".'
        Pause
        exit
    }
    return $files
}


#============================funzione per mostrare i profili, farne scegliere uno all'utente e restituirlo============================
function Select-Profile {
    param (
        [array]$Profiles
    )
    #============================se c'è un solo profilo, lo seleziono direttamente============================
    # if profiles.count == 1
    if ($Profiles.Count -eq 1) {
        $profilo_scelto = $Profiles[0].FullName
        Write-Host "ho trovato un solo profilo: '$profilo_scelto'"
        return $profilo_scelto
    }

    while ($true) {
        Write-Host "elenco dei profili trovati:"
        #for(int i = 0; i < profiles.count; i++)
        for ($i = 0; $i -lt $Profiles.Count; $i++) {
            $file = $Profiles[$i]
            $righe = (Get-Content $file.FullName) -join ', '
            Write-Host "$($i+1)) $($file.Name) ($righe)"
        }

        Write-Host
        $sel = Read-Host "seleziona il numero del profilo"
        #  if ( sel >= 1 && sel <= profiles.count ) 
        if ($sel -ge 1 -and $sel -le $Profiles.Count) {
            $profilo_scelto = $Profiles[$sel - 1].FullName  
            Write-Host "hai selezionato il profilo $sel - '$profilo_scelto'"
            return $profilo_scelto

        } else {
            Write-Host "selezione non valida, riprova."
        }
    }
}


#============================funzione per mostrare i pacchetti e confermare l'installazione============================
function Install-Packages {
    param (
        [string]$Profile
    )

    $pacchetti = Get-Content $Profile
    Write-Host "verranno installati i seguenti pacchetti:"
    $pacchetti | ForEach-Object { Write-Host $_ }

    $scelta = Read-Host "confermi? (y/n)"
        #if scelta.trim().tolower() == 'y'
    if ($scelta.Trim().ToLower() -eq 'y') {
        #============================questa è la parte che installa i pacchetti============================
        foreach ($pkg in $pacchetti) {dotnet add package $pkg}
        Write-Host "script completato non ho modo di sapere se l'installazione sia andata a buon fine, wish you luck"       
    } else {#if profiles.count==1
        if ($Profiles.Count -eq 1) {
            Write-Host "allora abbiamo finito."
            Write-Host "installazione annullata."
        } else {
            $profilo_scelto = Select-Profile -Profiles $Profiles
            Install-Packages -Profile $profilo_scelto
        }
    }
}

#============================SCRIPT PRINCIPALE============================
Write-Host "`nBenvenuto nell'installer automatico dei NuGet base,`n ricordati di eseguirmi nella cartella del progetto .NET dove vuoi installare i pacchetti`n"

$profiles = Get-Profiles
$profilo_scelto = Select-Profile -Profiles $profiles
Install-Packages -Profile $profilo_scelto
#=========================================================================

Pause

