# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

macOS/zsh 개인 dotfiles 저장소. 심볼릭 링크 방식으로 설정 파일들을 `$HOME`에 연결하여 관리.

## Commands

```bash
# 새 머신 초기 설정 (순서대로)
./install-plugins.sh   # Oh My Zsh 플러그인 + Powerlevel10k 설치
./install.sh           # 심볼릭 링크 생성 (기존 파일 자동 백업)

# 설정 복원 (롤백)
./restore.sh           # 백업에서 원본 복원

# 동기화
cd ~/dotfiles && git pull  # 심볼릭 링크라 즉시 반영
```

## Architecture

```
zsh/
├── .zshenv     # 환경변수 (모든 zsh 세션)
├── .zprofile   # PATH 초기화 (로그인 시 1회)
├── .zshrc      # 대화형 쉘 (Oh My Zsh, 플러그인, alias)
└── .p10k.zsh   # Powerlevel10k 테마

git/
├── .gitconfig              # 공통 설정 (includeIf로 조건부 로드)
└── .gitconfig.local.example  # 로컬 설정 템플릿

로드 순서: .zshenv → .zprofile → .zshrc
```

## Key Conventions

- `*.local` 파일은 커밋 금지 (머신별 개인 설정)
- 절대 경로 사용 금지 → `$HOME` 변수 사용
- Oh My Zsh 디렉토리(`~/.oh-my-zsh/`)는 별도 관리됨
- 머신별 설정이 필요하면 `~/.zshrc.local` 생성 후 `.zshrc`에서 source

## Dependencies

- [Oh My Zsh](https://ohmyz.sh/)
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k)
- [Homebrew](https://brew.sh/) (macOS)
