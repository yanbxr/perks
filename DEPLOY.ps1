# Builds the site and publishes it to GitHub Pages (gh-pages branch of origin) through scripts/deploy.mjs.
# Usage: .\DEPLOY.ps1
$ErrorActionPreference = "Stop"
npm --prefix $PSScriptRoot run deploy
if ($LASTEXITCODE -ne 0) { throw "Deploy failed." }
