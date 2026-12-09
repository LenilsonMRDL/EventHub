-- MySQL dump 10.13  Distrib 8.4.13, for Linux (x86_64)
--
-- Host: localhost    Database: eventhub
-- ------------------------------------------------------
-- Server version	8.4.13-0ubuntu0.26.04.1

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `compras`
--

DROP TABLE IF EXISTS `compras`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `compras` (
  `id_compra` int NOT NULL AUTO_INCREMENT,
  `data_compra` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `status` enum('pendente','aprovada','cancelada') NOT NULL DEFAULT 'pendente',
  `id_cliente` int NOT NULL,
  PRIMARY KEY (`id_compra`),
  KEY `idx_compras_cliente` (`id_cliente`),
  KEY `idx_compras_status` (`status`),
  CONSTRAINT `fk_compras_usuarios` FOREIGN KEY (`id_cliente`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `eventos`
--

DROP TABLE IF EXISTS `eventos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `eventos` (
  `id_evento` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(150) NOT NULL,
  `descricao` text,
  `data_evento` datetime NOT NULL,
  `status` enum('agendado','em_andamento','finalizado','cancelado') NOT NULL DEFAULT 'agendado',
  `id_organizador` int NOT NULL,
  `id_local` int NOT NULL,
  PRIMARY KEY (`id_evento`),
  KEY `fk_eventos_organizadores` (`id_organizador`),
  KEY `fk_eventos_locais` (`id_local`),
  KEY `idx_data_evento` (`data_evento`),
  KEY `idx_status_evento` (`status`),
  CONSTRAINT `fk_eventos_locais` FOREIGN KEY (`id_local`) REFERENCES `locais` (`id_local`),
  CONSTRAINT `fk_eventos_organizadores` FOREIGN KEY (`id_organizador`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `ingressos`
--

DROP TABLE IF EXISTS `ingressos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ingressos` (
  `id_ingresso` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `descricao` text,
  `preco` decimal(10,2) NOT NULL,
  `quantidade_total` int NOT NULL,
  `quantidade_disponivel` int NOT NULL,
  `id_evento` int NOT NULL,
  PRIMARY KEY (`id_ingresso`),
  KEY `idx_ingressos_evento` (`id_evento`),
  CONSTRAINT `fk_ingressos_eventos` FOREIGN KEY (`id_evento`) REFERENCES `eventos` (`id_evento`),
  CONSTRAINT `chk_preco` CHECK ((`preco` >= 0)),
  CONSTRAINT `chk_quantidade_disponivel` CHECK (((`quantidade_disponivel` >= 0) and (`quantidade_disponivel` <= `quantidade_total`))),
  CONSTRAINT `chk_quantidade_total` CHECK ((`quantidade_total` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `itens_compra`
--

DROP TABLE IF EXISTS `itens_compra`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `itens_compra` (
  `id_compra` int NOT NULL,
  `id_ingresso` int NOT NULL,
  `quantidade` int NOT NULL,
  `preco_unitario` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_compra`,`id_ingresso`),
  KEY `fk_itens_ingressos` (`id_ingresso`),
  CONSTRAINT `fk_itens_compras` FOREIGN KEY (`id_compra`) REFERENCES `compras` (`id_compra`),
  CONSTRAINT `fk_itens_ingressos` FOREIGN KEY (`id_ingresso`) REFERENCES `ingressos` (`id_ingresso`),
  CONSTRAINT `chk_item_preco` CHECK ((`preco_unitario` >= 0)),
  CONSTRAINT `chk_item_quantidade` CHECK ((`quantidade` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `locais`
--

DROP TABLE IF EXISTS `locais`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `locais` (
  `id_local` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(120) NOT NULL,
  `endereco` varchar(200) NOT NULL,
  `cidade` varchar(100) NOT NULL,
  `estado` char(2) NOT NULL,
  `capacidade` int NOT NULL,
  `descricao` text,
  PRIMARY KEY (`id_local`),
  CONSTRAINT `chk_capacidade` CHECK ((`capacidade` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pagamentos`
--

DROP TABLE IF EXISTS `pagamentos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pagamentos` (
  `id_pagamento` int NOT NULL AUTO_INCREMENT,
  `id_compra` int NOT NULL,
  `metodo` enum('pix','cartao','boleto') NOT NULL,
  `valor` decimal(10,2) NOT NULL,
  `status` enum('pendente','aprovado','recusado','estornado') NOT NULL DEFAULT 'pendente',
  `data_pagamento` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_pagamento`),
  UNIQUE KEY `uq_pagamento_compra` (`id_compra`),
  CONSTRAINT `fk_pagamentos_compras` FOREIGN KEY (`id_compra`) REFERENCES `compras` (`id_compra`),
  CONSTRAINT `chk_valor_pagamento` CHECK ((`valor` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `usuarios`
--

DROP TABLE IF EXISTS `usuarios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuarios` (
  `id_usuario` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `senha_hash` varchar(255) NOT NULL,
  `telefone` varchar(20) DEFAULT NULL,
  `tipo_usuario` enum('cliente','organizador','admin') NOT NULL DEFAULT 'cliente',
  `data_cadastro` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `email` (`email`),
  KEY `idx_tipo_usuario` (`tipo_usuario`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `vw_resumo_eventos`
--

DROP TABLE IF EXISTS `vw_resumo_eventos`;
/*!50001 DROP VIEW IF EXISTS `vw_resumo_eventos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_resumo_eventos` AS SELECT 
 1 AS `id_evento`,
 1 AS `evento`,
 1 AS `data_evento`,
 1 AS `status`,
 1 AS `organizador`,
 1 AS `local`,
 1 AS `cidade`,
 1 AS `qtd_tipos_ingresso`,
 1 AS `total_ingressos`,
 1 AS `ingressos_disponiveis`,
 1 AS `menor_preco`*/;
SET character_set_client = @saved_cs_client;

--
-- Final view structure for view `vw_resumo_eventos`
--

/*!50001 DROP VIEW IF EXISTS `vw_resumo_eventos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_resumo_eventos` AS select `e`.`id_evento` AS `id_evento`,`e`.`nome` AS `evento`,`e`.`data_evento` AS `data_evento`,`e`.`status` AS `status`,`u`.`nome` AS `organizador`,`l`.`nome` AS `local`,`l`.`cidade` AS `cidade`,coalesce(`i`.`qtd_tipos_ingresso`,0) AS `qtd_tipos_ingresso`,coalesce(`i`.`total_ingressos`,0) AS `total_ingressos`,coalesce(`i`.`disponiveis`,0) AS `ingressos_disponiveis`,`i`.`menor_preco` AS `menor_preco` from (((`eventos` `e` join `usuarios` `u` on((`e`.`id_organizador` = `u`.`id_usuario`))) join `locais` `l` on((`e`.`id_local` = `l`.`id_local`))) left join (select `ingressos`.`id_evento` AS `id_evento`,count(0) AS `qtd_tipos_ingresso`,sum(`ingressos`.`quantidade_total`) AS `total_ingressos`,sum(`ingressos`.`quantidade_disponivel`) AS `disponiveis`,min(`ingressos`.`preco`) AS `menor_preco` from `ingressos` group by `ingressos`.`id_evento`) `i` on((`e`.`id_evento` = `i`.`id_evento`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-08 20:02:06
