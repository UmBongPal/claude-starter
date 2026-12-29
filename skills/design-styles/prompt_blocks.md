# 스타일별 GPT 이미지 프롬프트 템플릿 (22종)

프롬프트는 영어로 씁니다. 한 장 = `[형식] + [주제] + [스타일 블록] + [금지]` 순서로 이어 붙입니다. 스타일 블록과 금지는 고정하고, **주제(SUBJECT)와 포인트 색(ACCENT)만** 바꿉니다. 같은 내용이 `tools/build_prompts.py`에 코드로 들어 있고, 예시 이미지 66장이 모두 이 문장으로 만들어졌습니다.

## 형식(FMT)

| 용도 | 문장 | 실제 크기 |
|---|---|---|
| 무드보드(기본 5종) | `A square 1:1 design moodboard photographed from directly above on a plain table.` | 1254×1254 |
| 무드보드(나머지 17종) | `A square 1:1 image (1024x1024) design moodboard collage for this style.` | 1254×1254(1024를 적어도 이 크기로 나옴) |
| 홈페이지 히어로 | `A wide landscape 3:2 image (1536x1024) for a website hero background.` | 1536×1024 |
| 문서 표지, 본문 | `A portrait 2:3 image (1024x1536) for a printed report cover or body illustration.` | 1024×1536 |

가로형(3:2)과 세로형(2:3)은 적은 크기 그대로 나오고, 정사각형은 크기를 적어도 1254×1254로 나옵니다. 「탁자 위에서 찍은 무드보드」 문장은 사진 계열 스타일에 맞고, 픽셀 아트나 네온처럼 화면 계열은 17종용 콜라주 문장이 낫습니다.

## 금지 문장

기본(대부분의 스타일): 글자 금지 + AI 상투 표현 금지

```text
Strictly no text, no letters, no numbers, no words, no logos, no brand marks, no watermarks, no signage with writing, no UI with readable labels. Avoid AI-cliche visuals: no purple-blue neon gradients, no glowing circuit-board patterns, no floating holograms, no lens flares, no sparkles, no glossy 3D isometric icons, no robots, no lightning-bolt symbols, no plastic-looking surfaces, no distorted hands or extra fingers.
```

기본 금지 목록과 부딪히는 스타일(Claymorphism의 입체 질감, Cybercore, Y2K, Synthwave, Cyberpunk의 네온, 광택, 반짝이)는 글자 금지만 공통으로 두고, 스타일별 금지를 그 뒤에 붙입니다.

```text
Strictly no text, no letters, no numbers, no words, no logos, no brand marks, no watermarks, no signage with writing, no UI with readable labels; any sign, screen or paper shows only abstract shapes. No distorted hands or extra fingers.
```

## 스타일 블록

`{ACCENT}`의 기본값은 스타일 고유 색입니다. 브랜드 색을 쓰려면 이 자리만 `brand color #XXXXXX`처럼 바꿉니다.

### Swiss Design (International Typographic Style)  (`swiss`)

- ACCENT 기본값: `signal red #E30613`
- 금지: 기본 + 스타일별
```text
Style: Swiss Design (International Typographic Style). Color palette: white and off-white #F4F3EF background, pure black #111111, and exactly one accent: {ACCENT}. Texture and light: crisp matte paper, sharp edges, flat even daylight, no gradients. Composition: strict orthogonal grid, strong left alignment, large geometric blocks, thick black rules, asymmetric balance with generous empty areas. Avoid: no decoration, no rounded soft shapes, no second accent color, no drop shadows.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/swiss_moodboard.jpg`): Contents: a 12-column grid sheet, large black circles and bars, thin black rules, one red square, four paint swatches (white, warm gray, black, red), two cropped black-and-white photos of concrete architecture, gray placeholder bars in place of any typography.
- **홈페이지 히어로** (`examples/gpt_images/swiss_hero.jpg`): Subject: a black-and-white high-contrast photograph of a modern concrete building facade seen frontally, strong horizontal and vertical lines, with one red vertical element (a painted steel column). Keep the left 40 percent as plain light concrete wall for headline text.
- **문서 표지, 본문** (`examples/gpt_images/swiss_doc.jpg`): Subject: an abstract printed poster composition of black circles, black bars and one red square aligned to a strict grid on white paper, in the spirit of 1960s Swiss posters. Keep the top 45 percent empty white for the report title.

### Bento Grid  (`bento`)

- ACCENT 기본값: `warm yellow #F2C230`
- 금지: 기본 + 스타일별
```text
Style: Bento Grid. Color palette: light warm gray #ECEBE7 base, matte black #161616 tiles, white tiles, one tile in {ACCENT}. Texture and light: soft studio light, matte surfaces, subtle realistic shadows, clean product-photo feel. Composition: tightly packed rounded-rectangle tiles of different sizes on a grid with equal gaps, one idea per tile, 6 to 9 tiles. Avoid: no clutter inside tiles, no overlapping tiles, no glassy shine, no rainbow colors.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/bento_moodboard.jpg`): Contents: 8 rounded tiles arranged as a bento grid: a ceramic cup, a matte black tile, a yellow tile, a tile with a simple abstract line chart without numbers, a tile with a folded linen cloth, a light gray tile with a small round button, a tile of brushed aluminum, a tile of soft concrete texture.
- **홈페이지 히어로** (`examples/gpt_images/bento_hero.jpg`): Subject: a studio still life of rounded rectangular blocks of different sizes packed into a bento grid on a light gray surface, some blocks matte black, one block yellow, a few small everyday objects (a pen, a small plant, a ceramic cup) resting on top of blocks, seen from a 30-degree high angle. Leave the left third of the frame calm and empty.
- **문서 표지, 본문** (`examples/gpt_images/bento_doc.jpg`): Subject: a set of six simple flat line icons, each centered in its own rounded light-gray tile, arranged 2 by 3: a leaf, a cloud, a shield, a gauge, a document, a globe. Black 2px lines, only one tile filled yellow. Pure flat vector illustration, no shading.

### Editorial Design (magazine)  (`editorial`)

- ACCENT 기본값: `vermilion #D9481C`
- 금지: 기본 + 스타일별
```text
Style: Editorial Design (magazine). Color palette: natural documentary colors, warm off-white paper #F6F2EA, deep black, {ACCENT} only as a small marker accent. Texture and light: 35mm film photograph look, fine grain, natural window or dawn light, uncoated paper. Composition: magazine-like framing, one strong subject, decisive crop, large calm negative space reserved for a headline. Avoid: no stock-photo smiles, no posed handshakes, no over-saturated HDR, no faces looking into the camera.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/editorial_moodboard.jpg`): Contents: open magazine spreads with large photographs and blurred gray placeholder columns instead of text, a documentary photo of a city street at dawn, a photo of hands holding a cup, paper texture samples, a red-orange marker pen, a pencil, a steel ruler.
- **홈페이지 히어로** (`examples/gpt_images/editorial_hero.jpg`): Subject: a documentary photograph of a quiet city crosswalk at dawn, one person seen from behind walking away, long soft shadows, light mist in the background. Large empty sky in the upper left for a headline.
- **문서 표지, 본문** (`examples/gpt_images/editorial_doc.jpg`): Subject: a close-up documentary photograph of a craftsperson's hands working on a small wooden object at a workbench, warm natural side light, shallow depth of field, dark neutral background. Subject in the lower half, upper half calm and dark for a title.

### Minimalism  (`minimal`)

- ACCENT 기본값: `muted terracotta #B5523B`
- 금지: 기본 + 스타일별
```text
Style: Minimalism. Color palette: white #FFFFFF, very light gray #F5F5F5, soft graphite #222222, a single small {ACCENT} detail. Texture and light: soft diffused light, gentle long shadows, matte materials. Composition: one small subject, at least 70 percent empty space, calm horizon line, centered or rule-of-thirds. Avoid: no extra props, no patterns, no busy backgrounds, no strong contrast lighting.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/minimal_moodboard.jpg`): Contents: a white ceramic tile, a light gray fabric swatch, a matte white stone, a single dried grass stem, one small terracotta round disc, a sheet of plain white paper, arranged with wide spacing.
- **홈페이지 히어로** (`examples/gpt_images/minimal_hero.jpg`): Subject: a single small terracotta ceramic vase standing on a pale warm-gray floor against a white wall, soft long shadow from window light. The vase sits in the lower right third, everything else empty.
- **문서 표지, 본문** (`examples/gpt_images/minimal_doc.jpg`): Subject: one thin terracotta line drawing a gentle arc across plain off-white paper with subtle fiber texture, an almost empty page. The line sits in the lower third.

### Glassmorphism (screen only, not for print)  (`glass`)

- ACCENT 기본값: `warm amber #FFB547`
- 금지: 기본 + 스타일별
```text
Style: Glassmorphism (screen only, not for print). Color palette: deep charcoal #14161A to black background, {ACCENT} light glows, cool white highlights. Texture and light: frosted translucent glass panels with thin bright edges, soft blur behind glass, night bokeh. Composition: layered depth, large calm dark areas where interface cards will be overlaid later, light sources off-center. Avoid: no purple or electric-blue palette, no neon tubes, no cyberpunk city signs, no readable screens.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/glass_moodboard.jpg`): Contents: frosted glass squares and rounded panels of different sizes leaning on a dark stone surface, warm amber light behind them, blurred night city lights, a dark brushed metal sample, a soft white light strip.
- **홈페이지 히어로** (`examples/gpt_images/glass_hero.jpg`): Subject: an out-of-focus night city scene seen through a large window, warm amber and soft white bokeh lights, gentle reflections on a polished dark floor, foreground with two blank frosted glass panels floating at different depths. Keep the center-left area dark and calm for text.
- **문서 표지, 본문** (`examples/gpt_images/glass_doc.jpg`): Subject: an abstract screen background of overlapping frosted glass rounded rectangles over a dark charcoal gradient with one warm amber glow from the lower right. For a dashboard or presentation section divider, not for print.

### Claymorphism  (`clay`)

- ACCENT 기본값: `soft coral #FF8A7A`
- 금지: 글자 금지 + 스타일별
```text
Style: Claymorphism. Color palette: pastel pink #FFD6E8, mint #C9F2E3, periwinkle #D6E4FF on lavender-white #F4F1FA, one {ACCENT} object. Texture and light: soft matte modeling clay, puffy inflated rounded forms, gentle inner shading, soft studio light. Composition: a few chunky rounded objects with generous pastel space, playful but tidy. Avoid: no hard edges, no dark colors, no photorealistic textures, no glossy reflections. Avoid: no purple-blue neon gradients, no glowing circuit boards, no holograms, no robots, no lightning-bolt symbols.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/clay_moodboard.jpg`): Contents: pastel clay swatches, a puffy clay cloud, a soft rounded button, a chunky clay cup, a rounded speech-bubble shape without text, color chips.
- **홈페이지 히어로** (`examples/gpt_images/clay_hero.jpg`): Subject: a cheerful pastel clay scene of a small rounded house, a puffy cloud and a round tree on a soft hill. Keep the left 40 percent empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/clay_doc.jpg`): Subject: three stacked puffy clay shapes (a rounded square, a pill, a ball) on a pastel floor. Keep the top 45 percent empty and calm for headline text.

### Neumorphism (soft UI)  (`neumorph`)

- ACCENT 기본값: `soft teal #3FB6A8`
- 금지: 기본 + 스타일별
```text
Style: Neumorphism (soft UI). Color palette: single tone light gray-blue #E6EBF0 for background and objects, tiny {ACCENT} indicator light. Texture and light: soft extruded and inset shapes with paired light and dark shadows, matte, very soft light. Composition: a few knobs, switches and rounded buttons arranged on a panel of the same color, lots of space. Avoid: no strong contrast, no extra colors, no text labels.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/neumorph_moodboard.jpg`): Contents: soft gray-blue panels with extruded round buttons, an inset slider, a toggle switch, a dial knob, all the same color as the background.
- **홈페이지 히어로** (`examples/gpt_images/neumorph_hero.jpg`): Subject: a soft UI control panel of the same gray-blue as the background with two dials and a toggle on the right side. Keep the left 45 percent empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/neumorph_doc.jpg`): Subject: one large extruded round dial and two small inset buttons in the lower half, all background-colored. Keep the top 45 percent empty and calm for headline text.

### Y2K aesthetic  (`y2k`)

- ACCENT 기본값: `hot pink #FF5EC4`
- 금지: 글자 금지 + 스타일별
```text
Style: Y2K aesthetic. Color palette: {ACCENT}, cyan #3DF5FF, lilac #C9C9FF, liquid chrome silver. Texture and light: glossy liquid chrome blobs, translucent bubbles, holographic sheen, tiny four-point star sparkles. Composition: floating chrome and bubble shapes, playful, centered, pastel gradient background. Avoid: no dark gloomy tones, no realistic people. Avoid: no glowing circuit boards, no robots, no lightning-bolt symbols.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/y2k_moodboard.jpg`): Contents: liquid chrome blobs, translucent pink and cyan bubbles, holographic foil swatch, star sparkles, a flip phone shape, color chips.
- **홈페이지 히어로** (`examples/gpt_images/y2k_hero.jpg`): Subject: floating liquid chrome blobs and translucent bubbles over a pink-to-cyan gradient, a few tiny star sparkles. Keep the left 40 percent empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/y2k_doc.jpg`): Subject: a cluster of glossy chrome and bubble shapes with holographic sheen in the lower half on a lilac gradient. Keep the top 45 percent empty and calm for headline text.

### Ethereal  (`ethereal`)

- ACCENT 기본값: `pale peach #FFE1CC`
- 금지: 기본 + 스타일별
```text
Style: Ethereal. Color palette: lavender mist #F8E8FF, pale sky #E0F4FF, {ACCENT}, pearl white. Texture and light: soft light bloom, mist, translucent flowing fabric, gentle glow, very soft focus. Composition: airy and weightless, subject small, lots of luminous empty space. Avoid: no dark tones, no sharp edges, no fantasy creatures, no faces.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/ethereal_moodboard.jpg`): Contents: sheer chiffon fabric, a pearl, a soft feather, misty landscape photo, pale flowers, glowing gradient chips.
- **홈페이지 히어로** (`examples/gpt_images/ethereal_hero.jpg`): Subject: sheer translucent fabric drifting in soft morning light over a pale misty field, small in the right third. Keep the left 50 percent empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/ethereal_doc.jpg`): Subject: a single pale flower in soft glowing mist near the bottom. Keep the top 55 percent empty and calm for headline text.

### Cybercore (early-internet hacker aesthetic)  (`cybercore`)

- ACCENT 기본값: `hot magenta #FF00A8`
- 금지: 글자 금지 + 스타일별
```text
Style: Cybercore (early-internet hacker aesthetic). Color palette: pure black #000000, terminal green #00FF66, cyan #00E5FF, small {ACCENT} glitches. Texture and light: CRT scanlines, pixel noise, chromatic glitch offsets, monitor glow, wireframe lines. Composition: dense grid of wireframe shapes and old computer hardware, centered tunnel or grid perspective. Avoid: no readable code or characters, use only abstract blocky marks, no faces. Avoid: no robots, no lightning-bolt symbols, no hooded hacker figure.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/cybercore_moodboard.jpg`): Contents: an old CRT monitor showing a green wireframe grid, a mechanical keyboard, a floppy disk, glitch strips, scanline texture swatches, a cyan wireframe globe.
- **홈페이지 히어로** (`examples/gpt_images/cybercore_hero.jpg`): Subject: a green wireframe tunnel grid receding into black, faint scanlines, a few magenta glitch bars. Keep the left 40 percent empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/cybercore_doc.jpg`): Subject: a wireframe globe and grid lines glowing green on black with CRT scanlines. Keep the top 45 percent empty and calm for headline text.

### Synthwave (80s retro-futurism)  (`synthwave`)

- ACCENT 기본값: `hot pink #FF2E97`
- 금지: 글자 금지 + 스타일별
```text
Style: Synthwave (80s retro-futurism). Color palette: deep purple #2B0B3F sky, {ACCENT}, cyan #00F0FF, sunset amber #FFB800. Texture and light: neon glow lines, striped retro sun, perspective grid floor, slight film haze. Composition: horizon in the lower third, big striped sun, wide calm sky for headline. Avoid: no cars with logos, no readable signs, no people. Avoid: no glowing circuit boards, no robots, no lightning-bolt symbols.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/synthwave_moodboard.jpg`): Contents: a striped retro sun, a neon perspective grid, palm tree silhouettes, a cassette tape without labels, sunset gradient chips.
- **홈페이지 히어로** (`examples/gpt_images/synthwave_hero.jpg`): Subject: a striped retro sun setting behind neon wireframe mountains over a glowing pink grid floor. Keep the left upper sky empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/synthwave_doc.jpg`): Subject: a neon grid floor running to the horizon with a big striped sun and two palm silhouettes. Keep the top 40 percent sky empty and calm for headline text.

### Cyberpunk  (`cyberpunk`)

- ACCENT 기본값: `electric yellow #FCEE0A`
- 금지: 글자 금지 + 스타일별
```text
Style: Cyberpunk. Color palette: night ink #0D0221, {ACCENT}, cyan #00F0FF, signal red #FF003C. Texture and light: rain-wet streets, neon reflections, haze, angular HUD-like light shapes. Composition: night city corridor in deep perspective, a calm dark area for headline. Avoid: no readable neon signs, all signs are abstract light shapes, no weapons, no faces. Avoid: no robots, no lightning-bolt symbols, no holograms of people.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/cyberpunk_moodboard.jpg`): Contents: wet neon-lit street photo, abstract angular HUD light shapes, yellow and cyan light strips, rain on glass, a dark metal sample.
- **홈페이지 히어로** (`examples/gpt_images/cyberpunk_hero.jpg`): Subject: a rainy night alley in deep perspective with abstract yellow, cyan and red neon light shapes on the right side and wet reflections. Keep the left 40 percent dark empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/cyberpunk_doc.jpg`): Subject: a tall narrow night city canyon seen from below with abstract neon light shapes and rain. Keep the top 40 percent as dark sky empty and calm for headline text.

### Pixel Art (8-bit)  (`pixel`)

- ACCENT 기본값: `game red #E43B44`
- 금지: 기본 + 스타일별
```text
Style: Pixel Art (8-bit). Color palette: limited 16-color retro palette, dark navy #262B44 background, {ACCENT}, warm yellow, grass green. Texture and light: crisp square pixels, no anti-aliasing, no blur, flat shading with dithering. Composition: side-view retro game scene or tidy sprite sheet, readable silhouettes, clear empty sky area. Avoid: no smooth gradients, no photorealism, no 3D rendering.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/pixel_moodboard.jpg`): Contents: a sheet of pixel art sprites: a heart, a coin, a tree, a house, a cloud, a small character seen from the side, a 16-color palette strip.
- **홈페이지 히어로** (`examples/gpt_images/pixel_hero.jpg`): Subject: an 8-bit side-scrolling landscape at dusk with pixel hills, a small house and trees on the right, pixel clouds. Keep the left 40 percent sky empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/pixel_doc.jpg`): Subject: a pixel art scene of a small tower on a hill with a winding path, seen from the side. Keep the top 45 percent sky empty and calm for headline text.

### Neo-Brutalism  (`neobrutal`)

- ACCENT 기본값: `bright yellow #FFE600`
- 금지: 기본 + 스타일별
```text
Style: Neo-Brutalism. Color palette: {ACCENT}, coral #FF6B6B, blue #4D96FF, white, thick pure black outlines. Texture and light: flat colors, 3px black outlines, hard offset solid black shadows, no gradients. Composition: chunky geometric shapes stacked asymmetrically, bold and blunt, big flat areas. Avoid: no soft shadows, no gradients, no realistic textures, no thin lines.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/neobrutal_moodboard.jpg`): Contents: flat paper cutout shapes with thick black outlines and hard black offset shadows: a yellow star, a coral circle, a blue rectangle, a black arrow, color chips.
- **홈페이지 히어로** (`examples/gpt_images/neobrutal_hero.jpg`): Subject: chunky flat geometric blocks (yellow square, coral circle, blue triangle) with thick black outlines and hard offset shadows stacked on the right side. Keep the left 45 percent empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/neobrutal_doc.jpg`): Subject: a bold flat illustration of a coral circle overlapping a blue square and a yellow star, thick black outlines, hard black shadows. Keep the top 45 percent empty and calm for headline text.

### Maximalism  (`maximal`)

- ACCENT 기본값: `violet #8338EC`
- 금지: 기본 + 스타일별
```text
Style: Maximalism. Color palette: hot pink #FF006E, sunflower #FFBE0B, blue #3A86FF, {ACCENT}, emerald, all at once. Texture and light: layered patterns, florals, stripes, checkerboards, bold collage, rich daylight. Composition: dense, joyful, every corner filled but with one clear focal object. Avoid: no muddy colors, no readable posters or labels.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/maximal_moodboard.jpg`): Contents: clashing patterned fabrics, a floral wallpaper swatch, a checkerboard tile, a striped vase, bright paint chips, a fruit bowl, layered without order.
- **홈페이지 히어로** (`examples/gpt_images/maximal_hero.jpg`): Subject: a joyful room corner with patterned wallpaper, striped armchair, plants and colorful objects packed on the right side. Keep the left 35 percent as a single flat pink wall empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/maximal_doc.jpg`): Subject: a dense colorful still life of flowers, fruit and patterned ceramics in the lower half. Keep the top 40 percent as a flat yellow background empty and calm for headline text.

### Scrapbook collage  (`scrapbook`)

- ACCENT 기본값: `masking-tape pink #F7C8C8`
- 금지: 기본 + 스타일별
```text
Style: Scrapbook collage. Color palette: kraft paper #E9DCC3, cream paper, {ACCENT} tape, black ink #2B2B2B, faded photo tones. Texture and light: torn paper edges, masking tape, instant-photo frames, pencil doodles, paper grain, soft daylight. Composition: tilted overlapping collage pieces, handmade feel, some empty paper areas. Avoid: no readable handwriting, no stickers with words, no digital-looking edges.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/scrapbook_moodboard.jpg`): Contents: torn kraft paper, two instant photos of a city street and a coffee cup, masking tape strips, a pressed leaf, pencil doodle arrows, ticket stubs without writing.
- **홈페이지 히어로** (`examples/gpt_images/scrapbook_hero.jpg`): Subject: a scrapbook spread on kraft paper with three tilted instant photos of everyday scenes taped on the right side, small doodles. Keep the left 40 percent empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/scrapbook_doc.jpg`): Subject: a single page of a scrapbook with one taped instant photo of a window with plants and a pressed flower at the bottom. Keep the top 45 percent empty and calm for headline text.

### Conceptual Sketch  (`sketch`)

- ACCENT 기본값: `blue ballpoint #2F6FEB`
- 금지: 기본 + 스타일별
```text
Style: Conceptual Sketch. Color palette: warm paper #FAF8F2, graphite pencil #444444, {ACCENT} pen for arrows and highlights. Texture and light: pencil and ink lines on paper, hand-drawn wireframes, construction lines, light paper grain. Composition: loose concept sketches with arrows and circles, plenty of white paper. Avoid: no readable labels or handwriting, use blank lines instead, no color fills.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/sketch_moodboard.jpg`): Contents: pages of pencil sketches: a chair, a lamp, a phone wireframe, a floor plan, arrows and circles in blue pen, blank lines where labels would be.
- **홈페이지 히어로** (`examples/gpt_images/sketch_hero.jpg`): Subject: a pencil concept sketch of a desk lamp and a chair with blue pen arrows on the right half of warm paper. Keep the left 45 percent empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/sketch_doc.jpg`): Subject: a pencil sketch of a simple building facade with construction lines and blue arrows in the lower half. Keep the top 45 percent empty and calm for headline text.

### Surrealism  (`surreal`)

- ACCENT 기본값: `soft pink #FFC6DD`
- 금지: 기본 + 스타일별
```text
Style: Surrealism. Color palette: sky-blue #9FD3FF to {ACCENT} gradient sky, chalk white, long hard shadows. Texture and light: clean dreamlike rendering, crisp sunlight, smooth surfaces. Composition: one impossible scene with a single hero object, lots of open sky, calm and quiet. Avoid: no creepy elements, no faces, no clutter, no melting clocks or copies of famous paintings.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/surreal_moodboard.jpg`): Contents: small pictures of a door standing alone in the sea, a staircase rising into clouds, a floating stone, a giant moon over dunes, color chips of sky gradients.
- **홈페이지 히어로** (`examples/gpt_images/surreal_hero.jpg`): Subject: a single white staircase rising out of a calm pastel sea into soft clouds, long shadow. Keep the left 45 percent empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/surreal_doc.jpg`): Subject: a large smooth stone floating above a calm desert under a pastel sky, with its shadow on the sand. Keep the top 45 percent empty and calm for headline text.

### Luxury Typography (premium editorial mood)  (`luxury`)

- ACCENT 기본값: `champagne gold #B89B5E`
- 금지: 기본 + 스타일별
```text
Style: Luxury Typography (premium editorial mood). Color palette: deep black #0E0E0E, ivory #F7F3EC, {ACCENT}. Texture and light: black velvet, brushed gold, polished stone, single soft spotlight. Composition: one precious object centered or low, vast dark negative space, dramatic soft shadow. Avoid: no sparkles, no glitter, no bling, no busy props.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/luxury_moodboard.jpg`): Contents: black velvet, a brushed gold bar, an ivory card without writing, a crystal glass, a polished black stone, a gold thread, laid out with wide spacing.
- **홈페이지 히어로** (`examples/gpt_images/luxury_hero.jpg`): Subject: a single gold-rimmed crystal glass on black velvet in a soft spotlight on the right third. Keep the left 55 percent dark empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/luxury_doc.jpg`): Subject: a small polished gold sphere resting on black stone at the bottom, single spotlight. Keep the top 60 percent dark empty and calm for headline text.

### Victorian  (`victorian`)

- ACCENT 기본값: `antique gold #B8964C`
- 금지: 기본 + 스타일별
```text
Style: Victorian. Color palette: burgundy #5C1A1B, forest green #1F3B2D, {ACCENT}, parchment #EFE3C8. Texture and light: fine copperplate engraving lines, damask patterns, ornate carved frames, aged paper. Composition: symmetrical ornate framing with an empty center panel, botanical engravings. Avoid: no readable script or lettering, no skulls, no gothic horror.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/victorian_moodboard.jpg`): Contents: a damask fabric swatch, an ornate gilt frame, a botanical engraving of a fern, a wax seal without letters, burgundy velvet, aged parchment.
- **홈페이지 히어로** (`examples/gpt_images/victorian_hero.jpg`): Subject: an ornate gilt frame on a dark green damask wall with botanical engravings around it on the right side. Keep the left 45 percent as plain dark green wall empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/victorian_doc.jpg`): Subject: a symmetrical ornate engraved border with fern and rose botanical engravings around an empty parchment center panel.

### Bohemian  (`bohemian`)

- ACCENT 기본값: `mustard #D9A441`
- 금지: 기본 + 스타일별
```text
Style: Bohemian. Color palette: terracotta #C8704E, {ACCENT}, olive #6B7A3A, cream #F3EAD8. Texture and light: woven textiles, rattan, macrame, dried pampas grass, warm afternoon sunlight. Composition: cozy layered interior corner or flat lay, natural asymmetry, one calm area. Avoid: no plastic, no neon, no clutter in the reserved empty area.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/bohemian_moodboard.jpg`): Contents: woven kilim fabric, rattan, macrame, dried pampas grass, a terracotta pot, a ceramic bowl, mustard linen.
- **홈페이지 히어로** (`examples/gpt_images/bohemian_hero.jpg`): Subject: a sunlit cozy corner with a rattan chair, woven rug, dried pampas in a terracotta vase on the right side. Keep the left 40 percent as a plain cream wall empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/bohemian_doc.jpg`): Subject: a flat lay of a woven textile, dried flowers and a terracotta bowl in the lower half. Keep the top 45 percent as plain linen empty and calm for headline text.

### Wabi-Sabi  (`wabisabi`)

- ACCENT 기본값: `red seal dot #B22A2A`
- 금지: 기본 + 스타일별
```text
Style: Wabi-Sabi. Color palette: rice paper #EFE9DF, sumi ink #2A2723, earth #9C8B76, one tiny {ACCENT}. Texture and light: rough hand-made ceramic, raw linen, weathered wood, soft overcast light. Composition: asymmetric, quiet, one imperfect object, wide empty space. Avoid: no shiny surfaces, no bright colors, no clutter, no Japanese characters.
```
주제 예시(예시 이미지에 쓴 것)

- **무드보드** (`examples/gpt_images/wabisabi_moodboard.jpg`): Contents: a rough hand-made ceramic bowl, raw linen, weathered wood, a dried branch, rice paper, one small red dot.
- **홈페이지 히어로** (`examples/gpt_images/wabisabi_hero.jpg`): Subject: a single imperfect hand-made ceramic cup on weathered wood in soft overcast light in the right third. Keep the left 55 percent empty and calm for headline text.
- **문서 표지, 본문** (`examples/gpt_images/wabisabi_doc.jpg`): Subject: one dried branch in a rough ceramic vase at the bottom on rice paper. Keep the top 55 percent empty and calm for headline text.

## 주제(SUBJECT) 쓰는 요령

- 피사체 1개 + 배경 + 빛 + **글을 얹을 빈 영역의 위치**를 꼭 적습니다. 예: `Keep the left 40 percent as plain wall for headline text.`
- 무드보드는 `placeholder gray bars in place of any typography`처럼 글자 자리를 회색 막대로 바꾸라고 적습니다.
- 간판, 화면, 종이가 나오는 스타일은 `any sign, screen or paper shows only abstract shapes`를 넣으면 글자가 덜 생깁니다(글자 금지 문장에 들어 있어 Cybercore, Cyberpunk 등 5종에는 자동으로 붙음). 그래도 글자 비슷한 것이 나오면 다시 만듭니다.
- 사람은 뒷모습, 손, 먼 거리로 둡니다. 얼굴 클로즈업은 어색함이 잘 드러납니다.
- 제품을 보여 줘야 하면 실제 제품 사진을 `-i`로 첨부하고 `keep the product exactly as in the reference, change only the background and lighting`처럼 보존할 것과 바꿀 것을 나눕니다.
- 투명 배경이 필요하면 `transparent background PNG`를 먼저 요청하고, 안 되면 `solid #FF00FF background, no shadow`로 받아 크로마키로 땁니다.

## 전체 예시(Swiss 히어로, 실제로 쓴 문장)

```text
A wide landscape 3:2 image (1536x1024) for a website hero background. Subject: a black-and-white high-contrast photograph of a modern concrete building facade seen frontally, strong horizontal and vertical lines, with one red vertical element (a painted steel column). Keep the left 40 percent as plain light concrete wall for headline text. Style: Swiss Design (International Typographic Style). Color palette: white and off-white #F4F3EF background, pure black #111111, and exactly one accent: signal red #E30613. Texture and light: crisp matte paper, sharp edges, flat even daylight, no gradients. Composition: strict orthogonal grid, strong left alignment, large geometric blocks, thick black rules, asymmetric balance with generous empty areas. Avoid: no decoration, no rounded soft shapes, no second accent color, no drop shadows. Strictly no text, no letters, no numbers, no words, no logos, no brand marks, no watermarks, no signage with writing, no UI with readable labels. Avoid AI-cliche visuals: no purple-blue neon gradients, no glowing circuit-board patterns, no floating holograms, no lens flares, no sparkles, no glossy 3D isometric icons, no robots, no lightning-bolt symbols, no plastic-looking surfaces, no distorted hands or extra fingers.
```
