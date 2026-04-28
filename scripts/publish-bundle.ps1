<# 
  Push the local bundle/ directory as an imgpkg OCI image.
  You must: docker login (or `imgpkg` auth) to your target registry first.

  Example:
    .\scripts\publish-bundle.ps1 -BundleImage 'harbor.mydomain.example/library/tanzu-platform-sample:0.1.0'
#>
param(
  [Parameter(Mandatory = $true)]
  [string] $BundleImage
)
$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path $PSScriptRoot)
Set-Location $root
$bundlePath = Join-Path $root 'bundle'
if (-not (Test-Path $bundlePath)) { throw "Missing bundle/ at $bundlePath" }
$imgpkg = Get-Command imgpkg -ErrorAction SilentlyContinue
if (-not $imgpkg) {
  throw 'imgpkg not on PATH. Install: https://carvel.dev/#whole-suite'
}
Write-Host "Pushing bundle to $BundleImage ..."
& imgpkg push -b $BundleImage -f $bundlePath
Write-Host @"

Update carvel/supervisor-service-v0.1.0.yaml:
  Replace the imgpkg image: under spec.template.spec.fetch[0].imgpkgBundle with the reference above (prefer the digest form imgpkg printed).
Then add carvel/supervisor-service-v0.1.0.yaml to vCenter (Workload Management -> Services) or use govc namespace.service.create -spec-type=carvel
"@
