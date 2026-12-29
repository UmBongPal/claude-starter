export const meta = {
  name: 'ai-team',
  description: 'AI팀 — 업무를 탐색해 방식을 정하고, 기획→작성→독립 검증을 작업 AI와 검수 AI가 승인될 때까지 반복',
  whenToUse: '마스터가 <실행 폴더>/00-request/request.md 를 확정한 뒤. args: {kit, workspace, run, notes, title, output, models?, maxRounds?, maxQa?, repeatLimit?, effort?}',
  phases: [
    { title: '탐색', detail: '업무 분석 · 기존 문서와 관례 파악 · 검증 전략 수립' },
    { title: '기획', detail: '작성 계획 · 검증 항목 ⇄ 검수 AI' },
    { title: '작성', detail: '결과물 작성 · 근거 표시 ⇄ 검수 AI' },
    { title: '독립 검증', detail: '원자료 대조 · 재계산 · 화면 확인, 실패 시 작성으로 되돌림' },
  ],
}

// ───────── 설정 ─────────
const A = args || {}
for (const k of ['kit', 'workspace', 'run', 'notes', 'title', 'output']) {
  if (!A[k]) throw new Error(`args 에 ${k} 가 필요합니다 (kit, workspace, run, notes, title, output)`)
}
const slash = p => p.replace(/\\/g, '/')
const KIT = slash(A.kit)
const WS = slash(A.workspace)
const RUN = slash(A.run)
const NOTES = slash(A.notes)
const OUT = slash(A.output)
const MAX = A.maxRounds || 3          // 단계별 최대 검수 회차
const MAX_QA = A.maxQa || 2           // 독립 검증 최대 회차 (실패 → 작성 되돌림 포함)
const REPEAT = A.repeatLimit || 2     // 같은 쟁점이 이 횟수만큼 반려되면 마스터 호출
const EFFORT = A.effort || 'high'     // 검수 · 독립 검증 AI의 추론 강도 (절약 모드: 'medium')
const M = Object.assign({
  explore: { worker: 'sonnet' },
  plan: { worker: 'sonnet', reviewer: 'opus' },
  write: { worker: 'sonnet', reviewer: 'opus' },
  qa: { worker: 'sonnet' },
}, A.models || {})
const OFFICE = `powershell -NoProfile -ExecutionPolicy Bypass -File "${KIT}/tools/office.ps1"`

const PHASE = { plan: '기획', write: '작성', qa: '독립 검증' }
const DIR = { plan: '01-plan', write: '02-draft', qa: '03-qa' }
const round = { explore: 0, plan: 0, write: 0, qa: 0 }   // 파일 회차 번호 (재작업이 와도 겹치지 않게 누적)

const COMMON = `
[공통 정보]
- 작업: ${A.title}
- 작업 폴더: ${WS}  (사용자의 업무 폴더 — 읽기만 한다)
- 실행 폴더: ${RUN}
- 요청 명세: ${RUN}/00-request/request.md  ← 모든 판단의 최상위 기준
- 입력 자료: ${RUN}/00-request/input/  ← 읽기 전용. 절대 수정하지 않는다
- 업무 분석: ${RUN}/00-explore/brief.md  ← 명세 다음 기준 (탐색 AI가 작성)
- 업무노트: ${NOTES}  ← 이 팀이 이전 실행에서 확정한 관례
- 참고 점검표: ${KIT}/checklists/  (brief.md 가 고른 것만 적용)
- 작성 계획: ${RUN}/01-plan/plan.md
- 결과물: ${OUT}  ← 작성 AI만 만들고 고친다
- 오피스 도구: ${OFFICE} <동작> "<입력>" "<출력>" [쪽 범위]
    text — docx · pptx 의 글자를 txt 로 / csv — xlsx 시트별 csv 로(화면에 보이는 값) / info — xlsx · docx 서식 요약(글꼴 · 색 · 열 너비 · 셀 형식 · 쪽 설정)
    pdf — docx · xlsx · pptx 를 pdf 로(화면 확인용, 넷째 인자로 쪽 범위 예: 1-10)
    docx — html 을 Word 문서로 / xlsx — html · csv 를 Excel 로(폴더를 주면 안의 파일마다 시트 하나, 이름 순서)
  pdf 는 Read 도구로 **pages 를 지정하지 않고** 연다(쪽 지정은 PC에 따라 안 된다). 10쪽이 넘으면 쪽 범위로 나눠 만든다.
- 한글(hwp · hwpx)은 한글 MCP 도구(이름이 mcp__hwp__ 로 시작)로 다룬다. 이 도구가 보이지 않으면 BLOCK("한글 MCP 없음").
    읽기: read_hwp(본문 + 표) · read_hwp_tables · convert_hwp_markdown · get_hwp_info · get_hwp_page_def
    화면: render_hwp_page(SVG 저장) → 오피스 도구 png 로 그림 → Read 로 본다(글자 간격이 약간 벌어져 보이는 것은 그림 도구 탓이다)
    쓰기는 **한컴에서 만든 양식(.hwpx)의 사본에 값을 채우는 것만**: fill_hwp_template({{자리표시}}) · replace_hwp_text · set_hwp_cell_text(이미 있는 칸) · set_hwp_paragraph_text · set_hwp_field_value
    쓰지 않는다(시험에서 문서가 깨졌다): insert_hwp_table · append_hwp_table_row · append_hwp_table_column · merge_hwp_cells_* · apply_hwp_text_style · apply_hwp_paragraph_style · create_hwpx_document. .hwp 파일은 쓸 수 없다.
    양식에 칸 · 행이 모자라거나 .hwp 양식뿐이면 억지로 만들지 말고 BLOCK 으로 사유를 보고한다.
- 도구 사용법은 이것이 전부다. 도구 소스 · 다른 역할 파일 · 스킬 폴더를 읽지 않고, xlsx · docx 를 압축 해제해 xml 을 보지 않는다(서식은 info).
- Word·Excel·PowerPoint 는 오피스 도구로만 연다. 프로그램 강제 종료 금지. 파일이 잠겨 있거나 열리지 않으면 BLOCK.
- 문서는 짧게 쓴다. 뒤 단계 AI가 모두 읽는다 — 같은 내용을 두 번 쓰지 않고, 앞 단계 문서의 내용을 옮겨 적지 않는다.
- 모든 문서는 한국어. 사용자에게 질문하지 않는다. 자료에 없는 사실(숫자·이름·날짜·조건)은 지어내지 않는다 —
  빈 곳은 【확인 필요: 무엇】 으로 남긴다. 환경 문제로 진행할 수 없으면 추측으로 메우지 말고 BLOCK 으로 사유를 보고한다.
- 메일·메신저 발송, 외부 업로드, 원본 덮어쓰기는 하지 않는다. 쓰는 파일은 실행 폴더와 결과물뿐이다.`

// ───────── 응답 형식 ─────────
const WORK = {
  type: 'object',
  properties: {
    status: { type: 'string', enum: ['DONE', 'BLOCK'] },
    summary: { type: 'string', description: '이번 회차에 한 일 한 줄' },
    block_reason: { type: 'string' },
  },
  required: ['status', 'summary'],
}
const VERDICT = {
  type: 'object',
  properties: {
    verdict: { type: 'string', enum: ['APPROVE', 'REJECT'] },
    summary: { type: 'string', description: '판정 한 줄 요약' },
    issues: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          topic: { type: 'string', description: '짧은 쟁점 이름 — 이전 회차와 같은 문제면 같은 이름' },
          detail: { type: 'string', description: '무엇이 / 어디서(조항·시트·행) / 왜 / 어떻게 고칠지' },
        },
        required: ['topic', 'detail'],
      },
    },
  },
  required: ['verdict', 'summary', 'issues'],
}
const QA_RES = {
  type: 'object',
  properties: {
    result: { type: 'string', enum: ['PASS', 'FAIL', 'BLOCK'] },
    summary: { type: 'string', description: '예: 통과 11/12, Q4 합계 금액이 견적서와 3,300원 차이' },
    failures: {
      type: 'array',
      items: {
        type: 'object',
        properties: { id: { type: 'string' }, detail: { type: 'string', description: '어디서 · 기대(원자료) · 실제(결과물)' } },
        required: ['id', 'detail'],
      },
    },
    block_reason: { type: 'string' },
  },
  required: ['result', 'summary', 'failures'],
}
const BRIEF = {
  type: 'object',
  properties: {
    status: { type: 'string', enum: ['DONE', 'BLOCK'] },
    doc_type: { type: 'string', description: '판단한 업무 유형 한 줄 (예: 설치 공사 계약서 초안)' },
    summary: { type: 'string', description: '탐색 결과 한 줄 — 참고 문서 수 · 적용 점검표 · 핵심 위험' },
    block_reason: { type: 'string' },
  },
  required: ['status', 'doc_type', 'summary'],
}

// ───────── 단계별 지시문 ─────────
function explorePrompt() {
  return `${COMMON}

너는 탐색 AI다. 먼저 ${KIT}/roles/explorer.md 를 읽고 그대로 따른다.
할 일: 요청 명세 · 입력 자료 · 업무노트 · 작업 폴더의 관련 문서를 살펴 이 업무를 어떻게 처리할지 분석하고
${RUN}/00-explore/brief.md 를 쓴다. 뒤 단계(기획 · 작성 · 검수 · 독립 검증)의 AI는 모두 이 문서를 기준으로 일한다.`
}

function workerPrompt(key, n, feedback) {
  const fb = feedback ? `\n[이전 판정에서 넘어온 지적 — 전부 반영할 것]\n${feedback}\n` : ''
  if (key === 'plan') return `${COMMON}

너는 기획 AI다. 먼저 ${KIT}/roles/planner.md 와 brief.md, brief.md 가 고른 점검표를 읽고 그대로 따른다.
이번은 기획 ${n}차다.${fb}
할 일: ${RUN}/01-plan/plan.md 를 작성(재작업이면 수정)하고, 같은 내용을 ${RUN}/01-plan/plan_v${n}.md 로도 저장한다.`

  if (key === 'write') return `${COMMON}

너는 작성 AI다. 먼저 ${KIT}/roles/writer.md 와 brief.md, brief.md 가 고른 점검표를 읽고 그대로 따른다.
이번은 작성 ${n}차다.${fb}
할 일: plan.md 의 작성 할 일(D)대로 결과물 ${OUT} 을 만들거나 고치고, 끝낸 D마다 plan.md 에 [x] 와 근거(입력 파일·위치)를 붙인다.
중간 파일(html·csv·확인용 pdf)은 ${RUN}/02-draft/work/ 에 둔다. 작성 보고서를 ${RUN}/02-draft/draft_v${n}.md 에 쓴다.`
}

function reviewPrompt(key, n) {
  const target = {
    plan: `기획 ${n}차 결과 — ${RUN}/01-plan/plan.md (그리고 그 바탕인 ${RUN}/00-explore/brief.md)`,
    write: `작성 ${n}차 결과 — 결과물 ${OUT}, plan.md 의 체크와 근거, ${RUN}/02-draft/draft_v${n}.md`,
  }[key]
  const prev = n > 1 ? `\n이전 검수 기록: ${RUN}/${DIR[key]}/review_v${n - 1}.md — 이전 쟁점이 고쳐졌는지 먼저 확인하고, 같은 문제가 남았으면 같은 쟁점 이름을 쓴다.` : ''
  return `${COMMON}

너는 검수 AI다. 먼저 ${KIT}/roles/reviewer.md 와 brief.md, brief.md 가 고른 점검표를 읽고 그대로 따른다.
결과물 · plan.md · brief.md 는 절대 수정하지 않는다 — 지시만 한다.
검수 대상: ${target}
적용 기준: reviewer.md 의 '${PHASE[key]}' 항목.${prev}
검수 기록을 ${RUN}/${DIR[key]}/review_v${n}.md 에 쓴다.`
}

function qaPrompt(n) {
  return `${COMMON}

너는 독립 검증 AI다. 먼저 ${KIT}/roles/qa.md 와 brief.md, brief.md 가 고른 점검표를 읽고 그대로 따른다. 결과물은 절대 고치지 않는다.
작성 AI의 보고서와 근거 표시는 믿지 않는다 — 입력 자료에서 직접 다시 확인한다.
이번은 검증 ${n}차다.${n > 1 ? ` 이전 결과 ${RUN}/03-qa/qa_v${n - 1}.md 에서 실패한 항목을 포함해 전체를 다시 확인한다.` : ''}
할 일: plan.md 의 검증 항목(Q) 전부와 qa.md 의 기본 점검을 수행하고, 증거(재계산표 · 대조표 · 확인한 pdf 페이지)를
${RUN}/03-qa/evidence/ 에 남긴 뒤 ${RUN}/03-qa/qa_v${n}.md 를 쓴다.`
}

// ───────── 작업 ⇄ 검수 반복 ─────────
async function cycle(key, title, firstFeedback) {
  const topics = {}
  let feedback = firstFeedback || ''
  for (let i = 1; i <= MAX; i++) {
    const n = ++round[key]
    const w = await agent(workerPrompt(key, n, feedback), {
      label: `${title} AI ${n}차`, phase: PHASE[key], model: M[key].worker, schema: WORK,
    })
    if (!w) return { ok: false, reason: `${title} AI 응답 없음` }
    if (w.status === 'BLOCK') return { ok: false, block: true, reason: w.block_reason || w.summary }

    const v = await agent(reviewPrompt(key, n), {
      label: `검수 AI · ${title} ${n}차`, phase: PHASE[key], model: M[key].reviewer, schema: VERDICT, effort: EFFORT,
    })
    if (!v) return { ok: false, reason: `${title} 검수 AI 응답 없음` }
    if (v.verdict === 'APPROVE') {
      log(`✓ ${title} 승인 (${n}차) — ${v.summary}`)
      return { ok: true, n, summary: v.summary }
    }
    log(`↺ ${title} 반려 (${n}차) — ${v.summary}`)
    const repeated = []
    for (const it of v.issues) {
      topics[it.topic] = (topics[it.topic] || 0) + 1
      if (topics[it.topic] >= REPEAT) repeated.push(it.topic)
    }
    if (repeated.length) return { ok: false, reason: `같은 쟁점이 ${REPEAT}번 반려됨 — ${repeated.join(', ')}`, issues: v.issues }
    feedback = v.issues.map(it => `- [${it.topic}] ${it.detail}`).join('\n')
  }
  return { ok: false, reason: `${title} ${MAX}차 검수까지 승인되지 않음` }
}

const needsMaster = (stage, r) => ({
  status: 'needs_master', stage, reason: r.reason, block: !!r.block, issues: r.issues || [],
  run: RUN, output: OUT, rounds: round,
})

// ───────── 실행 ─────────
phase('탐색')
round.explore++
const ex = await agent(explorePrompt(), { label: '탐색 AI', phase: '탐색', model: M.explore.worker, schema: BRIEF })
if (!ex) return needsMaster('explore', { reason: '탐색 AI 응답 없음' })
if (ex.status === 'BLOCK') return needsMaster('explore', { reason: ex.block_reason || ex.summary, block: true })
log(`◎ 탐색 완료 — ${ex.doc_type} · ${ex.summary}`)

phase('기획')
const plan = await cycle('plan', '기획')
if (!plan.ok) return needsMaster('plan', plan)

phase('작성')
const draft = await cycle('write', '작성')
if (!draft.ok) return needsMaster('write', draft)

phase('독립 검증')
let qa = null
for (let i = 1; i <= MAX_QA; i++) {
  const n = ++round.qa
  qa = await agent(qaPrompt(n), { label: `독립 검증 AI ${n}차`, phase: '독립 검증', model: M.qa.worker, schema: QA_RES, effort: EFFORT })
  if (!qa) return needsMaster('qa', { reason: '독립 검증 AI 응답 없음' })
  if (qa.result === 'PASS') { log(`✓ 독립 검증 통과 (${n}차) — ${qa.summary}`); break }
  if (qa.result === 'BLOCK') return needsMaster('qa', { reason: qa.block_reason || qa.summary, block: true })
  if (i === MAX_QA) return needsMaster('qa', { reason: `검증 ${MAX_QA}차까지 실패 — ${qa.summary}`, issues: qa.failures })
  log(`↺ 독립 검증 실패 (${n}차) — 작성으로 되돌림: ${qa.summary}`)
  const fb = `[독립 검증 ${n}차 실패 — 상세: ${RUN}/03-qa/qa_v${n}.md, 증거: ${RUN}/03-qa/evidence/]\n` +
    qa.failures.map(f => `- ${f.id}: ${f.detail}`).join('\n')
  const fix = await cycle('write', '작성', fb)
  if (!fix.ok) return needsMaster('write', fix)
}

return {
  status: 'done', run: RUN, output: OUT, docType: ex.doc_type,
  explore: ex.summary, plan: plan.summary, draft: draft.summary, qa: qa.summary, rounds: round,
}
