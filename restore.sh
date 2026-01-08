#!/bin/bash
set -e

#=============================================================================
# Dotfiles 백업 복원 스크립트
# - 심볼릭 링크 제거 후 백업된 원본 파일 복원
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

echo ""
echo "========================================"
echo "    Dotfiles 백업 복원"
echo "========================================"
echo ""

#-----------------------------------------------------------------------------
# 백업 디렉토리 찾기 (공백 안전)
#-----------------------------------------------------------------------------

BACKUPS=()
while IFS= read -r -d '' dir; do
    BACKUPS+=("$dir")
done < <(find "$HOME" -maxdepth 1 -type d -name ".dotfiles_backup_*" -print0 2>/dev/null | sort -rz)

if [ ${#BACKUPS[@]} -eq 0 ]; then
    log_warn "복원할 백업이 없습니다."
    echo ""
    echo "  백업 디렉토리 패턴: ~/.dotfiles_backup_YYYYMMDD_HHMMSS"
    echo ""
    exit 0
fi

#-----------------------------------------------------------------------------
# 백업 목록 출력
#-----------------------------------------------------------------------------

echo "사용 가능한 백업:"
echo ""

for i in "${!BACKUPS[@]}"; do
    BACKUP_PATH="${BACKUPS[$i]}"
    BACKUP_NAME=$(basename "$BACKUP_PATH")

    # 파일 개수 (공백 안전)
    FILE_COUNT=0
    while IFS= read -r -d '' _; do
        FILE_COUNT=$((FILE_COUNT + 1))
    done < <(find "$BACKUP_PATH" -maxdepth 1 -type f -print0 2>/dev/null)

    echo -e "  ${GREEN}[$i]${NC} $BACKUP_NAME (${FILE_COUNT} 파일)"

    # 파일 목록
    while IFS= read -r -d '' file; do
        echo "      - $(basename "$file")"
    done < <(find "$BACKUP_PATH" -maxdepth 1 -type f -print0 2>/dev/null)
    echo ""
done

#-----------------------------------------------------------------------------
# 선택 (입력 검증 강화)
#-----------------------------------------------------------------------------

MAX_INDEX=$((${#BACKUPS[@]} - 1))

echo -n "복원할 백업 번호 선택 (0-$MAX_INDEX, 취소: q): "
read -r SELECTION

# 취소
if [ "$SELECTION" = "q" ] || [ "$SELECTION" = "Q" ]; then
    echo ""
    log_info "취소됨."
    exit 0
fi

# 숫자 검증 (빈 값, 음수, 범위 초과)
if [ -z "$SELECTION" ]; then
    log_error "선택 값이 비어있습니다."
    exit 1
fi

if ! [[ "$SELECTION" =~ ^[0-9]+$ ]]; then
    log_error "숫자를 입력해주세요: '$SELECTION'"
    exit 1
fi

if [ "$SELECTION" -gt "$MAX_INDEX" ]; then
    log_error "범위를 벗어났습니다. (0-$MAX_INDEX)"
    exit 1
fi

BACKUP_DIR="${BACKUPS[$SELECTION]}"
echo ""
log_info "선택된 백업: $BACKUP_DIR"
echo ""

#-----------------------------------------------------------------------------
# 복원할 파일 목록 (공백 안전)
#-----------------------------------------------------------------------------

FILES_TO_RESTORE=()
while IFS= read -r -d '' file; do
    FILES_TO_RESTORE+=("$(basename "$file")")
done < <(find "$BACKUP_DIR" -maxdepth 1 -type f -print0 2>/dev/null)

if [ ${#FILES_TO_RESTORE[@]} -eq 0 ]; then
    log_warn "백업 디렉토리가 비어있습니다."
    exit 0
fi

#-----------------------------------------------------------------------------
# 확인 프롬프트
#-----------------------------------------------------------------------------

echo "다음 파일들이 복원됩니다:"
for FILE in "${FILES_TO_RESTORE[@]}"; do
    TARGET="$HOME/$FILE"
    if [ -L "$TARGET" ]; then
        echo -e "  ~/$FILE ${YELLOW}(현재: 심볼릭 링크 → 삭제됨)${NC}"
    elif [ -e "$TARGET" ]; then
        echo -e "  ~/$FILE ${RED}(현재: 파일 존재 → 덮어씀)${NC}"
    else
        echo "  ~/$FILE (새로 생성)"
    fi
done

echo ""
echo -e "${YELLOW}주의: 현재 심볼릭 링크는 제거되고, 백업된 원본 파일로 대체됩니다.${NC}"
echo ""
echo -n "계속하시겠습니까? (y/N): "
read -r CONFIRM

if [ "$CONFIRM" != "y" ] && [ "$CONFIRM" != "Y" ]; then
    echo ""
    log_info "취소됨."
    exit 0
fi

#-----------------------------------------------------------------------------
# 복원 실행
#-----------------------------------------------------------------------------

echo ""
echo "[복원 중]"

SUCCESS_COUNT=0
FAIL_COUNT=0

for FILE in "${FILES_TO_RESTORE[@]}"; do
    TARGET="$HOME/$FILE"
    SOURCE="$BACKUP_DIR/$FILE"

    # 현재 파일/링크 제거
    if [ -L "$TARGET" ]; then
        rm "$TARGET"
    elif [ -e "$TARGET" ]; then
        rm -rf "$TARGET"
    fi

    # 백업에서 복원 (권한 보존)
    if cp -rp "$SOURCE" "$TARGET"; then
        log_success "$FILE → ~/$FILE"
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    else
        log_error "$FILE: 복원 실패"
        FAIL_COUNT=$((FAIL_COUNT + 1))
    fi
done

#-----------------------------------------------------------------------------
# 결과 요약
#-----------------------------------------------------------------------------

echo ""
echo "========================================"
echo "       결과"
echo "========================================"
echo ""

if [ $SUCCESS_COUNT -gt 0 ]; then
    log_success "복원: ${SUCCESS_COUNT}개"
fi
if [ $FAIL_COUNT -gt 0 ]; then
    log_error "실패: ${FAIL_COUNT}개"
fi

echo ""
echo "----------------------------------------"
echo "다음 단계:"
echo "----------------------------------------"
echo ""
echo "  1. 새 터미널 열어서 확인"
echo ""
echo "  2. 백업 디렉토리 삭제 (선택):"
echo "     rm -rf \"$BACKUP_DIR\""
echo ""

if [ $FAIL_COUNT -gt 0 ]; then
    exit 1
fi
