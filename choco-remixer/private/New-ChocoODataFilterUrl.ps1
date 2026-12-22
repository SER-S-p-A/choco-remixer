# Modified by SER S.p.A. See UPSTREAM.md, section Differences.
Function New-ChocoODataFilterUrl {
    <#
    .SYNOPSIS
    Builds an encoded Chocolatey/NuGet v2 OData Packages() filter URL.

    .DESCRIPTION
    Doubles single quotes inside the package id (OData string literal escaping)
    and URL-encodes the whole filter expression so ids with spaces, ampersands
    or quotes cannot break the query.

    .PARAMETER ApiBase
    NuGet v2 API base, e.g. https://community.chocolatey.org/api/v2/

    .PARAMETER Filter
    Boolean feed property to filter on: IsLatestVersion or IsAbsoluteLatestVersion.

    .OUTPUTS
    The Packages() URL string.
    #>
    [CmdletBinding()]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Pure function, no state change', Scope = 'Function')]
    param (
        [parameter(Mandatory = $true)][string]$ApiBase,
        [parameter(Mandatory = $true)][string]$PackageId,
        [parameter(Mandatory = $true)][ValidateSet('IsLatestVersion', 'IsAbsoluteLatestVersion')][string]$Filter
    )

    if (-not $ApiBase.EndsWith('/')) {
        $ApiBase = $ApiBase + '/'
    }

    $escapedId = $PackageId.Replace("'", "''")
    $odataFilter = "(tolower(Id) eq '$escapedId') and $Filter"
    # .NET Framework, under Windows PowerShell 5.1, can leave these five characters unescaped where .NET escapes them,
    # so they are escaped here and the address is the same on every edition.
    $encodedFilter = [System.Uri]::EscapeDataString($odataFilter).Replace('(', '%28').Replace(')', '%29').Replace("'", '%27').Replace('!', '%21').Replace('*', '%2A')
    return $ApiBase + 'Packages()?$filter=' + $encodedFilter
}


