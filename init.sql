CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE unit_type (
  id_unit_type   INT PRIMARY KEY,
  unit_type      VARCHAR(64) NOT NULL
);

CREATE TABLE status_catalog (
  id_status_catalog  INT PRIMARY KEY,
  stsbr_catalog      VARCHAR(64) NOT NULL
);

CREATE TABLE status_order (
  id_status_order  INT PRIMARY KEY,
  stsbr_order      VARCHAR(64) NOT NULL
);

CREATE TABLE type_terminal (
  id_type_terminal  INT PRIMARY KEY,
  type_terminal     VARCHAR(64) NOT NULL
);

CREATE TABLE payment_method (
  id_payment_method  INT PRIMARY KEY,
  paym_method        VARCHAR(64) NOT NULL
);

CREATE TABLE tab_management (
  id_tab_management  INT PRIMARY KEY,
  tab_management     VARCHAR(64) NOT NULL
);

CREATE TABLE profiles (
  id_profile    INT PRIMARY KEY,
  type_profile  VARCHAR(64) NOT NULL
);

CREATE TABLE users (
  id_user     UUID PRIMARY KEY,
  username    VARCHAR(64) NOT NULL UNIQUE,
  email       VARCHAR(64) NOT NULL UNIQUE,
  password    VARCHAR(255) NOT NULL,
  salt        VARCHAR(64)  NOT NULL,
  id_profile  INT NOT NULL REFERENCES profiles(id_profile)
);

CREATE TABLE terminal (
  id_terminal       UUID PRIMARY KEY,
  serial_number     VARCHAR(64) NOT NULL UNIQUE,
  id_type_terminal  INT NOT NULL REFERENCES type_terminal(id_type_terminal)
);

CREATE TABLE user_terminal (
  id_user_terminal  UUID PRIMARY KEY,
  id_user           UUID NOT NULL REFERENCES users(id_user),
  id_terminal       UUID NOT NULL REFERENCES terminal(id_terminal),
  UNIQUE (id_user, id_terminal)
);

CREATE TABLE catalog (
  id_catalog         UUID PRIMARY KEY,
  name               VARCHAR(64) NOT NULL,
  value              NUMERIC(10,2) NOT NULL DEFAULT 0,
  id_status_catalog  INT NOT NULL REFERENCES status_catalog(id_status_catalog),
  description        VARCHAR(255)
);

CREATE TABLE combo (
  id_combo     UUID PRIMARY KEY,
  name         VARCHAR(64) NOT NULL,
  value        NUMERIC(10,2) NOT NULL DEFAULT 0,
  description  VARCHAR(255)
);

CREATE TABLE catalog_combo (
  id_catalog_combo  UUID PRIMARY KEY,
  id_combo          UUID NOT NULL REFERENCES combo(id_combo),
  id_catalog        UUID NOT NULL REFERENCES catalog(id_catalog),
  quantity_catalog  INT  NOT NULL CHECK (quantity_catalog >= 0),
  UNIQUE (id_combo, id_catalog)
);


CREATE TABLE stock_product (
  id_product      UUID PRIMARY KEY,
  name            VARCHAR(80) NOT NULL,
  type            VARCHAR(64),
  quantity_stock  NUMERIC(16,5) NOT NULL DEFAULT 0,
  id_unit_type    INT NOT NULL REFERENCES unit_type(id_unit_type)
);

CREATE TABLE catalog_product (
  id_catalog_product  UUID PRIMARY KEY,
  id_product          UUID NOT NULL REFERENCES stock_product(id_product),
  id_catalog          UUID NOT NULL REFERENCES catalog(id_catalog),
  product_quantity    NUMERIC(16,5) NOT NULL CHECK (product_quantity >= 0),
  id_unit_type        INT NOT NULL REFERENCES unit_type(id_unit_type),
  UNIQUE (id_catalog, id_product)
);

CREATE TABLE distributor (
  id_distributor  UUID PRIMARY KEY,
  doc_number      VARCHAR(64),
  name            VARCHAR(64) NOT NULL
);

CREATE TABLE distributor_contact (
  id_distributor_contact UUID PRIMARY KEY,
  contact_name           VARCHAR(64),
  phone_number           VARCHAR(25),
  email                  VARCHAR(64),
  id_distributor         UUID NOT NULL REFERENCES distributor(id_distributor)
);

CREATE TABLE distributor_address (
  id_distributor_address UUID PRIMARY KEY,
  street                 VARCHAR(80) NOT NULL,
  number                 INT,
  neighborhood_district  VARCHAR(64),
  city                   VARCHAR(64),
  state_province         VARCHAR(64),
  postal_code            VARCHAR(25),
  country                VARCHAR(80),
  complement             VARCHAR(64),
  id_distributor         UUID NOT NULL REFERENCES distributor(id_distributor)
);

CREATE TABLE stock_entries (
  id_stock_order  UUID PRIMARY KEY,
  id_distributor  UUID NOT NULL REFERENCES distributor(id_distributor),
  id_unit_type    INT  NOT NULL REFERENCES unit_type(id_unit_type),
  price           NUMERIC(16,5) NOT NULL CHECK (price >= 0),
  number_order    VARCHAR(64),
  inbound_date    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


CREATE TABLE table_map (
  id_table   UUID PRIMARY KEY,
  reference  VARCHAR(64) NOT NULL UNIQUE
);

CREATE TABLE tab_order (
  id_tab_order  UUID PRIMARY KEY,
  total_value   NUMERIC(10,2) NOT NULL DEFAULT 0
);

CREATE TABLE tab_order_terminal (
  id_tab_order_terminal UUID PRIMARY KEY,
  id_tab_order          UUID NOT NULL REFERENCES tab_order(id_tab_order),
  id_terminal           UUID NOT NULL REFERENCES terminal(id_terminal),
  id_tab_management     INT  NOT NULL REFERENCES tab_management(id_tab_management),
  created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE checkout (
  id_checkout          UUID PRIMARY KEY,
  id_tab_order_terminal UUID NOT NULL REFERENCES tab_order_terminal(id_tab_order_terminal),
  id_payment_method    INT  NOT NULL REFERENCES payment_method(id_payment_method),
  value                NUMERIC(10,2) NOT NULL CHECK (value >= 0)
);

CREATE TABLE withdraw (
  id_withdraw         UUID PRIMARY KEY,
  id_terminal         UUID NOT NULL REFERENCES terminal(id_terminal),
  value               NUMERIC(10,2) NOT NULL CHECK (value >= 0),
  id_withdraw_method  INT NOT NULL REFERENCES payment_method(id_payment_method)
);


CREATE TABLE orders (
  id_order         UUID PRIMARY KEY,
  id_catalog       UUID NOT NULL REFERENCES catalog(id_catalog),
  id_user          UUID NOT NULL REFERENCES users(id_user),
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  id_status_order  INT NOT NULL REFERENCES status_order(id_status_order)
);


CREATE INDEX idx_users_profile            ON users(id_profile);
CREATE INDEX idx_terminal_type            ON terminal(id_type_terminal);
CREATE INDEX idx_user_terminal_user       ON user_terminal(id_user);
CREATE INDEX idx_user_terminal_terminal   ON user_terminal(id_terminal);

CREATE INDEX idx_catalog_status           ON catalog(id_status_catalog);
CREATE INDEX idx_catalogcombo_combo       ON catalog_combo(id_combo);
CREATE INDEX idx_catalogcombo_catalog     ON catalog_combo(id_catalog);

CREATE INDEX idx_catprod_catalog          ON catalog_product(id_catalog);
CREATE INDEX idx_catprod_product          ON catalog_product(id_product);

CREATE INDEX idx_dist_contact_dist        ON distributor_contact(id_distributor);
CREATE INDEX idx_dist_addr_dist           ON distributor_address(id_distributor);

CREATE INDEX idx_stentries_dist           ON stock_entries(id_distributor);
CREATE INDEX idx_stentries_unit           ON stock_entries(id_unit_type);

CREATE INDEX idx_taborderterminal_order   ON tab_order_terminal(id_tab_order);
CREATE INDEX idx_taborderterminal_term    ON tab_order_terminal(id_terminal);
CREATE INDEX idx_taborderterminal_manage  ON tab_order_terminal(id_tab_management);
CREATE INDEX idx_checkout_tabterm         ON checkout(id_tab_order_terminal);

CREATE INDEX idx_withdraw_terminal        ON withdraw(id_terminal);

CREATE INDEX idx_orders_catalog           ON orders(id_catalog);
CREATE INDEX idx_orders_user              ON orders(id_user);
CREATE INDEX idx_orders_status            ON orders(id_status_order);
