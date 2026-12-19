#!/bin/zsh
# launchd 진입점 — macOS TCC가 백그라운드 잡의 ~/Documents 접근을 막으므로
# ~/Library/ainews-sync/ 아래 미러 클론에서 sync.sh를 실행한다 (결과는 GitHub push로 반영).
# 설치 위치: $HOME/Library/ainews-sync/run.sh  (install.sh가 복사)
set -euo pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.npm-global/bin:$HOME/.local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

MIRROR="$HOME/Library/ainews-sync/ai-news"
export AINEWS_LOG="$HOME/Library/Logs/ainews-channelsync.log"

echo "=== $(date '+%F %T') launchd-run start ==="

# Mac이 깨어난 직후에는 Wi-Fi가 아직 안 붙어 git fetch가 바로 죽는다 — 연결될 때까지 최대 10분 기다린다
NET_OK=0
for TRY in {1..60}; do
  if curl -sf -o /dev/null --max-time 5 https://github.com; then
    NET_OK=1
    break
  fi
  [ "$TRY" -eq 1 ] && echo "network not ready — waiting (max 10m)"
  sleep 10
done
if [ "$NET_OK" -ne 1 ]; then
  echo "NETWORK-FAILED: github.com unreachable after 10m"
  exit 1
fi
if [ ! -d "$MIRROR/.git" ]; then
  mkdir -p "$(dirname "$MIRROR")"
  git clone https://github.com/Jzzinsil/ai-news.git "$MIRROR"
fi
cd "$MIRROR"
git fetch origin
git reset --hard origin/main

AINEWS_REPO="$MIRROR" exec /bin/zsh "$MIRROR/channel-sync/daily-run.sh"
