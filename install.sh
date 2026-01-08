#!/bin/bash
set -e

#=============================================================================
# Dotfiles 설치 스크립트
# - 기존 파일 백업 후 심볼릭 링크 생성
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

# 스크립트 위치 기준 dotfiles 경로
DOTFILES="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup_$(date +%Y%m%d_%H%M%S)"
BACKUP_CREATED=false

echo ""
echo "========================================"
echo "       Dotfiles 설치"
echo "========================================"
echo ""
log_info "소스: $DOTFILES"
echo ""

#-----------------------------------------------------------------------------
# 함수 정의
#-----------------------------------------------------------------------------

backup_if_exists() {
    local file="$1"
    if [ -e "$file" ] && [ ! -L "$file" ]; then
        if [ "$BACKUP_CREATED" = false ]; then
            mkdir -p "$BACKUP_DIR"
            BACKUP_CREATED=true
        fi
        local filename
        filename=$(basename "$file")
        log_warn "백업: $file -> $BACKUP_DIR/$filename"
        mv "$file" "$BACKUP_DIR/"
    elif [ -L "$file" ]; then
        rm "$file"
    fi
}

create_link() {
    local src="$1"
    local dst="$2"
    local name="$3"

    # 소스 파일 존재 확인
    if [ ! -e "$src" ]; then
        log_error "$name: 소스 파일 없음 ($src)"
        FAIL_COUNT=$((FAIL_COUNT + 1))
        return 1
    fi

    # 이미 올바른 링크인지 확인
    if [ -L "$dst" ]; then
        local current_target
        current_target=$(readlink "$dst")
        if [ "$current_target" = "$src" ]; then
            log_info "$name: 이미 설정됨 (skip)"
            SKIP_COUNT=$((SKIP_COUNT + 1))
            return 0
        fi
    fi

    # 백업 후 링크 생성
    backup_if_exists "$dst"

    if ln -sf "$src" "$dst"; then
        log_success "$name: $dst -> $src"
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    else
        log_error "$name: 링크 생성 실패"
        FAIL_COUNT=$((FAIL_COUNT + 1))
        return 1
    fi
}

#-----------------------------------------------------------------------------
# 설치 실행
#-----------------------------------------------------------------------------

echo "[zsh 설정]"
create_link "$DOTFILES/zsh/.zshrc"    "$HOME/.zshrc"    ".zshrc"
create_link "$DOTFILES/zsh/.zshenv"   "$HOME/.zshenv"   ".zshenv"
create_link "$DOTFILES/zsh/.zprofile" "$HOME/.zprofile" ".zprofile"
create_link "$DOTFILES/zsh/.p10k.zsh" "$HOME/.p10k.zsh" ".p10k.zsh"

echo ""
echo "[git 설정]"
create_link "$DOTFILES/git/.gitconfig" "$HOME/.gitconfig" ".gitconfig"

#-----------------------------------------------------------------------------
# 결과 요약
#-----------------------------------------------------------------------------

echo ""
echo "========================================"
echo "       결과"
echo "========================================"
echo ""

if [ $SUCCESS_COUNT -gt 0 ]; then
    log_success "성공: ${SUCCESS_COUNT}개"
fi
if [ $SKIP_COUNT -gt 0 ]; then
    log_info "스킵: ${SKIP_COUNT}개 (이미 설정됨)"
fi
if [ $FAIL_COUNT -gt 0 ]; then
    log_error "실패: ${FAIL_COUNT}개"
fi

if [ "$BACKUP_CREATED" = true ]; then
    echo ""
    log_warn "기존 파일 백업됨: $BACKUP_DIR"
fi

echo ""
echo "----------------------------------------"
echo "다음 단계:"
echo "----------------------------------------"
echo ""
echo "  1. Git 로컬 설정 (이름/이메일):"
echo "     cp $DOTFILES/git/.gitconfig.local.example ~/.gitconfig.local"
echo "     \$EDITOR ~/.gitconfig.local"
echo ""
echo "  2. 새 터미널 열어서 확인"
echo ""

# 실패가 있으면 non-zero exit
if [ $FAIL_COUNT -gt 0 ]; then
    exit 1
fi
