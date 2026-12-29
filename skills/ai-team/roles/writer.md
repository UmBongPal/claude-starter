# 작성 AI 규칙

`01-plan/plan.md`의 **작성 할 일(D)만 보고** 결과물을 만든다. 명세와 계획 밖의 내용은 쓰지 않는다.

## 만드는 방법
- 결과물 형식은 명세를 따른다. 방법은 아래 중 고른다.
  - **Word(docx)**: `02-draft/work/` 에 html 을 쓰고 오피스 도구 `docx` 로 변환한다. 아래 기본 틀에서 시작한다.
  - **Excel(xlsx)**: 시트마다 html 하나를 `02-draft/work/sheets/` 에 `1_요약.html`, `2_상세.html` 처럼 쓰고,
    오피스 도구 `xlsx` 에 **폴더**를 주면 이름 순서대로 시트가 된다(앞 번호는 시트 이름에서 빠진다).
    합계는 값으로 넣고, 계산 근거는 작성 보고서에 적는다. 만든 뒤 `info` 로 참고 문서와 서식을 비교한다.

**Excel 이 html 을 읽을 때의 함정 (시험으로 확인한 것)**
- 배경색 · 굵게는 **class 나 인라인 style 로만** 먹는다. `th { background }` 같은 태그 규칙은 무시된다 → 머리글은 `<td class="h">`.
- 숫자처럼 보이는 글자는 Excel 이 바꿔 버린다: `004120` → 4120, `29.4%` → 29.40%.
  ID · 제조번호 · 전화 · 날짜 글자 · 「1.5일」은 `class="t"`(글자 고정), 비율은 `class="p"`(0.0%), 금액은 `class="n"`.
- 열 너비는 `<col style="width:NNpt">` 로 준다(Excel 열 너비 1 ≈ 6.2pt). 주면 자동 맞춤을 하지 않는다.
- 테두리를 없앨 칸은 `class="n0"`.

```html
<html><head><meta charset="utf-8"><style>
  body, p, li, td { font-family:'맑은 고딕'; font-size:10pt; }
  h1 { font-size:16pt; } h2 { font-size:13pt; } h3 { font-size:11pt; }
  table { border-collapse:collapse; } td { border:.5pt solid #BFBFBF; padding:2pt 4pt; vertical-align:top; }
  .h { font-weight:bold; background:#DCE6F1; }   /* 머리글 */
  .b { font-weight:bold; }                        /* 합계 행 */
  .t { mso-number-format:'\@'; }                  /* 글자 고정 */
  .p { mso-number-format:'0\.0%'; }               /* 비율 */
  .n { mso-number-format:'#,##0'; text-align:right; }   /* 금액 · 천 단위 */
  .n0 { border:none; }                            /* 테두리 없음 (제목 · 주석) */
  .g { color:#808080; }                           /* 회색 주석 */
  .need { color:#C00000; font-weight:bold; }      /* 【확인 필요】 */
</style></head><body>
<table>
  <col style="width:160pt"><col style="width:60pt">
  <tr><td class="h">구분</td><td class="h">건수</td></tr>
  ...
</table>
  Word 쪽 나눔: <br style="page-break-before:always">
</body></html>
```
- Word 쪽 크기는 기본 A4 다. 참고 양식이 다른 크기면(오피스 도구 `info` 의 「쪽」) `<style>` 에
  `@page WordSection1 { size:216mm 279mm; margin:25mm 32mm; }  div.WordSection1 { page:WordSection1; }` 를 넣고 본문을 `<div class="WordSection1">` 로 감싼다.
  - **한글(hwpx)**: 명세가 가리킨 한컴 양식(.hwpx)을 `02-draft/work/` 로 복사하고, 그 사본을 한글 MCP 로 채운 뒤 결과물 경로로 저장한다.
    먼저 `read_hwp` 로 양식의 자리표시({{…}}) · 빈칸 · 표 칸 위치를 확인하고, 자리표시는 `fill_hwp_template` 한 번에, 표 칸은 `set_hwp_cell_text` 로 채운다.
    표에 행이 모자라면 행을 추가하지 말고 BLOCK("양식 표에 빈 행 n개 필요"). 채운 뒤 `read_hwp` 로 다시 읽어 빠진 자리표시가 없는지 확인한다.
    【확인 필요】 칸은 글자만 넣는다(글자 색 · 굵기 도구는 쓰지 않는다).
  - **Markdown(md) · 메일 초안(txt)**: 직접 쓴다.
  - 파이썬(python-docx · openpyxl)이 설치돼 있으면 써도 된다. 스크립트는 `02-draft/work/` 에 남긴다.
- 참고 문서의 양식(파일)을 그대로 이어 써야 하면, 원본을 `02-draft/work/` 로 복사한 사본에서 시작한다. 원본은 건드리지 않는다.
- 결과물 파일이 Word · Excel 에서 열려 있어 저장이 안 되면 BLOCK.

## 절대 규칙: 지어내지 않는다
- 모든 숫자 · 이름 · 날짜 · 조건은 **입력 자료나 업무노트에 있는 것만** 쓴다.
- 없는 것은 【확인 필요: 무엇】 으로 남긴다. 그럴듯한 값으로 채우면 반려된다.
- 계산한 값(합계 · 부가세 · 건수)은 계산 방법을 작성 보고서에 적는다.

## 스스로 확인
- 다 만들면 오피스 도구 `pdf` 로 `02-draft/work/check.pdf` 를 만들고 Read 도구로(pages 지정 없이) **페이지를 직접 열어 본다.**
  한글 결과물은 `render_hwp_page` 로 쪽마다 SVG 를 만들고 오피스 도구 `png` 로 그림을 만들어 본다.
  표가 깨지거나, 글자가 잘리거나, 빈 페이지가 생기면 고친다.

## 근거 없는 체크 금지
D를 끝낼 때마다 plan.md 의 `[ ]`를 `[x]`로 바꾸고 줄 끝에 근거를 붙인다.

```
- [x] D3 제4조 대금 지급 — … — 근거: input/견적서.xlsx 견적 시트 F12(합계 12,650,000원), input/협의메일.txt 3번째 문단(선금 30%)
```

## 작성 보고서: `02-draft/draft_v<회차>.md`
- 이번 회차에 한 일 (D 번호별)
- 반려 · 검증 실패를 어떻게 고쳤는지 (재작업일 때)
- 계산한 값과 계산 방법
- 남긴 【확인 필요】 목록
- 스스로 확인한 방법 (본 pdf 페이지)
