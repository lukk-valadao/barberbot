-- WhataBotz: Migration - Auth & Multi-Unit (v1)
-- Objetivo: Criar estrutura para Administradores, Gerentes e Unidades (Empresas)

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. Tabela de Empresas (Unidades)
CREATE TABLE IF NOT EXISTS companies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    active BOOLEAN DEFAULT true,
    metadata JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Tabela de Usuários (Auth)
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id UUID REFERENCES companies(id) ON DELETE CASCADE,
    professional_id VARCHAR(50) REFERENCES professionals(id) ON DELETE SET NULL,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'manager' CHECK (role IN ('admin', 'manager', 'professional')),
    active BOOLEAN DEFAULT true,
    metadata JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Adicionar relacionamento nas tabelas existentes (Future-Proofing)
ALTER TABLE professionals ADD COLUMN IF NOT EXISTS company_id UUID      REFERENCES companies(id) ON DELETE SET NULL;
ALTER TABLE services      ADD COLUMN IF NOT EXISTS company_id UUID      REFERENCES companies(id) ON DELETE SET NULL;
ALTER TABLE appointments  ADD COLUMN IF NOT EXISTS company_id UUID      REFERENCES companies(id) ON DELETE SET NULL;
ALTER TABLE leads         ADD COLUMN IF NOT EXISTS company_id UUID      REFERENCES companies(id) ON DELETE SET NULL;

-- 4. Inicialização: Criar empresa base e vincular dados atuais
DO $$
DECLARE
    default_company_id UUID;
    company_name TEXT;
BEGIN
    -- Tentar pegar o nome atual da empresa nas configurações
    SELECT value->>'nome' INTO company_name FROM settings WHERE category='company' AND key='empresa';
    IF company_name IS NULL THEN
        company_name := 'Minha Barbearia';
    END IF;

    -- Criar a empresa padrão (UPSERT simulado pelo slug)
    INSERT INTO companies (name, slug) 
    VALUES (company_name, 'unidade-principal')
    ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name
    RETURNING id INTO default_company_id;

    -- Vincular dados existentes à empresa padrão
    UPDATE professionals SET company_id = default_company_id WHERE company_id IS NULL;
    UPDATE services      SET company_id = default_company_id WHERE company_id IS NULL;
    UPDATE appointments  SET company_id = default_company_id WHERE company_id IS NULL;
    UPDATE leads         SET company_id = default_company_id WHERE company_id IS NULL;

    RAISE NOTICE 'Empresa padrão criada/atualizada com ID: %', default_company_id;
END $$;
