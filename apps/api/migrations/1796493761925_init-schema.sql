-- Up Migration
CREATE TYPE transaction_type AS ENUM ('income', 'expense');

CREATE TABLE categories (
  id    SERIAL PRIMARY KEY,
  name  VARCHAR(80) NOT NULL UNIQUE,
  type  transaction_type NOT NULL,
  color VARCHAR(7)
);

CREATE TABLE import_batches (
  id          SERIAL PRIMARY KEY,
  filename    TEXT NOT NULL,
  imported_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  total_rows  INT NOT NULL DEFAULT 0
);

CREATE TABLE transactions (
  id          SERIAL PRIMARY KEY,
  description TEXT NOT NULL,
  amount      NUMERIC(12,2) NOT NULL CHECK (amount > 0),
  type        transaction_type NOT NULL,
  occurred_on DATE NOT NULL,
  category_id INT REFERENCES categories(id) ON DELETE SET NULL,
  batch_id    INT REFERENCES import_batches(id) ON DELETE SET NULL,
  dedup_hash  CHAR(64) UNIQUE,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_tx_date ON transactions (occurred_on);
CREATE INDEX idx_tx_category ON transactions (category_id);

CREATE TABLE goals (
  id           SERIAL PRIMARY KEY,
  name         TEXT NOT NULL,
  category_id  INT REFERENCES categories(id),
  target       NUMERIC(12,2) NOT NULL,
  period_start DATE NOT NULL,
  period_end   DATE NOT NULL
);

-- Down Migration
DROP TABLE goals;
DROP TABLE transactions;
DROP TABLE import_batches;
DROP TABLE categories;
DROP TYPE transaction_type;