# Simulador CBS/IBS

Uma tela simples e amigável para a **Calculadora de Tributos da Reforma Tributária do Consumo (RTC)** da Receita Federal, versão offline `calculadora-rtc-regime-regular`. Ela substitui o uso do Swagger no dia a dia.

## O que tem

- **Simular**: formulário em 2 passos (quando/onde e o que está sendo vendido), com listas de UF, município, CST e classificação tributária com descrição.
- **Descrição automática do NCM/NBS** enquanto você digita. Quando o produto paga **Imposto Seletivo**, o app já sugere a CST/classificação do IS e a base de cálculo.
- **Alíquotas nominais (2027+)** preenchidas com as alíquotas de referência oficiais. Você pode editar.
- **Resultado explicado**: total, divisão CBS / IBS estadual / IBS municipal / IS, valores por item e a memória de cálculo ("Por que esse valor?").
- **📅 Comparar anos**: a mesma venda em 2026, 2027, 2029 e 2033, lado a lado.
- **Consultar**: alíquotas ano a ano para o município, consulta de NCM/NBS e de cClassTrib.
- Gera **XML** (NF-e, NFC-e, CT-e…), copia o resumo, baixa o JSON e guarda o histórico das últimas simulações.
- Mensagens de erro em português claro, com dica de como resolver.

## Como instalar

1. Copie `simulador.html` e `Iniciar-Calculadora.ps1` para a pasta do projeto da calculadora (onde está o `mvnw.cmd`).
2. Rode `Iniciar-Calculadora.ps1` (botão direito → *Executar com PowerShell*).
3. O navegador abre sozinho em `http://localhost:8080/api/simulador.html`.

O script copia o simulador para `src/main/resources/static` (e para `target/classes/static`, se existir), assim a própria calculadora serve a página. Isso é necessário porque a API não aceita chamadas de outros endereços (CORS).

## Usar em equipe (outros computadores da rede)

1. No computador que roda a calculadora, execute **uma vez** `Liberar-Acesso-Rede.ps1`. Ele pede permissão de administrador e abre a porta 8080 **somente em redes privadas**.
2. O script mostra o endereço para a equipe, por exemplo `http://192.168.0.15:8080/api/simulador.html`.
3. Para desfazer: `powershell -File .\Liberar-Acesso-Rede.ps1 -Remover`.

> ⚠️ A calculadora não tem login. Libere só em redes de confiança e deixe a rede do Windows como **Privada**.

## Observações

- A calculadora calcula só os **tributos novos** (CBS, IBS e IS). ICMS, ISS, PIS e Cofins não entram na comparação entre anos.
- Os valores dependem das tabelas da sua versão da calculadora. A versão e a data das tabelas aparecem no canto superior da tela.
- Para outro endereço de API, abra a página com `?api=http://servidor:8080/api`.
