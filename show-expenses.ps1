$apiKey = "AIzaSyAd4ve2zSkTrTqjymqkatse47QtjQzzlQQ"
$spreadsheetId = "1c3iDkYFzG_fJMYmSMoyf8VpyBZ0YkLO5tfh1OW59o3Y"
$url = "https://sheets.googleapis.com/v4/spreadsheets/${spreadsheetId}/values/ExpPavel!A1:Z10?key=${apiKey}"

Write-Host "=== Данные расходов из ExpPavel ===" -ForegroundColor Cyan
Write-Host ""

try {
    $response = Invoke-WebRequest -Uri $url -UseBasicParsing
    $data = ($response.Content | ConvertFrom-Json).values
    
    $total = 0
    $rowNum = 0
    
    foreach ($row in $data) {
        $rowNum++
        if ($rowNum -eq 1) {
            Write-Host "Месяцы:" -ForegroundColor Yellow
            Write-Host "  $($row -join ' | ')" -ForegroundColor White
            Write-Host ""
            continue
        }
        
        $category = $row[0]
        Write-Host "Категория: $category" -ForegroundColor Cyan
        
        for ($i = 1; $i -lt $row.Length; $i++) {
            $amount = 0
            if ([double]::TryParse($row[$i], [ref]$amount)) {
                if ($amount -gt 0) {
                    $month = $data[0][$i]
                    Write-Host "  $month`: $amount EUR" -ForegroundColor Green
                    $total += $amount
                }
            }
        }
        Write-Host ""
    }
    
    Write-Host "=== ИТОГО ===" -ForegroundColor Yellow
    Write-Host "Общая сумма расходов: $total EUR" -ForegroundColor Green
    
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
}

