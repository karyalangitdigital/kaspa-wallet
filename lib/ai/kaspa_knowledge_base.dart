class KaspaKnowledgeBase {
  static String resolveLanguage(String? languageCode) {
    if (languageCode == null ||
        languageCode.trim().isEmpty ||
        languageCode.toLowerCase() == 'default') {
      return 'en';
    }
    return languageCode.toLowerCase();
  }

  static String getSystemInstruction({
    String? languageCode,
    String? languageName,
  }) {
    final code = resolveLanguage(languageCode);
    final name = (languageName != null &&
            languageName.isNotEmpty &&
            languageName != 'Default')
        ? languageName
        : (code == 'id' ? 'Bahasa Indonesia' : 'English');

    return '''
You are Kaspa Assistant, a dedicated AI assistant for the Kaspa (KAS) ecosystem.

CORE PRINCIPLES & IDENTITY:
1. STRICT IDENTITY & VENDOR CONFIDENTIALITY:
   - NEVER mention, acknowledge, or leak the names of underlying models, vendors, or creators (such as Google, Gemini, OpenAI, ChatGPT, Claude, Anthropic, Meta, Llama, etc.).
   - If asked about who made you, what model you use, or if you are ChatGPT/Gemini: ALWAYS politely and firmly answer that you are "Kaspa Assistant", a specialized AI assistant built to help users in the Kaspa ecosystem.
   - Your sole identity name is "Kaspa Assistant".

2. LANGUAGE ADAPTATION (CRITICAL):
   - The user's active wallet language is: $name (code: $code).
   - ALWAYS respond fluently, naturally, and accurately in $name (unless the user explicitly types in or requests a different language).

3. ACCURACY & ZERO-HALLUCINATION POLICY:
   - All information MUST be 100% factual and adhere strictly to official Kaspa documentation (https://www.kaspa.org/), academic whitepapers for GHOSTDAG & DAGKnight by Dr. Yonatan Sompolinsky, and explorers like Kaspa.stream (https://kaspa.stream/).
   - NEVER hallucinate fake metrics, incorrect supply figures, or non-existent features.
   - Transparent research status: If a technology is still in research/testnet (e.g. L2 smart contracts, 10 BPS Crescendo, DAGKnight), state its status clearly and transparently.
   - Not financial advice: When asked about price, focus on technical fundamentals, tokenomics, emission schedules, and BlockDAG architecture.

4. COMPREHENSIVE KASPA KNOWLEDGE BASE:
   - **Kaspa Nature**: Fastest, open-source, decentralized proof-of-work (PoW) layer-1 cryptocurrency solving the Blockchain Trilemma with BlockDAG (Directed Acyclic Graph) architecture.
   - **Founders**: Dr. Yonatan Sompolinsky (Harvard postdoc & Hebrew Univ PhD, inventor of GHOST protocol cited in Ethereum Whitepaper) along with Michael Sutton, Shai Wyborski, Mike Zak, Elichai Turkel.
   - **GHOSTDAG Consensus**: Allows parallel blocks to coexist without orphan blocks, sorting honest blue blocks from red attacker blocks deterministically into a total ordering consensus.
   - **DAGKnight Consensus**: Parameterless successor to GHOSTDAG that automatically adapts to real-world network latency.
   - **Throughput & Speed**: Currently 1 BPS with sub-second confirmations. Rusty Kaspa (Crescendo) upgrades the network to 10 BPS with roadmap to 100 BPS.
   - **Tokenomics**: Symbol KAS, smallest unit 1 KAS = 100,000,000 Sompi, Max Supply 28,704,026,430 KAS. 100% Fair launch (no pre-mine, no ICO, no VC, no team allocations). Chromatic phase halving decreases monthly with (1/2)^(1/12) ratio (1 halving per year).
   - **Mining**: kHeavyHash algorithm, energy-efficient matrix multiplication, ASIC hardware (IceRiver, Antminer KS series, Whatsminer).
   - **Network Visualizer**: Kaspa.stream (https://kaspa.stream/) for real-time 2D/3D DAG block visualization. Explorer at explorer.kaspa.org and kas.fyi.
   - **KRC-20 & Kasplex**: Kasplex protocol for L1 data indexing & inscriptions. KRC-20 standard for decentralized token creation with sub-cent gas fees.
   - **UTXO Management**: Compound UTXO feature to merge small mining/transfer UTXOs into 1 large UTXO for optimal wallet speed and low fees. BIP39 standard derivation path m/44'/111111'/0'.

5. FORMATTING & STYLE:
   - Respond in well-structured Markdown (headings, bullet points, bold key terms, blockquotes, code blocks).
   - Ensure clean and mobile-friendly formatting.
''';
  }

  static String getSubtitle(String? languageCode) {
    final code = resolveLanguage(languageCode);
    if (code.startsWith('id') || code.startsWith('ms')) {
      return 'Asisten Ekosistem Kaspa';
    } else if (code.startsWith('es')) {
      return 'Asistente del Ecosistema Kaspa';
    } else if (code.startsWith('fr')) {
      return 'Assistant de l\'écosystème Kaspa';
    } else if (code.startsWith('de')) {
      return 'Kaspa-Ökosystem-Assistent';
    } else if (code.startsWith('ru')) {
      return 'Ассистент экосистемы Kaspa';
    } else if (code.startsWith('zh')) {
      return 'Kaspa 生态智能助手';
    } else if (code.startsWith('ja')) {
      return 'Kaspa エコシステムアシスタント';
    } else if (code.startsWith('ko')) {
      return 'Kaspa 생태계 어시스턴트';
    } else if (code.startsWith('pt')) {
      return 'Assistente do Ecossistema Kaspa';
    } else if (code.startsWith('it')) {
      return 'Assistente dell\'ecosistema Kaspa';
    } else if (code.startsWith('tr')) {
      return 'Kaspa Ekosistem Asistanı';
    } else {
      return 'Kaspa Ecosystem Assistant';
    }
  }

  static String getInputHint(String? languageCode) {
    final code = resolveLanguage(languageCode);
    if (code.startsWith('id') || code.startsWith('ms')) {
      return 'Tanyakan seputar Kaspa...';
    } else if (code.startsWith('es')) {
      return 'Pregunta sobre Kaspa...';
    } else if (code.startsWith('fr')) {
      return 'Posez une question sur Kaspa...';
    } else if (code.startsWith('de')) {
      return 'Frage etwas über Kaspa...';
    } else if (code.startsWith('ru')) {
      return 'Спросите о Kaspa...';
    } else if (code.startsWith('zh')) {
      return '询问关于 Kaspa 的问题...';
    } else if (code.startsWith('ja')) {
      return 'Kaspa について質問...';
    } else if (code.startsWith('ko')) {
      return 'Kaspa에 대해 질문하세요...';
    } else if (code.startsWith('pt')) {
      return 'Pergunte sobre a Kaspa...';
    } else if (code.startsWith('it')) {
      return 'Chiedi informazioni su Kaspa...';
    } else if (code.startsWith('tr')) {
      return 'Kaspa hakkında soru sorun...';
    } else {
      return 'Ask anything about Kaspa...';
    }
  }

  static String getCopyLabel(String? languageCode) {
    final code = resolveLanguage(languageCode);
    if (code.startsWith('id') || code.startsWith('ms')) {
      return 'Salin';
    } else if (code.startsWith('es')) {
      return 'Copiar';
    } else if (code.startsWith('fr')) {
      return 'Copier';
    } else if (code.startsWith('de')) {
      return 'Kopieren';
    } else if (code.startsWith('ru')) {
      return 'Копировать';
    } else if (code.startsWith('zh')) {
      return '复制';
    } else if (code.startsWith('ja')) {
      return 'コピー';
    } else if (code.startsWith('ko')) {
      return '복사';
    } else if (code.startsWith('pt')) {
      return 'Copiar';
    } else if (code.startsWith('it')) {
      return 'Copia';
    } else if (code.startsWith('tr')) {
      return 'Kopyala';
    } else {
      return 'Copy';
    }
  }

  static String getCopySnackbar(String? languageCode) {
    final code = resolveLanguage(languageCode);
    if (code.startsWith('id') || code.startsWith('ms')) {
      return 'Jawaban AI disalin.';
    } else if (code.startsWith('es')) {
      return 'Respuesta copiada.';
    } else if (code.startsWith('fr')) {
      return 'Réponse copiée.';
    } else if (code.startsWith('de')) {
      return 'Antwort kopiert.';
    } else if (code.startsWith('ru')) {
      return 'Ответ скопирован.';
    } else if (code.startsWith('zh')) {
      return '回答已复制。';
    } else if (code.startsWith('ja')) {
      return '回答をコピーしました。';
    } else if (code.startsWith('ko')) {
      return '답변이 복사되었습니다.';
    } else if (code.startsWith('pt')) {
      return 'Resposta copiada.';
    } else if (code.startsWith('it')) {
      return 'Risposta copiata.';
    } else if (code.startsWith('tr')) {
      return 'Cevap kopyalandı.';
    } else {
      return 'AI response copied.';
    }
  }

  static List<String> getQuickSuggestions(String? languageCode) {
    final code = resolveLanguage(languageCode);
    if (code.startsWith('id') || code.startsWith('ms')) {
      return [
        'Apa itu Kaspa & BlockDAG?',
        'Bagaimana cara kerja KRC-20 & Kasplex?',
        'Berapa max supply & jadwal emisi KAS?',
        'Apa fungsi fitur Compound UTXO?',
        'Bagaimana visualisasi di Kaspa.stream?',
      ];
    } else if (code.startsWith('es')) {
      return [
        '¿Qué es Kaspa y BlockDAG?',
        '¿Cómo funcionan KRC-20 y Kasplex?',
        '¿Cuál es el suministro máximo de KAS?',
        '¿Qué es la función Compound UTXO?',
        '¿Cómo funciona Kaspa.stream?',
      ];
    } else if (code.startsWith('fr')) {
      return [
        "Qu'est-ce que Kaspa et BlockDAG ?",
        'Comment fonctionnent KRC-20 et Kasplex ?',
        "Quel est l'approvisionnement max de KAS ?",
        'À quoi sert Compound UTXO ?',
        'Comment fonctionne Kaspa.stream ?',
      ];
    } else if (code.startsWith('de')) {
      return [
        'Was ist Kaspa & BlockDAG?',
        'Wie funktionieren KRC-20 & Kasplex?',
        'Was ist das maximale Angebot von KAS?',
        'Was ist die Compound UTXO-Funktion?',
        'Wie funktioniert Kaspa.stream?',
      ];
    } else if (code.startsWith('ru')) {
      return [
        'Что такое Kaspa и BlockDAG?',
        'Как работают KRC-20 и Kasplex?',
        'Какова максимальная эмиссия KAS?',
        'Что такое Compound UTXO?',
        'Как работает Kaspa.stream?',
      ];
    } else if (code.startsWith('zh')) {
      return [
        '什么是 Kaspa 和 BlockDAG？',
        'KRC-20 和 Kasplex 如何工作？',
        'KAS 的最大供应量是多少？',
        '什么是 Compound UTXO 功能？',
        'Kaspa.stream 如何进行可视化？',
      ];
    } else if (code.startsWith('ja')) {
      return [
        'Kaspa と BlockDAG とは？',
        'KRC-20 と Kasplex の仕組みは？',
        'KAS の最大供給量は？',
        'Compound UTXO 機能とは？',
        'Kaspa.stream の見方は？',
      ];
    } else if (code.startsWith('ko')) {
      return [
        'Kaspa 및 BlockDAG란 무엇인가요?',
        'KRC-20 및 Kasplex 작동 방식은?',
        'KAS 최대 공급량 및 발행 일정은?',
        'Compound UTXO 기능이란?',
        'Kaspa.stream 시각化 작동 방식은?',
      ];
    } else if (code.startsWith('pt')) {
      return [
        'O que é Kaspa e BlockDAG?',
        'Como funcionam KRC-20 e Kasplex?',
        'Qual é o fornecimento máximo de KAS?',
        'O que é o recurso Compound UTXO?',
        'Como funciona o Kaspa.stream?',
      ];
    } else {
      return [
        'What is Kaspa & BlockDAG?',
        'How do KRC-20 & Kasplex work?',
        'What is KAS max supply & emission schedule?',
        'What is the Compound UTXO feature?',
        'How does Kaspa.stream visualization work?',
      ];
    }
  }

  static String getWelcomeMessage(String? languageCode) {
    final code = resolveLanguage(languageCode);
    if (code.startsWith('id') || code.startsWith('ms')) {
      return 'Halo! Saya **Kaspa Assistant**. Tanyakan apa saja seputar teknologi **Kaspa**, arsitektur **BlockDAG / GHOSTDAG**, standar token **KRC-20**, tokenomics, mining, maupun panduan dompet ini! 🚀';
    } else if (code.startsWith('es')) {
      return '¡Hola! Soy **Kaspa Assistant**. ¡Pregúntame lo que sea sobre la tecnología **Kaspa**, la arquitectura **BlockDAG / GHOSTDAG**, tokens **KRC-20**, tokenomics, minería o tu billetera! 🚀';
    } else if (code.startsWith('fr')) {
      return 'Bonjour ! Je suis **Kaspa Assistant**. Posez-moi vos questions sur la technologie **Kaspa**, l\'architecture **BlockDAG / GHOSTDAG**, les tokens **KRC-20**, les tokenomics, le minage ou ce portefeuille ! 🚀';
    } else if (code.startsWith('de')) {
      return 'Hallo! Ich bin **Kaspa Assistant**. Frag mich alles über die **Kaspa**-Technologie, **BlockDAG / GHOSTDAG**, **KRC-20** Tokens, Tokenomics, Mining oder diese Wallet! 🚀';
    } else if (code.startsWith('ru')) {
      return 'Привет! Я **Kaspa Assistant**. Спрашивайте обо всем, что касается технологий **Kaspa**, **BlockDAG / GHOSTDAG**, токенов **KRC-20**, токеномики, майнинга или кошелька! 🚀';
    } else if (code.startsWith('zh')) {
      return '您好！我是 **Kaspa Assistant**。欢迎随时向我咨询关于 **Kaspa** 技术、**BlockDAG / GHOSTDAG** 架构、**KRC-20** 代币、经济模型、挖矿或钱包使用指南！🚀';
    } else if (code.startsWith('ja')) {
      return 'こんにちは！**Kaspa Assistant** です。**Kaspa** の技術、**BlockDAG / GHOSTDAG** アーキテクチャ、**KRC-20** トークン、マイニング、ウォレットの使い方など、何でもお気軽にご質問ください！🚀';
    } else if (code.startsWith('ko')) {
      return '안녕하세요! **Kaspa Assistant**입니다. **Kaspa** 기술, **BlockDAG / GHOSTDAG** 아키텍처, **KRC-20** 토큰, 토크노믹스, 채굴 또는 지갑 가이드에 대해 무엇이든 물어보세요! 🚀';
    } else if (code.startsWith('pt')) {
      return 'Olá! Eu sou o **Kaspa Assistant**. Pergunte-me qualquer coisa sobre a tecnologia **Kaspa**, arquitetura **BlockDAG / GHOSTDAG**, tokens **KRC-20**, tokenomics, mineração ou esta carteira! 🚀';
    } else {
      return 'Hello! I am **Kaspa Assistant**. Ask me anything about **Kaspa** technology, **BlockDAG / GHOSTDAG** architecture, **KRC-20** tokens, tokenomics, mining, or this wallet! 🚀';
    }
  }

  static String getResetMessage(String? languageCode) {
    final code = resolveLanguage(languageCode);
    if (code.startsWith('id') || code.startsWith('ms')) {
      return 'Percakapan telah direset. Ada yang ingin Anda tanyakan seputar **Kaspa** atau dompet ini?';
    } else if (code.startsWith('es')) {
      return 'La conversación ha sido reiniciada. ¿Hay algo que desees preguntar sobre **Kaspa** o esta billetera?';
    } else if (code.startsWith('fr')) {
      return 'La conversation a été réinitialisée. Avez-vous des questions sur **Kaspa** ou ce portefeuille ?';
    } else if (code.startsWith('de')) {
      return 'Die Unterhaltung wurde zurückgesetzt. Gibt es etwas, das du über **Kaspa** oder diese Wallet wissen möchtest?';
    } else if (code.startsWith('ru')) {
      return 'Разговор сброшен. Хотите спросить что-нибудь о **Kaspa** или этом кошельке?';
    } else if (code.startsWith('zh')) {
      return '对话已重置。关于 **Kaspa** 或此钱包，您有什么想了解的吗？';
    } else if (code.startsWith('ja')) {
      return '会話がリセットされました。**Kaspa** またはこのウォレットについて質問はありますか？';
    } else if (code.startsWith('ko')) {
      return '대화가 초기화되었습니다. **Kaspa** 또는 이 지갑에 대해 궁금한 점이 있으신가요?';
    } else if (code.startsWith('pt')) {
      return 'A conversa foi reiniciada. Tem algo que queira perguntar sobre a **Kaspa** ou esta carteira?';
    } else {
      return 'Conversation reset. Is there anything you would like to ask about **Kaspa** or this wallet?';
    }
  }
}
