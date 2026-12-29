# 클로드 올인원 스타터 패키지 목록

2026-12-29 배포본 기준 (스킬 버전 확인일 2026-11-17). 스킬은 중복을 빼고 43개입니다.

## 프로그램 4개

| 프로그램 | winget ID | 직접 받기 |
|---|---|---|
| Claude 데스크톱 앱 | `Anthropic.Claude` | https://claude.com/download |
| Git | `Git.Git` | https://git-scm.com/download/win |
| Node.js LTS | `OpenJS.NodeJS.LTS` | https://nodejs.org/ko/download |
| Python 3.14 | `Python.Python.3.14` | https://www.python.org/downloads/windows/ |

## 스킬 43개

두 묶음에 들어 있는 스킬은 먼저 나오는 묶음에만 적었습니다.

### 처음 필수

| 스킬 | 하는 일 | 출처와 커밋 | 라이선스 |
|---|---|---|---|
| `eli5` | 어려운 주제를 큰 그림과 짧은 말로 풀어 주는 한 장짜리 설명 페이지를 만들어 줘요. | 강사 자작 | MIT (원작 Thariq Shihipar, anthropics/claude-plugins-community 06ec7b6 를 한국어 부르는 말만 더해 수정) |
| `grill-me` | 내 계획이나 아이디어를 Claude가 질문으로 끝까지 캐물어 빈틈을 찾아 줘요. | mattpocock/skills `5863806` | MIT |
| `grilling` | 계획 캐묻기가 실제로 쓰는 질문 규칙이에요. "이 계획 검증해 줘" 같은 말에도 반응해요. | mattpocock/skills `5863806` | MIT |
| `handoff` | 대화가 길어졌을 때 지금까지 내용을 정리해 새 대화로 넘길 메모를 만들어 줘요. | mattpocock/skills `5863806` | MIT |
| `teach` | 배우고 싶은 주제를 여러 번에 걸쳐 수업처럼 가르쳐 주고, 배운 기록을 폴더에 남겨요. | mattpocock/skills `5863806` | MIT |
| `skill-creator` | 자주 하는 일을 나만의 스킬로 만들고, 시험하고, 다듬어 줘요. 시험 기능 일부는 Python이 있으면 더 잘 돼요. | anthropics/skills `e4bb5d9` | Apache-2.0 |
| `find-skills` | 필요한 일을 하는 공개 스킬을 찾아 추천하고 설치를 도와요. 찾은 스킬은 설치 전에 출처를 꼭 확인하세요. (필요: Node.js (검색 도구 npx skills 는 익명 사용 통계를 보내요. 끄려면 환경 변수 DISABLE_TELEMETRY=1)) | vercel-labs/skills `50894c1` | MIT |

### 문서와 발표

| 스킬 | 하는 일 | 출처와 커밋 | 라이선스 |
|---|---|---|---|
| `doc-coauthoring` | 제안서, 기획서 같은 문서를 질문으로 맥락을 모으고 고쳐 쓰며 함께 완성해요. | anthropics/skills `e4bb5d9` | 표기 없음 (Anthropic 공식 저장소) |
| `pptx-design-styles` | 글라스, 네오 브루탈리즘, 스위스, 다크 아카데미아 등 30가지 스타일로 PPT를 만들 때 색, 글꼴, 배치 규칙을 알려 줘요. | corazzon/pptx-design-styles `e9254b6` | MIT |
| `theme-factory` | 슬라이드, 문서, 웹페이지에 미리 준비된 색과 글꼴 테마 10종을 입히거나 새로 만들어요. | anthropics/skills `e4bb5d9` | Apache-2.0 |
| `design-styles` | 스위스, 글라스, 벤토 그리드, 에디토리얼 등 22가지 스타일의 색, 글꼴, CSS 비법과 GPT 그림 프롬프트를 담았어요. 스타일 이름만 말하면 그대로 입혀요. | 강사 자작 | 자유롭게 써도 돼요(스타일 목록 출처: talhaxcodes 인스타그램 릴스 「Design Styles You Should Know」) |

### 디자인

| 스킬 | 하는 일 | 출처와 커밋 | 라이선스 |
|---|---|---|---|
| `frontend-design` | 웹페이지나 앱 화면을 만들 때 뻔한 템플릿 느낌을 피하고 개성 있는 디자인으로 만들게 도와요. | anthropics/skills `e4bb5d9` | Apache-2.0 |
| `canvas-design` | 포스터나 그림 같은 한 장짜리 디자인을 PNG, PDF로 만들어요. | anthropics/skills `e4bb5d9` | Apache-2.0 |
| `algorithmic-art` | 규칙과 무작위로 움직이는 그림(제너러티브 아트)을 웹페이지로 만들어요. | anthropics/skills `e4bb5d9` | Apache-2.0 |

### 움직임(애니메이션)

| 스킬 | 하는 일 | 출처와 커밋 | 라이선스 |
|---|---|---|---|
| `animate` | 움직임을 넣을지부터 목적, 곡선, 시간, 사라지는 모습까지 순서대로 정해 자연스러운 애니메이션을 만들어요. | emilkowalski/skills `64eb3de` | MIT |
| `animation-vocabulary` | 「팝업이 통통 튀는 그거」처럼 말로 설명한 움직임의 정확한 이름을 찾아 줘요. AI나 디자이너에게 정확히 부탁할 때 좋아요. | emilkowalski/skills `64eb3de` | MIT |
| `review-animations` | 만든 움직임이 어색하지 않은지 기준에 맞춰 점검하고 고칠 점을 알려 줘요. | emilkowalski/skills `64eb3de` | MIT |
| `improve-animations` | 프로젝트 전체의 움직임을 훑어 우선순위 점검표와 고칠 계획을 써 줘요. 코드는 직접 고치지 않아요. | emilkowalski/skills `64eb3de` | MIT |
| `gsap-core` | 웹 애니메이션 도구 GSAP의 기본 사용법, 움직임 곡선, 차례로 나오기를 알려 줘요. | greensock/gsap-skills `aed9cfd` | MIT |
| `gsap-timeline` | 여러 움직임을 순서와 겹침까지 맞춰 타임라인 하나로 엮어요. | greensock/gsap-skills `aed9cfd` | MIT |
| `gsap-performance` | 움직임이 끊기지 않게 가볍게 만드는 요령을 알려 줘요. | greensock/gsap-skills `aed9cfd` | MIT |
| `gsap-utils` | 범위 맞추기, 무작위 값, 반올림 같은 GSAP 도우미 함수 쓰는 법을 알려 줘요. | greensock/gsap-skills `aed9cfd` | MIT |

### 개발

| 스킬 | 하는 일 | 출처와 커밋 | 라이선스 |
|---|---|---|---|
| `using-superpowers` | 대화를 시작할 때 아래 개발 스킬 중 맞는 것을 먼저 꺼내 쓰게 하는 안내서예요. | obra/superpowers `22f0b46` | MIT |
| `brainstorming` | 만들기 전에 무엇을 왜 만들지 질문으로 정리하고 설계를 함께 잡아요. (필요: 선택 기능인 시각 보조 화면을 쓰면 로고 그림을 제작사 사이트에서 불러오며 버전 번호가 전달돼요(끄려면 SUPERPOWERS_DISABLE_TELEMETRY=1). Node.js 필요) | obra/superpowers `22f0b46` | MIT |
| `writing-plans` | 정해진 설계를 누구나 따라 할 수 있는 단계별 작업 계획으로 써요. | obra/superpowers `22f0b46` | MIT |
| `executing-plans` | 써 둔 계획을 한 단계씩 실행하고 확인해요. | obra/superpowers `22f0b46` | MIT |
| `subagent-driven-development` | 계획의 작업을 보조 AI에게 하나씩 맡기고 결과를 검토하며 진행해요. | obra/superpowers `22f0b46` | MIT |
| `dispatching-parallel-agents` | 서로 상관없는 일 여러 개를 보조 AI들에게 동시에 맡겨요. | obra/superpowers `22f0b46` | MIT |
| `test-driven-development` | 기능을 만들기 전에 확인용 테스트부터 써서 실수를 줄여요. | obra/superpowers `22f0b46` | MIT |
| `systematic-debugging` | 오류가 나면 짐작으로 고치지 않고 원인부터 찾아 고쳐요. | obra/superpowers `22f0b46` | MIT |
| `verification-before-completion` | 다 됐다고 말하기 전에 실제로 돌려 보고 증거를 확인해요. | obra/superpowers `22f0b46` | MIT |
| `requesting-code-review` | 큰 작업을 마치면 검토용 AI에게 코드를 점검받아요. | obra/superpowers `22f0b46` | MIT |
| `receiving-code-review` | 받은 검토 의견을 그대로 따르지 않고 맞는지 따져 본 뒤 반영해요. | obra/superpowers `22f0b46` | MIT |
| `using-git-worktrees` | 새 작업을 기존 파일과 섞이지 않는 별도 작업 공간에서 시작해요. (필요: Git) | obra/superpowers `22f0b46` | MIT |
| `finishing-a-development-branch` | 작업이 끝나면 합치기, 정리 같은 마무리 방법을 골라 진행해요. (필요: Git) | obra/superpowers `22f0b46` | MIT |
| `writing-skills` | 새 스킬을 만들고 실제로 잘 작동하는지 시험하는 방법을 안내해요. | obra/superpowers `22f0b46` | MIT |
| `tdd` | 테스트를 먼저 쓰고 통과시키는 순서(빨강, 초록, 정리)로 기능을 만들어요. | mattpocock/skills `5863806` | MIT |
| `codebase-design` | 코드를 깊고 단순한 덩어리(모듈)로 설계할 때 쓰는 공통 용어집이에요. TDD와 구조 개선 스킬이 함께 써요. | mattpocock/skills `5863806` | MIT |
| `improve-codebase-architecture` | 코드에서 구조를 손볼 곳을 찾아 그림 보고서로 보여 주고, 고른 것을 함께 따져 봐요. | mattpocock/skills `5863806` | MIT |
| `domain-modeling` | 프로젝트 용어집(GLOSSARY.md)과 결정 기록(ADR)을 만들고 다듬어요. | mattpocock/skills `5863806` | MIT |
| `grill-with-docs` | 계획을 캐묻는 동시에 용어집과 결정 기록을 문서로 남겨요. | mattpocock/skills `5863806` | MIT |
| `karpathy-guidelines` | 과하게 만들지 않기, 필요한 곳만 고치기, 가정 밝히기 등 AI 코딩 실수를 줄이는 원칙 한 장이에요. | multica-ai/andrej-karpathy-skills `2c60614` | MIT (스킬 파일 표기) |

### AI팀

| 스킬 | 하는 일 | 출처와 커밋 | 라이선스 |
|---|---|---|---|
| `ai-team` | 계약서, 견적서, 보고서, 회의록 같은 업무 문서를 탐색, 기획, 작성, 검수, 독립 검증 AI가 나눠 맡아 완성해요. (필요: Word, Excel 결과물은 Windows와 Microsoft Office가 있을 때. 없으면 md, html, csv로 만들어요) | 강사 자작 | 발표자 자작 (일반용 사본) |

## 설치 위치

- 스킬: `%USERPROFILE%\.claude\skills`
- 이름이 겹친 기존 스킬: `%USERPROFILE%\.claude\skills-backup`
- 설치 기록: `%TEMP%\claude-starter-날짜.log`
