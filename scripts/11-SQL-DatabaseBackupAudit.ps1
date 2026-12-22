
# SQL Database Backup Audit

# 1. Folder setup
$Base = "C:\AdminAutomation\PowerShell-Scripts"

$ReportFolder = "$Base\Reports\11-SQL-DatabaseBackupAudit"
$LogFolder = "$Base\Logs\11-SQL-DatabaseBackupAudit"

$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"

$ReportFile = "$ReportFolder\11-SQL-DatabaseBackupAudit_$Timestamp.txt"
$LogFile = "$LogFolder\11-SQL-DatabaseBackupAudit_$Timestamp.txt"

New-Item -Path "$Base\Scripts" -ItemType Directory -Force | Out-Null
New-Item -Path $ReportFolder -ItemType Directory -Force | Out-Null
New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null

# 2. Start logging
Start-Transcript -Path $LogFile

try {
    Write-Output "Starting SQL database backup audit..."

    Set-Content -Path $ReportFile -Value "SQL DATABASE BACKUP AUDIT"
    Add-Content -Path $ReportFile -Value "Date: $(Get-Date)"

    # 3. Find SQL Server instances
    Add-Content -Path $ReportFile -Value "`n--- SQL SERVER INSTANCES ---"

    $RegistryPath = "HKLM:\SOFTWARE\Microsoft\Microsoft SQL Server\Instance Names\SQL"

    $Instances = @()

    if (Test-Path $RegistryPath) {

        $SQLInstances = Get-ItemProperty -Path $RegistryPath

        foreach ($Instance in $SQLInstances.PSObject.Properties) {

            if ($Instance.Name -notlike "PS*") {

                if ($Instance.Name -eq "MSSQLSERVER") {
                    $ServiceName = "MSSQLSERVER"
                    $ServerName = $env:COMPUTERNAME
                }
                else {
                    $ServiceName = "MSSQL`$$($Instance.Name)"
                    $ServerName = "$env:COMPUTERNAME\$($Instance.Name)"
                }

                $Service = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue

                if ($Service) {

                    $Instances += [PSCustomObject]@{
                        Instance = $ServerName
                        Status = $Service.Status
                    }

                    Add-Content -Path $ReportFile -Value "`nInstance: $ServerName"
                    Add-Content -Path $ReportFile -Value "Service Status: $($Service.Status)"
                }
            }
        }
    }

    if ($Instances.Count -eq 0) {
        Add-Content -Path $ReportFile -Value "No SQL Server instances found."
    }

    # 4. Backup history and verification
    Add-Content -Path $ReportFile -Value "`n--- DATABASE BACKUP HISTORY ---"

    foreach ($Instance in $Instances) {

        if ($Instance.Status -ne "Running") {
            Add-Content -Path $ReportFile -Value "`nSkipped: $($Instance.Instance) - Service is not running."
            continue
        }

        $Connection = New-Object System.Data.SqlClient.SqlConnection

        $Connection.ConnectionString = "Server=$($Instance.Instance);Database=msdb;Integrated Security=True;Encrypt=False;Connection Timeout=5"

        try {
            $Connection.Open()

            Add-Content -Path $ReportFile -Value "`nSQL Instance: $($Instance.Instance)"
            Add-Content -Path $ReportFile -Value "Connection Status: Connected"

            $Command = $Connection.CreateCommand()

            $Command.CommandText = @"
SELECT
    bs.database_name AS DatabaseName,
    bs.backup_start_date AS BackupStart,
    bs.backup_finish_date AS BackupFinish,
    CASE bs.type
        WHEN 'D' THEN 'Full'
        WHEN 'I' THEN 'Differential'
        WHEN 'L' THEN 'Transaction Log'
        ELSE 'Other'
    END AS BackupType,
    CAST(bs.backup_size / 1048576.0 AS DECIMAL(18,2)) AS BackupSizeMB,
    bmf.physical_device_name AS BackupFile,
    bs.position AS BackupPosition,
    bmf.device_type AS DeviceType
FROM msdb.dbo.backupset bs
INNER JOIN msdb.dbo.backupmediafamily bmf
    ON bs.media_set_id = bmf.media_set_id
ORDER BY bs.backup_finish_date DESC
"@

            $Reader = $Command.ExecuteReader()

            while ($Reader.Read()) {

                $DatabaseName = $Reader["DatabaseName"]
                $BackupStart = $Reader["BackupStart"]
                $BackupFinish = $Reader["BackupFinish"]
                $BackupType = $Reader["BackupType"]
                $BackupSize = $Reader["BackupSizeMB"]
                $BackupFile = $Reader["BackupFile"]
                $BackupPosition = $Reader["BackupPosition"]
                $DeviceType = $Reader["DeviceType"]

                Add-Content -Path $ReportFile -Value "`nDatabase: $DatabaseName"
                Add-Content -Path $ReportFile -Value "Backup Type: $BackupType"
                Add-Content -Path $ReportFile -Value "Backup Start: $BackupStart"
                Add-Content -Path $ReportFile -Value "Backup Finish: $BackupFinish"
                Add-Content -Path $ReportFile -Value "Backup Size: $BackupSize MB"
                Add-Content -Path $ReportFile -Value "Backup File: $BackupFile"

                # 5. Backup verification
                Add-Content -Path $ReportFile -Value "Verification Status:"

                if ($DeviceType -eq 2 -and $BackupFile -ne [DBNull]::Value) {

                    $VerifyConnection = New-Object System.Data.SqlClient.SqlConnection
                    $VerifyConnection.ConnectionString = "Server=$($Instance.Instance);Database=master;Integrated Security=True;Encrypt=False;Connection Timeout=5"

                    try {
                        $VerifyConnection.Open()

                        $VerifyCommand = $VerifyConnection.CreateCommand()

                        $VerifyCommand.CommandText = "RESTORE VERIFYONLY FROM DISK = N'$BackupFile' WITH FILE = $BackupPosition"

                        $VerifyCommand.ExecuteNonQuery() | Out-Null

                        Add-Content -Path $ReportFile -Value "Verification Passed"
                    }
                    catch {
                        Add-Content -Path $ReportFile -Value "Verification Failed: $($_.Exception.Message)"
                    }
                    finally {
                        $VerifyConnection.Close()
                        $VerifyConnection.Dispose()
                    }
                }
                else {
                    Add-Content -Path $ReportFile -Value "Verification Skipped: Not a supported disk backup."
                }
            }

            $Reader.Close()

            Add-Content -Path $ReportFile -Value "`nBackup audit completed for $($Instance.Instance)."
        }
        catch {
            Add-Content -Path $ReportFile -Value "Backup audit failed: $($_.Exception.Message)"
            Write-Warning "Could not audit $($Instance.Instance)"
        }
        finally {
            if ($Connection.State -ne "Closed") {
                $Connection.Close()
            }

            $Connection.Dispose()
        }
    }

    Write-Output "SQL database backup audit report generated successfully."
}
catch {
    Write-Warning "SQL database backup audit failed."
    Write-Output $_
}
finally {
    Write-Output "Backup audit completed."
    Stop-Transcript
}
