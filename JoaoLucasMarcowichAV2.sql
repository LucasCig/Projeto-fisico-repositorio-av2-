DROP DATABASE IF EXISTS sistema_transporte_interestadual;
CREATE DATABASE sistema_transporte_interestadual;
USE sistema_transporte_interestadual;

CREATE TABLE tipo_onibus (
    id_tipo_onibus INT AUTO_INCREMENT PRIMARY KEY,
    descricao VARCHAR(100) NOT NULL,
    CONSTRAINT uq_tipo_onibus_descricao UNIQUE (descricao)
);

CREATE TABLE onibus (
    id_onibus INT AUTO_INCREMENT PRIMARY KEY,
    id_tipo_onibus INT NOT NULL,
    placa VARCHAR(10) NOT NULL,
    modelo VARCHAR(100) NOT NULL,
    capacidade SMALLINT NOT NULL,
    km_atual DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_onibus_placa UNIQUE (placa),
    CONSTRAINT fk_onibus_tipo_onibus FOREIGN KEY (id_tipo_onibus) REFERENCES tipo_onibus(id_tipo_onibus),
    CONSTRAINT chk_onibus_capacidade CHECK (capacidade > 0),
    CONSTRAINT chk_onibus_km CHECK (km_atual >= 0)
);

CREATE TABLE motorista (
    id_motorista INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    cpf VARCHAR(14) NOT NULL,
    cnh VARCHAR(20) NOT NULL,
    telefone VARCHAR(20),
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_motorista_cpf UNIQUE (cpf),
    CONSTRAINT uq_motorista_cnh UNIQUE (cnh)
);

CREATE TABLE rodoviaria (
    id_rodoviaria INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    cidade VARCHAR(100) NOT NULL,
    estado CHAR(2) NOT NULL,
    endereco VARCHAR(200)
);

CREATE TABLE guiche (
    id_guiche INT AUTO_INCREMENT PRIMARY KEY,
    id_rodoviaria INT NOT NULL,
    numero VARCHAR(20) NOT NULL,
    CONSTRAINT uq_guiche_rodoviaria_numero UNIQUE (id_rodoviaria, numero),
    CONSTRAINT fk_guiche_rodoviaria FOREIGN KEY (id_rodoviaria) REFERENCES rodoviaria(id_rodoviaria)
);

CREATE TABLE funcionario (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    id_guiche INT,
    nome VARCHAR(120) NOT NULL,
    cpf VARCHAR(14) NOT NULL,
    telefone VARCHAR(20),
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_funcionario_cpf UNIQUE (cpf),
    CONSTRAINT fk_funcionario_guiche FOREIGN KEY (id_guiche) REFERENCES guiche(id_guiche)
);

CREATE TABLE passageiro (
    id_passageiro INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    cpf VARCHAR(14) NOT NULL,
    email VARCHAR(120) NOT NULL,
    telefone VARCHAR(20),
    CONSTRAINT uq_passageiro_cpf UNIQUE (cpf),
    CONSTRAINT uq_passageiro_email UNIQUE (email)
);

CREATE TABLE usuario (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    login VARCHAR(80) NOT NULL,
    senha_hash VARCHAR(255) NOT NULL,
    tipo VARCHAR(30) NOT NULL,
    id_passageiro INT,
    id_funcionario INT,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_usuario_login UNIQUE (login),
    CONSTRAINT uq_usuario_passageiro UNIQUE (id_passageiro),
    CONSTRAINT uq_usuario_funcionario UNIQUE (id_funcionario),
    CONSTRAINT fk_usuario_passageiro FOREIGN KEY (id_passageiro) REFERENCES passageiro(id_passageiro),
    CONSTRAINT fk_usuario_funcionario FOREIGN KEY (id_funcionario) REFERENCES funcionario(id_funcionario),
    CONSTRAINT chk_usuario_tipo CHECK (tipo IN ('PASSAGEIRO', 'FUNCIONARIO', 'ADMIN'))
);

CREATE TABLE rota (
    id_rota INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    descricao VARCHAR(255),
    ativa BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE rota_parada (
    id_rota_parada INT AUTO_INCREMENT PRIMARY KEY,
    id_rota INT NOT NULL,
    id_rodoviaria INT NOT NULL,
    ordem SMALLINT NOT NULL,
    km_acumulado DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    tempo_estimado_min SMALLINT NOT NULL DEFAULT 0,
    permite_embarque_desembarque BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_rota_parada_ordem UNIQUE (id_rota, ordem),
    CONSTRAINT fk_rota_parada_rota FOREIGN KEY (id_rota) REFERENCES rota(id_rota),
    CONSTRAINT fk_rota_parada_rodoviaria FOREIGN KEY (id_rodoviaria) REFERENCES rodoviaria(id_rodoviaria),
    CONSTRAINT chk_rota_parada_ordem CHECK (ordem > 0),
    CONSTRAINT chk_rota_parada_km CHECK (km_acumulado >= 0),
    CONSTRAINT chk_rota_parada_tempo CHECK (tempo_estimado_min >= 0)
);

CREATE TABLE tarifa (
    id_tarifa INT AUTO_INCREMENT PRIMARY KEY,
    id_rota INT NOT NULL,
    id_tipo_onibus INT NOT NULL,
    percentual_preco_completo DECIMAL(5,2) NOT NULL DEFAULT 100.00,
    vigencia_inicio DATE NOT NULL,
    vigencia_fim DATE,
    CONSTRAINT uq_tarifa_rota_tipo_vigencia UNIQUE (id_rota, id_tipo_onibus, vigencia_inicio),
    CONSTRAINT fk_tarifa_rota FOREIGN KEY (id_rota) REFERENCES rota(id_rota),
    CONSTRAINT fk_tarifa_tipo_onibus FOREIGN KEY (id_tipo_onibus) REFERENCES tipo_onibus(id_tipo_onibus),
    CONSTRAINT chk_tarifa_percentual CHECK (percentual_preco_completo >= 0),
    CONSTRAINT chk_tarifa_vigencia CHECK (vigencia_fim IS NULL OR vigencia_fim >= vigencia_inicio)
);

CREATE TABLE tarifa_trecho (
    id_tarifa_trecho INT AUTO_INCREMENT PRIMARY KEY,
    id_tarifa INT NOT NULL,
    id_rota_parada_origem INT NOT NULL,
    id_rota_parada_destino INT NOT NULL,
    valor_base DECIMAL(10,2) NOT NULL,
    CONSTRAINT uq_tarifa_trecho_paradas UNIQUE (id_tarifa, id_rota_parada_origem, id_rota_parada_destino),
    CONSTRAINT fk_tarifa_trecho_tarifa FOREIGN KEY (id_tarifa) REFERENCES tarifa(id_tarifa),
    CONSTRAINT fk_tarifa_trecho_origem FOREIGN KEY (id_rota_parada_origem) REFERENCES rota_parada(id_rota_parada),
    CONSTRAINT fk_tarifa_trecho_destino FOREIGN KEY (id_rota_parada_destino) REFERENCES rota_parada(id_rota_parada),
    CONSTRAINT chk_tarifa_trecho_valor CHECK (valor_base >= 0),
    CONSTRAINT chk_tarifa_trecho_paradas_diferentes CHECK (id_rota_parada_origem <> id_rota_parada_destino)
);

CREATE TABLE regra_antecedencia (
    id_regra INT AUTO_INCREMENT PRIMARY KEY,
    descricao VARCHAR(150) NOT NULL,
    dias_minimos_antecedencia SMALLINT NOT NULL,
    percentual_desconto DECIMAL(5,2) NOT NULL,
    ativa BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_regra_dias CHECK (dias_minimos_antecedencia >= 0),
    CONSTRAINT chk_regra_desconto CHECK (percentual_desconto >= 0 AND percentual_desconto <= 100)
);

CREATE TABLE viagem (
    id_viagem INT AUTO_INCREMENT PRIMARY KEY,
    id_rota INT NOT NULL,
    id_onibus INT NOT NULL,
    saida DATETIME NOT NULL,
    chegada_prevista DATETIME NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'AGENDADA',
    CONSTRAINT uq_viagem_onibus_saida UNIQUE (id_onibus, saida),
    CONSTRAINT fk_viagem_rota FOREIGN KEY (id_rota) REFERENCES rota(id_rota),
    CONSTRAINT fk_viagem_onibus FOREIGN KEY (id_onibus) REFERENCES onibus(id_onibus),
    CONSTRAINT chk_viagem_horarios CHECK (chegada_prevista > saida),
    CONSTRAINT chk_viagem_status CHECK (status IN ('AGENDADA', 'EM_ANDAMENTO', 'CONCLUIDA', 'CANCELADA'))
);

CREATE TABLE viagem_parada (
    id_viagem_parada INT AUTO_INCREMENT PRIMARY KEY,
    id_viagem INT NOT NULL,
    id_rota INT NOT NULL,
    id_rota_parada INT NOT NULL,
    chegada_prevista DATETIME NOT NULL,
    chegada_real DATETIME,
    CONSTRAINT uq_viagem_parada UNIQUE (id_viagem, id_rota_parada),
    CONSTRAINT fk_viagem_parada_viagem FOREIGN KEY (id_viagem) REFERENCES viagem(id_viagem),
    CONSTRAINT fk_viagem_parada_rota FOREIGN KEY (id_rota) REFERENCES rota(id_rota),
    CONSTRAINT fk_viagem_parada_rota_parada FOREIGN KEY (id_rota_parada) REFERENCES rota_parada(id_rota_parada)
);

CREATE TABLE escala_motorista (
    id_escala INT AUTO_INCREMENT PRIMARY KEY,
    id_viagem INT NOT NULL,
    id_motorista INT NOT NULL,
    id_viagem_parada_inicio INT NOT NULL,
    id_viagem_parada_fim INT NOT NULL,
    inicio_previsto DATETIME NOT NULL,
    tempo_previsto_horas DECIMAL(6,2) NOT NULL,
    CONSTRAINT fk_escala_viagem FOREIGN KEY (id_viagem) REFERENCES viagem(id_viagem),
    CONSTRAINT fk_escala_motorista FOREIGN KEY (id_motorista) REFERENCES motorista(id_motorista),
    CONSTRAINT fk_escala_parada_inicio FOREIGN KEY (id_viagem_parada_inicio) REFERENCES viagem_parada(id_viagem_parada),
    CONSTRAINT fk_escala_parada_fim FOREIGN KEY (id_viagem_parada_fim) REFERENCES viagem_parada(id_viagem_parada),
    CONSTRAINT chk_escala_tempo CHECK (tempo_previsto_horas > 0)
);

CREATE TABLE revisao (
    id_revisao INT AUTO_INCREMENT PRIMARY KEY,
    id_onibus INT NOT NULL,
    data_revisao DATETIME NOT NULL,
    hodometro DECIMAL(10,2) NOT NULL,
    descricao VARCHAR(255) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'AGENDADA',
    CONSTRAINT fk_revisao_onibus FOREIGN KEY (id_onibus) REFERENCES onibus(id_onibus),
    CONSTRAINT chk_revisao_hodometro CHECK (hodometro >= 0),
    CONSTRAINT chk_revisao_status CHECK (status IN ('AGENDADA', 'EM_EXECUCAO', 'CONCLUIDA', 'CANCELADA'))
);

CREATE TABLE assento (
    id_assento INT AUTO_INCREMENT PRIMARY KEY,
    id_onibus INT NOT NULL,
    numero SMALLINT NOT NULL,
    CONSTRAINT uq_assento_onibus_numero UNIQUE (id_onibus, numero),
    CONSTRAINT fk_assento_onibus FOREIGN KEY (id_onibus) REFERENCES onibus(id_onibus),
    CONSTRAINT chk_assento_numero CHECK (numero > 0)
);

CREATE TABLE passagem (
    id_passagem INT AUTO_INCREMENT PRIMARY KEY,
    id_viagem INT NOT NULL,
    id_onibus INT NOT NULL,
    id_assento INT NOT NULL,
    id_passageiro INT NOT NULL,
    id_rota_parada_embarque INT NOT NULL,
    id_rota_parada_desembarque INT NOT NULL,
    id_tarifa_trecho INT NOT NULL,
    id_regra_antecedencia INT,
    data_compra DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor_base DECIMAL(10,2) NOT NULL,
    desconto_antecedencia DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    valor_final DECIMAL(10,2) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'RESERVADA',
    CONSTRAINT uq_passagem_viagem_assento UNIQUE (id_viagem, id_assento),
    CONSTRAINT fk_passagem_viagem FOREIGN KEY (id_viagem) REFERENCES viagem(id_viagem),
    CONSTRAINT fk_passagem_onibus FOREIGN KEY (id_onibus) REFERENCES onibus(id_onibus),
    CONSTRAINT fk_passagem_assento FOREIGN KEY (id_assento) REFERENCES assento(id_assento),
    CONSTRAINT fk_passagem_passageiro FOREIGN KEY (id_passageiro) REFERENCES passageiro(id_passageiro),
    CONSTRAINT fk_passagem_embarque FOREIGN KEY (id_rota_parada_embarque) REFERENCES rota_parada(id_rota_parada),
    CONSTRAINT fk_passagem_desembarque FOREIGN KEY (id_rota_parada_desembarque) REFERENCES rota_parada(id_rota_parada),
    CONSTRAINT fk_passagem_tarifa_trecho FOREIGN KEY (id_tarifa_trecho) REFERENCES tarifa_trecho(id_tarifa_trecho),
    CONSTRAINT fk_passagem_regra FOREIGN KEY (id_regra_antecedencia) REFERENCES regra_antecedencia(id_regra),
    CONSTRAINT chk_passagem_valores CHECK (valor_base >= 0 AND desconto_antecedencia >= 0 AND valor_final >= 0),
    CONSTRAINT chk_passagem_status CHECK (status IN ('RESERVADA', 'CONFIRMADA', 'UTILIZADA', 'CANCELADA'))
);

CREATE TABLE pagamento (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_passagem INT NOT NULL,
    id_guiche INT,
    canal_venda VARCHAR(30) NOT NULL,
    forma_pagamento VARCHAR(30) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'PENDENTE',
    valor DECIMAL(10,2) NOT NULL,
    data_pagamento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    codigo_transacao VARCHAR(100),
    CONSTRAINT uq_pagamento_codigo_transacao UNIQUE (codigo_transacao),
    CONSTRAINT fk_pagamento_passagem FOREIGN KEY (id_passagem) REFERENCES passagem(id_passagem),
    CONSTRAINT fk_pagamento_guiche FOREIGN KEY (id_guiche) REFERENCES guiche(id_guiche),
    CONSTRAINT chk_pagamento_valor CHECK (valor >= 0),
    CONSTRAINT chk_pagamento_canal CHECK (canal_venda IN ('WEB', 'APP', 'GUICHE', 'TOTEM')),
    CONSTRAINT chk_pagamento_forma CHECK (forma_pagamento IN ('PIX', 'CARTAO_CREDITO', 'CARTAO_DEBITO', 'DINHEIRO')),
    CONSTRAINT chk_pagamento_status CHECK (status IN ('PENDENTE', 'APROVADO', 'RECUSADO', 'ESTORNADO'))
);

CREATE INDEX idx_onibus_tipo ON onibus(id_tipo_onibus);
CREATE INDEX idx_guiche_rodoviaria ON guiche(id_rodoviaria);
CREATE INDEX idx_funcionario_guiche ON funcionario(id_guiche);
CREATE INDEX idx_rota_parada_rota ON rota_parada(id_rota);
CREATE INDEX idx_rota_parada_rodoviaria ON rota_parada(id_rodoviaria);
CREATE INDEX idx_tarifa_rota_tipo ON tarifa(id_rota, id_tipo_onibus);
CREATE INDEX idx_tarifa_trecho_tarifa ON tarifa_trecho(id_tarifa);
CREATE INDEX idx_viagem_rota_saida ON viagem(id_rota, saida);
CREATE INDEX idx_viagem_onibus ON viagem(id_onibus);
CREATE INDEX idx_viagem_parada_viagem ON viagem_parada(id_viagem);
CREATE INDEX idx_escala_viagem ON escala_motorista(id_viagem);
CREATE INDEX idx_escala_motorista ON escala_motorista(id_motorista);
CREATE INDEX idx_revisao_onibus_data ON revisao(id_onibus, data_revisao);
CREATE INDEX idx_assento_onibus ON assento(id_onibus);
CREATE INDEX idx_passagem_viagem_status ON passagem(id_viagem, status);
CREATE INDEX idx_passagem_passageiro ON passagem(id_passageiro);
CREATE INDEX idx_pagamento_passagem ON pagamento(id_passagem);
CREATE INDEX idx_pagamento_guiche ON pagamento(id_guiche);

DELIMITER //

CREATE TRIGGER trg_passagem_before_insert
BEFORE INSERT ON passagem
FOR EACH ROW
BEGIN
    DECLARE v_onibus_viagem INT;
    DECLARE v_rota_viagem INT;
    DECLARE v_onibus_assento INT;
    DECLARE v_rota_orig INT;
    DECLARE v_ordem_orig SMALLINT;
    DECLARE v_rota_dest INT;
    DECLARE v_ordem_dest SMALLINT;
    DECLARE v_saida_viagem DATETIME;
    DECLARE v_perc_desconto DECIMAL(5,2) DEFAULT 0.00;
    DECLARE v_regra_id INT DEFAULT NULL;

    SELECT id_onibus, id_rota, saida
      INTO v_onibus_viagem, v_rota_viagem, v_saida_viagem
      FROM viagem
     WHERE id_viagem = NEW.id_viagem;

    IF v_onibus_viagem IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Viagem inexistente para a passagem.';
    END IF;

    IF NEW.id_onibus <> v_onibus_viagem THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O onibus da passagem deve corresponder ao onibus da viagem.';
    END IF;

    SELECT id_onibus
      INTO v_onibus_assento
      FROM assento
     WHERE id_assento = NEW.id_assento;

    IF v_onibus_assento IS NULL OR v_onibus_assento <> NEW.id_onibus THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O assento nao pertence ao onibus da viagem.';
    END IF;

    SELECT id_rota, ordem
      INTO v_rota_orig, v_ordem_orig
      FROM rota_parada
     WHERE id_rota_parada = NEW.id_rota_parada_embarque;

    SELECT id_rota, ordem
      INTO v_rota_dest, v_ordem_dest
      FROM rota_parada
     WHERE id_rota_parada = NEW.id_rota_parada_desembarque;

    IF v_rota_orig IS NULL OR v_rota_dest IS NULL OR v_rota_orig <> v_rota_viagem OR v_rota_dest <> v_rota_viagem THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Paradas de embarque e desembarque devem pertencer a rota da viagem.';
    END IF;

    IF v_ordem_orig >= v_ordem_dest THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A ordem da parada de embarque deve ser anterior a de desembarque.';
    END IF;

    SELECT id_regra, percentual_desconto
      INTO v_regra_id, v_perc_desconto
      FROM regra_antecedencia
     WHERE ativa = TRUE
       AND DATEDIFF(DATE(v_saida_viagem), CURDATE()) >= dias_minimos_antecedencia
     ORDER BY percentual_desconto DESC
     LIMIT 1;

    IF v_regra_id IS NOT NULL THEN
        SET NEW.id_regra_antecedencia = v_regra_id;
        SET NEW.desconto_antecedencia = ROUND(NEW.valor_base * (v_perc_desconto / 100.00), 2);
    ELSE
        SET NEW.id_regra_antecedencia = NULL;
        SET NEW.desconto_antecedencia = 0.00;
    END IF;

    SET NEW.valor_final = ROUND(GREATEST(NEW.valor_base - NEW.desconto_antecedencia, 0.00), 2);
END//

CREATE TRIGGER trg_passagem_before_update
BEFORE UPDATE ON passagem
FOR EACH ROW
BEGIN
    SET NEW.valor_final = ROUND(GREATEST(NEW.valor_base - NEW.desconto_antecedencia, 0.00), 2);
END//

CREATE TRIGGER trg_pagamento_after_insert
AFTER INSERT ON pagamento
FOR EACH ROW
BEGIN
    IF NEW.status = 'APROVADO' THEN
        UPDATE passagem
           SET status = 'CONFIRMADA'
         WHERE id_passagem = NEW.id_passagem
           AND status = 'RESERVADA';
    ELSEIF NEW.status = 'ESTORNADO' THEN
        UPDATE passagem
           SET status = 'CANCELADA'
         WHERE id_passagem = NEW.id_passagem;
    END IF;
END//

CREATE TRIGGER trg_pagamento_after_update
AFTER UPDATE ON pagamento
FOR EACH ROW
BEGIN
    IF NEW.status = 'APROVADO' THEN
        UPDATE passagem
           SET status = 'CONFIRMADA'
         WHERE id_passagem = NEW.id_passagem
           AND status = 'RESERVADA';
    ELSEIF NEW.status = 'ESTORNADO' THEN
        UPDATE passagem
           SET status = 'CANCELADA'
         WHERE id_passagem = NEW.id_passagem;
    END IF;
END//

DELIMITER ;

INSERT INTO tipo_onibus (descricao) VALUES
('Convencional'),
('Executivo'),
('Semi-Leito'),
('Leito');

SELECT id_tipo_onibus INTO @id_tipo_exec FROM tipo_onibus WHERE descricao = 'Executivo';
SELECT id_tipo_onibus INTO @id_tipo_leito FROM tipo_onibus WHERE descricao = 'Leito';

UPDATE tipo_onibus
   SET descricao = 'Executivo Plus'
 WHERE id_tipo_onibus = @id_tipo_exec;

SELECT * FROM tipo_onibus;

INSERT INTO onibus (id_tipo_onibus, placa, modelo, capacidade, km_atual, ativo) VALUES
(@id_tipo_exec, 'BRA2E19', 'Marcopolo Paradiso G8 1200', 4, 85420.50, TRUE),
(@id_tipo_leito, 'RIO4J20', 'Busscar Vissta Buss DD', 2, 112300.00, TRUE);

SELECT id_onibus INTO @id_onibus_1 FROM onibus WHERE placa = 'BRA2E19';
SELECT id_onibus INTO @id_onibus_2 FROM onibus WHERE placa = 'RIO4J20';

UPDATE onibus
   SET km_atual = 86000.00
 WHERE id_onibus = @id_onibus_1;

SELECT * FROM onibus;

INSERT INTO assento (id_onibus, numero) VALUES
(@id_onibus_1, 1),
(@id_onibus_1, 2),
(@id_onibus_1, 3),
(@id_onibus_1, 4),
(@id_onibus_2, 1),
(@id_onibus_2, 2);

SELECT id_assento INTO @id_assento_1_1 FROM assento WHERE id_onibus = @id_onibus_1 AND numero = 1;
SELECT id_assento INTO @id_assento_1_2 FROM assento WHERE id_onibus = @id_onibus_1 AND numero = 2;

UPDATE assento
   SET numero = 11
 WHERE id_assento = @id_assento_1_1;

UPDATE assento
   SET numero = 1
 WHERE id_assento = @id_assento_1_1;

SELECT * FROM assento;

INSERT INTO motorista (nome, cpf, cnh, telefone, ativo) VALUES
('Joao Carlos Mendes', '12345678901', '04125896370', '21998877665', TRUE),
('Rafael Almeida Costa', '23456789012', '05236987410', '11987766554', TRUE);

SELECT id_motorista INTO @id_motorista_1 FROM motorista WHERE cpf = '12345678901';

UPDATE motorista
   SET telefone = '21991122334'
 WHERE id_motorista = @id_motorista_1;

SELECT * FROM motorista;

INSERT INTO rodoviaria (nome, cidade, estado, endereco) VALUES
('Terminal Rodoviario Novo Rio', 'Rio de Janeiro', 'RJ', 'Av. Francisco Bicalho, 1 - Santo Cristo'),
('Rodoviaria de Resende', 'Resende', 'RJ', 'Av. Rita Maria Ferreira da Rocha, 1000'),
('Terminal Rodoviario do Tiete', 'Sao Paulo', 'SP', 'Av. Cruzeiro do Sul, 1800 - Santana');

SELECT id_rodoviaria INTO @id_rod_rio FROM rodoviaria WHERE nome = 'Terminal Rodoviario Novo Rio';
SELECT id_rodoviaria INTO @id_rod_res FROM rodoviaria WHERE nome = 'Rodoviaria de Resende';
SELECT id_rodoviaria INTO @id_rod_sp FROM rodoviaria WHERE nome = 'Terminal Rodoviario do Tiete';

UPDATE rodoviaria
   SET endereco = 'Av. Francisco Bicalho, 1'
 WHERE id_rodoviaria = @id_rod_rio;

SELECT * FROM rodoviaria;

INSERT INTO guiche (id_rodoviaria, numero) VALUES
(@id_rod_rio, 'G01'),
(@id_rod_rio, 'G02'),
(@id_rod_sp, 'G10');

SELECT id_guiche INTO @id_guiche_1 FROM guiche WHERE id_rodoviaria = @id_rod_rio AND numero = 'G01';
SELECT id_guiche INTO @id_guiche_2 FROM guiche WHERE id_rodoviaria = @id_rod_rio AND numero = 'G02';

UPDATE guiche
   SET numero = 'G01-A'
 WHERE id_guiche = @id_guiche_1;

SELECT * FROM guiche;

INSERT INTO funcionario (id_guiche, nome, cpf, telefone, ativo) VALUES
(@id_guiche_1, 'Mariana Rocha Lima', '34567890123', '21976655443', TRUE),
(@id_guiche_2, 'Pedro Henrique Dias', '45678901234', '11965544332', TRUE);

SELECT id_funcionario INTO @id_func_1 FROM funcionario WHERE cpf = '34567890123';

UPDATE funcionario
   SET id_guiche = @id_guiche_2
 WHERE id_funcionario = @id_func_1;

SELECT * FROM funcionario;

INSERT INTO passageiro (nome, cpf, email, telefone) VALUES
('Lucas Ferreira Andrade', '56789012345', 'lucas.andrade@email.com', '21954433221'),
('Camila Santos Oliveira', '67890123456', 'camila.oliveira@email.com', '11943322110');

SELECT id_passageiro INTO @id_pass_1 FROM passageiro WHERE cpf = '56789012345';
SELECT id_passageiro INTO @id_pass_2 FROM passageiro WHERE cpf = '67890123456';

UPDATE passageiro
   SET telefone = '21950001122'
 WHERE id_passageiro = @id_pass_1;

SELECT * FROM passageiro;

INSERT INTO usuario (login, senha_hash, tipo, id_passageiro, id_funcionario, ativo) VALUES
('lucas.andrade', '$2b$12$exemploHashPassageiro1', 'PASSAGEIRO', @id_pass_1, NULL, TRUE),
('camila.oliveira', '$2b$12$exemploHashPassageiro2', 'PASSAGEIRO', @id_pass_2, NULL, TRUE),
('mariana.lima', '$2b$12$exemploHashFuncionario1', 'FUNCIONARIO', NULL, @id_func_1, TRUE),
('admin.sistema', '$2b$12$exemploHashAdmin1', 'ADMIN', NULL, NULL, TRUE);

SELECT id_usuario INTO @id_user_1 FROM usuario WHERE login = 'lucas.andrade';

UPDATE usuario
   SET ativo = TRUE
 WHERE id_usuario = @id_user_1;

SELECT * FROM usuario;

INSERT INTO rota (nome, descricao, ativa) VALUES
('RJ -> Resende -> SP', 'Linha interestadual Rio de Janeiro a Sao Paulo via Resende', TRUE);

SELECT id_rota INTO @id_rota_1 FROM rota WHERE nome = 'RJ -> Resende -> SP';

UPDATE rota
   SET ativa = TRUE
 WHERE id_rota = @id_rota_1;

SELECT * FROM rota;

INSERT INTO rota_parada (id_rota, id_rodoviaria, ordem, km_acumulado, tempo_estimado_min, permite_embarque_desembarque) VALUES
(@id_rota_1, @id_rod_rio, 1, 0.00, 0, TRUE),
(@id_rota_1, @id_rod_res, 2, 165.00, 135, TRUE),
(@id_rota_1, @id_rod_sp, 3, 430.00, 360, TRUE);

SELECT id_rota_parada INTO @id_parada_1 FROM rota_parada WHERE id_rota = @id_rota_1 AND ordem = 1;
SELECT id_rota_parada INTO @id_parada_2 FROM rota_parada WHERE id_rota = @id_rota_1 AND ordem = 2;
SELECT id_rota_parada INTO @id_parada_3 FROM rota_parada WHERE id_rota = @id_rota_1 AND ordem = 3;

UPDATE rota_parada
   SET tempo_estimado_min = 140
 WHERE id_rota_parada = @id_parada_2;

SELECT * FROM rota_parada;

INSERT INTO tarifa (id_rota, id_tipo_onibus, percentual_preco_completo, vigencia_inicio, vigencia_fim) VALUES
(@id_rota_1, @id_tipo_exec, 100.00, '2026-01-01', '2026-12-31'),
(@id_rota_1, @id_tipo_leito, 130.00, '2026-01-01', '2026-12-31');

SELECT id_tarifa INTO @id_tarifa_exec FROM tarifa WHERE id_rota = @id_rota_1 AND id_tipo_onibus = @id_tipo_exec;
SELECT id_tarifa INTO @id_tarifa_leito FROM tarifa WHERE id_rota = @id_rota_1 AND id_tipo_onibus = @id_tipo_leito;

UPDATE tarifa
   SET percentual_preco_completo = 105.00
 WHERE id_tarifa = @id_tarifa_exec;

SELECT * FROM tarifa;

INSERT INTO tarifa_trecho (id_tarifa, id_rota_parada_origem, id_rota_parada_destino, valor_base) VALUES
(@id_tarifa_exec, @id_parada_1, @id_parada_2, 65.00),
(@id_tarifa_exec, @id_parada_2, @id_parada_3, 95.00),
(@id_tarifa_exec, @id_parada_1, @id_parada_3, 150.00),
(@id_tarifa_leito, @id_parada_1, @id_parada_3, 210.00);

SELECT id_tarifa_trecho INTO @id_trecho_1_3 FROM tarifa_trecho WHERE id_tarifa = @id_tarifa_exec AND id_rota_parada_origem = @id_parada_1 AND id_rota_parada_destino = @id_parada_3;

UPDATE tarifa_trecho
   SET valor_base = 155.00
 WHERE id_tarifa_trecho = @id_trecho_1_3;

SELECT * FROM tarifa_trecho;

INSERT INTO regra_antecedencia (descricao, dias_minimos_antecedencia, percentual_desconto, ativa) VALUES
('Antecedencia minima de 7 dias', 7, 10.00, TRUE),
('Antecedencia minima de 15 dias', 15, 20.00, TRUE);

SELECT id_regra INTO @id_regra_7d FROM regra_antecedencia WHERE dias_minimos_antecedencia = 7;

UPDATE regra_antecedencia
   SET percentual_desconto = 15.00
 WHERE id_regra = @id_regra_7d;

SELECT * FROM regra_antecedencia;

INSERT INTO viagem (id_rota, id_onibus, saida, chegada_prevista, status) VALUES
(@id_rota_1, @id_onibus_1, DATE_ADD(NOW(), INTERVAL 10 DAY), DATE_ADD(NOW(), INTERVAL 10 DAY) + INTERVAL 6 HOUR, 'AGENDADA'),
(@id_rota_1, @id_onibus_2, DATE_ADD(NOW(), INTERVAL 20 DAY), DATE_ADD(NOW(), INTERVAL 20 DAY) + INTERVAL 6 HOUR, 'AGENDADA');

SELECT id_viagem INTO @id_viagem_1 FROM viagem WHERE id_onibus = @id_onibus_1 ORDER BY id_viagem DESC LIMIT 1;

UPDATE viagem
   SET status = 'AGENDADA'
 WHERE id_viagem = @id_viagem_1;

SELECT * FROM viagem;

INSERT INTO viagem_parada (id_viagem, id_rota, id_rota_parada, chegada_prevista, chegada_real)
SELECT
    @id_viagem_1,
    rp.id_rota,
    rp.id_rota_parada,
    DATE_ADD(v.saida, INTERVAL rp.tempo_estimado_min MINUTE),
    NULL
FROM rota_parada rp
JOIN viagem v ON v.id_viagem = @id_viagem_1
WHERE rp.id_rota = @id_rota_1;

SELECT id_viagem_parada INTO @id_vp_1 FROM viagem_parada WHERE id_viagem = @id_viagem_1 AND id_rota_parada = @id_parada_1;
SELECT id_viagem_parada INTO @id_vp_3 FROM viagem_parada WHERE id_viagem = @id_viagem_1 AND id_rota_parada = @id_parada_3;

UPDATE viagem_parada
   SET chegada_real = chegada_prevista
 WHERE id_viagem_parada = @id_vp_1;

SELECT * FROM viagem_parada;

INSERT INTO escala_motorista (id_viagem, id_motorista, id_viagem_parada_inicio, id_viagem_parada_fim, inicio_previsto, tempo_previsto_horas)
SELECT
    v.id_viagem,
    @id_motorista_1,
    @id_vp_1,
    @id_vp_3,
    v.saida,
    6.00
FROM viagem v
WHERE v.id_viagem = @id_viagem_1;

SELECT id_escala INTO @id_escala_1 FROM escala_motorista WHERE id_viagem = @id_viagem_1 AND id_motorista = @id_motorista_1;

UPDATE escala_motorista
   SET tempo_previsto_horas = 6.25
 WHERE id_escala = @id_escala_1;

SELECT * FROM escala_motorista;

INSERT INTO revisao (id_onibus, data_revisao, hodometro, descricao, status) VALUES
(@id_onibus_1, DATE_SUB(NOW(), INTERVAL 15 DAY), 84500.00, 'Revisao preventiva de freios e suspensao', 'CONCLUIDA');

SELECT id_revisao INTO @id_revisao_1 FROM revisao WHERE id_onibus = @id_onibus_1 ORDER BY id_revisao DESC LIMIT 1;

UPDATE revisao
   SET status = 'CONCLUIDA'
 WHERE id_revisao = @id_revisao_1;

SELECT * FROM revisao;

INSERT INTO passagem (
    id_viagem,
    id_onibus,
    id_assento,
    id_passageiro,
    id_rota_parada_embarque,
    id_rota_parada_desembarque,
    id_tarifa_trecho,
    id_regra_antecedencia,
    data_compra,
    valor_base,
    desconto_antecedencia,
    valor_final,
    status
)
SELECT
    v.id_viagem,
    v.id_onibus,
    @id_assento_1_1,
    @id_pass_1,
    @id_parada_1,
    @id_parada_3,
    tt.id_tarifa_trecho,
    NULL,
    NOW(),
    tt.valor_base,
    0.00,
    tt.valor_base,
    'RESERVADA'
FROM viagem v
JOIN tarifa_trecho tt ON tt.id_tarifa_trecho = @id_trecho_1_3
WHERE v.id_viagem = @id_viagem_1;

SET @id_passagem_1 = LAST_INSERT_ID();

UPDATE passagem
   SET status = 'RESERVADA'
 WHERE id_passagem = @id_passagem_1;

SELECT * FROM passagem;

INSERT INTO pagamento (
    id_passagem,
    id_guiche,
    canal_venda,
    forma_pagamento,
    status,
    valor,
    data_pagamento,
    codigo_transacao
)
SELECT
    p.id_passagem,
    NULL,
    'WEB',
    'PIX',
    'APROVADO',
    p.valor_final,
    NOW(),
    CONCAT('TXN-INIT-', p.id_passagem)
FROM passagem p
WHERE p.id_passagem = @id_passagem_1;

SET @id_pagamento_1 = LAST_INSERT_ID();

UPDATE pagamento
   SET status = 'APROVADO'
 WHERE id_pagamento = @id_pagamento_1;

SELECT * FROM pagamento;

SELECT
    v.id_viagem,
    r.nome AS rota,
    o.placa,
    to_on.descricao AS tipo_onibus,
    v.saida,
    v.chegada_prevista,
    rp_orig.id_rodoviaria AS id_rodoviaria_origem,
    rod_orig.nome AS rodoviaria_origem,
    rp_dest.id_rodoviaria AS id_rodoviaria_destino,
    rod_dest.nome AS rodoviaria_destino,
    a.id_assento,
    a.numero AS numero_assento,
    tt.id_tarifa_trecho,
    tt.valor_base,
    COALESCE(ra.percentual_desconto, 0.00) AS percentual_desconto_antecedencia,
    ROUND(tt.valor_base * (COALESCE(ra.percentual_desconto, 0.00) / 100.00), 2) AS valor_desconto_estimado,
    ROUND(tt.valor_base - (tt.valor_base * (COALESCE(ra.percentual_desconto, 0.00) / 100.00)), 2) AS valor_final_estimado
FROM viagem v
JOIN rota r ON r.id_rota = v.id_rota
JOIN onibus o ON o.id_onibus = v.id_onibus
JOIN tipo_onibus to_on ON to_on.id_tipo_onibus = o.id_tipo_onibus
JOIN assento a ON a.id_onibus = o.id_onibus
JOIN rota_parada rp_orig ON rp_orig.id_rota = v.id_rota AND rp_orig.id_rodoviaria = @id_rod_rio AND rp_orig.permite_embarque_desembarque = TRUE
JOIN rodoviaria rod_orig ON rod_orig.id_rodoviaria = rp_orig.id_rodoviaria
JOIN rota_parada rp_dest ON rp_dest.id_rota = v.id_rota AND rp_dest.id_rodoviaria = @id_rod_sp AND rp_dest.permite_embarque_desembarque = TRUE
JOIN rodoviaria rod_dest ON rod_dest.id_rodoviaria = rp_dest.id_rodoviaria
JOIN tarifa t ON t.id_rota = v.id_rota
   AND t.id_tipo_onibus = o.id_tipo_onibus
   AND CURDATE() >= t.vigencia_inicio
   AND (t.vigencia_fim IS NULL OR CURDATE() <= t.vigencia_fim)
JOIN tarifa_trecho tt ON tt.id_tarifa = t.id_tarifa
   AND tt.id_rota_parada_origem = rp_orig.id_rota_parada
   AND tt.id_rota_parada_destino = rp_dest.id_rota_parada
LEFT JOIN regra_antecedencia ra ON ra.id_regra = (
    SELECT r2.id_regra
      FROM regra_antecedencia r2
     WHERE r2.ativa = TRUE
       AND DATEDIFF(DATE(v.saida), CURDATE()) >= r2.dias_minimos_antecedencia
     ORDER BY r2.percentual_desconto DESC
     LIMIT 1
)
WHERE v.status = 'AGENDADA'
  AND r.ativa = TRUE
  AND o.ativo = TRUE
  AND rp_orig.ordem < rp_dest.ordem
  AND NOT EXISTS (
      SELECT 1
        FROM passagem p
       WHERE p.id_viagem = v.id_viagem
         AND p.id_assento = a.id_assento
         AND p.status <> 'CANCELADA'
  )
ORDER BY v.saida, a.numero;

START TRANSACTION;

INSERT INTO passagem (
    id_viagem,
    id_onibus,
    id_assento,
    id_passageiro,
    id_rota_parada_embarque,
    id_rota_parada_desembarque,
    id_tarifa_trecho,
    data_compra,
    valor_base,
    desconto_antecedencia,
    valor_final,
    status
)
SELECT
    v.id_viagem,
    v.id_onibus,
    @id_assento_1_2,
    @id_pass_2,
    rp_orig.id_rota_parada,
    rp_dest.id_rota_parada,
    tt.id_tarifa_trecho,
    NOW(),
    tt.valor_base,
    0.00,
    tt.valor_base,
    'RESERVADA'
FROM viagem v
JOIN onibus o ON o.id_onibus = v.id_onibus
JOIN rota_parada rp_orig ON rp_orig.id_rota = v.id_rota AND rp_orig.id_rodoviaria = @id_rod_rio
JOIN rota_parada rp_dest ON rp_dest.id_rota = v.id_rota AND rp_dest.id_rodoviaria = @id_rod_sp
JOIN tarifa t ON t.id_rota = v.id_rota
   AND t.id_tipo_onibus = o.id_tipo_onibus
   AND CURDATE() >= t.vigencia_inicio
   AND (t.vigencia_fim IS NULL OR CURDATE() <= t.vigencia_fim)
JOIN tarifa_trecho tt ON tt.id_tarifa = t.id_tarifa
   AND tt.id_rota_parada_origem = rp_orig.id_rota_parada
   AND tt.id_rota_parada_destino = rp_dest.id_rota_parada
WHERE v.id_viagem = @id_viagem_1
  AND v.status = 'AGENDADA'
  AND rp_orig.ordem < rp_dest.ordem
  AND NOT EXISTS (
      SELECT 1
        FROM passagem p
       WHERE p.id_viagem = v.id_viagem
         AND p.id_assento = @id_assento_1_2
         AND p.status <> 'CANCELADA'
  );

SET @nova_passagem_id = LAST_INSERT_ID();

INSERT INTO pagamento (
    id_passagem,
    id_guiche,
    canal_venda,
    forma_pagamento,
    status,
    valor,
    data_pagamento,
    codigo_transacao
)
SELECT
    p.id_passagem,
    NULL,
    'WEB',
    'CARTAO_CREDITO',
    'APROVADO',
    p.valor_final,
    NOW(),
    CONCAT('TXN-', p.id_passagem, '-', UNIX_TIMESTAMP())
FROM passagem p
WHERE p.id_passagem = @nova_passagem_id
  AND @nova_passagem_id > 0;

COMMIT;

SELECT
    p.id_passagem,
    pas.nome AS passageiro,
    v.id_viagem,
    v.saida,
    a.numero AS assento,
    p.valor_base,
    p.desconto_antecedencia,
    p.valor_final,
    p.status AS status_passagem,
    pag.id_pagamento,
    pag.forma_pagamento,
    pag.status AS status_pagamento,
    pag.codigo_transacao
FROM passagem p
JOIN passageiro pas ON pas.id_passageiro = p.id_passageiro
JOIN viagem v ON v.id_viagem = p.id_viagem
JOIN assento a ON a.id_assento = p.id_assento
LEFT JOIN pagamento pag ON pag.id_passagem = p.id_passagem
WHERE p.id_passagem = @nova_passagem_id;

DELETE FROM pagamento WHERE id_passagem IN (@id_passagem_1, @nova_passagem_id);
DELETE FROM passagem WHERE id_passagem IN (@id_passagem_1, @nova_passagem_id);
DELETE FROM escala_motorista WHERE id_escala = @id_escala_1;
DELETE FROM viagem_parada WHERE id_viagem = @id_viagem_1;
DELETE FROM viagem WHERE id_rota = @id_rota_1;
DELETE FROM regra_antecedencia WHERE descricao IN ('Antecedencia minima de 7 dias', 'Antecedencia minima de 15 dias');
DELETE FROM tarifa_trecho WHERE id_tarifa IN (@id_tarifa_exec, @id_tarifa_leito);
DELETE FROM tarifa WHERE id_rota = @id_rota_1;
DELETE FROM rota_parada WHERE id_rota = @id_rota_1;
DELETE FROM rota WHERE id_rota = @id_rota_1;
DELETE FROM usuario WHERE login IN ('lucas.andrade', 'camila.oliveira', 'mariana.lima', 'admin.sistema');
DELETE FROM passageiro WHERE cpf IN ('56789012345', '67890123456');
DELETE FROM funcionario WHERE cpf IN ('34567890123', '45678901234');
DELETE FROM guiche WHERE id_rodoviaria IN (@id_rod_rio, @id_rod_sp);
DELETE FROM rodoviaria WHERE id_rodoviaria IN (@id_rod_rio, @id_rod_res, @id_rod_sp);
DELETE FROM motorista WHERE cpf IN ('12345678901', '23456789012');
DELETE FROM assento WHERE id_onibus IN (@id_onibus_1, @id_onibus_2);
DELETE FROM onibus WHERE id_onibus IN (@id_onibus_1, @id_onibus_2);
DELETE FROM tipo_onibus WHERE descricao IN ('Convencional', 'Executivo Plus', 'Semi-Leito', 'Leito');
```[cite: 4]