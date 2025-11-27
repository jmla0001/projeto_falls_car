-- Criação das Tabelas

CREATE TABLE cidade (
    id_cidade INT PRIMARY KEY AUTO_INCREMENT,
    nome_cidade VARCHAR(100) NOT NULL,
    estado CHAR(2) NOT NULL
);

CREATE TABLE loja (
    id_loja INT PRIMARY KEY AUTO_INCREMENT,
    id_cidade INT,
    nome_loja VARCHAR(100) NOT NULL,
    endereco TEXT,
    telefone VARCHAR(20),
    status BOOLEAN DEFAULT TRUE,
    aeroporto BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (id_cidade) REFERENCES cidade(id_cidade)
);

CREATE TABLE cliente (
    id_cliente INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) UNIQUE,
    data_nascimento DATE,
    telefone VARCHAR(20),
    email VARCHAR(100),
    endereco TEXT,
    tem_cnh BOOLEAN DEFAULT FALSE
);

CREATE TABLE motorista (
    id_motorista INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    status BOOLEAN DEFAULT TRUE
);

CREATE TABLE cnh (
    id_cnh INT PRIMARY KEY AUTO_INCREMENT,
    id_cliente INT,
    id_motorista INT,
    tipo ENUM('pessoal', 'profissional'),
    numero VARCHAR(20) UNIQUE,
    categoria VARCHAR(5),
    validade DATE,
    data_emissao DATE,
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente),
    FOREIGN KEY (id_motorista) REFERENCES motorista(id_motorista)
);

CREATE TABLE categoria_veiculo (
    id_categoria_veiculo INT PRIMARY KEY AUTO_INCREMENT,
    nome_categoria VARCHAR(50) NOT NULL,
    descricao TEXT,
    preco_diaria DECIMAL(10,2) NOT NULL,
    taxa_aluguel DECIMAL(5,2) DEFAULT 0.00
);

CREATE TABLE modelo_veiculo (
    id_modelo INT PRIMARY KEY AUTO_INCREMENT,
    id_categoria_veiculo INT,
    modelo VARCHAR(100) NOT NULL,
    marca VARCHAR(50) NOT NULL,
    ano INT,
    lugares INT,
    transmissao ENUM('manual', 'automatico'),
    motorizacao VARCHAR(50),
    FOREIGN KEY (id_categoria_veiculo) REFERENCES categoria_veiculo(id_categoria_veiculo)
);

CREATE TABLE veiculo (
    id_veiculo INT PRIMARY KEY AUTO_INCREMENT,
    id_modelo_veiculo INT,
    id_loja INT,
    placa VARCHAR(10) UNIQUE NOT NULL,
    ano INT,
    cor VARCHAR(30),
    quilometragem INT DEFAULT 0,
    status BOOLEAN DEFAULT TRUE, 
    FOREIGN KEY (id_modelo_veiculo) REFERENCES modelo_veiculo(id_modelo),
    FOREIGN KEY (id_loja) REFERENCES loja(id_loja)
);

CREATE TABLE cartao_credito (
    id_cartao_credito INT PRIMARY KEY AUTO_INCREMENT,
    id_cliente INT,
    ultimos_quatro_digitos CHAR(4),
    bandeira VARCHAR(20),
    nome_titular VARCHAR(100),
    data_validade DATE,
    token_gateway VARCHAR(255),
    status BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
);

CREATE TABLE seguro (
    id_seguro INT PRIMARY KEY AUTO_INCREMENT,
    tipo_seguro VARCHAR(50),
    nome_seguro VARCHAR(100),
    descricao TEXT,
    cobertura TEXT,
    valor_diario DECIMAL(10,2),
    franquia DECIMAL(10,2)
);

CREATE TABLE pagamento (
    id_pagamento INT PRIMARY KEY AUTO_INCREMENT,
    id_cartao_credito INT,
    valor_total DECIMAL(10,2),
    data_pagamento DATE,
    hora_pagamento TIME,
    status BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (id_cartao_credito) REFERENCES cartao_credito(id_cartao_credito)
);

CREATE TABLE opcional (
    id_opcional INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100),
    valor DECIMAL(10,2),
    descricao TEXT,
    status BOOLEAN DEFAULT TRUE
);

CREATE TABLE locacao (
    id_locacao INT PRIMARY KEY AUTO_INCREMENT,
    id_veiculo INT NOT NULL,
    id_categoria_veiculo INT,
    id_cliente INT NOT NULL,
    id_condutor INT, 
    id_motorista INT, 
    id_loja_retirada INT,
    id_loja_devolucao INT,
    id_seguro INT,
    id_pagamento INT, 
    data_retirada DATETIME,
    data_devolucao_prevista DATE,
    data_devolucao_realizada DATETIME,
    quilometragem_inicial INT,
    quilometragem_final INT,
    status BOOLEAN DEFAULT TRUE, 
    FOREIGN KEY (id_veiculo) REFERENCES veiculo(id_veiculo),
    FOREIGN KEY (id_categoria_veiculo) REFERENCES categoria_veiculo(id_categoria_veiculo),
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente),
    FOREIGN KEY (id_motorista) REFERENCES motorista(id_motorista),
    FOREIGN KEY (id_loja_retirada) REFERENCES loja(id_loja),
    FOREIGN KEY (id_loja_devolucao) REFERENCES loja(id_loja),
    FOREIGN KEY (id_seguro) REFERENCES seguro(id_seguro),
    FOREIGN KEY (id_pagamento) REFERENCES pagamento(id_pagamento)
);

ALTER TABLE pagamento ADD COLUMN id_locacao INT;
ALTER TABLE pagamento ADD FOREIGN KEY (id_locacao) REFERENCES locacao(id_locacao);

CREATE TABLE opcional_locacao (
    id_opcional INT,
    id_locacao INT,
    quantidade INT DEFAULT 1,
    valor_cobrado DECIMAL(10,2), 
    valor_total DECIMAL(10,2),
    PRIMARY KEY (id_opcional, id_locacao),
    FOREIGN KEY (id_opcional) REFERENCES opcional(id_opcional),
    FOREIGN KEY (id_locacao) REFERENCES locacao(id_locacao)
);

--Inserção dos Dados

-- Cidades e Lojas
INSERT INTO cidade (nome_cidade, estado) VALUES ('São Paulo', 'SP'), ('Rio de Janeiro', 'RJ');
INSERT INTO loja (id_cidade, nome_loja, endereco, aeroporto) VALUES 
(1, 'Loja Centro SP', 'Av Paulista 1000', FALSE),
(2, 'Loja Galeão', 'Aeroporto Galeão', TRUE);

-- Categorias e Veículos
INSERT INTO categoria_veiculo (nome_categoria, preco_diaria) VALUES ('SUV', 200.00), ('Compacto', 100.00);
INSERT INTO modelo_veiculo (id_categoria_veiculo, modelo, marca, ano, transmissao) VALUES 
(1, 'Renegade', 'Jeep', 2023, 'automatico'),
(2, 'Onix', 'Chevrolet', 2024, 'manual');
INSERT INTO veiculo (id_modelo_veiculo, id_loja, placa, cor, quilometragem, status) VALUES 
(1, 1, 'ABC-1234', 'Preto', 15000, TRUE),
(2, 2, 'XYZ-9876', 'Branco', 5000, TRUE);

-- Cliente, Motorista e CNH
INSERT INTO cliente (nome, cpf, email, tem_cnh) VALUES ('João da Silva', '12345678900', 'joao@email.com', TRUE);
INSERT INTO motorista (nome) VALUES ('Motorista Particular Jose');
INSERT INTO cnh (id_cliente, numero, categoria, validade) VALUES (1, '123456789', 'B', '2028-01-01');

-- Seguros e Opcionais
INSERT INTO seguro (tipo_seguro, valor_diario, franquia) VALUES ('Total', 50.00, 0.00), ('Básico', 20.00, 2000.00);
INSERT INTO opcional (nome, valor, descricao) VALUES 
('Assento de Elevação', 15.00, 'Assento de Elevação para o banco'),
('Cadeirinha Bebê', 25.00, 'Cadeira certificada para crianças');

-- Criando locação
INSERT INTO locacao (id_veiculo, id_categoria_veiculo, id_cliente, id_loja_retirada, id_seguro, data_retirada, data_devolucao_prevista, quilometragem_inicial) 
VALUES (1, 1, 1, 1, 1, NOW(), DATE_ADD(NOW(), INTERVAL 5 DAY), 15000);

-- Atualizando status do veículo para indisponível
UPDATE veiculo SET status = FALSE WHERE id_veiculo = 1;

-- Adicionando Opcionais à locação
INSERT INTO opcional_locacao (id_locacao, id_opcional, quantidade, valor_cobrado, valor_total) 
VALUES (1, 1, 1, 15.00, 15.00);

-- Consultas

-- Veículos disponíveis por Loja e Categoria
SELECT 
    l.nome_loja,
    cv.nome_categoria,
    m.modelo,
    v.placa,
    v.cor
FROM veiculo v
JOIN loja l ON v.id_loja = l.id_loja
JOIN modelo_veiculo m ON v.id_modelo_veiculo = m.id_modelo
JOIN categoria_veiculo cv ON m.id_categoria_veiculo = cv.id_categoria_veiculo
WHERE v.status = TRUE
ORDER BY l.nome_loja, cv.nome_categoria;

-- Locações Ativas
SELECT 
    loc.id_locacao,
    c.nome AS cliente,
    v.placa,
    m.modelo,
    loja_ret.nome_loja AS retirada_em,
    loc.data_retirada,
    loc.data_devolucao_prevista,
    s.nome_seguro,
    (SELECT COALESCE(SUM(valor_total), 0) FROM opcional_locacao WHERE id_locacao = loc.id_locacao) AS total_opcionais
FROM locacao loc
JOIN cliente c ON loc.id_cliente = c.id_cliente
JOIN veiculo v ON loc.id_veiculo = v.id_veiculo
JOIN modelo_veiculo m ON v.id_modelo_veiculo = m.id_modelo
JOIN loja loja_ret ON loc.id_loja_retirada = loja_ret.id_loja
JOIN seguro s ON loc.id_seguro = s.id_seguro
WHERE loc.status = TRUE;

-- Estimativa de Faturamento (Locações Finalizadas)
SELECT 
    m.modelo,
    cv.nome_categoria,
    DATEDIFF(l.data_devolucao_realizada, l.data_retirada) AS dias_alugados,
    (DATEDIFF(l.data_devolucao_realizada, l.data_retirada) * cv.preco_diaria) AS custo_diarias,
    (SELECT COALESCE(SUM(valor_total), 0) FROM opcional_locacao WHERE id_locacao = l.id_locacao) AS custo_opcionais,
    p.valor_total AS valor_pago_final
FROM locacao l
JOIN veiculo v ON l.id_veiculo = v.id_veiculo
JOIN modelo_veiculo m ON v.id_modelo_veiculo = m.id_modelo
JOIN categoria_veiculo cv ON l.id_categoria_veiculo = cv.id_categoria_veiculo
LEFT JOIN pagamento p ON l.id_pagamento = p.id_pagamento
WHERE l.status = FALSE; 

-- Procedures e Transações

-- Criar Locação
DELIMITER //

CREATE PROCEDURE sp_realizar_locacao_completa(
    IN p_id_veiculo INT,
    IN p_id_cliente INT,
    IN p_id_motorista INT,
    IN p_id_loja_retirada INT,
    IN p_id_seguro INT,
    IN p_dias_previstos INT,
    IN p_metodo_pagamento INT,
    IN p_opcionais_json JSON
)
BEGIN
    DECLARE v_preco_diaria_carro DECIMAL(10,2);
    DECLARE v_preco_diaria_seguro DECIMAL(10,2);
    DECLARE v_total_opcionais DECIMAL(10,2) DEFAULT 0;
    
    DECLARE v_subtotal_locacao DECIMAL(10,2);
    DECLARE v_total_geral DECIMAL(10,2);
    
    DECLARE v_km_atual INT;
    DECLARE v_veiculo_disponivel BOOLEAN;
    DECLARE v_id_locacao_gerada INT;

    DECLARE v_i INT DEFAULT 0;
    DECLARE v_json_count INT DEFAULT 0;
    DECLARE v_temp_id_opcional INT;
    DECLARE v_temp_qtd INT;
    DECLARE v_temp_valor_unitario DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Erro: Falha na transação. Verifique os dados.' AS Mensagem;
    END;

    START TRANSACTION;

    SELECT v.quilometragem, v.status, cv.preco_diaria
    INTO v_km_atual, v_veiculo_disponivel, v_preco_diaria_carro
    FROM veiculo v
    JOIN modelo_veiculo m ON v.id_modelo_veiculo = m.id_modelo
    JOIN categoria_veiculo cv ON m.id_categoria_veiculo = cv.id_categoria_veiculo
    WHERE v.id_veiculo = p_id_veiculo;

    SELECT valor_diario INTO v_preco_diaria_seguro 
    FROM seguro WHERE id_seguro = p_id_seguro;

    IF v_veiculo_disponivel = TRUE THEN

        INSERT INTO locacao (
            id_veiculo, id_cliente, id_motorista, id_loja_retirada, id_seguro, 
            data_retirada, data_devolucao_prevista, 
            quilometragem_inicial, status
        ) VALUES (
            p_id_veiculo, p_id_cliente, p_id_motorista, p_id_loja_retirada, p_id_seguro,
            NOW(), DATE_ADD(NOW(), INTERVAL p_dias_previstos DAY),
            v_km_atual, TRUE
        );
        
        SET v_id_locacao_gerada = LAST_INSERT_ID();

        IF p_opcionais_json IS NOT NULL THEN
            SET v_json_count = JSON_LENGTH(p_opcionais_json);
            SET v_i = 0;

            WHILE v_i < v_json_count DO
                SET v_temp_id_opcional = JSON_UNQUOTE(JSON_EXTRACT(p_opcionais_json, CONCAT('$[', v_i, '].id')));
                SET v_temp_qtd = JSON_UNQUOTE(JSON_EXTRACT(p_opcionais_json, CONCAT('$[', v_i, '].qtd')));

                SELECT valor INTO v_temp_valor_unitario 
                FROM opcional WHERE id_opcional = v_temp_id_opcional;

                INSERT INTO opcional_locacao (id_opcional, id_locacao, quantidade, valor_cobrado, valor_total)
                VALUES (
                    v_temp_id_opcional, 
                    v_id_locacao_gerada, 
                    v_temp_qtd, 
                    v_temp_valor_unitario, 
                    (v_temp_valor_unitario * v_temp_qtd * p_dias_previstos)
                );

                SET v_i = v_i + 1;
            END WHILE;

            SELECT COALESCE(SUM(valor_total), 0) INTO v_total_opcionais
            FROM opcional_locacao 
            WHERE id_locacao = v_id_locacao_gerada;
        END IF;

        SET v_subtotal_locacao = (v_preco_diaria_carro + COALESCE(v_preco_diaria_seguro, 0)) * p_dias_previstos;
        SET v_total_geral = v_subtotal_locacao + v_total_opcionais;

        UPDATE veiculo SET status = FALSE WHERE id_veiculo = p_id_veiculo;

        INSERT INTO pagamento (
            id_locacao, id_cartao_credito, valor_total, data_pagamento, hora_pagamento, status, tipo
        ) VALUES (
            v_id_locacao_gerada, p_metodo_pagamento, v_total_geral, CURDATE(), CURTIME(), TRUE, 'ANTECIPADO'
        );
        
        UPDATE locacao SET id_pagamento = LAST_INSERT_ID() WHERE id_locacao = v_id_locacao_gerada;

        COMMIT;
        SELECT CONCAT('Sucesso! Locação: ', v_id_locacao_gerada, ' | Total Previsto: R$ ', v_total_geral) AS Mensagem;

    ELSE
        ROLLBACK;
        SELECT 'Erro: Veículo indisponível.' AS Mensagem;
    END IF;

END //
DELIMITER ;

-- Finalizar Locação
DELIMITER //

CREATE PROCEDURE sp_registrar_devolucao_completa(
    IN p_id_locacao INT,
    IN p_id_loja_devolucao INT,
    IN p_km_final INT,
    IN p_metodo_pagamento_extra INT 
)
BEGIN
    DECLARE v_id_veiculo INT;
    DECLARE v_km_inicial INT;
    DECLARE v_data_retirada DATETIME;
    DECLARE v_dias_reais INT;
    
    DECLARE v_preco_diaria_carro DECIMAL(10,2);
    DECLARE v_preco_diaria_seguro DECIMAL(10,2);
    DECLARE v_diaria_total_opcionais DECIMAL(10,2) DEFAULT 0;
    
    DECLARE v_custo_total_real DECIMAL(10,2);
    DECLARE v_total_ja_pago DECIMAL(10,2);
    DECLARE v_saldo_devedor DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Erro Crítico: Falha ao processar devolução. Verifique os dados.' AS Mensagem;
    END;

    START TRANSACTION;

    SELECT 
        l.id_veiculo, 
        l.data_retirada, 
        l.quilometragem_inicial, 
        cv.preco_diaria,
        COALESCE(s.valor_diario, 0)
    INTO 
        v_id_veiculo, 
        v_data_retirada, 
        v_km_inicial,
        v_preco_diaria_carro,
        v_preco_diaria_seguro
    FROM locacao l
    JOIN veiculo v ON l.id_veiculo = v.id_veiculo
    JOIN modelo_veiculo m ON v.id_modelo_veiculo = m.id_modelo
    JOIN categoria_veiculo cv ON m.id_categoria_veiculo = cv.id_categoria_veiculo
    LEFT JOIN seguro s ON l.id_seguro = s.id_seguro
    WHERE l.id_locacao = p_id_locacao;

    IF p_km_final < v_km_inicial THEN
        ROLLBACK;
        SELECT CONCAT('Erro: A KM de devolução (', p_km_final, ') não pode ser menor que a de retirada (', v_km_inicial, ').') AS Mensagem;
    ELSE
 
        SET v_dias_reais = DATEDIFF(NOW(), v_data_retirada);
        IF v_dias_reais <= 0 THEN SET v_dias_reais = 1; END IF;

        SELECT COALESCE(SUM(valor_cobrado * quantidade), 0)
        INTO v_diaria_total_opcionais
        FROM opcional_locacao
        WHERE id_locacao = p_id_locacao;

        SET v_custo_total_real = (v_preco_diaria_carro + v_preco_diaria_seguro + v_diaria_total_opcionais) * v_dias_reais;

        SELECT COALESCE(SUM(valor_total), 0) INTO v_total_ja_pago
        FROM pagamento
        WHERE id_locacao = p_id_locacao;

        SET v_saldo_devedor = v_custo_total_real - v_total_ja_pago;

        IF v_saldo_devedor > 0 THEN
            IF p_metodo_pagamento_extra IS NULL THEN
                ROLLBACK;
                SELECT CONCAT('Erro: Há um saldo devedor de R$ ', v_saldo_devedor, '. Informe um método de pagamento.') AS Mensagem;
            ELSE
                INSERT INTO pagamento (
                    id_cartao_credito, id_locacao, valor_total, data_pagamento, hora_pagamento, status, tipo
                ) VALUES (
                    p_metodo_pagamento_extra, p_id_locacao, v_saldo_devedor, CURDATE(), CURTIME(), TRUE, 'FINALIZACAO'
                );
                
                UPDATE locacao 
                SET data_devolucao_realizada = NOW(),
                    quilometragem_final = p_km_final,
                    id_loja_devolucao = p_id_loja_devolucao,
                    status = FALSE 
                WHERE id_locacao = p_id_locacao;

                UPDATE veiculo 
                SET status = TRUE, 
                    quilometragem = p_km_final,
                    id_loja = p_id_loja_devolucao
                WHERE id_veiculo = v_id_veiculo;

                COMMIT;
                
                SELECT 
                    'Devolução Finalizada com Sucesso' AS Status,
                    v_dias_reais AS Dias_Cobrados,
                    v_custo_total_real AS Custo_Total_Final,
                    v_saldo_devedor AS Valor_Pago_Agora;
            END IF;
        ELSE
            UPDATE locacao 
            SET data_devolucao_realizada = NOW(),
                quilometragem_final = p_km_final,
                id_loja_devolucao = p_id_loja_devolucao,
                status = FALSE 
            WHERE id_locacao = p_id_locacao;

            UPDATE veiculo 
            SET status = TRUE, 
                quilometragem = p_km_final,
                id_loja = p_id_loja_devolucao
            WHERE id_veiculo = v_id_veiculo;

            COMMIT;
            
            SELECT 
                'Devolução Finalizada (Sem custos extras)' AS Status,
                v_dias_reais AS Dias_Cobrados,
                0.00 AS Valor_Pago_Agora;
        END IF; 
    END IF; 

END //
DELIMITER ;

-- Buscar Veículo em Lojas Vizinhas
DELIMITER //

CREATE PROCEDURE sp_buscar_veiculo_vizinho(
    IN p_id_loja_atual INT,
    IN p_id_categoria INT
)
BEGIN
    SELECT 
        l.nome_loja,
        l.endereco,
        l.telefone,
        COUNT(v.id_veiculo) AS quantidade_disponivel
    FROM loja l
    JOIN veiculo v ON l.id_loja = v.id_loja
    JOIN modelo_veiculo mv ON v.id_modelo_veiculo = mv.id_modelo
    WHERE 
        v.status = TRUE
        AND mv.id_categoria_veiculo = p_id_categoria 
        AND l.id_cidade = (SELECT id_cidade FROM loja WHERE id_loja = p_id_loja_atual) 
        AND l.id_loja <> p_id_loja_atual
    GROUP BY 
        l.id_loja, l.nome_loja, l.endereco, l.telefone
    ORDER BY 
        quantidade_disponivel DESC;
END //

DELIMITER ;

-- Exclusão de Dados

-- Remover os opcionais de uma locação
DELETE FROM opcional_locacao WHERE id_locacao = X AND id_opcional = Y;

-- Desvinculando locação e pagamento 
UPDATE locacao SET id_pagamento = NULL WHERE id_locacao = X;

-- Remover pagamento 
DELETE FROM pagamento WHERE id_locacao = X;

-- Remover locação
DELETE FROM locacao WHERE id_locacao = X;

-- Remover Veículo
DELETE FROM veiculo WHERE id_veiculo = X;

-- Remover Cartão de Crédito
DELETE FROM cartao_credito WHERE id_cartao_credito = X;

-- Remover CNH
DELETE FROM cnh WHERE id_cnh = X;

-- Remover Clientes 
DELETE FROM cliente WHERE id_cliente = X;

-- Remover Motoristas
DELETE FROM motorista WHERE id_motorista = X;

-- Remover Modelo do Veículo 
DELETE FROM modelo_veiculo WHERE id_modelo = X;

-- Remover Categoria do Veículo
DELETE FROM categoria_veiculo WHERE id_categoria_veiculo = X;

-- Remover Seguro
DELETE FROM seguro WHERE id_seguro = X;

-- Remover Opcional
DELETE FROM opcional WHERE id_opcional = X;

-- Remover Loja
DELETE FROM loja WHERE id_loja = X;

-- Remover Cidade
DELETE FROM cidade WHERE id_cidade = X;

-- Reset do Banco de Dados
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE opcional_locacao;
TRUNCATE TABLE pagamento;
TRUNCATE TABLE locacao;
TRUNCATE TABLE veiculo;
TRUNCATE TABLE cartao_credito;
TRUNCATE TABLE cnh;
TRUNCATE TABLE modelo_veiculo;
TRUNCATE TABLE categoria_veiculo;
TRUNCATE TABLE motorista;
TRUNCATE TABLE cliente;
TRUNCATE TABLE loja;
TRUNCATE TABLE cidade;
TRUNCATE TABLE seguro;
TRUNCATE TABLE opcional;

SET FOREIGN_KEY_CHECKS = 1;

SELECT 'Banco de dados limpo com sucesso!' AS Status;

-- Remover Locação e Pagamento
START TRANSACTION;

UPDATE locacao SET id_pagamento = NULL WHERE id_locacao = 1;

DELETE FROM pagamento WHERE id_locacao = 1;

DELETE FROM opcional_locacao WHERE id_locacao = 1;

DELETE FROM locacao WHERE id_locacao = 1;

COMMIT;
