#!/usr/bin/env bash
# ติดตั้งชุด skills สำหรับ Claude Code — ดูรายละเอียดใน README.md
# ใช้: bash install.sh [--global]
set -euo pipefail

SCOPE_FLAG=()
IMPECCABLE_SCOPE=project
if [[ "${1:-}" == "--global" || "${1:-}" == "-g" ]]; then
  SCOPE_FLAG=(-g)
  IMPECCABLE_SCOPE=global
fi

command -v npx >/dev/null || { echo "ไม่พบ npx — ติดตั้ง Node.js ก่อน" >&2; exit 1; }

add() { npx -y skills add "$@" -a claude-code -y ${SCOPE_FLAG[@]+"${SCOPE_FLAG[@]}"}; }

echo "==> [1/5] claude-mem skills"
add thedotmack/claude-mem --skill "Agent Cost Report" babysit ccs-align cloud-sync \
  design-is do handoff how-it-works knowledge-agent learn-codebase make-plan \
  mem-search mem-setup mode-creator oh-my-issues pathfinder screenpipe \
  smart-explore standup timeline-report version-bump weekly-digests what-the wowerpoint

echo "==> [2/5] anthropics/skills"
add anthropics/skills --skill frontend-design

echo "==> [3/5] vercel-labs"
add vercel-labs/agent-skills --skill web-design-guidelines
add vercel-labs/skills --skill find-skills

echo "==> [4/5] task-observer"
add rebelytics/one-skill-to-rule-them-all

echo "==> [5/5] impeccable"
npx -y impeccable install --providers=claude --scope="$IMPECCABLE_SCOPE"

MP_REPO=https://github.com/mattpocock/skills
MP_PICKED=()
ask_optional() { # ask_optional <skill> <คำอธิบาย>
  echo "==> [ไม่บังคับ] $1 (mattpocock/skills)"
  echo "    $2"
  if [[ ! -t 0 ]]; then
    echo "    ไม่ได้รันแบบโต้ตอบ — ข้าม (ติดตั้งเองภายหลัง: npx skills add $MP_REPO --skill $1 setup-matt-pocock-skills)"
    return
  fi
  read -r -p "    ติดตั้ง $1 ด้วยไหม? [y/N] " ans || ans=""
  case "$ans" in
    [yY]|[yY][eE][sS]) MP_PICKED+=("$1") ;;
    *) echo "    ข้าม $1" ;;
  esac
}

ask_optional wayfinder "ใช้หา solution: แตกงานใหญ่ที่ยังมองไม่เห็นทางเป็น decision tickets แล้วไล่ตัดสินใจทีละใบ"
ask_optional to-spec   "ทำ spec ให้คนอ่านง่าย: สรุปสิ่งที่คุยกันไว้เป็น spec (ปัญหา ทางแก้ user stories ขอบเขต) แล้วเปิดเป็น issue"

if (( ${#MP_PICKED[@]} )); then
  # ทั้งสองตัวต้องใช้ setup-matt-pocock-skills เพื่อตั้งค่า issue tracker
  add "$MP_REPO" --skill "${MP_PICKED[@]}" setup-matt-pocock-skills
fi

cat <<'EOF'

เสร็จแล้ว ขั้นที่เหลือต้องตอบคำถาม จึงต้องรันเอง:

  1) SDLC harness (รันที่ root ของโปรเจกต์ ครั้งเดียวต่อโปรเจกต์)
       npx @warnyin/sdlc init --tool claude

  2) claude-mem worker (จำเป็นสำหรับ mem-search และ skills กลุ่ม memory)
       npx claude-mem install

  3) เปิด Claude Code ใหม่ แล้วรัน /impeccable init และ /sdlc:next
     (ถ้าติดตั้ง wayfinder หรือ to-spec ให้รัน /setup-matt-pocock-skills ก่อนใช้ครั้งแรก)

  ไม่บังคับ: Claude Code mods (status bar, guard, pane)
       npx claude-code-mods@latest
EOF
