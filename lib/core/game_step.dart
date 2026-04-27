enum GameStep {
  // Hakim modu
  setupPlayers,
  modeSelection,
  roleRevealIntro,
  roleRevealPrivate,
  phaseStory,
  discussion,
  writtenInput,
  aiAnalysis,
  finalDecision,
  finalReveal,
  finished,

  // Dedektif RPG modu
  detectiveSetup,      // Konu girişi
  detectiveIntro,      // AI hikayeyi ve karakterleri kurar
  detectiveSkillReveal, // Her oyuncu kendi yeteneğini görür
  detectiveScene,      // AI sahneyi anlatır, karar beklenir
  detectiveDice,       // Zar atma ekranı
  detectiveEnding,     // AI hikayeyi sonlandırır

  // Kadı modu
  kadiSetup,          // Konu girişi
  kadiRoundOne,       // İlk savunma/suçlama turu
  kadiQuestions,      // Kadının yorum ve soruları
  kadiVerdict,        // Komik hüküm
}
