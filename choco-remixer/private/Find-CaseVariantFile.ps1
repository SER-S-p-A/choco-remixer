# Modified by SER S.p.A. See UPSTREAM.md, section Differences.
Function Find-CaseVariantFile {
    <#
    .SYNOPSIS
    Returns the first file in a directory whose name differs from the given
    name only in case, or $null when there is none.

    .DESCRIPTION
    Files left behind by an earlier run (or an older revision of a package) can
    differ from a new file's name only in case. Chocolatey treats such names as
    one destination when packing, so the stale copy has to go before the new
    file is written. The lookup compares each name itself, so it also finds such
    a file on Windows, where the old file would otherwise keep its old case.
    It returns files only, never a folder, because its callers delete what it
    returns.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param (
        [parameter(Mandatory = $true)][string]$Directory,
        [parameter(Mandatory = $true)][string]$FileName
    )

    if (!(Test-Path -LiteralPath $Directory -PathType Container)) {
        return $null
    }

    foreach ($existingPath in [System.IO.Directory]::GetFiles($Directory)) {
        $existingName = [System.IO.Path]::GetFileName($existingPath)
        if (($existingName -cne $FileName) -and ($existingName -ieq $FileName)) {
            return $existingPath
        }
    }

    return $null
}


