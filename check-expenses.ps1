$apiKey = "AIzaSyAd4ve2zSkTrTqjymqkatse47QtjQzzlQQ"
$spreadsheetId = "1c3iDkYFzG_fJMYmSMoyf8VpyBZ0YkLO5tfh1OW59o3Y"

Write-Host "=== Проверка доступа к таблице расходов ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "Spreadsheet ID: $spreadsheetId" -ForegroundColor Yellow
Write-Host ""

try {
    # Проверка метаданных таблицы
    $url = "https://sheets.googleapis.com/v4/spreadsheets/${spreadsheetId}?key=${apiKey}"
    Write-Host "Запрос метаданных..." -ForegroundColor Gray
    
    $response = Invoke-WebRequest -Uri $url -UseBasicParsing
    $data = $response.Content | ConvertFrom-Json
    
    Write-Host "SUCCESS: Таблица доступна!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Название таблицы: $($data.properties.title)" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Доступные листы:" -ForegroundColor Cyan
    
    foreach ($sheet in $data.sheets) {
        Write-Host "  - $($sheet.properties.title)" -ForegroundColor White
    }
    
    Write-Host ""
    
    # Попытка загрузить данные из первого листа
    $firstSheetName = $data.sheets[0].properties.title
    Write-Host "Загрузка данных из листа '$firstSheetName'..." -ForegroundColor Cyan
    
    $encodedSheetName = [uri]::EscapeDataString($firstSheetName)
    $dataUrl = "https://sheets.googleapis.com/v4/spreadsheets/${spreadsheetId}/values/${encodedSheetName}!A1:Z10?key=${apiKey}"
    
    $dataResponse = Invoke-WebRequest -Uri $dataUrl -UseBasicParsing
    $sheetData = $dataResponse.Content | ConvertFrom-Json
    
    Write-Host "SUCCESS: Загружено $($sheetData.values.Count) строк" -ForegroundColor Green
    Write-Host ""
    Write-Host "Первые строки:" -ForegroundColor Yellow
    
    foreach ($row in $sheetData.values) {
        Write-Host "  $($row -join ' | ')" -ForegroundColor White
    }
    
} catch {
    Write-Host "ERROR: Не удалось получить доступ к таблице" -ForegroundColor Red
    Write-Host ""
    
    if ($_.Exception.Response) {
        $statusCode = $_.Exception.Response.StatusCode.value__
        Write-Host "HTTP Status: $statusCode" -ForegroundColor Red
        
        if ($statusCode -eq 403) {
            Write-Host "" 
            Write-Host "ПРИЧИНА: Нет доступа к таблице" -ForegroundColor Yellow
            Write-Host ""
            Write-Host "РЕШЕНИЕ:" -ForegroundColor Cyan
            Write-Host "1. Откройте таблицу: https://docs.google.com/spreadsheets/d/$spreadsheetId" -ForegroundColor White
            Write-Host "2. Нажмите 'Настройки доступа' (Share)" -ForegroundColor White
            Write-Host "3. Выберите 'Доступно всем, у кого есть ссылка' (Anyone with the link can view)" -ForegroundColor White
            Write-Host "4. Или добавьте API key в список разрешенных" -ForegroundColor White
        } elseif ($statusCode -eq 404) {
            Write-Host ""
            Write-Host "ПРИЧИНА: Таблица не найдена" -ForegroundColor Yellow
            Write-Host "Проверьте правильность Spreadsheet ID" -ForegroundColor White
        }
    }
    
    if ($_.ErrorDetails) {
        Write-Host ""
        Write-Host "Детали ошибки:" -ForegroundColor Gray
        Write-Host $_.ErrorDetails.Message -ForegroundColor DarkGray
    }
}

Write-Host ""
Write-Host "=== Проверка завершена ===" -ForegroundColor Cyan

