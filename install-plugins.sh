#!/bin/bash
set -e

#=============================================================================
# Oh My Zsh 플러그인 설치 스크립트
# - Powerlevel10k 테마 + 유용한 플러그인들
#=============================================================================

# 색상 (tty일 때만)
if [ -t 1 ]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    BLUE='\033[0;34m'
    NC='\033[0m'
else
    RED='' GREEN='' YELLOW='' BLUE='' NC=''
fi

log_info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[OK]${NC}   $1"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error()   { echo -e "${RED}[FAIL]${NC} $1"; }

# 카운터
SUCCESS_COUNT=0
FAIL_COUNT=0
SKIP_COUNT=0
FAILED_LIST=()

echo ""
echo "========================================"
echo "   Oh My Zsh 플러그인 설치"
echo "========================================"
echo ""

#-----------------------------------------------------------------------------
# 의존성 체크
#-----------------------------------------------------------------------------

log_info "의존성 확인 중..."

# git 확인
if ! command -v git &>/dev/null; then
    echo ""
    log_error "git이 설치되어 있지 않습니다."
    echo ""
    echo "  macOS:  brew install git"
    echo "  Ubuntu: sudo apt install git"
    echo ""
    exit 1
fi
log_success "git: $(git --version | cut -d' ' -f3)"

# Oh My Zsh 확인
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo ""
    log_error "Oh My Zsh가 설치되어 있지 않습니다."
    echo ""
    echo "  설치 명령어:"
    echo '  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"'
    echo ""
    exit 1
fi
log_success "Oh My Zsh: $HOME/.oh-my-zsh"

echo ""

#-----------------------------------------------------------------------------
# 경로 설정
#-----------------------------------------------------------------------------

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
PLUGINS_DIR="$ZSH_CUSTOM/plugins"
THEMES_DIR="$ZSH_CUSTOM/themes"

log_info "플러그인 디렉토리: $PLUGINS_DIR"
echo ""

# 디렉토리 생성
mkdir -p "$PLUGINS_DIR"
mkdir -p "$THEMES_DIR"

#-----------------------------------------------------------------------------
# 플러그인 정의 (name|repo|description)
#-----------------------------------------------------------------------------

PLUGINS=(
    "zsh-autosuggestions|https://github.com/zsh-users/zsh-autosuggestions|명령어 자동 제안"
    "zsh-completions|https://github.com/zsh-users/zsh-completions|추가 자동완성"
    "fast-syntax-highlighting|https://github.com/zdharma-continuum/fast-syntax-highlighting|문법 하이라이팅"
    "fzf-tab|https://github.com/Aloxaf/fzf-tab|fzf 기반 탭 완성"
    "forgit|https://github.com/wfxr/forgit|git 인터랙티브 명령"
    "zsh-vi-mode|https://github.com/jeffreytse/zsh-vi-mode|Vi 모드 개선"
    "zsh-history-substring-search|https://github.com/zsh-users/zsh-history-substring-search|히스토리 검색"
    "zsh-hangul|https://github.com/gomjellie/zsh-hangul|한글 입력 개선"
)

#-----------------------------------------------------------------------------
# 설치 함수
#-----------------------------------------------------------------------------

install_plugin() {
    local name="$1"
    local repo="$2"
    local desc="$3"
    local target="$PLUGINS_DIR/$name"

    # 이미 설치됨
    if [ -d "$target" ]; then
        log_info "$name: 이미 설치됨 (skip)"
        SKIP_COUNT=$((SKIP_COUNT + 1))
        return 0
    fi

    # 설치 시도
    echo -n "  설치 중: $name ($desc)... "

    # git clone 실행 (에러 출력 포함)
    local clone_output
    if clone_output=$(git clone --depth=1 "$repo" "$target" 2>&1); then
        echo -e "${GREEN}✓${NC}"
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    else
        echo -e "${RED}✗${NC}"
        log_error "$name: clone 실패"
        echo "    └─ $clone_output" | head -3
        FAIL_COUNT=$((FAIL_COUNT + 1))
        FAILED_LIST+=("$name")
        # 실패한 빈 디렉토리 정리
        [ -d "$target" ] && rm -rf "$target"
        return 1
    fi
}

install_theme() {
    local name="$1"
    local repo="$2"
    local target="$THEMES_DIR/$name"

    if [ -d "$target" ]; then
        log_info "$name: 이미 설치됨 (skip)"
        SKIP_COUNT=$((SKIP_COUNT + 1))
        return 0
    fi

    echo -n "  설치 중: $name (테마)... "

    local clone_output
    if clone_output=$(git clone --depth=1 "$repo" "$target" 2>&1); then
        echo -e "${GREEN}✓${NC}"
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    else
        echo -e "${RED}✗${NC}"
        log_error "$name: clone 실패"
        echo "    └─ $clone_output" | head -3
        FAIL_COUNT=$((FAIL_COUNT + 1))
        FAILED_LIST+=("$name")
        [ -d "$target" ] && rm -rf "$target"
        return 1
    fi
}

#-----------------------------------------------------------------------------
# 설치 실행
#-----------------------------------------------------------------------------

echo "[플러그인]"

for plugin in "${PLUGINS[@]}"; do
    IFS='|' read -r name repo desc <<< "$plugin"
    install_plugin "$name" "$repo" "$desc" || true  # 실패해도 계속 진행
done

echo ""
echo "[테마]"

install_theme "powerlevel10k" "https://github.com/romkatv/powerlevel10k" || true

#-----------------------------------------------------------------------------
# 결과 요약
#-----------------------------------------------------------------------------

echo ""
echo "========================================"
echo "       결과"
echo "========================================"
echo ""

if [ $SUCCESS_COUNT -gt 0 ]; then
    log_success "설치: ${SUCCESS_COUNT}개"
fi
if [ $SKIP_COUNT -gt 0 ]; then
    log_info "스킵: ${SKIP_COUNT}개 (이미 설치됨)"
fi
if [ $FAIL_COUNT -gt 0 ]; then
    log_error "실패: ${FAIL_COUNT}개"
    echo ""
    echo "  실패한 항목:"
    for failed in "${FAILED_LIST[@]}"; do
        echo "    - $failed"
    done
    echo ""
    echo "  네트워크 연결 확인 후 다시 시도하세요."
fi

echo ""
echo "----------------------------------------"
echo "다음 단계:"
echo "----------------------------------------"
echo ""
echo "  1. 새 터미널 열어서 확인"
echo ""
echo "  2. 플러그인 업데이트:"
echo "     omz update"
echo ""

# 실패가 있으면 non-zero exit
if [ $FAIL_COUNT -gt 0 ]; then
    exit 1
fi
