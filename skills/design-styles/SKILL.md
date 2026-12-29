---
name: design-styles
description: 디자인 스타일 22종(Claymorphism, Cybercore, Neo-Brutalism, Scrapbook, Surrealism, Y2K, Pixel Art, Synthwave, Glassmorphism, Neumorphism, Bento Grid, Editorial, Swiss, Minimalism, Maximalism, Luxury Typography, Conceptual Sketch, Ethereal, Bohemian, Victorian, Cyberpunk, Wabi-Sabi)의 색, 글꼴, CSS 레시피, 업무물 적합도와 GPT 이미지(무드보드, 히어로, 표지) 프롬프트. "OO 스타일로", "스위스 스타일", "벤토 그리드", "디자인 스타일 적용", "스타일 골라줘", "무드보드 만들어줘", "GPT로 배경 이미지" 요청이나 문서, PDF, 웹, 대시보드의 시각 스타일을 정할 때 사용.
---

# 디자인 스타일 22종 적용

사용자가 스타일 이름을 말하거나 스타일을 골라 달라고 하면 이 스킬을 쓴다.

1. `styles.md`(이 폴더)에서 해당 스타일 항목을 읽는다. 색, 글꼴, CSS 핵심, 주의를 그대로 따른다.
2. 스타일을 정해 달라는 요청이면 `styles.md` 끝의 「업무물 조합 추천」 표와 적합도(◎ ○ △)로 2~3개 후보를 고르고, 이유를 한 줄씩 붙여 묻는다.
3. 견본 갤러리: 이 폴더의 `gallery-22.html` (사용자에게 보여 줄 때 파일로).
4. 실제 문서에 적용할 때
   - 원본은 남기고 `_v2`, `_swiss` 처럼 시안 파일을 따로 만든다.
   - 사용자의 브랜드 색이 있으면 스타일의 포인트 색 자리에만 넣는다. 스타일 고유 색(스위스 빨강 등)은 브랜드 색이 없을 때 기본값.
   - 인쇄물(PDF)에는 Glassmorphism의 흐림, 애니메이션이 안 나오므로 쓰지 않는다.
   - △ 스타일은 이벤트, 포스터, SNS에만. 공식 문서에 쓰려면 먼저 확인.
5. **GPT 이미지 단계**(무드보드, 히어로 배경, 표지와 본문 그림이 필요할 때): `gpt_images.md`를 읽고 따른다. 22종 전체 프롬프트 블록은 `prompt_blocks.md`.
   - Claude는 구성, 문구, 숫자, HTML 조립을 맡고, GPT는 글자 없는 이미지만 맡는다.
   - 프롬프트는 영어로, 스타일 블록 + 공통 금지 + 빈 영역 위치를 넣는다.
   - 한 장씩 순서대로 만들고, 받은 이미지는 100% 확대로 글자, 로고 흔적을 확인한 뒤 쓴다.
6. 대외 문구 나열은 가운뎃점 대신 쉼표를 쓰고, 최상급 표현은 근거 없이 쓰지 않는다.

출처: talhaxcodes 인스타그램 릴스 「Design Styles You Should Know」(2026-11-06). 목록 외 설명, 색, CSS, 프롬프트는 정리하며 붙인 것이므로 사실 자료가 아니라 제작 가이드로 쓴다.
