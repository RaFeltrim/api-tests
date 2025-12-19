## Comandos reproduzíveis — exemplos/api-tests

Este arquivo documenta os comandos usados para executar o teste de exemplo e gerar logs/resultados de forma reproduzível no Windows.

Pré-requisitos
- Java JDK 11+ instalado e `JAVA_HOME` configurado.
- Executar a partir do diretório raiz do projeto (onde está a pasta `apache-jmeter-5.6.3`).

1) Execução recomendada no PowerShell (a partir do diretório `apache-jmeter-5.6.3\\apache-jmeter-5.6.3`):

```powershell
& '.\\bin\\run_jmeter.bat' -n -t '.\\examples\\api-tests\\sample_api_test_param.jmx' \\
  -l '.\\examples\\api-tests\\results_param.jtl' \\
  -j '.\\examples\\api-tests\\jmeter-run.log' \\
  -Jthreads=1 -Jramp=1 -Jiterations=1 -Jlog_level.jmeter=DEBUG
```

Observações:
- Use `&` no PowerShell para executar scripts `.bat` com parâmetros.
- Ajuste `-Jthreads`, `-Jramp` e `-Jiterations` conforme necessário.

2) Execução a partir de `bin` no `cmd.exe` (modo seguro relativo):

```cmd
cd apache-jmeter-5.6.3\\apache-jmeter-5.6.3\\bin
run_jmeter.bat -n -t "..\\..\\examples\\api-tests\\sample_api_test_param.jmx" \\
  -l "..\\..\\examples\\api-tests\\results_param.jtl" \\
  -j "..\\..\\examples\\api-tests\\jmeter-run.log" \\
  -Jthreads=1 -Jramp=1 -Jiterations=1 -Jlog_level.jmeter=DEBUG
```

3) Execução com wrapper (gera relatório HTML via `-e -o`):

```cmd
examples\\api-tests\\run_param_wrapper.bat 10 5 1
```

Observação sobre o wrapper:
- O wrapper chama `run_jmeter.bat` com `-e -o` (gera dashboard). Se o JTL estiver vazio, o gerador de relatório pode lançar NullPointerException. Para depuração prefira executar sem `-e -o` (ver itens 1 ou 2) e analisar `jmeter-run.log` e o JTL.

Dicas de depuração
- Se receber "file doesn't exist or can't be opened", verifique o diretório corrente e os caminhos relativos. Use caminhos relativos corretos a partir de `bin` ou da raiz.
- No PowerShell, não use `call` — use `&` para executar `.bat` com parâmetros.
- Verifique `examples\\api-tests\\expected_status.csv` para garantir que o CSVDataSet tenha linhas e que `recycle`/`stopThread` estejam configurados conforme esperado.
- Ao investigar ausência de amostras, abra `examples\\api-tests\\jmeter-run.log` e `examples\\api-tests\\results_param.jtl`.

Arquivos gerados esperados
- `examples\\api-tests\\results_param.jtl` — arquivo JTL com cabeçalho + linhas de amostra (ou só cabeçalho se nenhuma amostra executada).
- `examples\\api-tests\\jmeter-run.log` — log do JMeter (útil para erros/stack traces).

Exemplo rápido (linha única cmd via `cmd /c` a partir da raiz):

```cmd
cmd /c "apache-jmeter-5.6.3\\bin\\run_jmeter.bat -n -t apache-jmeter-5.6.3\\examples\\api-tests\\sample_api_test_param.jmx -l apache-jmeter-5.6.3\\examples\\api-tests\\results_param.jtl -j apache-jmeter-5.6.3\\examples\\api-tests\\jmeter-run.log -Jthreads=1 -Jramp=1 -Jiterations=1 -Jlog_level.jmeter=DEBUG"
```

Se quiser, eu posso criar um pequeno script `run-local.cmd` que encapsula o comando correto e torna a reprodução mais simples.

---

**Mudanças aplicadas nesta suíte (resumo)**

- Removido `/status/100` do `expected_status.csv` (caso experimental separado).
- `expected_status.csv` agora tem 3 colunas: `path,expected_status,followRedirects` (valores `true`/`false`).
- Corrigido `CSVDataSet` no JMX (`filename` property) para evitar "Filename must not be null".
- Corrigido `ResultCollector` (atributo `fieldNames` com aspas) para evitar erro XML.
- Adicionado `HTTPSampler.follow_redirects` parametrizado com `${followRedirects}`.
- Substituída a `JSR223Assertion` por uma `ResponseAssertion` que compara `Response Code` com `${expected_status}`.
- Adicionados scripts utilitários:
  - `run-local.cmd` — roda o JMX em modo debug (gera apenas `.jtl` e `jmeter-run.log`).
  - `generate-report-if-data.cmd` — gera dashboard HTML somente se o `.jtl` tiver amostras.

**Recomendações práticas**

- Para uma suíte didática inicial, inclua estes códigos: `200,201,204,301,302,400,401,403,404,500` e mantenha `100` em um arquivo separado para estudos.
- Use `Response Assertion` (campo `Response Code`, tipo `Equals`) para validar códigos esperados — evita regex e é mais robusto.
- Para 4xx/5xx esperados, considere `ignore status` no sampler e valide explicitamente o código com `Response Assertion`.
- Para testes de redirecionamento, decida se a verificação deve validar apenas o 3xx (redirect) ou a jornada até o 200 final; documente a decisão no CSV (`followRedirects`).

**Como executar (rápido)**

```cmd
cd apache-jmeter-5.6.3\apache-jmeter-5.6.3\examples\api-tests
.\run-local.cmd 1 1 1
.\generate-report-if-data.cmd
```

**Manutenção da documentação**

- Este arquivo deve ser o ponto único de verdade para comandos e mudanças nesta pasta `examples/api-tests`.
- Quando eu aplicar alterações nos JMX/CSV/scripts, eu atualizo este README automaticamente. Se você editar arquivos manualmente, atualize este README com o resumo da mudança.

---

Se quiser, crio também `experimental_status.csv` com `/status/100` isolado para exercícios — quer que eu adicione agora?
