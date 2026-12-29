# GPT 이미지 단계 (design-styles 부록)

스타일을 정한 뒤 무드보드, 배경 사진, 일러스트가 필요하면 이 순서를 따른다. 글자, 숫자, 로고는 이미지에 넣지 않고 HTML로 얹는다.

## 언제 쓰나
- 스타일 후보를 사람에게 보여 줄 때: 후보마다 무드보드 1장
- 홈페이지 히어로, 섹션 배경, 보고서 표지와 본문 그림, 아이콘 세트
- 쓰지 않는 곳: 표, 차트, 스펙, 로고, 실제 제품 사진의 대체

## 프롬프트 조립
영어로, `[형식] + [주제] + [스타일 블록] + [공통 금지]`.

형식
- 무드보드: `A square 1:1 design moodboard photographed from directly above on a plain table.`
- 히어로: `A wide landscape 3:2 image (1536x1024) for a website hero background.`
- 문서: `A portrait 2:3 image (1024x1536) for a printed report cover or body illustration.`

스타일 블록(ACCENT 자리만 브랜드 색으로 바꿔 쓴다). 아래는 업무물 기본 5종이고, **22종 전체 블록과 주제 예시는 이 폴더 `prompt_blocks.md`** 에 있다. 기본 금지 목록과 부딪히는 스타일(Claymorphism의 입체 질감, Cybercore, Y2K, Synthwave, Cyberpunk의 네온, 광택)에는 공통 금지 대신 글자 금지 + 스타일별 금지를 쓴다.
- Swiss: `Style: Swiss Design. Color palette: white and off-white #F4F3EF, pure black #111111, exactly one accent {ACCENT, 기본 signal red #E30613}. Texture and light: crisp matte paper, sharp edges, flat even daylight. Composition: strict orthogonal grid, strong left alignment, large geometric blocks, thick black rules, generous empty areas. Avoid: decoration, rounded soft shapes, second accent color, drop shadows.`
- Bento: `Style: Bento Grid. Color palette: light warm gray #ECEBE7 base, matte black and white tiles, one tile in {ACCENT, 기본 warm yellow #F2C230}. Texture and light: soft studio light, matte surfaces, subtle realistic shadows. Composition: tightly packed rounded-rectangle tiles of different sizes with equal gaps, one idea per tile, 6 to 9 tiles. Avoid: clutter, overlapping tiles, glassy shine, rainbow colors.`
- Editorial: `Style: Editorial Design (magazine). Color palette: natural documentary colors, warm off-white paper #F6F2EA, deep black, {ACCENT, 기본 vermilion #D9481C} only as a small marker. Texture and light: 35mm film look, fine grain, natural window or dawn light. Composition: one strong subject, decisive crop, large calm negative space for a headline. Avoid: stock-photo smiles, posed handshakes, HDR, faces looking into the camera.`
- Minimal: `Style: Minimalism. Color palette: white, very light gray #F5F5F5, soft graphite, a single small {ACCENT, 기본 muted terracotta #B5523B} detail. Texture and light: soft diffused light, gentle long shadows, matte materials. Composition: one small subject, at least 70 percent empty space. Avoid: extra props, patterns, busy backgrounds.`
- Glass(화면 전용): `Style: Glassmorphism. Color palette: deep charcoal #14161A to black, {ACCENT, 기본 warm amber #FFB547} light glows, cool white highlights. Texture and light: frosted translucent glass panels with thin bright edges, night bokeh. Composition: layered depth, large calm dark areas for interface cards. Avoid: purple or electric-blue palette, neon tubes, readable screens.`

공통 금지(항상 끝에)
```text
Strictly no text, no letters, no numbers, no words, no logos, no brand marks, no watermarks, no signage with writing, no UI with readable labels. Avoid AI-cliche visuals: no purple-blue neon gradients, no glowing circuit-board patterns, no floating holograms, no lens flares, no sparkles, no glossy 3D isometric icons, no robots, no lightning-bolt symbols, no plastic-looking surfaces, no distorted hands or extra fingers.
```

주제에는 피사체, 배경, 빛, **글을 얹을 빈 영역 위치**(예: `Keep the left 40 percent as plain wall for headline text.`)를 꼭 적는다.

## 생성
- ChatGPT(이미지 만들기)나 쓰는 이미지 도구에 위 영어 프롬프트를 그대로 붙여 넣는다. 참조 사진이 있으면 함께 올린다.
- 한 장씩 순서대로 만든다.
- 마음에 안 들면 같은 대화에서 고치지 말고 프롬프트를 고쳐 새로 요청(수정은 1회까지).
- 제품이 나와야 하면 실제 사진을 참조로 올리고 보존할 것과 바꿀 것을 나눠 적는다.

## 받은 뒤 확인
- 100% 확대: 글자, 숫자, 로고 흔적, 손가락, 휜 직선, 이상한 반복 무늬
- 빈 영역이 실제로 비었는지, 팔레트 밖 색이 섞였는지
- 쓴 프롬프트를 결과 파일 옆에 남긴다(같은 톤 재생성용)
