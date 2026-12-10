<?php
declare(strict_types=1);
require_once __DIR__ . '/conexoes.php';

$results = [];
try {
    $pdo = conectarMysql();
    $version = (string)$pdo->query('SELECT VERSION()')->fetchColumn();
    $results[] = ['MySQL', true, 'Conexão estabelecida. Versão: ' . $version];
} catch (Throwable $e) {
    $results[] = ['MySQL', false, $e->getMessage()];
}
try {
    $pdo = conectarSqlServer();
    $version = (string)$pdo->query('SELECT @@VERSION')->fetchColumn();
    $results[] = ['SQL Server', true, substr($version, 0, 180)];
} catch (Throwable $e) {
    $results[] = ['SQL Server', false, $e->getMessage()];
}
?>
<!doctype html><html lang="pt-br"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Teste de conexões</title>
<style>body{font-family:Arial;background:#f3f5f8;padding:25px;color:#202938}.wrap{max-width:800px;margin:auto;background:#fff;padding:24px;border-radius:12px}.row{padding:14px;margin:10px 0;border-radius:8px}.ok{background:#e7f7ec}.fail{background:#fff0ef}a{color:#1e4f91}</style></head>
<body><div class="wrap"><h1>Teste de conexão - FinanceTec</h1>
<?php foreach ($results as [$name,$ok,$message]): ?>
<div class="row <?= $ok ? 'ok' : 'fail' ?>"><strong><?= h($name) ?> — <?= $ok ? 'OK' : 'FALHOU' ?></strong><p><?= h($message) ?></p></div>
<?php endforeach; ?>
<p><a href="index.php">Voltar ao início</a></p></div></body></html>
