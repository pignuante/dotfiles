# install-plugins.sh

Oh My Zsh 플러그인과 Powerlevel10k 테마를 자동 설치.

## 사용법

```bash
cd ~/dotfiles
./install-plugins.sh
```

## 전제 조건

Oh My Zsh가 먼저 설치되어 있어야 함:
```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

## 설치되는 플러그인

| 플러그인 | 설명 |
|----------|------|
| zsh-autosuggestions | 히스토리 기반 명령어 자동 제안 |
| zsh-completions | 추가 자동완성 정의 |
| fast-syntax-highlighting | 명령어 구문 하이라이팅 |
| fzf-tab | Tab 자동완성을 fzf로 대체 |
| forgit | git 명령어에 fzf 인터페이스 |
| zsh-vi-mode | vi 스타일 키바인딩 |
| zsh-history-substring-search | 히스토리 부분 검색 |
| zsh-hangul | 한글 입력 상태 명령어 변환 |

## 설치되는 테마

- **Powerlevel10k**: 빠르고 커스터마이징 가능한 프롬프트 테마

## 설치 위치

```
~/.oh-my-zsh/custom/
├── plugins/
│   ├── zsh-autosuggestions/
│   ├── zsh-completions/
│   └── ...
└── themes/
    └── powerlevel10k/
```

## 출력 예시

```
=== Oh My Zsh 플러그인 설치 ===

플러그인 디렉토리: ~/.oh-my-zsh/custom/plugins

[플러그인]
  [install] zsh-autosuggestions
  [skip] zsh-completions (이미 설치됨)
  ...

[테마]
  [install] powerlevel10k

=== 완료 ===
```

## 플러그인 업데이트

```bash
omz update
```
