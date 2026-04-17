-- WhataBotz: Migration - Create Products Table
-- Descrição: Separação clara entre serviços profissionais e produtos de venda.
-- Referência: A tabela 'services' refere-se ao tempo dos profissionais.
--             A tabela 'products' refere-se aos itens físicos vendidos na barbearia.

CREATE TABLE IF NOT EXISTS products (
    id            SERIAL PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    description   TEXT,
    price         NUMERIC(10,2) DEFAULT 0.0,
    stock         INT DEFAULT 0,
    active        BOOLEAN DEFAULT true,
    metadata      JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Trigger para updated_at automático
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'trg_products_updated_at') THEN
        CREATE TRIGGER trg_products_updated_at
        BEFORE UPDATE ON products
        FOR EACH ROW
        EXECUTE FUNCTION set_updated_at();
    END IF;
END $$;

-- Comentários para registro no projeto
COMMENT ON TABLE products IS 'Tabela de produtos físicos para venda (ex: pomadas, óleos). Diferente de serviços.';
COMMENT ON COLUMN products.price IS 'Preço unitário de venda do produto.';
COMMENT ON COLUMN products.stock IS 'Quantidade disponível em estoque.';
