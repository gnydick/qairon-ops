$setupDir = New-Item -Type Directory -Path ./AMD -Force
Write-Host $setupDir
$archiveFileName = "20.10.25.04-210414a-365562C-V520-SN1000-WHQLCert.zip"

aws s3 cp s3://$env:S3_BUCKET_NAME/windows/drivers/$archiveFileName $setupDir/

Expand-Archive $setupDir/$archiveFileName -DestinationPath $setupDir -Verbose

$driverDirPath = Join-Path -Path $setupDir -ChildPath $setupDir.GetDirectories()[0]
$driverDirPath = Join-Path -Path $driverDirPath -ChildPath "\packages\Drivers\Display\WT6A_INF"
$pnpUtilDriverArg = $driverDirPath + "/*.inf"
Write-Host $pnpUtilDriverArg
pnputil /add-driver $pnpUtilDriverArg /install

