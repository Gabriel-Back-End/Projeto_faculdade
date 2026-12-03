<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" isELIgnored="true" %>
<%@ page import="java.sql.*, java.math.BigDecimal, java.math.RoundingMode" %>
<%!
    // ===== CONFIGURAÇÃO DO BANCO =====
    // Configuração padrão do XAMPP: usuário "root" sem senha.
    // Se você definiu uma senha no MySQL, coloque em DB_PASS.
    private static final String DB_URL  = "jdbc:mysql://localhost:3306/pezzo_db"
            + "?useSSL=false&allowPublicKeyRetrieval=true&characterEncoding=UTF-8&serverTimezone=America/Sao_Paulo";
    private static final String DB_USER = "root";
    private static final String DB_PASS = "";

    // Deixe true enquanto estiver testando: mostra o erro real do banco na tela.
    // Quando tudo funcionar, troque para false.
    private static final boolean DEBUG = true;

    // ===== FUNÇÕES AUXILIARES =====
    private String limpar(String s, int max) {
        if (s == null) return "";
        s = s.trim();
        return s.length() > max ? s.substring(0, max) : s;
    }

    private String esc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"")
                .replace("\n", "\\n").replace("\r", "").replace("\t", " ");
    }

    private String resposta(boolean ok, String mensagem, int id, BigDecimal total) {
        return "{\"ok\":" + ok
                + ",\"mensagem\":\"" + esc(mensagem) + "\""
                + ",\"id\":" + id
                + ",\"total\":" + (total == null ? "0" : total.toPlainString()) + "}";
    }
%>
<%
    request.setCharacterEncoding("UTF-8");

    // Só aceita POST
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.setStatus(405);
        out.print(resposta(false, "Método não permitido.", 0, null));
        return;
    }

    // ===== 1) LÊ OS DADOS DO FORMULÁRIO =====
    String nome      = limpar(request.getParameter("nome"), 60);
    String entrega   = limpar(request.getParameter("entrega"), 30);
    String endereco  = limpar(request.getParameter("endereco"), 255);
    String pagamento = limpar(request.getParameter("pagamento"), 30);
    String troco     = limpar(request.getParameter("troco"), 40);
    String obsGeral  = limpar(request.getParameter("obsGeral"), 1000);

    String[] sabores    = request.getParameterValues("sabor");
    String[] tamanhos   = request.getParameterValues("tamanho");
    String[] qtds       = request.getParameterValues("qtd");
    String[] removidos  = request.getParameterValues("removidos");
    String[] obsItens   = request.getParameterValues("obsItem");

    // ===== 2) VALIDAÇÕES (mesmas regras do formulário) =====
    String erro = null;
    if (nome.isEmpty()) {
        erro = "Informe seu nome.";
    } else if (!entrega.equals("Entrega") && !entrega.equals("Retirada no local")) {
        erro = "Forma de recebimento inválida.";
    } else if (entrega.equals("Entrega") && endereco.isEmpty()) {
        erro = "Informe o endereço de entrega.";
    } else if (!(pagamento.equals("Pix") || pagamento.equals("Cartão de crédito")
            || pagamento.equals("Cartão de débito") || pagamento.equals("Dinheiro"))) {
        erro = "Forma de pagamento inválida.";
    } else if (sabores == null || sabores.length == 0) {
        erro = "Adicione pelo menos uma pizza.";
    } else if (tamanhos == null || qtds == null || removidos == null || obsItens == null
            || tamanhos.length != sabores.length || qtds.length != sabores.length
            || removidos.length != sabores.length || obsItens.length != sabores.length) {
        erro = "Dados do pedido incompletos.";
    }

    if (erro != null) {
        response.setStatus(400);
        out.print(resposta(false, erro, 0, null));
        return;
    }

    // Retirada no local não tem endereço; só Dinheiro tem troco
    if (entrega.equals("Retirada no local")) endereco = null;
    if (!pagamento.equals("Dinheiro") || troco.isEmpty()) troco = null;
    if (obsGeral.isEmpty()) obsGeral = null;

    // ===== 3) GRAVA NO BANCO (tudo em uma transação) =====
    Connection con = null;
    try {
        // Aceita o driver novo (8.x) e o antigo (5.x, como o do seu projeto)
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            Class.forName("com.mysql.jdbc.Driver");
        }
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
        con.setAutoCommit(false);

        // 3.1) Cliente
        int idCliente;
        try (PreparedStatement ps = con.prepareStatement(
                "INSERT INTO cliente (nome) VALUES (?)", Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, nome);
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                rs.next();
                idCliente = rs.getInt(1);
            }
        }

        // 3.2) Pedido (o total é atualizado no final)
        int idPedido;
        try (PreparedStatement ps = con.prepareStatement(
                "INSERT INTO pedido (id_cliente, forma_recebimento, endereco_entrega, forma_pagamento, "
                + "troco_para, observacao_geral, valor_total) VALUES (?, ?, ?, ?, ?, ?, 0)",
                Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, idCliente);
            ps.setString(2, entrega);
            ps.setString(3, endereco);
            ps.setString(4, pagamento);
            ps.setString(5, troco);
            ps.setString(6, obsGeral);
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                rs.next();
                idPedido = rs.getInt(1);
            }
        }

        // 3.3) Itens: o PREÇO É BUSCADO AQUI no servidor (tabela preco_pizza) (nunca confie no preço vindo do navegador)
        BigDecimal total = BigDecimal.ZERO;

        try (PreparedStatement psPizza = con.prepareStatement(
                     "SELECT id_pizza, preco_base FROM pizza WHERE sabor = ?");
             PreparedStatement psTam = con.prepareStatement(
                     "SELECT id_tamanho, fator_preco FROM tamanho WHERE nome = ?");
             PreparedStatement psPreco = con.prepareStatement(
                     "SELECT preco FROM preco_pizza WHERE id_pizza = ? AND id_tamanho = ?");
             PreparedStatement psItem = con.prepareStatement(
                     "INSERT INTO item_pedido (id_pedido, id_pizza, id_tamanho, quantidade, preco_unitario, "
                     + "ingredientes_removidos, observacao) VALUES (?, ?, ?, ?, ?, ?, ?)")) {

            for (int i = 0; i < sabores.length; i++) {
                // sabor
                psPizza.setString(1, sabores[i]);
                int idPizza;
                BigDecimal precoBase;
                try (ResultSet rs = psPizza.executeQuery()) {
                    if (!rs.next()) throw new IllegalArgumentException("Sabor inválido: " + limpar(sabores[i], 40));
                    idPizza = rs.getInt("id_pizza");
                    precoBase = rs.getBigDecimal("preco_base");
                }

                // tamanho
                psTam.setString(1, tamanhos[i]);
                int idTamanho;
                BigDecimal fator;
                try (ResultSet rs = psTam.executeQuery()) {
                    if (!rs.next()) throw new IllegalArgumentException("Tamanho inválido: " + limpar(tamanhos[i], 40));
                    idTamanho = rs.getInt("id_tamanho");
                    fator = rs.getBigDecimal("fator_preco");
                }

                // quantidade (1 a 20)
                int qtd;
                try {
                    qtd = Integer.parseInt(qtds[i].trim());
                } catch (NumberFormatException e) {
                    throw new IllegalArgumentException("Quantidade inválida.");
                }
                if (qtd < 1 || qtd > 20) throw new IllegalArgumentException("Quantidade deve ser de 1 a 20.");

                // preço por sabor e tamanho, cadastrado na tabela preco_pizza (cardápio)
                psPreco.setInt(1, idPizza);
                psPreco.setInt(2, idTamanho);
                BigDecimal precoUnit;
                try (ResultSet rs = psPreco.executeQuery()) {
                    if (!rs.next()) throw new IllegalArgumentException("Preço não cadastrado para " + limpar(sabores[i], 40) + " (" + limpar(tamanhos[i], 40) + ").");
                    precoUnit = rs.getBigDecimal("preco").setScale(2, RoundingMode.HALF_UP);
                }
                total = total.add(precoUnit.multiply(BigDecimal.valueOf(qtd)));

                String rem = limpar(removidos[i], 500);
                String obs = limpar(obsItens[i], 255);

                psItem.setInt(1, idPedido);
                psItem.setInt(2, idPizza);
                psItem.setInt(3, idTamanho);
                psItem.setInt(4, qtd);
                psItem.setBigDecimal(5, precoUnit);
                psItem.setString(6, rem.isEmpty() ? null : rem);
                psItem.setString(7, obs.isEmpty() ? null : obs);
                psItem.executeUpdate();
            }
        }

        // 3.4) Atualiza o total do pedido
        try (PreparedStatement ps = con.prepareStatement(
                "UPDATE pedido SET valor_total = ? WHERE id_pedido = ?")) {
            ps.setBigDecimal(1, total);
            ps.setInt(2, idPedido);
            ps.executeUpdate();
        }

        con.commit();
        out.print(resposta(true, "Pedido registrado com sucesso!", idPedido, total));

    } catch (IllegalArgumentException e) {
        // Erro de validação (sabor/tamanho/quantidade inválidos)
        if (con != null) { try { con.rollback(); } catch (SQLException ignore) {} }
        response.setStatus(400);
        out.print(resposta(false, e.getMessage(), 0, null));

    } catch (Exception e) {
        // Erro interno: registra no log do servidor e devolve mensagem genérica
        if (con != null) { try { con.rollback(); } catch (SQLException ignore) {} }
        application.log("Erro ao salvar pedido", e);
        response.setStatus(500);
        String detalhe = DEBUG ? " [" + e.getClass().getName() + ": " + e.getMessage() + "]" : "";
        out.print(resposta(false, "Não foi possível registrar o pedido. Tente novamente." + detalhe, 0, null));

    } finally {
        if (con != null) { try { con.close(); } catch (SQLException ignore) {} }
    }
%>