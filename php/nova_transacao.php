<?php
declare(strict_types=1);
session_start();
require_once __DIR__ . '/conexoes.php';

if (empty($_SESSION['csrf_financetec'])) {
    $_SESSION['csrf_financetec'] = bin2hex(random_bytes(32));
}
$mensagem = '';
$tipoMensagem = 'ok';
$clientes = [];
$tipos = [];

try {
    $pdo = conectarMysql();
    $clientes = $pdo->query("SELECT id, nome, status_conta FROM tbl_clientes ORDER BY nome LIMIT 500")->fetchAll();
    $tipos = $pdo->query("SELECT id, descricao FROM tbl_tipos_operacao ORDER BY id")->fetchAll();

    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        $token = (string)($_POST['csrf'] ?? '');
        if (!hash_equals($_SESSION['csrf_financetec'], $token)) {
            throw new RuntimeException('Requisição inválida. Atualize a página e tente novamente.');
        }

        $idCliente = filter_input(INPUT_POST, 'id_cliente', FILTER_VALIDATE_INT);
        $idTipo = filter_input(INPUT_POST, 'id_tipo', FILTER_VALIDATE_INT);
        $valor = filter_input(INPUT_POST, 'valor', FILTER_VALIDATE_FLOAT);
        if (!$idCliente || !$idTipo || $valor === false || $valor === null || $valor <= 0) {
            throw new InvalidArgumentException('Informe cliente, operação e um valor maior que zero.');
        }

        try {
            $pdo->beginTransaction();
            $stmt = $pdo->prepare('INSERT INTO tbl_transacoes (id_cliente, id_tipo, valor) VALUES (:cliente, :tipo, :valor)');
            $stmt->execute([':cliente' => $idCliente, ':tipo' => $idTipo, ':valor' => $valor]);
            $idTransacao = (int)$pdo->lastInsertId();
            $pdo->commit();
            $mensagem = "Transação #{$idTransacao} registrada. A taxa foi calculada pela Stored Function e pela Trigger do MySQL.";
            $tipoMensagem = 'ok';
        } catch (PDOException $e) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            $detalhe = $e->errorInfo[2] ?? $e->getMessage();
            // Registra tentativa recusada sem esconder a mensagem que veio do banco.
            try {
                $log = $pdo->prepare('INSERT INTO tbl_log_fraudes (id_cliente, valor_tentado, motivo, usuario_mysql) VALUES (:cliente, :valor, :motivo, CURRENT_USER())');
                $log->execute([
                    ':cliente' => $idCliente,
                    ':valor' => $valor,
                    ':motivo' => substr((string)$detalhe, 0, 500),
                ]);
            } catch (Throwable $logError) {
                $detalhe .= ' | Aviso: não foi possível gravar o log: ' . $logError->getMessage();
            }
            $mensagem = (string)$detalhe;
            $tipoMensagem = 'erro';
        }
    }
} catch (Throwable $e) {
    $mensagem = $e->getMessage();
    $tipoMensagem = 'erro';
}
?>
<!doctype html><html lang="pt-br"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Nova transação</title>
<style>body{font-family:Arial;background:#f3f5f8;padding:24px;color:#202938}.wrap{max-width:720px;margin:auto;background:#fff;padding:24px;border-radius:12px}label{display:block;margin:14px 0 6px}input,select{width:100%;padding:11px;border:1px solid #cbd2dc;border-radius:7px}button{margin-top:18px;padding:12px 18px;background:#1e4f91;color:#fff;border:0;border-radius:7px;cursor:pointer}.msg{padding:12px;border-radius:8px;margin:12px 0}.ok{background:#e7f7ec;color:#176b34}.erro{background:#fff0ef;color:#9b2222}a{color:#1e4f91}</style></head>
<body><div class="wrap"><h1>Terminal de Transações</h1><p>Regra individual: bloqueio acima de R$ 22.500,00. Taxa administrativa: 8%.</p>
<?php if ($mensagem !== ''): ?><div class="msg <?= h($tipoMensagem) ?>"><?= h($mensagem) ?></div><?php endif; ?>
<form method="post">
<input type="hidden" name="csrf" value="<?= h($_SESSION['csrf_financetec']) ?>">
<label for="id_cliente">Cliente</label><select name="id_cliente" id="id_cliente" required><option value="">Selecione</option>
<?php foreach ($clientes as $cliente): ?><option value="<?= h($cliente['id']) ?>"><?= h($cliente['nome']) ?> — <?= h($cliente['status_conta']) ?></option><?php endforeach; ?>
</select>
<label for="id_tipo">Tipo de operação</label><select name="id_tipo" id="id_tipo" required><option value="">Selecione</option>
<?php foreach ($tipos as $tipo): ?><option value="<?= h($tipo['id']) ?>"><?= h($tipo['descricao']) ?></option><?php endforeach; ?>
</select>
<label for="valor">Valor da transação (R$)</label><input type="number" name="valor" id="valor" min="0.01" max="999999999" step="0.01" required>
<button type="submit">Registrar transação</button></form>
<p><a href="index.php">Início</a> · <a href="auditoria.php">Auditoria</a></p></div></body></html>
