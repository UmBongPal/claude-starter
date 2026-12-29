---
name: eli5
description: Explain a topic like I'm a 5 year old. Use when the user types /eli5 <topic> or asks for a dead-simple picture explainer of how something works (e.g. "초등학생도 알게 설명해줘", "그림으로 쉽게 설명해줘").
---

<!-- 원본: anthropics/claude-plugins-community 의 eli5 (만든 사람 Thariq Shihipar, plugin.json 표기 MIT) 커밋 06ec7b6
     스타터 팩 사본에서 바꾼 점: 설명(description)에 한국어 부르는 말 2개, 맨 아래 한국어 안내 1줄 -->

# eli5

Explain like I'm someone who knows nothing about this topic, using a HTML artifact with big pictures and few words.

Topic: $ARGUMENTS

사용자가 한국어로 물었으면 설명 페이지도 한국어로 쓴다.
