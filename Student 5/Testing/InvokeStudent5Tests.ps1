# Student Name: Amir Tarek
# Student ID: 61-5649
# Team: 147 | Student: 5 | Course: CSEN501 - Database 1
# Executes only the guarded Student 5 disposable-database test scripts.
param(
    [Parameter(Mandatory=$true)][string]$SqlFile,
    [Parameter(Mandatory=$true)][string]$OutputPath,
    [string]$Server = 'localhost\SQLEXPRESS'
)
$ErrorActionPreference = 'Stop'
$s5Started = [DateTimeOffset]::Now
$s5Log = [ordered]@{
    server = $Server
    client = 'System.Data.SqlClient / PowerShell'
    started_at = $s5Started.ToString('o')
    sql_file = [System.IO.Path]::GetFullPath($SqlFile)
    sql_file_sha256 = (Get-FileHash -LiteralPath $SqlFile -Algorithm SHA256).Hash.ToLowerInvariant()
    environment = $null
    original_database_before = $null
    original_database_after = $null
    result_sets = [System.Collections.Generic.List[object]]::new()
    errors = [System.Collections.Generic.List[object]]::new()
    messages = [System.Collections.Generic.List[string]]::new()
}
$s5Connection = [System.Data.SqlClient.SqlConnection]::new("Server=$Server;Database=master;Integrated Security=True;Encrypt=False;TrustServerCertificate=True;Connect Timeout=10;Application Name=Team147Student5Verification")
try {
    $s5Connection.Open()
    $s5Metadata = $s5Connection.CreateCommand()
    $s5Metadata.CommandText = "SELECT CONVERT(nvarchar(128),SERVERPROPERTY('MachineName')),CONVERT(nvarchar(128),SERVERPROPERTY('InstanceName')),CONVERT(nvarchar(128),SERVERPROPERTY('Edition')),CONVERT(nvarchar(128),SERVERPROPERTY('ProductVersion')),SYSDATETIMEOFFSET(),DB_ID(N'LocalDeliveryMarketplace_Team_147'),DB_ID(N'LocalDeliveryMarketplace_Team_147_S5_TEST');"
    $s5MetaReader = $s5Metadata.ExecuteReader()
    [void]$s5MetaReader.Read()
    $s5Log.environment = [ordered]@{machine=$s5MetaReader.GetString(0);instance=$s5MetaReader.GetString(1);edition=$s5MetaReader.GetString(2);version=$s5MetaReader.GetString(3);server_time=$s5MetaReader.GetValue(4).ToString()}
    if (-not $s5MetaReader.IsDBNull(5)) { $s5Log.original_database_before = $s5MetaReader.GetInt32(5) }
    $s5AlreadyExists = -not $s5MetaReader.IsDBNull(6)
    $s5MetaReader.Close()
    if ($s5AlreadyExists) { throw 'Disposable test database already exists; this runner refuses to reuse, reset or drop it.' }
    $s5MessageHandler = [System.Data.SqlClient.SqlInfoMessageEventHandler]{ param($sender,$eventArgs) $s5Log.messages.Add($eventArgs.Message) }
    $s5Connection.add_InfoMessage($s5MessageHandler)
    $s5Sql = [System.IO.File]::ReadAllText([System.IO.Path]::GetFullPath($SqlFile),[System.Text.Encoding]::UTF8)
    $s5Batches = [regex]::Split($s5Sql,'(?im)^\s*GO\s*(?:--[^\r\n]*)?\r?$')
    $s5BatchNumber = 0
    foreach ($s5Batch in $s5Batches) {
        if ([string]::IsNullOrWhiteSpace($s5Batch)) { continue }
        $s5BatchNumber++
        $s5Command = $s5Connection.CreateCommand()
        $s5Command.CommandTimeout = 180
        $s5Command.CommandText = $s5Batch
        $s5Reader = $null
        try {
            $s5Reader = $s5Command.ExecuteReader()
            do {
                if ($s5Reader.FieldCount -gt 0) {
                    $s5Rows = [System.Collections.Generic.List[object]]::new()
                    $s5Columns = [System.Collections.Generic.List[string]]::new()
                    for ($s5Index=0;$s5Index -lt $s5Reader.FieldCount;$s5Index++) { $s5Columns.Add($s5Reader.GetName($s5Index)) }
                    $s5Set = [ordered]@{batch=$s5BatchNumber;columns=$s5Columns;rows=$s5Rows}
                    $s5Log.result_sets.Add($s5Set)
                    while ($s5Reader.Read()) {
                        $s5Row = [ordered]@{}
                        for ($s5Index=0;$s5Index -lt $s5Reader.FieldCount;$s5Index++) {
                            $s5Value = $s5Reader.GetValue($s5Index)
                            if ($s5Value -is [DBNull]) { $s5Value=$null }
                            $s5Row[$s5Reader.GetName($s5Index)]=$s5Value
                        }
                        $s5Rows.Add($s5Row)
                    }
                }
            } while ($s5Reader.NextResult())
        } catch {
            $s5Exception=$_.Exception
            while ($s5Exception.InnerException) { $s5Exception=$s5Exception.InnerException }
            if ($s5Exception -is [System.Data.SqlClient.SqlException]) {
                foreach ($s5Error in $s5Exception.Errors) { $s5Log.errors.Add([ordered]@{batch=$s5BatchNumber;number=$s5Error.Number;state=$s5Error.State;severity=$s5Error.Class;line=$s5Error.LineNumber;procedure=$s5Error.Procedure;message=$s5Error.Message}) }
            } else { $s5Log.errors.Add([ordered]@{batch=$s5BatchNumber;message=$s5Exception.Message}) }
        } finally {
            if ($null -ne $s5Reader) { $s5Reader.Dispose() }
            $s5Command.Dispose()
        }
        if ($s5Log.errors.Count -gt 0) { break }
    }
    $s5Connection.ChangeDatabase('master')
    $s5Metadata.CommandText="SELECT DB_ID(N'LocalDeliveryMarketplace_Team_147');"
    $s5OriginalAfter=$s5Metadata.ExecuteScalar()
    if ($s5OriginalAfter -isnot [DBNull] -and $null -ne $s5OriginalAfter) { $s5Log.original_database_after=[int]$s5OriginalAfter }
} catch {
    $s5Log.errors.Add([ordered]@{message=$_.Exception.Message})
} finally {
    $s5Connection.Dispose()
    $s5Log.finished_at=[DateTimeOffset]::Now.ToString('o')
    $s5Log.duration_seconds=[math]::Round(([DateTimeOffset]::Now-$s5Started).TotalSeconds,3)
    $s5Json=$s5Log | ConvertTo-Json -Depth 30
    [System.IO.File]::WriteAllText([System.IO.Path]::GetFullPath($OutputPath),$s5Json,[System.Text.UTF8Encoding]::new($false))
}
$s5Details=@($s5Log.result_sets | Where-Object { $_.columns.Contains('result_id') } | ForEach-Object { $_.rows } | ForEach-Object { $_ })
$s5Cases=@($s5Details | Where-Object { $_.phase -in @('CONTRACT','BEHAVIOR','PUBLIC_GUIDE','HARNESS_CONTROL') })
[ordered]@{output=[System.IO.Path]::GetFullPath($OutputPath);duration_seconds=$s5Log.duration_seconds;case_count=$s5Cases.Count;passed=@($s5Cases | Where-Object { $_.status -eq 'PASS' }).Count;failed=@($s5Cases | Where-Object { $_.status -eq 'FAIL' }).Count;skipped=@($s5Cases | Where-Object { $_.status -eq 'SKIP' }).Count;sql_errors=$s5Log.errors} | ConvertTo-Json -Depth 10
if ($s5Log.errors.Count -gt 0 -or @($s5Details | Where-Object { $_.status -eq 'FAIL' }).Count -gt 0) { exit 1 }
