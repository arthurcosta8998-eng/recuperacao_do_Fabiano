<?php
declare(strict_types=1);

require_once __DIR__ . '/config.php';

/** Conexão PDO com MySQL. */
function conectarMysql(): PDO
{
    if (!extension_loaded('pdo_mysql')) {
        throw new RuntimeException('A extensão PDO_MYSQL não está habilitada no PHP.');
    }

    $host = envv('MYSQL_HOST', '127.0.0.1');
    $port = envv('MYSQL_PORT', '3306');
    $database = envv('MYSQL_DB', 'db_financetec_23556');
    $user = envv('MYSQL_USER', 'root');
    $password = envv('MYSQL_PASS', '');

    $dsn = "mysql:host={$host};port={$port};dbname={$database};charset=utf8mb4";
    return new PDO($dsn, $user, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
}

/** Conexão PDO com Microsoft SQL Server (driver PDO_SQLSRV). */
function conectarSqlServer(): PDO
{
    if (!extension_loaded('pdo_sqlsrv')) {
        throw new RuntimeException('A extensão PDO_SQLSRV não está habilitada. Instale o Microsoft Drivers for PHP for SQL Server compatível com sua versão do PHP.');
    }

    $host = envv('SQLSERVER_HOST', 'localhost');
    $port = envv('SQLSERVER_PORT', '1433');
    $database = envv('SQLSERVER_DB', 'db_financetec_23556');
    $user = envv('SQLSERVER_USER', 'sa');
    $password = envv('SQLSERVER_PASS', '');
    $encrypt = envv('SQLSERVER_ENCRYPT', '1');
    $trustCert = envv('SQLSERVER_TRUST_CERT', '1');

    // SQLSERVER_PORT pode ficar vazio quando a instância é nomeada (ex.: localhost\\SQLEXPRESS).
    $server = $port === '' ? $host : $host . ',' . $port;
    $dsn = "sqlsrv:Server={$server};Database={$database};Encrypt={$encrypt};TrustServerCertificate={$trustCert}";
    return new PDO($dsn, $user, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
}
