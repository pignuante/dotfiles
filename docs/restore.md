# restore.sh

dotfiles 설치 전 원래 설정으로 롤백.

## 사용법

```bash
cd ~/dotfiles
./restore.sh
```

## 동작

1. `~/.dotfiles_backup_*` 디렉토리 목록 표시
2. 복원할 백업 선택
3. 현재 심볼릭 링크 제거
4. 백업 파일을 홈 디렉토리로 복원

## 출력 예시

```
=== Dotfiles 백업 복원 ===

사용 가능한 백업:

  [0] .dotfiles_backup_20240101_120000 (5 파일)
      - .zshrc
      - .zshenv
      - .zprofile
      - .p10k.zsh
      - .gitconfig

  [1] .dotfiles_backup_20231215_090000 (3 파일)
      - .zshrc
      - .gitconfig
      - .p10k.zsh

복원할 백업 번호 선택 (0-1, 취소: q): 0

선택된 백업: ~/.dotfiles_backup_20240101_120000

다음 파일들이 복원됩니다:
  ~/.zshrc
  ~/.zshenv
  ...

현재 심볼릭 링크는 제거되고, 백업된 원본 파일로 대체됩니다.

계속하시겠습니까? (y/N): y

[복원 중]
  링크 제거: ~/.zshrc
  복원: ~/.dotfiles_backup_.../zshrc -> ~/.zshrc
  ...

=== 복원 완료 ===

백업 디렉토리 삭제하려면:
  rm -rf ~/.dotfiles_backup_20240101_120000
```

## 사용 시나리오

- dotfiles 설정이 맘에 안 들 때
- 문제가 생겨서 원래대로 돌리고 싶을 때
- 다른 dotfiles로 교체하기 전

## 주의사항

- 백업이 없으면 복원 불가
- 복원 후 백업 디렉토리는 수동 삭제 필요
- 복원 후 터미널 재시작 필요
