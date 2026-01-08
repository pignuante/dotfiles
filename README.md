# Dotfiles

개인 개발 환경 설정 파일 모음 (macOS/zsh)

## 빠른 시작

```bash
# 1. Clone
git clone git@github.com:USERNAME/dotfiles.git ~/dotfiles
cd ~/dotfiles

# 2. 플러그인 설치 (Oh My Zsh + Powerlevel10k)
./install-plugins.sh

# 3. 심볼릭 링크 생성 (기존 파일 자동 백업됨)
./install.sh

# 4. Git 로컬 설정
cp git/.gitconfig.local.example ~/.gitconfig.local
vim ~/.gitconfig.local  # 이름/이메일 수정

# 5. 터미널 재시작
```

## 구조

```
dotfiles/
├── zsh/
│   ├── .zshenv      # 환경변수 (모든 세션)
│   ├── .zprofile    # PATH (로그인 시 1회)
│   ├── .zshrc       # 플러그인, alias (대화형 쉘)
│   └── .p10k.zsh    # Powerlevel10k 테마
├── git/
│   ├── .gitconfig   # Git 전역 설정
│   └── .gitconfig.local.example
├── install.sh       # 설치 (심볼릭 링크)
├── install-plugins.sh
├── restore.sh       # 백업 복원
└── docs/            # 스크립트 상세 문서
```

## 해야 할 것 / 하지 말 것

| ✅ DO | ❌ DON'T |
|-------|----------|
| `~/.gitconfig.local` 생성 후 이름/이메일 설정 | `*.local` 파일 커밋 |
| 설정 변경 후 commit & push | API 키, 토큰 하드코딩 |
| 다른 머신에서 `git pull`로 동기화 | 절대 경로 사용 (`/Users/...`) |
| 머신별 설정은 `~/.zshrc.local`에 | `.zsh_history`, `~/.oh-my-zsh/` 커밋 |

## 자주 쓰는 명령어

```bash
# 설정 동기화 (심볼릭 링크라 pull만 하면 즉시 반영)
cd ~/dotfiles && git pull

# 설정 변경 후 푸시
cd ~/dotfiles && git add -A && git commit -m "update: ..." && git push

# 백업 복원 (롤백)
./restore.sh
```

> 상세 문서: [docs/](docs/) - [install.sh](docs/install.md) | [install-plugins.sh](docs/install-plugins.md) | [restore.sh](docs/restore.md)

## 머신별 설정 추가

`.zshrc` 맨 끝에 추가:
```bash
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
```

`~/.zshrc.local` 예시:
```bash
export CORP_PROXY="http://proxy.company.com:8080"
alias vpn="networksetup -connectpppoeservice 'Company VPN'"
```

## 의존성

설치 전 필요:
- [Homebrew](https://brew.sh/)
- [Oh My Zsh](https://ohmyz.sh/)

`install-plugins.sh`로 자동 설치되는 것들:
- Powerlevel10k (테마)
- zsh-autosuggestions, zsh-completions, fast-syntax-highlighting
- fzf-tab, forgit, zsh-vi-mode, zsh-hangul 등
