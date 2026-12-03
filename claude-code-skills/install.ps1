# ติดตั้งชุด skills สำหรับ Claude Code — ดูรายละเอียดใน README.md
# ใช้: .\install.ps1 [-Global]
param([switch]$Global)
$ErrorActionPreference = 'Stop'

if (-not (Get-Command npx -ErrorAction SilentlyContinue)) { throw 'ไม่พบ npx — ติดตั้ง Node.js ก่อน' }

$scope = if ($Global) { @('-g') } else { @() }
$impeccableScope = if ($Global) { 'global' } else { 'project' }

function Add-Skills([string[]]$SkillArgs) {
  & npx -y skills add @SkillArgs -a claude-code -y @scope
  if ($LASTEXITCODE -ne 0) { throw "ติดตั้งไม่สำเร็จ: $($SkillArgs[0])" }
}

Write-Host '==> [1/5] claude-mem skills'
Add-Skills @('thedotmack/claude-mem', '--skill', 'Agent Cost Report', 'babysit', 'ccs-align', 'cloud-sync',
  'design-is', 'do', 'handoff', 'how-it-works', 'knowledge-agent', 'learn-codebase', 'make-plan',
  'mem-search', 'mem-setup', 'mode-creator', 'oh-my-issues', 'pathfinder', 'screenpipe',
  'smart-explore', 'standup', 'timeline-report', 'version-bump', 'weekly-digests', 'what-the', 'wowerpoint')

Write-Host '==> [2/5] anthropics/skills'
Add-Skills @('anthropics/skills', '--skill', 'frontend-design')

Write-Host '==> [3/5] vercel-labs'
Add-Skills @('vercel-labs/agent-skills', '--skill', 'web-design-guidelines')
Add-Skills @('vercel-labs/skills', '--skill', 'find-skills')

Write-Host '==> [4/5] task-observer'
Add-Skills @('rebelytics/one-skill-to-rule-them-all')

Write-Host '==> [5/5] impeccable'
& npx -y impeccable install --providers=claude "--scope=$impeccableScope"
if ($LASTEXITCODE -ne 0) { throw 'ติดตั้ง impeccable ไม่สำเร็จ' }

$mpRepo = 'https://github.com/mattpocock/skills'
$mpPicked = @()
function Read-Optional([string]$Name, [string]$Desc) {
  Write-Host "==> [ไม่บังคับ] $Name (mattpocock/skills)"
  Write-Host "    $Desc"
  if ([Console]::IsInputRedirected) {
    Write-Host "    ไม่ได้รันแบบโต้ตอบ — ข้าม (ติดตั้งเองภายหลัง: npx skills add $mpRepo --skill $Name setup-matt-pocock-skills)"
    return $false
  }
  if ((Read-Host "    ติดตั้ง $Name ด้วยไหม? [y/N]") -match '^(?i)y(es)?$') { return $true }
  Write-Host "    ข้าม $Name"
  return $false
}

if (Read-Optional 'wayfinder' 'ใช้หา solution: แตกงานใหญ่ที่ยังมองไม่เห็นทางเป็น decision tickets แล้วไล่ตัดสินใจทีละใบ') { $mpPicked += 'wayfinder' }
if (Read-Optional 'to-spec' 'ทำ spec ให้คนอ่านง่าย: สรุปสิ่งที่คุยกันไว้เป็น spec (ปัญหา ทางแก้ user stories ขอบเขต) แล้วเปิดเป็น issue') { $mpPicked += 'to-spec' }

if ($mpPicked.Count -gt 0) {
  # ทั้งสองตัวต้องใช้ setup-matt-pocock-skills เพื่อตั้งค่า issue tracker
  Add-Skills (@($mpRepo, '--skill') + $mpPicked + @('setup-matt-pocock-skills'))
}

Write-Host @'

เสร็จแล้ว ขั้นที่เหลือต้องตอบคำถาม จึงต้องรันเอง:

  1) SDLC harness (รันที่ root ของโปรเจกต์ ครั้งเดียวต่อโปรเจกต์)
       npx @warnyin/sdlc init --tool claude

  2) claude-mem worker (จำเป็นสำหรับ mem-search และ skills กลุ่ม memory)
       npx claude-mem install

  3) เปิด Claude Code ใหม่ แล้วรัน /impeccable init และ /sdlc:next
     (ถ้าติดตั้ง wayfinder หรือ to-spec ให้รัน /setup-matt-pocock-skills ก่อนใช้ครั้งแรก)

  ไม่บังคับ: Claude Code mods (status bar, guard, pane)
       npx claude-code-mods@latest
'@
