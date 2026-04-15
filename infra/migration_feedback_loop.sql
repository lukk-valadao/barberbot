-- WhataBotz: Migration — Feedback Loop de Linguagem
-- Executar: docker exec whatabotz_db psql -U whatabotz -d whatabotz_data -f /migration_feedback_loop.sql

-- =============================================
-- TABELA: fallback_logs
-- Armazena cada mensagem que causou fallback
-- =============================================
CREATE TABLE IF NOT EXISTS fallback_logs (
    id            SERIAL PRIMARY KEY,
    phone_id      VARCHAR(50),
    nome          VARCHAR(100),
    message       TEXT NOT NULL,
    intent_guess  VARCHAR(50),             -- intent que quase bateu (ou null)
    context       JSONB NOT NULL DEFAULT '{
        "etapa": null,
        "fluxo_atual": null,
        "ultima_intencao": null,
        "historico_resumido": []
    }'::jsonb,
    nivel         INT DEFAULT 1,           -- 1=primeiro fallback, 2=segundo
    resolved      BOOLEAN DEFAULT false,
    created_at    TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_fallback_resolved
    ON fallback_logs(resolved, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_fallback_intent
    ON fallback_logs(intent_guess);

CREATE INDEX IF NOT EXISTS idx_fallback_phone
    ON fallback_logs(phone_id);

-- =============================================
-- TABELA: ai_suggestions
-- Sugestões geradas pela IA a partir dos fallbacks
-- =============================================
CREATE TABLE IF NOT EXISTS ai_suggestions (
    id              SERIAL PRIMARY KEY,
    fallback_ids    INT[] NOT NULL,         -- IDs agrupados que geraram esta sugestão
    suggestion_type VARCHAR(30) NOT NULL,   -- 'intent' | 'keyword' | 'context' | 'flow'
    target_intent   VARCHAR(50),            -- intent alvo (ex: 'mostrar_valores')
    suggestion      TEXT NOT NULL,          -- descrição legível para o operador
    payload         JSONB,                  -- dados prontos para aplicar
    confidence      FLOAT DEFAULT 0.0,      -- score 0.0 → 1.0 retornado pela IA
    approved        BOOLEAN DEFAULT false,
    applied         BOOLEAN DEFAULT false,
    created_at      TIMESTAMP DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_suggestions_pending
    ON ai_suggestions(approved, applied, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_suggestions_intent
    ON ai_suggestions(target_intent);

-- =============================================
-- POLÍTICA DE RETENÇÃO (cleanup manual ou job)
-- resolved=true → delete após 30 dias
-- ai_suggestions → nunca deletar
-- =============================================
-- Função auxiliar para cleanup (pode ser chamada via API)
CREATE OR REPLACE FUNCTION cleanup_resolved_fallbacks() RETURNS INTEGER AS $$
DECLARE
    deleted_count INTEGER;
BEGIN
    DELETE FROM fallback_logs
    WHERE resolved = true
      AND created_at < NOW() - INTERVAL '30 days';
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    RETURN deleted_count;
END;
$$ LANGUAGE plpgsql;
