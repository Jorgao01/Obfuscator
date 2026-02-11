# 🤖 Prometheus Discord Bot

Bot de Discord para obfuscar código Lua usando o Prometheus Obfuscator com técnicas avançadas!

## 🌟 Recursos

- ✅ 5 níveis de obfuscação (Minify, Weak, Medium, Strong, **Ultra**)
- ✅ Suporta arquivos até 5MB
- ✅ Processamento rápido
- ✅ Fácil de usar
- ✅ Técnicas avançadas de proteção

## 📋 Pré-requisitos

- Node.js 18+
- Conta no Discord (para criar o bot)
- Conta no Railway (para hospedar)

---

## 🚀 Como Criar o Bot no Discord

### 1️⃣ Criar Aplicação no Discord

1. Acesse: https://discord.com/developers/applications
2. Clique em **"New Application"**
3. Dê um nome (ex: "Prometheus Obfuscator")
4. Clique em **"Create"**

### 2️⃣ Configurar o Bot

1. No menu lateral, clique em **"Bot"**
2. Clique em **"Add Bot"** → **"Yes, do it!"**
3. Em **"Privileged Gateway Intents"**, ative:
   - ✅ **MESSAGE CONTENT INTENT**
   - ✅ **SERVER MEMBERS INTENT** (opcional)

### 3️⃣ Copiar o Token

1. Na seção **"TOKEN"**, clique em **"Reset Token"**
2. Copie o token (você vai precisar depois!)
3. ⚠️ **NUNCA compartilhe esse token!**

### 4️⃣ Convidar o Bot para seu Servidor

1. No menu lateral, clique em **"OAuth2"** → **"URL Generator"**
2. Em **"SCOPES"**, marque:
   - ✅ `bot`
   - ✅ `applications.commands`
3. Em **"BOT PERMISSIONS"**, marque:
   - ✅ Send Messages
   - ✅ Embed Links
   - ✅ Attach Files
   - ✅ Read Message History
   - ✅ Use Slash Commands
4. Copie o link gerado no final da página
5. Abra o link no navegador e adicione o bot ao seu servidor

---

## 🚂 Como Hospedar no Railway

### 1️⃣ Criar Conta no Railway

1. Acesse: https://railway.app/
2. Clique em **"Login"** e use sua conta do GitHub

### 2️⃣ Criar Novo Projeto

1. Clique em **"New Project"**
2. Selecione **"Deploy from GitHub repo"**
3. Se não tiver conectado o GitHub, conecte agora
4. Selecione **"Deploy from GitHub repo"**

### 3️⃣ Fazer Upload do Código

**OPÇÃO A: Via GitHub (Recomendado)**

1. Crie um repositório no GitHub
2. Faça upload de todos os arquivos do bot
3. No Railway, selecione seu repositório
4. Clique em **"Deploy Now"**

**OPÇÃO B: Via CLI do Railway**

```bash
# Instalar Railway CLI
npm i -g @railway/cli

# Fazer login
railway login

# Iniciar projeto
railway init

# Deploy
railway up
```

### 4️⃣ Configurar Variáveis de Ambiente

1. No painel do Railway, clique no seu projeto
2. Vá em **"Variables"**
3. Adicione a variável:
   - **Nome:** `DISCORD_TOKEN`
   - **Valor:** (cole o token do bot que você copiou)
4. Clique em **"Add"**

### 5️⃣ Verificar Deploy

1. Aguarde o deploy finalizar (1-3 minutos)
2. Verifique os logs em **"Deployments"**
3. Se aparecer `✅ Bot online como [nome do bot]`, está funcionando!

---

## 💡 Como Usar o Bot

### Comandos Disponíveis

#### **!obfuscar [preset]**
Obfusca um arquivo .lua

```
!obfuscar Medium
```
Depois anexe o arquivo .lua

#### **!info**
Mostra informações sobre os presets

#### **!help**
Mostra lista de comandos

### 📊 Presets Disponíveis

| Preset | Proteção | Uso |
|--------|----------|-----|
| **Minify** | ⭐☆☆☆☆ | Apenas reduzir tamanho |
| **Weak** | ⭐⭐☆☆☆ | Proteção básica |
| **Medium** | ⭐⭐⭐☆☆ | Uso geral (padrão) |
| **Strong** | ⭐⭐⭐⭐☆ | Alta proteção |
| **Ultra** | ⭐⭐⭐⭐⭐ | MÁXIMA proteção |

### 🎯 Exemplo de Uso

1. No Discord, envie: `!obfuscar Ultra`
2. Anexe seu arquivo `.lua`
3. Aguarde o processamento (5-30 segundos)
4. Receba o arquivo obfuscado!

---

## 🔧 Desenvolvimento Local

### 1️⃣ Clonar/Baixar o Projeto

```bash
cd discord-obfuscator-bot
```

### 2️⃣ Instalar Dependências

```bash
npm install
```

### 3️⃣ Configurar Token

Crie arquivo `.env`:
```
DISCORD_TOKEN=seu_token_aqui
```

### 4️⃣ Rodar o Bot

```bash
npm start
```

Para desenvolvimento com auto-reload:
```bash
npm run dev
```

---

## 📁 Estrutura do Projeto

```
discord-obfuscator-bot/
├── index.js              # Bot principal
├── package.json          # Dependências
├── .env.example          # Exemplo de configuração
├── railway.json          # Config Railway
├── nixpacks.toml         # Config Lua no Railway
├── prometheus/           # Obfuscador Prometheus
│   └── src/             # Código fonte
│       ├── prometheus/  # Steps de obfuscação
│       └── presets.lua  # Presets (com Ultra!)
└── temp/                # Arquivos temporários
```

---

## 🆕 Preset Ultra - Técnicas

O preset **Ultra** usa 13 técnicas em 5 camadas:

### Camada 1: Obfuscação Inicial
- Dead Code Injection (60%)
- Opaque Predicates (40%)
- Advanced Strings
- Vmify

### Camada 2: Criptografia
- Encrypt Strings
- Anti-Tamper

### Camada 3: Control Flow
- Control Flow Flattening (70%)
- Vmify (2ª vez)

### Camada 4: Dados
- Constant Array
- Numbers to Expressions

### Camada 5: Confusão Final
- Dead Code Injection (40%)
- Opaque Predicates (30%)
- Wrap In Function

---

## ⚙️ Configuração Avançada

### Limites Personalizados

Edite `index.js`:

```javascript
const MAX_FILE_SIZE = 10 * 1024 * 1024; // 10MB
```

### Timeout de Processamento

```javascript
timeout: 60000 // 60 segundos
```

---

## 🐛 Solução de Problemas

### Bot não conecta
- ✅ Verifique se o token está correto
- ✅ Verifique se ativou **MESSAGE CONTENT INTENT**

### Erro ao obfuscar
- ✅ Verifique se o arquivo é .lua válido
- ✅ Verifique tamanho do arquivo (max 5MB)

### Railway não faz deploy
- ✅ Verifique se tem `nixpacks.toml`
- ✅ Verifique logs do Railway
- ✅ Tente rebuildar

### Lua não encontrado
- ✅ Certifique-se que `nixpacks.toml` está presente
- ✅ Verifique se Railway detectou o arquivo

---

## 📊 Requisitos do Railway

- **RAM:** 512MB mínimo
- **CPU:** 0.5 vCPU
- **Storage:** 1GB

O plano gratuito do Railway é suficiente para começar!

---

## 🔐 Segurança

- ⚠️ **NUNCA** compartilhe seu `DISCORD_TOKEN`
- ⚠️ **NUNCA** commite o arquivo `.env`
- ✅ Use `.gitignore` para evitar vazamentos

---

## 🤝 Contribuindo

Contribuições são bem-vindas! Sinta-se livre para:
- Reportar bugs
- Sugerir features
- Melhorar documentação
- Adicionar presets customizados

---

## 📝 Licença

MIT License - Use livremente!

---

## 💬 Suporte

Se precisar de ajuda:
1. Verifique a seção de **Solução de Problemas**
2. Veja os logs no Railway
3. Teste localmente primeiro

---

## 🎉 Pronto!

Agora você tem um bot de Discord profissional para obfuscar código Lua com as técnicas mais avançadas disponíveis!

**Bom uso! 🚀**
