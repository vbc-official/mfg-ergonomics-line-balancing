<#
.SYNOPSIS
PowerShell runner for standalone skill repository mfg-ergonomics-line-balancing.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/mfg-ergonomics-line-balancing'
)

$ErrorActionPreference = 'Stop'
$SkillId = '299'
$SkillSlug = 'mfg-ergonomics-line-balancing'
$RepoUrl = 'https://github.com/vbc-official/mfg-ergonomics-line-balancing.git'

$RequiredInputs = @(
    @{ Field = 'Nhu cầu sản lượng và thời gian ca'; Detail = 'Số lượng sản phẩm cần hoàn thành trong ngày/ca và tổng số phút làm việc thực tế khả dụng mỗi ca.' },
    @{ Field = 'Danh sách công đoạn trên chuyền'; Detail = 'Thứ tự các bước lắp ráp/gia công, số lượng công nhân hiện tại ở mỗi trạm và yêu cầu kỹ năng đặc thù.' },
    @{ Field = 'Dữ liệu đo thời gian (Time Study)'; Detail = 'Thời gian hoàn thành thực tế của từng công đoạn (đo lặp lại tối thiểu 5-10 chu kỳ cho mỗi trạm).' },
    @{ Field = 'Điều kiện thể chất tại trạm'; Detail = 'Chiều cao bàn làm việc, ghế ngồi, trọng lượng vật nâng, tần suất lặp lại thao tác và độ chiếu sáng.' }
)
$Checklist = @(
    'Bảng tính Takt Time và Bảng đo thời gian thao tác (Time Study Sheet) chi tiết từng bước.',
    'Biểu đồ Yamazumi Trước và Sau khi cân bằng chuyền kèm chỉ số Line Balancing Efficiency %.',
    'Checklist đánh giá Công thái học (Ergonomics Audit) tại từng trạm làm việc và đề xuất cải tiến đồ gá/chiều cao bàn.',
    'Sơ đồ bố trí chuyền mới (Line Layout) và Ma trận kỹ năng công nhân đa năng (Multi-skill Matrix).'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Cân bằng chuyền sản xuất (Line Balancing) và cải thiện công thái học'
            Category = 'Sản xuất, Chất lượng, ISO & An toàn'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
