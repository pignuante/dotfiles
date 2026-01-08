# install.sh

심볼릭 링크를 생성하여 dotfiles를 홈 디렉토리에 연결.

## 사용법

```bash
cd ~/dotfiles
./install.sh
```

## 동작

1. 기존 설정 파일이 있으면 `~/.dotfiles_backup_YYYYMMDD_HHMMSS/`에 백업
2. 기존 심볼릭 링크가 있으면 삭제 후 재생성
3. 다음 파일들을 심볼릭 링크로 연결:

| 소스 | 타겟 |
|------|------|
| `zsh/.zshrc` | `~/.zshrc` |
| `zsh/.zshenv` | `~/.zshenv` |
| `zsh/.zprofile` | `~/.zprofile` |
| `zsh/.p10k.zsh` | `~/.p10k.zsh` |
| `git/.gitconfig` | `~/.gitconfig` |

## 출력 예시

```
=== Dotfiles 설치 ===
소스: /Users/you/dotfiles

[zsh]
백업: /Users/you/.zshrc -> ~/.dotfiles_backup_20240101_120000/
  ~/.zshrc -> /Users/you/dotfiles/zsh/.zshrc
  ...

[git]
  ~/.gitconfig -> /Users/you/dotfiles/git/.gitconfig

=== 완료 ===

기존 파일 백업됨: ~/.dotfiles_backup_20240101_120000

TODO:
  1. ~/.gitconfig.local 생성 (이름/이메일 설정)
  2. 새 터미널 열어서 확인
```

## 주의사항

- 실행 전 `install-plugins.sh`로 플러그인 먼저 설치 권장
- 심볼릭 링크라서 dotfiles repo 수정 시 즉시 반영됨
- 백업은 실제 파일만 (기존 심볼릭 링크는 삭제)
