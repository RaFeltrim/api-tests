# Exemplos para API testing com JMeter

Esta pasta traz um exemplo simples para você treinar testes de API com o JMeter.

Arquivos:
- `sample_api_test.jmx` — Test Plan com 10 threads fazendo GET em `https://postman-echo.com/get?param1=valor`.
- `run_sample_non_gui.bat` — Script para executar o `.jmx` em modo não-GUI e gerar relatório HTML.
 - `sample_api_test_all_codes.jmx` — Test Plan com vários HTTP Requests para códigos (100,200,201,204,301,302,400,401,403,404,500 etc.).
 - `sample_api_test_broken.jmx` — Arquivo deliberadamente corrompido para testar erros de carregamento.

Como usar:
1. Abrir no GUI (para editar): execute `run_jmeter.bat` na raiz ou abra `examples/api-tests/sample_api_test.jmx` no JMeter GUI.
2. Rodar em non-GUI (gerar relatório): abra um terminal na raiz do projeto e execute:

```bat
examples\api-tests\run_sample_non_gui.bat
```

Ou diretamente com o helper `run_jmeter.bat`:

```bat
run_jmeter.bat -n -t examples\api-tests\sample_api_test.jmx -l examples\api-tests\results.jtl -e -o examples\api-tests\report_html
```

Notas:
- Troque `postman-echo.com` pelo host da sua API e ajuste `path` no `.jmx`.
- Para autenticação, adicione um `HTTP Header Manager` ou `CSV Data Set Config` no `Thread Group`.
- Se for rodar testes maiores, aumente `HEAP` em `bin\jmeter.bat`.

Testes e verificação de códigos HTTP
 - Abra `sample_api_test_all_codes.jmx` no GUI para ver cada `HTTP Request` apontando para `https://httpstat.us/<code>`.
 - Execute o Test Plan e verifique o `View Results Tree` e `Aggregate Report` para ver o `Response Code` retornado para cada amostra.
 - Para simular erro de carregamento do JMX, tente abrir `sample_api_test_broken.jmx` — ele foi intencionalmente corrompido e gerará um erro de parsing.

Guia rápido de HTTP response codes (resumo):
 - 1xx (Informational): indica transferências em progresso (ex: 100 Continue). Geralmente não usadas diretamente em testes de API, mas importantes para protocolos em camadas.
 - 2xx (Success): a requisição foi bem sucedida. Exemplos: 200 OK, 201 Created, 204 No Content.
 - 3xx (Redirection): recurso movido/redirecionamento. Exemplos: 301 Moved Permanently, 302 Found. Verifique headers `Location` quando relevantes.
 - 4xx (Client Error): erro causado pelo cliente (requisição inválida ou não autorizada). Exemplos: 400 Bad Request, 401 Unauthorized, 403 Forbidden, 404 Not Found, 429 Too Many Requests.
 - 5xx (Server Error): erro no lado do servidor. Exemplos: 500 Internal Server Error, 502 Bad Gateway, 503 Service Unavailable, 504 Gateway Timeout.

Como validar códigos no JMeter:
 - No GUI, adicione um `Response Assertion` como filho do `HTTP Request` e defina `Field to Test` = `Response Code`, `Pattern Matching Rules` = `Equals`, e coloque o código esperado (ex: `200`).
 - Em non-GUI, você pode rodar e depois filtrar/inspecionar o arquivo `.jtl` para verificar os `responseCode` salvos.
 - Para testes automatizados, use um `BeanShell PostProcessor` ou `JSR223 PostProcessor` (Groovy) para capturar `prev.getResponseCode()` e falhar a amostra conforme regras personalizadas.

Exemplo de verificação em Groovy (JSR223 PostProcessor):
```
if (prev.getResponseCode() != '200') {
	SampleResult.setSuccessful(false)
	SampleResult.setResponseMessage('Unexpected response code: ' + prev.getResponseCode())
}
```

Use esses arquivos para treinar: abra o `sample_api_test_all_codes.jmx` no GUI para inspecionar cada amostra e rode `sample_api_test_broken.jmx` para ver o erro de parsing.

**Guia Completo de HTTP Response Codes (para estudo e validação no JMeter)**

Visão geral:
- Códigos HTTP indicam o resultado de uma requisição. Agrupam-se por categoria: 1xx–5xx. Para testes de API foque em 2xx (sucesso), 3xx (redirecionamento), 4xx (erro do cliente) e 5xx (erro do servidor).

1xx — Informational
- 100 Continue: o cliente deve continuar (ex.: envio de corpo grande). Raro em testes funcionais.
- 101 Switching Protocols: troca de protocolo (ex.: WebSocket).

2xx — Success
- 200 OK: requisição bem-sucedida, resposta com recurso.
- 201 Created: recurso criado (usado em POST).
- 202 Accepted: aceito para processamento assíncrono.
- 204 No Content: sucesso sem corpo (ex.: DELETE).

Como validar no JMeter:
- Adicione um `Response Assertion` → `Field to Test = Response Code` → `Pattern Matching Rules = Equals` e coloque o código esperado.
- Valide também payload com `JSON Extractor` e `JSR223 Assertion` (Groovy) para checar campos/estrutura.

3xx — Redirection
- 301 Moved Permanently, 302 Found: redirecionamentos. Observe o header `Location` quando necessário.
- 304 Not Modified: cache — respostas sem corpo.

Dicas de teste:
- Em `HTTP Request`, altere `Follow Redirects` / `Auto Redirects` para testar comportamento com/sem seguir redirecionamentos.
- Verifique `Location` com `Response Assertion` em `Response Headers`.

4xx — Client Error
- 400 Bad Request: requisição inválida (payload mal formado).
- 401 Unauthorized: autenticação ausente ou inválida (Bearer/Basic).
- 403 Forbidden: sem permissão apesar de autenticado.
- 404 Not Found: recurso inexistente.
- 429 Too Many Requests: rate limiting.

Como testar:
- Use `CSV Data Set Config` para enviar entradas inválidas e validar mensagens de erro.
- `Response Assertion` sobre `Response Code` e `Response Data` garante que o erro e a mensagem estejam corretos.

5xx — Server Error
- 500 Internal Server Error: erro genérico no servidor.
- 502/503/504: problemas de infraestrutura (gateway, indisponibilidade, timeout).

Dicas:
- Em testes de carga (non-GUI), monitore `responseCode` e latência; gere logs no servidor para diagnosticar.
- Aumente `HEAP` em `bin\\jmeter.bat` para grandes testes se ocorrer OOM.

Nota sobre endpoints de teste
- Em caso de indisponibilidade do `httpstat.us` (ERR_EMPTY_RESPONSE), você pode usar `httpbin.org` como alternativa para simular códigos HTTP. O Test Plan `sample_api_test_all_codes.jmx` foi temporariamente atualizado para usar `httpbin.org/status/<code>` para os exemplos de teste.

Comandos úteis:
```bat
run_jmeter.bat -n -t examples\api-tests\sample_api_test_all_codes.jmx -l examples\api-tests\results.jtl -e -o examples\api-tests\report_html
start examples\api-tests\report_html\index.html
```

Validações dinâmicas com Groovy (JSR223 PostProcessor)
```
def rc = prev.getResponseCode()
if (!['200','201','204'].contains(rc)) {
	prev.setSuccessful(false)
	prev.setResponseMessage('Unexpected response code: ' + rc)
}
```

Boas práticas
- Teste happy paths (2xx) e falhas (4xx/5xx).  Use `View Results Tree` apenas para depuração com poucos threads.
- Para carga, use non-GUI e colete resultados em `.jtl` para análise.
- Automatize asserts em Groovy para lógica complexa e geração clara de falhas.

Diagnóstico de erros de JMX
- `MissingFieldException` ou `XmlPullParserException` indicam campos obsoletos ou XML mal formado. Remova campos incompatíveis ou corrija o XML e reabra no GUI.

Use este guia como seu material de referência enquanto treina com os exemplos da pasta `examples/api-tests`.

Definir `JMETER_HOME` permanentemente (Windows)

Se você encontrar o erro "The JMETER_HOME environment variable is not defined correctly", defina a variável de ambiente do usuário para o diretório raiz do JMeter e acrescente o `bin` ao `PATH`. Exemplo (executar em CMD como usuário):

```bat
setx JMETER_HOME "C:\Users\RafaelFeltrim\Downloads\apache-jmeter-5.6.3\apache-jmeter-5.6.3"
setx PATH "%PATH%;%JMETER_HOME%\bin"
```

Observações:
- Após `setx` feche e reabra o terminal (ou reinicie a sessão) para que as variáveis fiquem disponíveis.
- Para definir a variável para todos os usuários, execute com prompt do Administrador e adicione `/M` (ex: `setx JMETER_HOME "<path>" /M`).
- Você pode verificar o valor definido com:

```bat
reg query "HKCU\Environment" /v JMETER_HOME
echo %JMETER_HOME%
```

Nota: eu já corrigi `JMETER_HOME` e ajustei o `PATH` do usuário neste ambiente de trabalho para apontar para a instalação atual do JMeter.
