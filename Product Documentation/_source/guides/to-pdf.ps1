# Fills in the contents tables and writes a PDF next to each Word file given, with Microsoft Word.
param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Files)
$ErrorActionPreference = 'Stop'
$word = New-Object -ComObject Word.Application
try {
  $word.Visible = $false
  $word.DisplayAlerts = 0
  foreach ($f in $Files) {
    $doc = $word.Documents.Open($f, $false, $false, $false)
    foreach ($toc in $doc.TablesOfContents) { $toc.Update() }
    if ($doc.TablesOfContents.Count -gt 0) { $doc.Save() }
    $doc.Repaginate()
    $doc.ExportAsFixedFormat([System.IO.Path]::ChangeExtension($f, '.pdf'), 17, $false, 0, 0, 1, 1, 0, $true, $true, 1)
    $doc.Close(0)
  }
} finally { $word.Quit() }
