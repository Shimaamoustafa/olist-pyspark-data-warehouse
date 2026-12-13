
$ErrorActionPreference = "Stop"
Set-Location "D:\olist-pyspark-data-warehouse"

git add README.md
git commit -m "Improve project README with architecture and results"

if ($LASTEXITCODE -ne 0) {
    throw "Commit failed. Check the message above."
}

git push
if ($LASTEXITCODE -ne 0) {
    throw "Push failed. Check the message above."
}

Write-Host "README updated successfully!" -ForegroundColor Green
