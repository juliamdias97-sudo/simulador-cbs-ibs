# Simulador CBS/IBS

Uma tela simples e amigável para a **Calculadora de Tributos da Reforma Tributária do Consumo (RTC)** da Receita Federal, versão offline `calculadora-rtc-regime-regular`. Ela substitui o uso do Swagger no dia a dia.

## O que tem

- **Simular**: formulário em 2 passos (quando/onde e o que está sendo vendido), com listas de UF, município, CST e classificação tributária com descrição.
- **Descrição automática do NCM/NBS** enquanto você digita. Quando o produto paga **Imposto Seletivo**, o app já sugere a CST/classificação do IS e a base de cálculo.
- **Montar a base a partir da DANFE**: digite valor dos produtos, frete, ICMS, IPI, PIS e Cofins como estão na nota. A calculadora calcula a base de cálculo e preenche o campo "Valor". Também aceita as **alíquotas** em vez dos valores: ICMS (%) e PIS + Cofins (%) — 3,65 para Lucro Presumido (0,65 + 3,00) ou 9,25 para Lucro Real (1,65 + 7,60) —, e calcula os valores do jeito da nota (PIS/Cofins sem o ICMS na base). Os campos de tributos extintos são desligados a partir do ano em que deixam de existir (PIS/Cofins em 2027, ICMS em 2033).
- **Aviso de alíquota fora da regra de 2026**: se a tabela da calculadora aplicar algo diferente de CBS 0,9% / IBS 0,1% em 2026 (como acontece em versões de teste), o resultado avisa e mostra o valor pela regra legal.
- **Alíquotas nominais (2027+)** preenchidas com as alíquotas de referência oficiais. Você pode editar.
- **Resultado explicado**: total, divisão CBS / IBS estadual / IBS municipal / IS, valores por item e a memória de cálculo ("Por que esse valor?").
- **📅 Comparar anos (hoje x sistema novo)**: a mesma venda em 2026, 2027, 2029, 2031 e 2033, com os tributos atuais (ICMS reduzido gradualmente de 2029 a 2032, PIS/Cofins até 2026) ao lado da CBS/IBS. A base de cada ano é refeita pela calculadora. Como as alíquotas do IBS depois de 2028 ainda são provisórias nas tabelas, há uma coluna extra com o IBS completo estimado (17,7% por padrão, editável). Não considera créditos das compras.
- **Consultar**: alíquotas ano a ano para o município, consulta de NCM/NBS e de cClassTrib.
- Gera **XML** (NF-e, NFC-e, CT-e…), copia o resumo, baixa o JSON e guarda o histórico das últimas simulações.
- Mensagens de erro em português claro, com dica de como resolver.

## Como instalar (passo a passo)

1. Baixe o arquivo **simulador-cbs-ibs.zip**. No GitHub: botão verde **Code** → **Download ZIP**.
2. Clique com o botão direito no ZIP → **Extrair tudo…**
3. Abra a pasta extraída e **copie todos os arquivos** de dentro dela.
4. Abra a pasta da calculadora (`Documentos\calculadora-rtc-regime-regular`, onde está o arquivo `mvnw.cmd`) e **cole** os arquivos lá.
5. Dê **dois cliques** em **`LIGAR-CALCULADORA.bat`**.
6. Uma janela preta abre. **Não feche**: ela é a calculadora funcionando. Quando estiver pronta, o navegador abre sozinho no simulador.

Se o Windows mostrar "O Windows protegeu o computador", clique em **Mais informações** → **Executar assim mesmo**.

Para desligar: clique na janela preta e aperte **Ctrl + C**.

> Por que copiar para a pasta da calculadora? A própria calculadora precisa servir a página, porque ela não aceita chamadas de outros endereços (CORS). O script faz isso sozinho.

## Usar em equipe (outros computadores da rede)

1. No computador que roda a calculadora, dê dois cliques **uma vez** em `Liberar-Acesso-Rede.bat`. Ele pede permissão de administrador e abre a porta 8080 **somente em redes privadas**.
2. O script mostra o endereço para a equipe, por exemplo `http://192.168.0.15:8080/api/simulador.html`.
3. Para desfazer: `powershell -File .\Liberar-Acesso-Rede.ps1 -Remover`.

> ⚠️ A calculadora não tem login. Libere só em redes de confiança e deixe a rede do Windows como **Privada**.

## Observações

- A calculadora calcula só os **tributos novos** (CBS, IBS e IS). ICMS, ISS, PIS e Cofins não entram na comparação entre anos.
- Os valores dependem das tabelas da sua versão da calculadora. A versão e a data das tabelas aparecem no canto superior da tela.
- Para outro endereço de API, abra a página com `?api=http://servidor:8080/api`.
