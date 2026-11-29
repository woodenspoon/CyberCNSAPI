<#
.SYNOPSIS

Remove a PDScanResult (PII Scan Results).

.DESCRIPTION

This function will call the CyberCNS API to delete a PDScanResult.

The result is identified by its internal ID, which can be retrieve with Get-CCNSObject -Endpoint 'pdscanresults'.

.PARAMETER ID

Either a collection of object(s) containing an 'id' or '_id' property or an id.

.LINK

https://cybercns.atlassian.net/wiki/spaces/Verison2/pages/1755676675/CyberCNS+API+Documentation

.EXAMPLE

$pdscanresults = Get-CCNSObject -Endpoint 'pdscanresults'
Remove-CCNSBulkPDScanResult -ID ($pdscanresults[0]._id)

Will remove the first scan result found

#>
Function Remove-CCNSBulkPDScanResult {
	[CmdletBinding()]
	Param (
        [Parameter(ValueFromPipeline,Mandatory)]
        [object]$ID
	)

	# Initialize the connection if it has expired (or is not active yet)
	if(-Not (Start-CCNSConnection)) {
		return $null
	}

    # Determine the ID to delete
    if ($ID.id) {
        $_id = $ID.id
    } elseif ($ID._id) {
        $_id = $ID._id
    } else {
        $_id = $ID
    }

    # Verify we have a valid ID
    if (!([guid]::TryParse($_id, $([ref][guid]::Empty)))) {

        Write-Error ("Error parsing ID '{0}', verify syntax" -f $_id)
        return $false

    }

    # Run the EndPoint
	$EndPoint = "pdscanresults/{0}/pdscanbulkdelete" -f $_id
	Write-Verbose "Executing POST on endpoint '$EndPoint'"
	Add-Type -AssemblyName System.Web
	$URL = "https://{0}/api/{0}" -f $script:ccnsBaseURI, $EndPoint

	$Request = [System.UriBuilder]($URL)
	$Parameters = [System.Web.HttpUtility]::ParseQueryString([String]::Empty)
    $Request.Query = $Parameters.ToString()

	$Headers = New-Object "System.Collections.Generic.Dictionary[[String],[String]]"
	$Headers.Add("CustomerID", $script:ccnsTenantName)
	$Headers.Add("Authorization", $script:ccnsBasicAuth)

	$ReturnObject = @()

    $restCallResult = @{}
    try {

        Write-Verbose "Hitting URL '$($Request.Uri)'"
        $res = Invoke-RestMethod -Uri "$($Request.Uri)" -Method Post -Headers $Headers -ContentType 'application/json' -Body ''
    
    }
    catch {

        $restCallResult.exception = $_.Exception
        $restCallResult.error = 1

    }

    if ($restCallResult.error) {

        Write-Error ("Error connecting: Response was {0} - {1}" -f $restCallResult.exception.response.StatusCode, $restCallResult.exception.response.StatusDescription)
        return $false

    }

	$ReturnObject = $res

	return $ReturnObject
}
