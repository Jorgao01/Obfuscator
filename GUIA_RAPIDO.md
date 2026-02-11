# ⚡ GUIA RÁPIDO - BOT DISCORD NO RAILWAY

## 🎯 PASSO A PASSO COMPLETO

### 1️⃣ CRIAR BOT NO DISCORD (5 minutos)

1. Entre em: https://discord.com/developers/applications
2. Clique em **"New Application"**
3. Dê um nome qualquer
4. Vá em **"Bot"** no menu lateral
5. Clique em **"Add Bot"**
6. Ative: **MESSAGE CONTENT INTENT** ✅
7. Clique em **"Reset Token"** e COPIE o token
8. Vá em **"OAuth2"** → **"URL Generator"**
9. Marque: `bot` + `applications.commands`
10. Marque permissões: Send Messages, Embed Links, Attach Files
11. Copie o link e adicione o bot no seu servidor

---

### 2️⃣ HOSPEDAR NO RAILWAY (10 minutos)

#### OPÇÃO A: Via GitHub (Mais Fácil!)

1. Crie conta no Railway: https://railway.app/
2. Faça login com GitHub
3. No GitHub, crie um repositório NOVO
4. Faça upload de TODOS os arquivos desta pasta
5. No Railway:
   - Clique em **"New Project"**
   - Selecione **"Deploy from GitHub repo"**
   - Escolha seu repositório
6. Quando o deploy iniciar:
   - Clique no projeto
   - Vá em **"Variables"**
   - Adicione: `DISCORD_TOKEN` = (cole seu token)
7. Aguarde deploy (2-3 min)

#### OPÇÃO B: Via Upload Direto

1. No Railway, clique **"New Project"**
2. Selecione **"Empty Project"**
3. Clique em **"Create"**
4. Faça upload dos arquivos
5. Configure a variável `DISCORD_TOKEN`

---

### 3️⃣ USAR O BOT

No Discord:
```
!obfuscar Ultra
```
Depois anexe seu arquivo `.lua`

Pronto! Vai receber o arquivo obfuscado em até 30 segundos!

---

## 🎮 COMANDOS

- `!obfuscar [preset]` - Obfuscar arquivo (anexe .lua)
- `!info` - Ver presets disponíveis
- `!help` - Ver comandos

## 📊 PRESETS

- **Minify** - Só reduz tamanho
- **Weak** - Proteção fraca
- **Medium** - Proteção média (padrão)
- **Strong** - Proteção forte
- **Ultra** - MÁXIMA proteção! ⭐⭐⭐⭐⭐

---

## ⚠️ IMPORTANTE

✅ **FUNCIONA**: Railway detecta Lua automaticamente via `nixpacks.toml`
✅ **GRÁTIS**: Plano grátis do Railway é suficiente
❌ **NÃO COMPARTILHE**: Seu token do Discord NUNCA!

---

## 🐛 PROBLEMAS?

**Bot não liga:**
- Verifique se colocou o token certo
- Ative MESSAGE CONTENT INTENT no Discord

**Erro ao obfuscar:**
- Arquivo tem que ser .lua válido
- Máximo 5MB

**Railway deu erro:**
- Veja os logs no painel
- Rebuilde o projeto

---

## 📁 ARQUIVOS NECESSÁRIOS

Certifique-se de ter TODOS estes arquivos:

```
✅ index.js
✅ package.json
✅ railway.json
✅ nixpacks.toml
✅ .gitignore
✅ README.md
✅ prometheus/ (pasta completa)
```

---

## 🚀 PRONTO!

Seu bot está ONLINE e funcionando!

Teste enviando: `!help` no Discord

**Boa sorte! 🎉**
