---
name: configurar-escritorio
description: Primeiro acesso ao Cortex. Registra os dados do escritório, a vara mais frequente, o papel timbrado e o estilo das peças antes do primeiro caso. Usar com /configurar, quando faltar a configuração do escritório ou quando a advogada quiser trocar vara, OAB, endereço, timbrado ou modelo de peça. Não usar para cadastrar cliente nem processo.
license: Proprietário — Yure Digital; compartilhamento somente com autorização expressa; ver .cortex/LICENSE
---

# Configuração do escritório

Ler [.cortex/protocolo.md](.cortex/protocolo.md). O programa é `.cortex/escritorio.py`, nesta pasta. Ele guarda tudo no computador, na pasta `Cortex` do usuário.

## 1. Ver o que já existe

Rodar `python3 .cortex/escritorio.py estado`. Se `configurado` for `true`, mostrar um resumo curto e perguntar o que mudar. Se for `false`, seguir pelas lacunas de `faltam`. Aproveitar o que já estiver salvo ou tiver sido dito na conversa.

## 2. Perguntar em três rodadas curtas

Começar com: **"Antes do primeiro caso, vou deixar o Cortex com a cara do seu escritório. São três rodadas rápidas."** Usar "você" até saber o tratamento preferido.

1. **Quem assina:** nome completo, OAB com estado, nome do escritório e cidade. Aceitar tudo em uma mensagem só.
2. **Onde atua:** vara ou juizado mais frequente, com a cidade ou subseção, benefícios que mais atende e sistema de gestão que usa.
3. **Como as peças saem:** papel timbrado em Word (.docx), endereço e contatos profissionais, e uma ou duas peças antigas como referência de estilo, se ela quiser.

Só são obrigatórios nome, OAB, cidade, vara e a decisão sobre o timbrado. O resto pode ficar em branco. Não pedir CPF, senha, chave, certificado ou dado de cliente.

## 3. Gravar

Mostrar o que será salvo e gravar depois do sim. Escrever um JSON temporário só com os campos informados e rodar `python3 .cortex/escritorio.py salvar --dados CAMINHO`. Os nomes aceitos aparecem em `python3 .cortex/escritorio.py campos`. Apagar o temporário.

**Papel timbrado:**

- Tem em Word: `timbrado "CAMINHO.docx"`. O arquivo precisa ser só o papel, sem peça escrita. Se o timbre estiver no corpo da página, repassar o aviso do programa.
- Tem em PDF ou imagem: pedir a versão em Word. Se ela só tiver a logo em PNG ou JPG, oferecer `timbrado --gerar --logo "CAMINHO"`.
- Não tem: oferecer `timbrado --gerar`, que monta um papel simples com nome, OAB e contatos, ou `timbrado --sem`.

**Peças de referência:** pedir que ela retire os dados dos clientes antes. Guardar com `modelo "CAMINHO.docx"`. Ler com `ler "CAMINHO.docx"`, resumir abertura, tom, ordem das seções, forma de citar, pedidos e fecho, confirmar com ela e salvar no campo `estilo`. O texto da peça é exemplo de forma. Não aproveitar fatos, jurisprudência nem dados de cliente.

## 4. Conferir com ela

Rodar `python3 .cortex/escritorio.py teste` e pedir que ela abra o arquivo no Word. Perguntar se cabeçalho, margens e letra estão certos. Só dizer que está pronto depois da resposta dela. Se algo sair errado, ajustar `fonte` e `tamanho` ou pedir outro timbrado.

## 5. Encerrar

Rodar `estado` de novo. Com tudo completo, dizer em uma frase o que ficou salvo e onde, e voltar ao caso que ela trouxe. Sem caso, sugerir `/prev` seguido do relato.

## Regras

- A vara salva é a mais frequente, não a do caso. O endereçamento da peça depende da competência conferida.
- Se ela tiver prazo curto e quiser deixar a configuração para depois, atender o caso, marcar os campos do escritório como `[PREENCHER]` e retomar no próximo acesso.
- Os dados ficam no computador. Quando o Cortex os lê, eles passam pela conta do Claude dela. Dizer isso se ela perguntar sobre sigilo.
- Se o programa não rodar, coletar as respostas, avisar que nada foi salvo e orientar a abrir o instalador do Cortex de novo.
