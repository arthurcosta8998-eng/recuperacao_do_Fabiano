<?php
declare(strict_types=1);
require_once __DIR__ . '/conexoes.php';
$busca = trim((string)($_GET['nome'] ?? 'Silva'));
$banco = (string)($_GET['banco'] ?? 'mysql');
if (!in_array($banco, ['mysql', 'sqlserver'], true)) $banco = 'mysql';
$resultados = [];
$tempoMs = null;
$erro = '';
if (isset($_GET['executar'])) {
    try {
        $pdo = $banco === 'mysql' ? conectarMysql() : conectarSqlServer();
        $inicio = microtime(true);
        if ($banco === 'mysql') {
            $stmt = $pdo->prepare('SELECT id, nome, email FROM tbl_clientes WHERE nome LIKE :busca ORDER BY id LIMIT 100');
            $stmt->execute([':busca' => '%' . $busca . '%']);
        } else {
            $stmt = $pdo->prepare('SELECT TOP (100) id, nome, email FROM dbo.tbl_clientes WHERE nome LIKE :busca ORDER BY id');
            $stmt->execute([':busca' => '%' . $busca . '%']);
        }
        $resultados = $stmt->fetchAll();
        $tempoMs = (microtime(true) - $inicio) * 1000;
    } catch (Throwable $e) {
        $erro = $e->getMessage();
    }
}
?>
<!doctype html><html lang="pt-br"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Benchmark Web</title>
<style>body{font-family:Arial;background:#f3f5f8;padding:24px;color:#202938}.wrap{max-width:900px;margin:auto;background:#fff;padding:24px;border-radius:12px}input,select{padding:10px;border:1px solid #cbd2dc;border-radius:7px;margin:4px}button{padding:11px 16px;background:#1e4f91;color:white;border:0;border-radius:7px}table{border-collapse:collapse;width:100%;margin-top:16px}td,th{border:1px solid #d8dee8;padding:8px;text-align:left}.erro{background:#fff0ef;color:#9b2222;padding:12px;border-radius:8px}a{color:#1e4f91}</style></head>
<body><div class="wrap"><h1>Monitor de Performance Web</h1><p>O cronômetro inclui a execução e a leitura dos até 100 resultados, medidos com <code>microtime(true)</code>.</p>
<form method="get"><label>Banco <select name="banco"><option value="mysql" <?= $banco==='mysql'?'selected':'' ?>>MySQL</option><option value="sqlserver" <?= $banco==='sqlserver'?'selected':'' ?>>SQL Server</option></select></label>
<label>Nome contém <input name="nome" value="<?= h($busca) ?>"></label><button name="executar" value="1">Executar busca</button></form>
<?php if($erro!==''): ?><p class="erro"><?= h($erro) ?></p><?php endif; ?>
<?php if($tempoMs!==null): ?><h2>Tempo medido: <?= number_format($tempoMs,3,',','.') ?> ms</h2><p>Banco: <?= h(strtoupper($banco)) ?> · Linhas retornadas: <?= count($resultados) ?></p>
<table><thead><tr><th>ID</th><th>Nome</th><th>E-mail</th></tr></thead><tbody><?php foreach($resultados as $r): ?><tr><td><?= h($r['id']) ?></td><td><?= h($r['nome']) ?></td><td><?= h($r['email']) ?></td></tr><?php endforeach; ?></tbody></table><?php endif; ?>
<p><a href="index.php">Início</a></p></div></body></html>
