#!/usr/bin/env bash
# 핫딜 링크 모음집 → GitHub Pages 배포 (skahs021205-pixel/hotdeal)
# 저장소가 이미 있다는 전제.  1) push  2) Pages 활성화  3) 빌드 상태 확인
set -u
REPO="skahs021205-pixel/hotdeal"
URL="https://skahs021205-pixel.github.io/hotdeal/"
cd "$(dirname "$0")" || exit 1

echo "=== 1) 저장소 접근 확인"
if ! gh api "repos/$REPO" --jq '.full_name + " | private=" + (.private|tostring) + " | branch=" + .default_branch' 2>&1; then
  echo "FAIL: 저장소 접근 불가 (앱 설치에 이 저장소가 없거나 아직 생성 전)"
  exit 2
fi

echo "=== 2) 원격 기본 브랜치에 맞춰 push"
git fetch -q origin 2>&1
git branch -M main
git push -u origin main 2>&1 || { echo "FAIL: push 실패"; exit 3; }

echo "=== 3) Pages 활성화 시도 (main / root)"
gh api -X POST "repos/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" 2>&1 | head -5
echo "--- 현재 Pages 상태"
gh api "repos/$REPO/pages" 2>&1 | head -20

echo "=== 4) 빌드 상태 대기"
for i in $(seq 1 30); do
  st=$(gh api "repos/$REPO/pages" --jq '.status + " | " + (.html_url // "")' 2>/dev/null)
  echo "[$i] $st"
  case "$st" in
    built*) break ;;
  esac
  sleep 10
done

echo "=== 5) 실제 URL 응답 코드"
curl -s -o /dev/null -w "%{http_code}\n" "$URL"
echo "URL: $URL"
