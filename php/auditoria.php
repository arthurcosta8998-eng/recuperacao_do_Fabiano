<?php
declare(strict_types=1);
require_once __DIR__ . '/conexoes.php';
$erro = '';
$q2 = $q4 = $q6 = $logs = [];
try {
    $pdo = conectarMysql();
    $q2 = $pdo->query("SELECT a.cidade, c.nome AS cliente, t.id, op.descricao AS operacao, t.valor, t.data_hora FROM tbl_agencias a INNER JOIN tbl_clientes c ON c.id_agencia=a.id INNER JOIN tbl_transacoes t ON t.id_cliente=c.id INNER JOIN tbl_tipos_operacao op ON op.id=t.id_tipo WHERE t.valor BETWEEN 100 AND 10000 AND op.descricao IN ('PIX','TED') ORDER BY t.data_hora DESC LIMIT 50")->fetchAll();
    $q4 = $pdo->query("SELECT a.cidade, op.descricao AS operacao, COUNT(t.id) AS quantidade, SUM(t.valor) AS soma, AVG(t.valor) AS media, MAX(t.valor) AS maior FROM tbl_agencias a INNER JOIN tbl_clientes c ON c.id_agencia=a.id INNER JOIN tbl_transacoes t ON t.id_cliente=c.id INNER JOIN tbl_tipos_operacao op ON op.id=t.id_tipo GROUP BY a.cidade, op.descricao HAVING AVG(t.valor)>2000 ORDER BY media DESC LIMIT 50")->fetchAll();
    $q6 = $pdo->query("SELECT v.id, v.id_cliente, op.descricao AS operacao, v.valor, v.taxa_aplicada, fn_calcular_custo_operacao(v.valor,op.taxa_base) AS total_recalculado FROM vw_operacoes_validas v INNER JOIN tbl_tipos_operacao op ON op.id=v.id_tipo ORDER BY v.data_hora DESC LIMIT 50")->fetchAll();
    $logs = $pdo->query("SELECT id_log,id_cliente,valor_tentado,motivo,data_tentativa,usuario_mysql FROM tbl_log_fraudes ORDER BY data_tentativa DESC LIMIT 50")->fetchAll();
} catch (Throwable $e) {
    $erro = $e->getMessage();
}
function tabela(string $titulo, array $linhas): void {
    echo '<h2>' . h($titulo) . '</h2>';
    if (!$linhas) { echo '<p>Nenhum registro encontrado (ou a consulta ainda não foi executada).</p>'; return; }
    echo '<div style="overflow:auto"><table><thead><tr>';
    foreach (array_keys($linhas[0]) as $coluna) echo '<th>' . h($coluna) . '</th>';
    echo '</tr></thead><tbody>';
    foreach ($linhas as $linha) { echo '<tr>'; foreach ($linha as $valor) echo '<td>' . h($valor) . '</td>'; echo '</tr>'; }
    echo '</tbody></table></div>';
}
?>
<!doctype html><html lang="pt-br"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Auditoria</title>
<style>body{font-family:Arial;background:#f3f5f8;padding:24px;color:#202938}.wrap{max-width:1100px;margin:auto;background:#fff;padding:24px;border-radius:12px}table{border-collapse:collapse;width:100%;font-size:13px}th,td{border:1px solid #d8dee8;padding:8px;text-align:left}th{background:#edf1f6}.erro{background:#fff0ef;color:#9b2222;padding:12px;border-radius:8px}a{color:#1e4f91}</style></head>
<body><div class="wrap"><h1>Painel de Auditoria</h1><?php if($erro!==''): ?><p class="erro"><?= h($erro) ?></p><?php endif; ?>
<?php tabela('Q2 — Junção das quatro tabelas', $q2); ?>
<?php tabela('Q4 — Agregação por cidade e operação', $q4); ?>
<?php tabela('Q6 — View e Stored Function', $q6); ?>
<?php tabela('Tentativas bloqueadas — tbl_log_fraudes', $logs); ?>
<p><a href="index.php">Início</a> · <a href="nova_transacao.php">Nova transação</a></p></div></body></html>
