<div align="center">
  <h1>🚀 Claude Code Unlocked</h1>
  <p><strong>A ferramenta de codificação agentiva da Anthropic, turbinada por um gateway local com fallback automático para múltiplos modelos (LLMs).</strong></p>

  [![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
  [![Claude Code](https://img.shields.io/badge/Claude%20Code-v2.1.90-orange)]()
  [![OmniRoute](https://img.shields.io/badge/OmniRoute-Stable-green)]()
  [![Made for Windows](https://img.shields.io/badge/OS-Windows%20%7C%20PowerShell-blue.svg)]()
</div>

<br/>

## 📖 Sobre o Projeto

Este projeto integra o **[Claude Code](https://github.com/anthropic-ai/claude-code)** (a ferramenta oficial de linha de comando da Anthropic para agentes autônomos de código) com o **OmniRoute**, um gateway de IA local robusto.

Normalmente, o Claude Code é restrito à API fechada da Anthropic e faturado por uso isolado. Com esta stack, você **"sequestra"** o tráfego do Claude Code e o redireciona para o OmniRoute, permitindo que a ferramenta rode com **Qualquer Provedor** (Codex, Llama, Qwen, Gemini), usando **Regras Inteligentes de Roteamento (Fallback Chains)**.

### ✨ O Que Nós Resolvemos
* 🔓 **Lock-in de Provedor:** Não fique preso apenas à API da Anthropic. Use OpenAI Codex, Github Copilot, Groq, Qwen, ou qualquer IA suportada.
* 🛡️ **Quedas de Serviço (Downtime):** Se o modelo principal falhar ou atingir limites de taxa (rate limit), a arquitetura faz fallback imediato (transparente para o CLI) usando o modelo reserva.
* 💸 **Economia de Custo:** Direcione requisições mais simples para modelos OSS via Groq, e reserve o Anthropic/Codex apenas para código complexo.

---

## 🛠️ Tecnologias Envolvidas

### 1. Claude Code CLI
A revolução da Anthropic para engenharia de software autônoma. O Claude não apenas gera código; ele explora diretórios, executa testes em bash, pesquisa arquivos (`grep`), e aplica diffs diretos em refatorações massivas no terminal. É o seu par-programmer onipresente.

### 2. OmniRoute
Um gateway / proxy multimodelo ultrarrápido (geralmente executado em Docker). Em vez do seu terminal falar com o servidor `api.anthropic.com`, ele fala com o `localhost:20128`. O OmniRoute recebe essa carga e roteia o tráfego baseado em chaves e aliases parametrizados localmente.

---

## 🏗️ A Arquitetura Invisível

```mermaid
graph TD;
    A[Terminal: Claude Code] -->|Pede Modelo Claude 3.5| B((Proxy Local \n ENV Variables));
    B -->|http://localhost:20128| C[OmniRoute Gateway];
    C -->|Intercepta & Lê Routing Rule| D{Super Combo de Fallback};
    D -->|Prioridade 1| E[OpenAI Codex];
    D -->|Prioridade 2| F[Qwen Coder Plus];
    D -->|Prioridade 3| G[Groq Llama 3];
    D -->|Prioridade 4: Ouro| H[Anthropic Sonnet 4.6];
    H -.->|Tradução de Protocolo| A;
    E -.->|Tradução de Protocolo| A;
```

Nossa configuração engana o SDK do Claude. Ele pensa estar conectando-se ao endpoint `/v1/messages` da Anthropic, mas a variável de ambiente `ANTHROPIC_BASE_URL` direciona para nosso gateway local, com a nossa própria chave de API isolada. O OmniRoute então traduz a assinatura se o provedor final usar o formato OpenAI em vez de Claude (cross-provider support).

---

## 🚀 Guia Rápido de Instalação 

### 1. Requisitos
* Node.js instalado globalmente.
* Claude Code instalado (`npm install -g @anthropic-ai/claude-code`).
* Dashboard do OmniRoute rodando localmente (na porta `20128`).

### 2. Configurando o OmniRoute (O "Cérebro" por trás do CLI)
Para que a mágica aconteça de forma transparente e que o Claude Code não perceba a troca de modelo, o OmniRoute deve estar devidamente configurado:

**Passo A) Gerar sua API Key Local:**
1. Acesse o dashboard do OmniRoute em `http://localhost:20128`.
2. Vá no menu **API Manager** e clique em **Create API Key**.
3. Copie o valor gerado (ex: `sk-1234abcd...`). Você usará isso no arquivo `.env`.

**Passo B) Criar a Fila de Segurança (Super Combo):**
1. No dashboard, acesse a página **Combos**.
2. Clique em **Create Combo** e dê o nome `claude-safe-group`.
3. Adicione todos os modelos desejados e escolha a lógica **"Failover (Priority)"**.
   * *Exemplo de Ordem:* `Codex (GPT-5)` ➔ `Qwen Coder` ➔ `Groq` ➔ `Antigravity (Sonnet)`.
4. Salve o Combo.

**Passo C) Criar o Roteamento Fantasma (A Mágica):**
O Claude Code sempre solicita nomes fixos de modelos. Precisamos interceptar o pedido.
1. Em **Combos**, role até **Model Routing Rules** (ou em **Settings > Routing**).
2. Clique em **+ Add Rule**.
3. No campo **Pattern** (ou Source), escreva o modelo oficial, ex: `claude-3-5-sonnet-20240620`.
4. No campo **Route to Combo**, selecione o combo recém-criado: `claude-safe-group`.
5. Salve a regra. (Faça o mesmo para a versão `-20241022`).

Agora, tudo que o Claude pedir será silenciosamente roteado pelo seu mega combo de fallback!

### 3. Configurando suas Credenciais de Acesso
1. Clone ou baixe este repositório.
2. Renomeie o arquivo `.env.example` para `.env`.
3. Abra o `.env` e adicione a sua chave de API gerada no Passo A.
*(Fique tranquilo, o `.gitignore` barra o `.env` para que ele não vaze no seu GitHub!)*

### 4. Acelerando no Terminal

No Windows, abra o PowerShell dentro desta pasta e rode o Launcher:

```powershell
.\start-claude.ps1
```

*(Dica Pró: Para trabalhar em outros diretórios, utilize: `.\start-claude.ps1 -ProjectDir "C:\MeusProjetos"` )*


---

## ⚠️ Dicas e Troubleshooting

* **Erro 401 Unauthorized:** Verifique se as variáveis dentro do seu `.env` estão preenchidas corretamente e se a sua API Key do OmniRoute é válida.
* **"There is an issue with the selected model":** O Claude-CLI faz validação client-side da string do modelo. Em vez de passar o Provider na string, crie uma **Routing Rule** local no seu OmniRoute para interceptar o nome que o Claude envia por padrão e mandá-lo para seus provedores reais.

---

> Desenvolvido com foco em resiliência e liberdade para a comunidade Open Source.
> Dúvidas ou sugestões? Sinta-se livre para abrir uma *Issue* ou submeter um *PR*. 🌟 **Se este projeto ajudou você, deixe uma estrela no Github!**
