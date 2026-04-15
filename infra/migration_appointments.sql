-- WhataBotz: Migration - Agenda / Appointments
-- Objetivo: criar a base transacional de agendamentos para o template de barbearia
--
-- Execucao sugerida:
-- docker compose exec db psql -U "$DB_USER" -d "$DB_NAME" -f /docker-entrypoint-initdb.d/migration_appointments.sql

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- =============================================
-- TABELA: professionals
-- Cadastro de barbeiros/profissionais operacionais
-- =============================================
CREATE TABLE IF NOT EXISTS professionals (
    id            VARCHAR(50) PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    role          VARCHAR(50) DEFAULT 'barbeiro',
    specialties   JSONB NOT NULL DEFAULT '[]'::jsonb,
    active        BOOLEAN DEFAULT true,
    metadata      JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_professionals_active
    ON professionals(active);

-- =============================================
-- TABELA: appointments
-- Registro oficial dos agendamentos
-- =============================================
CREATE TABLE IF NOT EXISTS appointments (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone_id          VARCHAR(50) NOT NULL,
    customer_name     VARCHAR(100),
    customer_phone    VARCHAR(20),
    customer_email    VARCHAR(100),
    service_id        VARCHAR(50) NOT NULL,
    service_name      VARCHAR(100) NOT NULL,
    professional_id   VARCHAR(50) REFERENCES professionals(id) ON DELETE SET NULL,
    professional_name VARCHAR(100),
    appointment_date  DATE NOT NULL,
    appointment_time  TIME NOT NULL,
    end_time          TIME NOT NULL,
    duration_min      INT NOT NULL CHECK (duration_min > 0),
    status            VARCHAR(20) NOT NULL DEFAULT 'scheduled'
                      CHECK (status IN ('scheduled', 'confirmed', 'cancelled', 'completed', 'no_show')),
    source            VARCHAR(30) NOT NULL DEFAULT 'whatsapp',
    notes             JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_appointments_phone
    ON appointments(phone_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_appointments_date_time
    ON appointments(appointment_date, appointment_time);

CREATE INDEX IF NOT EXISTS idx_appointments_professional
    ON appointments(professional_id, appointment_date, appointment_time);

CREATE INDEX IF NOT EXISTS idx_appointments_status
    ON appointments(status, appointment_date);

-- Evita duplicidade operacional no mesmo slot para o mesmo profissional
CREATE UNIQUE INDEX IF NOT EXISTS uq_appointments_active_slot
    ON appointments(professional_id, appointment_date, appointment_time)
    WHERE professional_id IS NOT NULL
      AND status IN ('scheduled', 'confirmed');

-- =============================================
-- TABELA: blocked_slots
-- Bloqueios manuais ou operacionais de agenda
-- =============================================
CREATE TABLE IF NOT EXISTS blocked_slots (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    professional_id  VARCHAR(50) REFERENCES professionals(id) ON DELETE CASCADE,
    appointment_date DATE NOT NULL,
    start_time       TIME NOT NULL,
    end_time         TIME NOT NULL,
    reason           VARCHAR(100),
    active           BOOLEAN DEFAULT true,
    metadata         JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CHECK (end_time > start_time)
);

CREATE INDEX IF NOT EXISTS idx_blocked_slots_lookup
    ON blocked_slots(professional_id, appointment_date, start_time, end_time);

CREATE INDEX IF NOT EXISTS idx_blocked_slots_active
    ON blocked_slots(active, appointment_date);

-- =============================================
-- TRIGGER: updated_at automatico
-- =============================================
CREATE OR REPLACE FUNCTION set_updated_at() RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_professionals_updated_at ON professionals;
CREATE TRIGGER trg_professionals_updated_at
BEFORE UPDATE ON professionals
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS trg_appointments_updated_at ON appointments;
CREATE TRIGGER trg_appointments_updated_at
BEFORE UPDATE ON appointments
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS trg_blocked_slots_updated_at ON blocked_slots;
CREATE TRIGGER trg_blocked_slots_updated_at
BEFORE UPDATE ON blocked_slots
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- =============================================
-- SEED INICIAL: profissionais padrao para template barbearia
-- =============================================
INSERT INTO professionals (id, name, role, specialties, active, metadata) VALUES
('joao', 'João', 'barbeiro', '["degrade", "social", "barba"]'::jsonb, true, '{"template": "barbearia"}'::jsonb),
('marcos', 'Marcos', 'barbeiro', '["navalhado", "combo", "sobrancelha"]'::jsonb, true, '{"template": "barbearia"}'::jsonb)
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    role = EXCLUDED.role,
    specialties = EXCLUDED.specialties,
    active = EXCLUDED.active,
    metadata = EXCLUDED.metadata;
