# recuperacao_do_Fabiano
recuperacao de banco de dados, feito pelo Arthur Mendes Costa 2D.S
FINANCETEC — Projeto de Recuperação BDII — RM 23556
1. Individualização pelo RM
RM informado: 23556. O enunciado usa os três últimos dígitos para os parâmetros individuais:
- D1 = 5 (antepenúltimo dígito, ímpar): bloquear transações acima de R$ 22.500,00.
- D2 = 5 (penúltimo dígito): taxa administrativa = (5 + 3)% = 8%.
- D3 = 6 (último dígito): base massiva = 300.000 + (6 × 25.000) = 450.000 registros.
- Nome do banco exigido: db_financetec_23556 (usa o RM completo, não apenas os três últimos dígitos).
A carga massiva foi dimensionada para que, após a carga pequena de 100 clientes e 500 transações, o total final seja de 450.000 clientes e 450.000 transações em cada SGBD, para que os dois bancos tenham volume comparável e as consultas de junção/agregação possam ser testadas. Essa escolha está explicitada para não esconder como a base foi interpretada.
2. Conteúdo do ZIP
- mysql/: estrutura, função, trigger, view, consultas DQL, carga pequena/massiva, benchmarks e índices para MySQL 8+.
- sqlserver/: estrutura equivalente, função/trigger/view/procedure, consultas T-SQL, carga pequena/massiva, benchmarks e índices para Microsoft SQL Server.
- php/: aplicação PHP com duas conexões PDO separadas no mesmo projeto: conectarMysql() e conectarSqlServer(). A página inicial testa as duas.
3. Ordem de execução — MySQL Workbench
Use MySQL 8.0.18 ou superior (os CHECK são aplicados a partir de 8.0.16 e o arquivo de benchmark usa EXPLAIN ANALYZE, disponível a partir de 8.0.18). Abra os arquivos na ordem:
1. mysql/01_estrutura.sql
2. mysql/02_rotinas_views.sql
3. mysql/03_consultas_dql.sql
4. mysql/04_carga_pequena.sql — insere 100 clientes e 500 transações.
5. mysql/06_benchmark_sem_indices.sql — faça os testes sem índices e anote os resultados da base pequena. O Teste A retorna muitas linhas.
6. mysql/07_indices.sql — crie os índices e repita os Testes B e C para a base pequena.
7. mysql/09_remover_indices.sql — remova os índices antes de medir a base massiva.
8. mysql/05_carga_massiva.sql — pressupõe a carga pequena já executada; acrescenta 449.900 clientes e 449.500 transações, fechando exatamente 450.000 linhas em cada tabela.
9. Repita mysql/06_benchmark_sem_indices.sql para a base massiva sem índices; depois execute mysql/07_indices.sql e repita B e C com índices.
10. mysql/08_testes_excecoes.sql — prepare o cliente bloqueado. Os comandos que provocam erro estão comentados: retire o comentário e execute um por vez para capturar o SQLSTATE 45000 e o erro da WITH CHECK OPTION.
Atenção: para uma comparação limpa de benchmark, anote se cada medição foi feita na base pequena ou na base massiva. O script de carga massiva acrescenta linhas; ele não apaga a base pequena. A carga pode levar tempo e ocupar bastante disco. Não execute duas vezes, a menos que queira duplicar o volume.
4. Ordem de execução — SQL Server Management Studio (SSMS)
Execute na ordem:
1. sqlserver/01_estrutura.sql
2. sqlserver/02_rotinas_views.sql
3. sqlserver/03_consultas_dql.sql
4. sqlserver/04_carga_pequena.sql
5. sqlserver/06_benchmark_sem_indices.sql — habilite Include Actual Execution Plan (Ctrl+M) e registre os resultados da base pequena sem índices.
6. sqlserver/07_indices.sql — crie os índices e repita os Testes B e C para a base pequena.
7. sqlserver/08_remover_indices.sql — remova os índices antes da carga massiva.
8. sqlserver/05_carga_massiva.sql — pressupõe a carga pequena já executada; acrescenta 449.900 clientes e 449.500 transações, fechando exatamente 450.000 linhas em cada tabela.
9. Repita sqlserver/06_benchmark_sem_indices.sql para a base massiva sem índices; depois execute sqlserver/07_indices.sql e repita B e C com índices.
10. sqlserver/09_testes_excecoes.sql prepara o cliente bloqueado e demonstra a exceção da trigger e a restrição da view.
No SQL Server, ON DELETE NO ACTION é o equivalente funcional ao ON DELETE RESTRICT usado no MySQL.
5. Conectar o PHP aos dois bancos
Requisitos
- PHP 8.0 ou superior.
- Extensão PDO_MYSQL habilitada para conectar ao MySQL.
- Para SQL Server, o Microsoft Drivers for PHP for SQL Server e a extensão PDO_SQLSRV correspondentes à versão do PHP, arquitetura e modo TS/NTS, além do Microsoft ODBC Driver for SQL Server. O driver ausente não pode ser resolvido apenas alterando o PHP do projeto: é uma dependência que precisa ser instalada no ambiente local.
- MySQL e SQL Server em execução e os bancos criados com o mesmo nome db_financetec_23556.
Configuração
1. Copie php/.env.example para php/.env (no Windows, copie e renomeie o arquivo).
2. Edite php/.env: informe a senha real do MySQL em MYSQL_PASS e a senha do login SQL Server em SQLSERVER_PASS (ou escolha SQLSERVER_AUTH=windows em ambiente Windows com permissões integradas corretamente configuradas). Nunca cole suas senhas no chat ou no GitHub. Se o usuário MySQL local realmente estiver sem senha, mantenha MYSQL_PASS= e mude MYSQL_ALLOW_EMPTY_PASSWORD=1; essa opção fica desativada por padrão. Para uma instância nomeada do SQL Server (ex.: localhost\SQLEXPRESS), informe esse nome em SQLSERVER_HOST e deixe SQLSERVER_PORT vazio; para uma instância padrão, mantenha a porta TCP (geralmente 1433).
3. Não coloque o arquivo .env no GitHub. O .gitignore já o exclui.
4. Coloque a pasta php dentro da pasta pública do servidor local (por exemplo, htdocs/financetec).
5. Abra http://localhost/financetec/.
6. A página inicial mostra o estado das duas conexões. teste_conexoes.php consulta a versão de cada SGBD.
A conexão é implementada em php/conexoes.php. Os valores ficam no arquivo local php/.env; o projeto não contém nem deve receber as suas senhas:
- conectarMysql(): PDO
- conectarSqlServer(): PDO
A aplicação de nova transação, auditoria e log de fraude usa MySQL conforme a Parte 3 do enunciado. O SQL Server fica conectado no mesmo projeto para comprovar a segunda conexão e permitir a medição comparativa no benchmark_web.php.

Consulte também php/GUIA_ERROS_CONEXAO.txt para o passo a passo de correção das mensagens 1045 do MySQL e de ausência do PDO_SQLSRV.
6. Páginas PHP incluídas
- index.php: testa e apresenta o estado das duas conexões.
- teste_conexoes.php: teste separado de versão/consulta nos dois bancos.
- nova_transacao.php: formulário que consulta clientes e tipos no MySQL; a trigger bloqueia valores acima de R$ 22.500,00 ou cliente bloqueado. O PHP captura o erro e tenta registrá-lo em tbl_log_fraudes.
- auditoria.php: exibe consultas equivalentes às Q2, Q4 e Q6 e as tentativas registradas.
- benchmark_web.php: permite pesquisar por nome nos dois bancos e mede execução + leitura de até 100 linhas com microtime(true).
7. Regras implementadas
A função soma a taxa-base do tipo de operação aos 8% individuais e retorna o valor final da operação (valor original acrescido das taxas). A coluna taxa_aplicada recebe esse retorno, conforme a exigência de preenchimento pela trigger.

O enunciado solicita uma view que filtre clientes ativos e auditoria normal com WITH CHECK OPTION. Para manter a view realmente atualizável no MySQL, tbl_transacoes possui a coluna auxiliar status_cliente_snapshot, preenchida na inserção e sincronizada quando o status do cliente muda. Assim a view de uma única tabela pode aplicar WITH CASCADED CHECK OPTION, que bloqueia alterações que violem os filtros.

O benchmark LIKE '%Silva%' está mantido como pedido. Um índice B-tree comum em nome normalmente não elimina a varredura quando o padrão começa com %; registre esse resultado como parte da análise, em vez de afirmar que o índice necessariamente acelera essa busca.
8. Evidências que ainda precisam ser coletadas no seu computador
Os scripts e páginas estão preparados, mas as medições reais dependem das instalações e do hardware em que você executará o trabalho. Antes de concluir o relatório, capture:
1. Estrutura das cinco tabelas e relacionamentos nos dois SGBDs.
2. Resultado das seis consultas DQL.
3. Teste de bloqueio acima de R$ 22.500,00 e tentativa de cliente bloqueado (SQLSTATE 45000 no MySQL).
4. Tentativa de atualização que viole a WITH CHECK OPTION.
5. Prints dos planos antes e depois dos índices.
6. Tempos em ms para base pequena e massiva, nos dois SGBDs, antes/depois dos índices.
7. Página inicial PHP comprovando as conexões MySQL e SQL Server, além das telas de transação/auditoria/benchmark.
Importante: não foram inventados prints nem tempos. Este pacote contém scripts e código para realizar os testes; os resultados do relatório devem ser os que aparecerem no seu computador.
9. Diagnostico dos erros de conexao apresentados na primeira execucao
A captura enviada pelo aluno mostrou dois erros concretos:
- MySQL — SQLSTATE[HY000] [1045], using password: NO: o PHP tentou autenticar root@`localhost` sem enviar senha. Abra php/.env e preencha MYSQL_PASS com a senha que ja funciona no MySQL Workbench. Se a conta local tiver sido configurada intencionalmente sem senha, a opcao MYSQL_ALLOW_EMPTY_PASSWORD=1 deve ser ativada conscientemente. Nao altere a senha do servidor sem necessidade.
- SQL Server — PDO_SQLSRV ausente: o PHP atual nao carregou o driver PDO da Microsoft. Instale o Microsoft ODBC Driver e o Microsoft Drivers for PHP for SQL Server que correspondam a versao, arquitetura e modo TS/NTS do PHP. Ative a extensao correta no php.ini realmente carregado pelo Apache/servidor e reinicie o processo. O comando php --ini mostra o arquivo de configuracao da linha de comando; o diagnostico web mostra o arquivo do servidor. Eles podem ser diferentes.
Depois de configurar, abra diagnostico.php, confira PDO_MYSQL e PDO_SQLSRV, e so entao abra teste_conexoes.php. O estado esperado e que as duas conexoes apresentem as versoes dos servidores. Se aparecer falha de autenticacao no SQL Server, confira se o login esta habilitado, se o modo de autenticacao SQL esta permitido e se o usuario tem acesso ao banco. Para autenticação integrada no Windows, configure SQLSERVER_AUTH=windows; a identidade do processo Apache/PHP precisa estar autorizada no SQL Server.

O teste da primeira captura nao comprova conexao bem-sucedida. A confirmacao deve ser feita com uma nova captura da pagina de teste apos a configuracao.
10. Referencias tecnicas
- Microsoft Learn. Install the PHP Drivers for SQL Server on Windows. https://learn.microsoft.com/en-us/sql/connect/php/windows-install.
- Microsoft Learn. System Requirements for the PHP SQL Driver. https://learn.microsoft.com/en-us/sql/connect/php/system-requirements-for-the-php-sql-driver.
- PHP. PDO connections. https://www.php.net/manual/en/pdo.connections.php.
- MySQL. MySQL 8.4 Reference Manual: CREATE TRIGGER Statement. https://dev.mysql.com/doc/refman/8.4/en/create-trigger.html.
