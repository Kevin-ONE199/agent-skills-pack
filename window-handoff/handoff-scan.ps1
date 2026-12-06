param(
    # 不给就自动用项目目录里最新的 transcript
    [string]$Path = "",
    [string]$OutFile = "",
    # 话题过滤：逗号/空格分隔的关键词。给了就只输出与这些词相关的消息；
    # 不给则退化为「全量提炼」（旧行为）。
    [string]$Topic = "",
    # 只看最近 N 小时（0 = 全时段）
    [int]$TailHours = 0,
    # 输出上限，防止一次吐出太多（0 = 不限）
    [int]$MaxRows = 0,
    # 至少命中几个不同的关键词才算相关（默认 1）
    [int]$MinHits = 1,
    [int]$UserClip = 300,
    [int]$LineClip = 220
)
# handoff-scan.ps1 —— 交接扫描：不读全文进上下文，只提炼「人话 + 关键句」
# 规则：
#   user 消息        -> 全收（user messages matter most）
#   assistant 文本   -> 只收含决策/证据/待办/结论/风险的句子
#   其余类型          -> 跳过（tool_use / tool_result / system / api-request / 通知）
# -Topic 给定后：
#   user 消息 -> 文本命中任一话题词才收
#   assistant -> 整条消息命中话题词，才从其决策句里挑；否则整条跳过
# 流式读取，156MB 级别的 transcript 也不会一次吃进内存。

if (-not $Path) {
    $dir = Join-Path $env:USERPROFILE '.claude\projects'
    $Path = (Get-ChildItem $dir -Filter *.jsonl | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName
    if (-not $Path) { throw "找不到 transcript：$dir" }
}

$kwDecision = '决定|结论|完成|验证|证据|备份|待办|回滚|失败|PASS|FAIL|切换|安装|启动|发现|错误|风险|下一步|注意|修|改|钉'
$topicWords = @()
if ($Topic.Trim()) {
    $topicWords = $Topic -split '[,，;；\s]+' | Where-Object { $_.Trim() } | ForEach-Object { $_.Trim() }
}
$topicMode = $topicWords.Count -gt 0

function Test-Topic([string]$text) {
    if (-not $topicMode) { return $true }
    $hits = 0
    foreach ($w in $topicWords) {
        if ($text.IndexOf($w, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) { $hits++ }
    }
    return ($hits -ge $MinHits)
}

function Get-TimeFloor {
    if ($TailHours -gt 0) { return (Get-Date).AddHours(-$TailHours) } else { return $null }
}
$floor = Get-TimeFloor

$rows = New-Object System.Collections.Generic.List[string]
$statTotal = 0; $statUser = 0; $statKept = 0
$hitTopic = 0

$reader = [System.IO.StreamReader]::new($Path, [System.Text.Encoding]::UTF8, $false, 1MB)
try {
    while ($null -ne ($l = $reader.ReadLine())) {
        $statTotal++
        if (-not $l.Trim()) { continue }
        # 话题预筛：整行不含任何话题词就直接跳过，不解析 JSON（156MB 级别快 10 倍以上）
        if ($topicMode -and -not (Test-Topic $l)) { continue }
        try { $obj = $l | ConvertFrom-Json } catch { continue }
        if ($obj.type -notin @('user','assistant')) { continue }
        if ($obj.isSidechain) { continue }


        $tv = $obj.timestamp
        if ($tv -is [datetime]) {
            $dt = if ($tv.Kind -eq [System.DateTimeKind]::Utc) { $tv.ToLocalTime() } else { $tv }
        } else {
            $dt = [datetime]::MinValue
            if ($tv -and -not [datetime]::TryParse([string]$tv, [ref]$dt)) { $dt = [datetime]::MinValue }
        }
        if ($floor -and $dt -ne [datetime]::MinValue -and $dt -lt $floor) { continue }
        $ts = if ($dt -ne [datetime]::MinValue) { $dt.ToString('yyyy-MM-dd HH:mm') } else { '' }
        $c = $obj.message.content
        $txt = if ($c -is [string]) { $c } elseif ($c) { ($c | Where-Object { $_.type -eq 'text' } | ForEach-Object { $_.text }) -join ' ' } else { '' }
        if (-not $txt -or $txt -match '^\s*<(system-reminder|task-notification|command-name)') { continue }

        $relevant = Test-Topic $txt
        if ($topicMode -and -not $relevant) { continue }
        if ($topicMode) { $hitTopic++ }

        if ($obj.type -eq 'user') {
            $statUser++
            $t = ($txt -replace "`r?`n", ' ').Trim()
            if ($t.Length -gt $UserClip) { $t = $t.Substring(0,$UserClip) + '…' }
            $rows.Add("[$ts] K: $t")
            $statKept++
        } else {
            $sents = $txt -split '(?<=[。！？!?\n])'
            $picked = @()
            foreach ($s in $sents) {
                $s = $s.Trim()
                if ($s -and $s.Length -ge 6 -and $s -match $kwDecision) { $picked += $s }
            }
            if ($picked.Count -gt 0) {
                $t = (($picked -join ' ') -replace "`r?`n", ' ')
                if ($t.Length -gt $LineClip) { $t = $t.Substring(0,$LineClip) + '…' }
                $rows.Add("[$ts] A*: $t")
                $statKept++
            }
        }
        if ($MaxRows -gt 0 -and $rows.Count -ge $MaxRows) { break }
    }
}
finally { $reader.Dispose() }

$header = "SCAN: $Path lines=$statTotal topic='$Topic' tailHours=$TailHours kept=$statKept"
if ($topicMode) { $header += " (topic-matched messages=$hitTopic)" }
$rows.Insert(0, $header)

if (-not $OutFile) { $OutFile = Join-Path $env:TEMP "handoff-scan-$(Get-Date -Format yyyyMMdd-HHmmss).txt" }
$rows -join "`n" | Out-File -Encoding utf8 $OutFile
"WROTE $OutFile  chars=$((Get-Item $OutFile).Length)  lines=$($rows.Count)"
