
CREATE DATABASE IF NOT EXISTS pezzo_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE pezzo_db;

CREATE TABLE IF NOT EXISTS cliente (
  id_cliente INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(60) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pizza (
  id_pizza INT AUTO_INCREMENT PRIMARY KEY,
  sabor VARCHAR(60) NOT NULL UNIQUE,
  preco_base DECIMAL(10,2) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS tamanho (
  id_tamanho INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(40) NOT NULL UNIQUE,
  fator_preco DECIMAL(4,2) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pedido (
  id_pedido INT AUTO_INCREMENT PRIMARY KEY,
  id_cliente INT NOT NULL,
  data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  forma_recebimento VARCHAR(30) NOT NULL,
  endereco_entrega VARCHAR(255) NULL,
  forma_pagamento VARCHAR(30) NOT NULL,
  troco_para VARCHAR(40) NULL,
  observacao_geral VARCHAR(1000) NULL,
  valor_total DECIMAL(10,2) NOT NULL DEFAULT 0,
  FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS item_pedido (
  id_item INT AUTO_INCREMENT PRIMARY KEY,
  id_pedido INT NOT NULL,
  id_pizza INT NOT NULL,
  id_tamanho INT NOT NULL,
  quantidade INT NOT NULL,
  preco_unitario DECIMAL(10,2) NOT NULL,
  ingredientes_removidos VARCHAR(500) NULL,
  observacao VARCHAR(255) NULL,
  FOREIGN KEY (id_pedido)  REFERENCES pedido(id_pedido),
  FOREIGN KEY (id_pizza)   REFERENCES pizza(id_pizza),
  FOREIGN KEY (id_tamanho) REFERENCES tamanho(id_tamanho)
) ENGINE=InnoDB;

-- Preço por sabor e tamanho (conforme o cardápio)
CREATE TABLE IF NOT EXISTS preco_pizza (
  id_pizza INT NOT NULL,
  id_tamanho INT NOT NULL,
  preco DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (id_pizza, id_tamanho),
  FOREIGN KEY (id_pizza)   REFERENCES pizza(id_pizza),
  FOREIGN KEY (id_tamanho) REFERENCES tamanho(id_tamanho)
) ENGINE=InnoDB;

-- Tamanhos (fator_preco não é mais usado no cálculo)
INSERT INTO tamanho (nome, fator_preco) VALUES
 ('Brotinho (4 pedaços)', 0.60),
 ('Grande', 1.00)
ON DUPLICATE KEY UPDATE fator_preco = VALUES(fator_preco);

-- Sabores (preco_base = preço do tamanho Grande)
INSERT INTO pizza (sabor, preco_base) VALUES
 ('Mussarela', 45.00),
 ('Calabresa', 45.00),
 ('Frango com Catupiry', 65.00),
 ('Marguerita', 60.00),
 ('Napolitana', 60.00),
 ('Portuguesa', 60.00),
 ('Baiana', 60.00),
 ('Palmito', 60.00),
 ('Italiana', 60.00),
 ('2 Queijos', 60.00),
 ('3 Queijos', 65.00),
 ('4 Queijos', 70.00),
 ('Atum', 65.00),
 ('Atum com Catupiry', 70.00),
 ('Atum com Mussarela', 70.00),
 ('Milho', 55.00),
 ('Brócolis', 60.00),
 ('Argentina', 55.00),
 ('Bauru', 60.00),
 ('Toscana', 65.00),
 ('Calabresa com Queijo', 60.00),
 ('Minestrona', 60.00),
 ('Lombinho', 70.00),
 ('Pepperoni', 75.00),
 ('Casela', 70.00),
 ('Siciliana', 60.00),
 ('Paranaense', 60.00),
 ('Tropical', 65.00),
 ('Bacon', 60.00),
 ('Escarola', 60.00)
ON DUPLICATE KEY UPDATE preco_base = VALUES(preco_base);

-- Preços (pode rodar de novo sempre que mudar algum valor)
INSERT INTO preco_pizza (id_pizza, id_tamanho, preco) VALUES
  ((SELECT id_pizza FROM pizza WHERE sabor='Mussarela'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 28.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Mussarela'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 45.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Calabresa'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 28.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Calabresa'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 45.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Frango com Catupiry'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 32.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Frango com Catupiry'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 65.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Marguerita'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 30.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Marguerita'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Napolitana'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 30.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Napolitana'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Portuguesa'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 30.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Portuguesa'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Baiana'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 28.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Baiana'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Palmito'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 30.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Palmito'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Italiana'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 30.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Italiana'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='2 Queijos'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 30.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='2 Queijos'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='3 Queijos'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 32.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='3 Queijos'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 65.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='4 Queijos'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 34.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='4 Queijos'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 70.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Atum'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 32.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Atum'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 65.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Atum com Catupiry'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 34.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Atum com Catupiry'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 70.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Atum com Mussarela'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 34.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Atum com Mussarela'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 70.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Milho'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 28.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Milho'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 55.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Brócolis'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 32.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Brócolis'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Argentina'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 28.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Argentina'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 55.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Bauru'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 30.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Bauru'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Toscana'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 32.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Toscana'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 65.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Calabresa com Queijo'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 30.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Calabresa com Queijo'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Minestrona'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 30.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Minestrona'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Lombinho'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 35.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Lombinho'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 70.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Pepperoni'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 37.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Pepperoni'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 75.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Casela'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 35.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Casela'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 70.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Siciliana'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 30.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Siciliana'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Paranaense'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 30.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Paranaense'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Tropical'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 32.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Tropical'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 65.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Bacon'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 30.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Bacon'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Escarola'), (SELECT id_tamanho FROM tamanho WHERE nome='Brotinho (4 pedaços)'), 30.00),
  ((SELECT id_pizza FROM pizza WHERE sabor='Escarola'), (SELECT id_tamanho FROM tamanho WHERE nome='Grande'), 60.00)
ON DUPLICATE KEY UPDATE preco = VALUES(preco);
