<?php
declare(strict_types=1);
require_once __DIR__ . '/conexoes.php';

$mysqlOk = false;
$sqlOk = false;
$mysqlMsg = '';
$sqlMsg = '';

try {
    $db = conectarMysql();
    $db->query('SELECT 1')->fetchColumn();
    $mysqlOk = true;
    $mysqlMsg = 'Conectado ao MySQL.';
} catch (Throwable $e) {
    $mysqlMsg = $e->getMessage();
}

try {
    $dbSql = conectarSqlServer();
    $dbSql->query('SELECT 1')->fetchColumn();
    $sqlOk = true;
    $sqlMsg = 'Conectado ao SQL Server.';
} catch (Throwable $e) {
    $sqlMsg = $e->getMessage();
}
?>
<!doctype html>
<html lang="pt-br">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>FinanceTec - RM 23556</title>
<style>
*{box-sizing:border-box}body{font-family:Arial,sans-serif;background:#f3f5f8;color:#202938;margin:0;padding:28px}
main{max-width:900px;margin:auto}.panel{background:#fff;border-radius:12px;padding:22px;margin:14px 0;box-shadow:0 2px 12px #17203312}
h1{margin:0 0 8px}.muted{color:#657184}.status{padding:12px;border-radius:8px;margin:10px 0}.ok{background:#e7f7ec;color:#176b34}.fail{background:#fff0ef;color:#9b2222}
a{display:inline-block;margin:6px 8px 4px 0;padding:10px 14px;background:#1e4f91;color:#fff;text-decoration:none;border-radius:7px}
</style></head>
<body><main>
<div class="panel"><h1>FinanceTec</h1><p class="muted">Banco de Dados II — RM 23556</p><p>MySQL: limite R$ 22.500,00 · taxa administrativa 8% · base massiva 450.000.</p></div>
<div class="panel"><h2>Teste das duas conexões</h2>
<div class="status <?= $mysqlOk ? 'ok' : 'fail' ?>"><strong>MySQL:</strong> <?= h($mysqlMsg) ?></div>
<div class="status <?= $sqlOk ? 'ok' : 'fail' ?>"><strong>SQL Server:</strong> <?= h($sqlMsg) ?></div>
<p class="muted">O SQL Server precisa do driver PDO_SQLSRV instalado no PHP. A aplicação principal de transações usa MySQL; a conexão SQL Server é usada para validação e benchmark comparativo.</p>
<a href="teste_conexoes.php">Testar conexões</a><a href="nova_transacao.php">Nova transação (MySQL)</a><a href="auditoria.php">Auditoria</a><a href="benchmark_web.php">Benchmark Web</a>
</div>
</main></body></html>
