-- Active: 1791543223289@@127.0.0.1@3306@smartcoffee_procedures_manfredi
-- Function: Armazena uma rotina criada dentro do MYSQL que recebe parametros, executa uma logica e devolve um valor com RETURN
-- Exemplos de utilização:
-- - Calculo de frete (valor do frete)
-- - Escola (classificar medias com aprovado e reprovado)
-- - Financeiro (calcular juros - valor corrigido)
-- - Estoque (situacao estoque - opcoes de checagem)

-- EX 0: Estrutura básica (modelo)

-- DELIMITER $$
-- CREATE FUNCTION nome_funcao(parametro TIPO)
-- RETURNS TIPO_DE_RETORNO
-- DETERMINISTIC
-- BEGIN
--     -- PROCESSAMENTO
--     RETURN VALOR;
-- END $$
-- DELIMITER ;
-- OBS: RETURNS: informa qual tipo será devolvido. RETURN informa o resultado devolvido.

-- EX 1: Total de item

DELIMITER $$

CREATE FUNCTION calcular_total_item
(p_preco DECIMAL(10,2), p_quantidade INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN p_preco * p_quantidade;
END $$ 

DELIMITER ;

-- OBS: Agora a função pode ser usada como se fosse uma função nativa

SELECT nome, preco, calcular_total_item(preco, 3) AS Total_3_Unidades
FROM produto;

-- Ex 2:

DELIMITER $$

CREATE FUNCTION classificar_fidelidade
(p_pontos INT)
RETURNS varchar(20)
DETERMINISTIC
BEGIN
    IF p_pontos >= 500 THEN
        RETURN 'OURO';
    ELSEIF p_pontos >= 200 THEN
    RETURN 'PRATA';
    ELSE RETURN 'BRONZE';
    END IF;
END $$
DELIMITER ;

SELECT nome, pontos_fidelidade, classificar_fidelidade(pontos_fidelidade) AS Nível
FROM cliente;

-- Ex 3: EXEMPLO COM VARIÁVEL LOCAL

DELIMITER $$

CREATE FUNCTION calcular_desconto
(
    p_valor DECIMAL(10,2),
    p_pontos INT
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_percentual DECIMAL (5,2);
    IF p_pontos >= 500 THEN
        SET v_percentual = 0.10;
    ELSEIF p_pontos >= 200 THEN
        SET v_percentual = 0.05;
    ELSE
        SET v_percentual = 0;
    END IF;
    RETURN p_valor * v_percentual;
END $$

DELIMITER ;

-- OBS: DETERMINISTIC?
-- Uma função marcada como DETERMINISTIC declara que, para os mesmos valores de entrada, o resultado sera o mesmo.

-- Comparações entre FUNCTION x PROCEDURE x VIEW

-- VIEW: SELECT ... FROM view - consulta reutilizável - vw_pedidos_abertos
-- PROCEDUTE: CALL ... - processo com várias etapas - registrar_pedido
-- FUNCTION: dentro da expressão / SELECT - cálculo ou classificação - calcular_desconto

-- ATIVIDADE AMPLIADA - AULAS 14 E 15

-- 1. Function calcular_total_item

DELIMITER $$

CREATE FUNCTION calcular_total_do_item
(p_preco DECIMAL(10,2), p_quantidade INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN p_preco * p_quantidade;
END $$ 

DELIMITER ;

-- 2. Function classificar_fidelidade

DELIMITER $$

CREATE FUNCTION Classificar_a_fidelidade
(p_pontos INT)
RETURNS varchar(20)
DETERMINISTIC
BEGIN
    IF p_pontos >= 500 THEN
        RETURN 'OURO';
    ELSEIF p_pontos >= 200 THEN
    RETURN 'PRATA';
    ELSE RETURN 'BRONZE';
    END IF;
END $$
DELIMITER ;

-- 3. Function calcular_desconto

DELIMITER $$

CREATE FUNCTION Calcular_Descontos
(
    p_preco DECIMAL(10,2),
    p_pontos INT
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_percentual DECIMAL (5,2);
    IF p_pontos >= 500 THEN
        SET v_percentual = 0.10;
    ELSEIF p_pontos >= 200 THEN
        SET v_percentual = 0.05;
    ELSE
        SET v_percentual = 0;
    END IF;
    RETURN p_preco * v_percentual;
END $$

DELIMITER ;

-- 4. Function situacao_estoque

DELIMITER $$

CREATE FUNCTION Situacao_estoque
(p_quantidade INT)
RETURNS varchar(20)
DETERMINISTIC
BEGIN
    IF p_quantidade = 0 THEN
        RETURN 'SEM ESTOQUE';
    ELSEIF p_quantidade <= 5 THEN
        RETURN 'ESTOQUE BAIXO';
    ELSE
        RETURN 'ESTOQUE NORMAL';
    END IF;
END $$

DELIMITER ;

-- 5. Testar todas em SELECT

SELECT calcular_total_do_item(10.00, 3) AS Total_do_item;

SELECT Classificar_a_fidelidade(600) AS Nivel_de_fidelidade;

SELECT Calcular_Descontos(100.00, 500) AS Valor_do_desconto;

SELECT Situacao_estoque(3) AS Situacao_do_estoque;

-- TRIGGERS
-- TRIGGER É UMA ROTINA ASSOCIADA A UMA TABELA QUE É EXECUTADA AUTOMATICAMENTE QUANDO OCORRE UM INSERT, UPDATE, DELETE
-- APLICAÇÕES NO DIA-A-DIA
-- AUDITORIA: REGISTRAR PRECO ANTIGO E NOVO SEMPRE QUE UM PRODUTO MUDA
-- SEGURANÇA: REGISTRAR EXCLUSÕES IMPORTANTES
-- ESTOQUE: IMPEDIR QUANTIDADE NEGATIVA
-- HOSPITAL: REGISTRAR ALTERAÇÕES EM DADOS CRITICOS
-- FINANCEIRA: CRIAR HISTORICO DE MUDANCA DE STATUS DE PAGAMENTO

-- EX 1: AUDITORIA DE PRECO

CREATE TABLE AUDITORIA_PRECO (
    ID_AUDITORIA INT AUTO_INCREMENT,
    ID_PRODUTO INT NOT NULL,
    PRECO_ANTERIOR DECIMAL(10,2),
    PRECO_NOVO DECIMAL(10,2),
    ALTERADO_EM DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT PK_ID_AUDITORIA PRIMARY KEY (ID_AUDITORIA),
    CONSTRAINT FK_PRODUTO FOREIGN KEY (ID_PRODUTO) REFERENCES PRODUTO (ID_PRODUTO)
);

DELIMITER $$

CREATE TRIGGER TRG_PRODUTO_PRECO_UPDATE
AFTER UPDATE ON PRODUTO
FOR EACH ROW
BEGIN
    IF OLD.PRECO <> NEW.PRECO THEN
        INSERT INTO AUDITORIA_PRECO (ID_PRODUTO, PRECO_ANTERIOR, PRECO_NOVO)
        VALUES (NEW.ID_PRODUTO, OLD.PRECO, NEW.PRECO);
        END IF;
END $$

DELIMITER ;

SELECT ID_PRODUTO, NOME, PRECO FROM PRODUTO
WHERE ID_PRODUTO = 1;

UPDATE PRODUTO
SET PRECO = 10.50
WHERE ID_PRODUTO = 1;

SELECT * FROM AUDITORIA_PRECO
ORDER BY ID_AUDITORIA DESC;

-- OBS: BOA PRÁTICA - SEMPRE MOSTRE O ESTADO ANTES (BEFORE), EXECUTE A MUDANÇA E DEPOIS CONSULTE O ESTADO DEPOIS (AFTER)
-- BEFORE antes de gravar validar o estoque negativo
-- AFTER depois de gravar registrar histórico/auditoria
-- INSERT (OLD não) (NEW sim)
-- UPDATE (OLD sim) (NEW sim)
-- DELETE (OLD sim) (NEW não)

-- EX 2 - VALIDAÇÃO AUTOMÁTICA COM SIGNAL

DELIMITER $$

CREATE TRIGGER TRG_ESTOQUE_BEFORE_UPDATE
BEFORE UPDATE ON ESTOQUE
FOR EACH ROW
BEGIN
    IF NEW.QUANTIDADE < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ESTOQUE NAO PODE FICAR NEGATIVO';
    END IF;
END $$

DELIMITER ;

-- EX 3: BEFORE INSERT - ANTES DE INSERIR DADOS

DELIMITER $$

CREATE TRIGGER TRG_PRODUTO_BEFORE_INSERT
BEFORE INSERT ON PRODUTO
FOR EACH ROW
BEGIN
    IF NEW.PRECO <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'PREÇO DEVE SER MAIOR QUE ZERO';
    END IF;
END $$

DELIMITER ;

SELECT * FROM PRODUTO;

-- INSERT INTO PRODUTO (ID_CATEGORIA, NOME, PRECO, ATIVO) VALUES (1, 'CAFÉ AMERICANO', -2.00, TRUE);

-- Ex 4: EXCLUSÃO DE REGISTRO - AFTER DELETE

CREATE TABLE LOG_EXCLUSAO_PRODUTO_EXEMPLO
(
    ID_LOG INT AUTO_INCREMENT,
    ID_PRODUTO INT,
    NOME_PRODUTO VARCHAR(120),
    EXCLUIDO_EM DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT PK_ID_LOG_EXEMPLO PRIMARY KEY (ID_LOG)
);

DELIMITER $$

CREATE TRIGGER TRG_PRODUTO_AFTER_DELETE_EXEMPLO
AFTER DELETE ON PRODUTO
FOR EACH ROW
BEGIN
    INSERT INTO LOG_EXCLUSAO_PRODUTO_EXEMPLO (ID_PRODUTO, NOME_PRODUTO)
    VALUES (OLD.ID_PRODUTO, OLD.NOME);
END $$

DELIMITER ;

SELECT * FROM LOG_EXCLUSAO_PRODUTO_EXEMPLO;

-- 6. Criar auditoria_preco

CREATE TABLE AUDITORIA_PRECOS(
    ID_AUDITORIA INT AUTO_INCREMENT,
    ID_PRODUTO INT NOT NULL,
    PRECO_ANTERIOR DECIMAL(10,2),
    PRECO_NOVO DECIMAL(10,2),
    ALTERADO_EM DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT PK_AUDITORIA_PRECOS PRIMARY KEY (ID_AUDITORIA),
    CONSTRAINT FK_AUDITORIA_PRECOS_PRODUTO FOREIGN KEY (ID_PRODUTO) REFERENCES PRODUTO (ID_PRODUTO)
);

-- 7. Trigger AFTER UPDATE de preço

DELIMITER $$

CREATE TRIGGER TRG_PRODUTOS_PRECO_UPDATE
AFTER UPDATE ON PRODUTO
FOR EACH ROW
BEGIN
    IF OLD.PRECO <> NEW.PRECO THEN
        INSERT INTO AUDITORIA_PRECOS (ID_PRODUTO, PRECO_ANTERIOR, PRECO_NOVO)
        VALUES (NEW.ID_PRODUTO, OLD.PRECO, NEW.PRECO);
    END IF;
END $$

DELIMITER ;

-- 8. Trigger BEFORE UPDATE impedindo estoque negativo

DELIMITER $$

CREATE TRIGGER TRG_ESTOQUE_BEFORE_UPDATE_ATIVIDADE
BEFORE UPDATE ON ESTOQUE
FOR EACH ROW
BEGIN
    IF NEW.QUANTIDADE < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ESTOQUE NAO PODE FICAR NEGATIVO';
    END IF;
END $$

DELIMITER ;

-- 9. Criar log_exclusao_produto

CREATE TABLE LOG_EXCLUSAO_PRODUTO
(
    ID_LOG INT AUTO_INCREMENT,
    ID_PRODUTO INT,
    NOME_PRODUTO VARCHAR(120),
    EXCLUIDO_EM DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT PK_LOG_EXCLUSAO_PRODUTO PRIMARY KEY (ID_LOG)
);


-- 10. Trigger AFTER DELETE

DELIMITER $$

CREATE TRIGGER TRG_PRODUTO_AFTER_DELETE
AFTER DELETE ON PRODUTO
FOR EACH ROW
BEGIN
    INSERT INTO LOG_EXCLUSAO_PRODUTO (ID_PRODUTO, NOME_PRODUTO)
    VALUES (OLD.ID_PRODUTO, OLD.NOME);
END $$

DELIMITER ;



-- 11. Demonstrar operação bloqueada


UPDATE ESTOQUE
SET QUANTIDADE = -1
WHERE ID_PRODUTO = 1;



-- 12. Demonstrar histórico gerado automaticamente

UPDATE PRODUTO
SET PRECO = 10.60
WHERE ID_PRODUTO = 1;

SELECT * FROM AUDITORIA_PRECOS
ORDER BY ID_AUDITORIA DESC;



-- 13. SHOW TRIGGERS

SHOW TRIGGERS;



-- 14. SHOW CREATE TRIGGER

SHOW CREATE TRIGGER TRG_PRODUTOS_PRECO_UPDATE;



-- 15. Explique: Function x Procedure x View x Trigger

-- FUNCTION: recebe valores, calcula e retorna um resultado; pode ser usada em um SELECT.
-- PROCEDURE: executa um conjunto de comandos e e chamada com CALL.
-- VIEW: guarda uma consulta SELECT para reutilizar como uma tabela.
-- TRIGGER: executa automaticamente quando ocorre INSERT, UPDATE ou DELETE em uma tabela.



-- 16. Cite 3 regras em que CHECK/UNIQUE/FK seriam melhores que Trigger

-- CHECK: impedir que o preco ou a quantidade sejam menores que zero.
-- UNIQUE: impedir que dois clientes tenham o mesmo e-mail.
-- FOREIGN KEY: garantir que o id_categoria de um produto exista na tabela categoria.
