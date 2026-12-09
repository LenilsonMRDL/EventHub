-- =====================================================
-- Projeto: EventHub
-- Descricao: Plataforma de Gestao de Eventos e Ingressos
-- Banco de dados: MySQL 8.4
-- =====================================================

-- ATENCAO: DROP DATABASE apaga o banco anterior.
-- Utilizado para permitir a execucao completa do projeto
-- em um ambiente de demonstracao limpo.

DROP DATABASE IF EXISTS eventhub;
CREATE DATABASE eventhub;
USE eventhub;

-- =====================================================
-- 1. CRIACAO DAS TABELAS
-- =====================================================

-- Tabela de usuarios
CREATE TABLE usuarios (
    id_usuario INT AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    senha_hash VARCHAR(255) NOT NULL,
    telefone VARCHAR(20),
    tipo_usuario ENUM('cliente', 'organizador', 'admin')
        NOT NULL DEFAULT 'cliente',
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_usuario),
    UNIQUE (email),
    INDEX idx_tipo_usuario (tipo_usuario)
);

-- Tabela de locais
CREATE TABLE locais (
    id_local INT AUTO_INCREMENT,
    nome VARCHAR(120) NOT NULL,
    endereco VARCHAR(200) NOT NULL,
    cidade VARCHAR(100) NOT NULL,
    estado CHAR(2) NOT NULL,
    capacidade INT NOT NULL,
    descricao TEXT,
    PRIMARY KEY (id_local),
    CONSTRAINT chk_capacidade CHECK (capacidade > 0)
);

-- Tabela de eventos
CREATE TABLE eventos (
    id_evento INT AUTO_INCREMENT,
    nome VARCHAR(150) NOT NULL,
    descricao TEXT,
    data_evento DATETIME NOT NULL,
    status ENUM('agendado', 'em_andamento', 'finalizado', 'cancelado')
        NOT NULL DEFAULT 'agendado',
    id_organizador INT NOT NULL,
    id_local INT NOT NULL,
    PRIMARY KEY (id_evento),
    CONSTRAINT fk_eventos_organizadores
        FOREIGN KEY (id_organizador) REFERENCES usuarios(id_usuario),
    CONSTRAINT fk_eventos_locais
        FOREIGN KEY (id_local) REFERENCES locais(id_local),
    INDEX idx_data_evento (data_evento),
    INDEX idx_status_evento (status)
);

-- Tabela de ingressos
CREATE TABLE ingressos (
    id_ingresso INT AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    preco DECIMAL(10,2) NOT NULL,
    quantidade_total INT NOT NULL,
    quantidade_disponivel INT NOT NULL,
    id_evento INT NOT NULL,
    PRIMARY KEY (id_ingresso),
    CONSTRAINT fk_ingressos_eventos
        FOREIGN KEY (id_evento) REFERENCES eventos(id_evento),
    CONSTRAINT chk_preco CHECK (preco >= 0),
    CONSTRAINT chk_quantidade_total CHECK (quantidade_total > 0),
    CONSTRAINT chk_quantidade_disponivel CHECK (
        quantidade_disponivel >= 0
        AND quantidade_disponivel <= quantidade_total
    ),
    INDEX idx_ingressos_evento (id_evento)
);

-- Tabela de compras
CREATE TABLE compras (
    id_compra INT AUTO_INCREMENT,
    data_compra TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('pendente', 'aprovada', 'cancelada')
        NOT NULL DEFAULT 'pendente',
    id_cliente INT NOT NULL,
    PRIMARY KEY (id_compra),
    CONSTRAINT fk_compras_usuarios
        FOREIGN KEY (id_cliente) REFERENCES usuarios(id_usuario),
    INDEX idx_compras_cliente (id_cliente),
    INDEX idx_compras_status (status)
);

-- Tabela associativa entre compras e ingressos
CREATE TABLE itens_compra (
    id_compra INT NOT NULL,
    id_ingresso INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_compra, id_ingresso),
    CONSTRAINT fk_itens_compras
        FOREIGN KEY (id_compra) REFERENCES compras(id_compra),
    CONSTRAINT fk_itens_ingressos
        FOREIGN KEY (id_ingresso) REFERENCES ingressos(id_ingresso),
    CONSTRAINT chk_item_quantidade CHECK (quantidade > 0),
    CONSTRAINT chk_item_preco CHECK (preco_unitario >= 0)
);

-- Tabela de pagamentos
CREATE TABLE pagamentos (
    id_pagamento INT AUTO_INCREMENT,
    id_compra INT NOT NULL,
    metodo ENUM('pix', 'cartao', 'boleto') NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    status ENUM('pendente', 'aprovado', 'recusado', 'estornado')
        NOT NULL DEFAULT 'pendente',
    data_pagamento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_pagamento),
    CONSTRAINT fk_pagamentos_compras
        FOREIGN KEY (id_compra) REFERENCES compras(id_compra),
    CONSTRAINT uq_pagamento_compra UNIQUE (id_compra),
    CONSTRAINT chk_valor_pagamento CHECK (valor >= 0)
);

-- =====================================================
-- 2. INSERCAO DOS DADOS
-- =====================================================

-- Usuarios
INSERT INTO usuarios
(nome, email, senha_hash, telefone, tipo_usuario)
VALUES
('Ana Souza', 'ana@email.com', SHA2('senha_demo_ana', 256), '21999990001', 'cliente'),
('Pedro Lima', 'pedro@email.com', SHA2('senha_demo_pedro', 256), '21999990002', 'organizador'),
('Maria Costa', 'maria@email.com', SHA2('senha_demo_maria', 256), '21999990003', 'cliente'),
('Joao Silva', 'joao@email.com', SHA2('senha_demo_joao', 256), '21999990004', 'organizador'),
('Lucas Alves', 'lucas@email.com', SHA2('senha_demo_lucas', 256), '21999990005', 'admin');

-- Locais
INSERT INTO locais
(nome, endereco, cidade, estado, capacidade, descricao)
VALUES
('Arena Central', 'Rua das Flores, 100', 'Rio de Janeiro', 'RJ', 5000, 'Arena para grandes shows'),
('Espaco Cultural', 'Avenida Brasil, 250', 'Rio de Janeiro', 'RJ', 800, 'Espaco para eventos culturais'),
('Centro de Convencoes', 'Rua Principal, 50', 'Sao Paulo', 'SP', 3000, 'Local para feiras e congressos'),
('Teatro Municipal', 'Praca Central, 10', 'Niteroi', 'RJ', 600, 'Teatro para apresentacoes'),
('Sitio das Palmeiras', 'Estrada Verde, 500', 'Petropolis', 'RJ', 1200, 'Espaco para festivais');

-- Eventos
INSERT INTO eventos
(nome, descricao, data_evento, status, id_organizador, id_local)
VALUES
('Festival de Verao', 'Festival de musica ao vivo', '2027-01-15 18:00:00', 'agendado', 2, 1),
('Feira de Tecnologia', 'Exposicao de inovacoes tecnologicas', '2027-02-10 09:00:00', 'agendado', 4, 3),
('Show Acustico', 'Apresentacao musical intimista', '2027-03-20 20:00:00', 'agendado', 2, 2),
('Peca Teatral', 'Apresentacao de teatro', '2027-04-05 19:30:00', 'agendado', 4, 4),
('Festival Cultural', 'Festival de arte e cultura', '2027-05-12 14:00:00', 'agendado', 2, 5);

-- Ingressos
INSERT INTO ingressos
(nome, descricao, preco, quantidade_total, quantidade_disponivel, id_evento)
VALUES
('Pista', 'Ingresso para area comum', 50.00, 1000, 1000, 1),
('VIP', 'Ingresso com acesso a area VIP', 120.00, 300, 300, 1),
('Camarote', 'Ingresso com acesso ao camarote', 250.00, 100, 100, 1),
('Entrada Inteira', 'Acesso geral ao evento', 80.00, 500, 500, 2),
('Entrada Promocional', 'Ingresso com desconto promocional', 40.00, 200, 200, 3);

-- Compras
INSERT INTO compras (status, id_cliente)
VALUES
('aprovada', 1),
('aprovada', 3),
('pendente', 1),
('aprovada', 3),
('aprovada', 1);

-- Itens das compras
INSERT INTO itens_compra
(id_compra, id_ingresso, quantidade, preco_unitario)
VALUES
(1, 1, 2, 50.00),
(1, 2, 1, 120.00),
(2, 1, 1, 50.00),
(2, 4, 2, 80.00),
(3, 3, 1, 250.00),
(3, 1, 1, 50.00),
(4, 5, 2, 40.00),
(4, 4, 1, 80.00),
(5, 2, 2, 120.00),
(5, 3, 1, 250.00);

-- Pagamentos
INSERT INTO pagamentos (id_compra, metodo, valor, status)
VALUES
(1, 'pix', 220.00, 'aprovado'),
(2, 'cartao', 210.00, 'aprovado'),
(3, 'pix', 300.00, 'pendente'),
(4, 'boleto', 160.00, 'aprovado'),
(5, 'cartao', 490.00, 'aprovado');

-- =====================================================
-- 3. CONSULTAS SQL
-- =====================================================

-- Consulta 1: JOIN entre eventos, organizadores e locais
SELECT
    eventos.nome AS evento,
    usuarios.nome AS organizador,
    locais.nome AS local,
    eventos.data_evento
FROM eventos
INNER JOIN usuarios
    ON eventos.id_organizador = usuarios.id_usuario
INNER JOIN locais
    ON eventos.id_local = locais.id_local;

-- Consulta 2: WHERE e ORDER BY
SELECT nome, data_evento, status
FROM eventos
WHERE status = 'agendado'
ORDER BY data_evento ASC;

-- Consulta 3: COUNT e GROUP BY
SELECT
    usuarios.nome AS organizador,
    COUNT(eventos.id_evento) AS total_eventos
FROM usuarios
INNER JOIN eventos
    ON usuarios.id_usuario = eventos.id_organizador
GROUP BY usuarios.id_usuario, usuarios.nome;

-- Consulta 4: SUM
SELECT
    eventos.nome AS evento,
    SUM(itens_compra.quantidade * itens_compra.preco_unitario) AS total_arrecadado
FROM pagamentos
INNER JOIN compras
    ON pagamentos.id_compra = compras.id_compra
INNER JOIN itens_compra
    ON compras.id_compra = itens_compra.id_compra
INNER JOIN ingressos
    ON itens_compra.id_ingresso = ingressos.id_ingresso
INNER JOIN eventos
    ON ingressos.id_evento = eventos.id_evento
WHERE pagamentos.status = 'aprovado'
GROUP BY eventos.id_evento, eventos.nome;

-- Consulta 5: AVG
SELECT
    eventos.nome AS evento,
    AVG(ingressos.preco) AS preco_medio
FROM eventos
INNER JOIN ingressos
    ON eventos.id_evento = ingressos.id_evento
GROUP BY eventos.id_evento, eventos.nome;

-- Consulta 6: HAVING
SELECT
    eventos.nome AS evento,
    COUNT(ingressos.id_ingresso) AS tipos_ingresso
FROM eventos
INNER JOIN ingressos
    ON eventos.id_evento = ingressos.id_evento
GROUP BY eventos.id_evento, eventos.nome
HAVING COUNT(ingressos.id_ingresso) > 1;

-- =====================================================
-- 4. VIEW
-- =====================================================

CREATE VIEW vw_resumo_eventos AS
SELECT
    e.id_evento,
    e.nome AS evento,
    e.data_evento,
    e.status,
    u.nome AS organizador,
    l.nome AS local,
    l.cidade,
    COALESCE(i.qtd_tipos_ingresso, 0) AS qtd_tipos_ingresso,
    COALESCE(i.total_ingressos, 0) AS total_ingressos,
    COALESCE(i.disponiveis, 0) AS ingressos_disponiveis,
    i.menor_preco
FROM eventos e
INNER JOIN usuarios u
    ON e.id_organizador = u.id_usuario
INNER JOIN locais l
    ON e.id_local = l.id_local
LEFT JOIN (
    SELECT
        id_evento,
        COUNT(*) AS qtd_tipos_ingresso,
        SUM(quantidade_total) AS total_ingressos,
        SUM(quantidade_disponivel) AS disponiveis,
        MIN(preco) AS menor_preco
    FROM ingressos
    GROUP BY id_evento
) i ON e.id_evento = i.id_evento;

-- Consulta da VIEW
SELECT * FROM vw_resumo_eventos;
