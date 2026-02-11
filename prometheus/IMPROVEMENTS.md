# 🚀 Prometheus Obfuscator - Melhorias Implementadas

## 📋 Sumário das Melhorias

Esta versão aprimorada do Prometheus Obfuscator inclui **4 novos steps de obfuscação avançados** e um novo preset **"Ultra"** que combina todas as técnicas para máxima proteção.

---

## 🆕 Novos Steps de Obfuscação

### 1. **Control Flow Flattening** (`ControlFlowFlattening.lua`)
**Descrição:** Transforma o fluxo de controle do código em um padrão switch-case, tornando extremamente difícil seguir a lógica do programa.

**Como funciona:**
- Converte blocos de código sequenciais em um loop while com estados
- Cada instrução vira um "case" que salta para o próximo estado
- O fluxo linear vira uma máquina de estados impossível de seguir

**Configurações:**
- `Intensity` (0-100): Porcentagem de blocos a serem flatten

**Exemplo:**
```lua
-- Antes:
print("Hello")
print("World")

-- Depois:
local state = 1
while true do
    if state == 1 then
        print("Hello")
        state = 2
    elseif state == 2 then
        print("World")
        break
    end
end
```

---

### 2. **Opaque Predicates** (`OpaquePredicates.lua`)
**Descrição:** Adiciona condições que sempre são verdadeiras ou falsas, mas parecem dinâmicas para análise estática.

**Como funciona:**
- Injeta expressões matemáticas que sempre retornam o mesmo valor
- Esconde código real dentro de condições "sempre verdadeiras"
- Adiciona código falso em condições "sempre falsas"

**Configurações:**
- `Frequency` (0-100): Frequência de injeção de predicados

**Técnicas usadas:**
- `(x * 2) % 2 == 0` - Sempre verdadeiro
- `(x^2 >= 0)` - Sempre verdadeiro
- `(x * 0 == 1)` - Sempre falso
- `(x < x)` - Sempre falso

**Exemplo:**
```lua
-- Antes:
print("test")

-- Depois:
if (42 * 2) % 2 == 0 then  -- Sempre verdadeiro, mas parece dinâmico
    print("test")
else
    local junk = 0  -- Código morto
end
```

---

### 3. **Dead Code Injection** (`DeadCodeInjection.lua`)
**Descrição:** Injeta código que nunca será executado, mas confunde análise automática e manual.

**Como funciona:**
- Adiciona funções que nunca são chamadas
- Cria loops impossíveis (while false)
- Insere código após condições impossíveis
- Adiciona cálculos matemáticos complexos que resultam em zero

**Configurações:**
- `Amount` (0-100): Quantidade de código morto a injetar

**Tipos de código morto:**
- Variáveis locais nunca usadas
- Funções nunca chamadas
- Condições impossíveis (if 1 > 2)
- Loops que nunca executam
- Operações matemáticas inúteis

**Exemplo:**
```lua
-- Antes:
print("real code")

-- Depois:
local deadFunc = function() local x = "dead" end  -- Nunca chamada
print("real code")
if 1 > 2 then  -- Nunca executa
    local dead = 42
end
while false do  -- Nunca executa
    break
end
```

---

### 4. **Advanced Strings** (`AdvancedStrings.lua`)
**Descrição:** Obfuscação avançada de strings usando múltiplas técnicas.

**Como funciona:**
- Converte strings para arrays de char codes
- Divide strings em múltiplas partes e concatena
- Usa operações bit-wise para encoding (quando disponível)

**Configurações:**
- `UseBitOperations`: Usar operações bit-wise
- `UseCharCodes`: Converter para char codes
- `SplitStrings`: Dividir strings em partes

**Exemplo:**
```lua
-- Antes:
local str = "Hello World"

-- Depois (char codes):
local str = string.char(table.unpack({72, 101, 108, 108, 111, 32, 87, 111, 114, 108, 100}))

-- Depois (split):
local str = "Hel".."lo ".."Wor".."ld"
```

---

## ⚡ Novo Preset: Ultra

O preset **"Ultra"** combina TODAS as técnicas em 5 camadas de proteção:

### Camadas de Proteção:

**Camada 1: Obfuscação Inicial**
- Dead Code Injection (60%)
- Opaque Predicates (40%)
- Advanced Strings (todas as técnicas)
- Vmify (virtualização)

**Camada 2: Criptografia e Proteção**
- Encrypt Strings
- Anti-Tamper

**Camada 3: Controle de Fluxo**
- Control Flow Flattening (70%)
- Vmify (segunda virtualização)

**Camada 4: Obfuscação de Dados**
- Constant Array (completo)
- Numbers to Expressions

**Camada 5: Confusão Final**
- Dead Code Injection (40%)
- Opaque Predicates (30%)
- Wrap In Function

### Como usar:

```lua
local Prometheus = require("prometheus");

-- Carregar preset Ultra
local config = Prometheus.Presets.Ultra;

-- Processar código
local pipeline = Prometheus.Pipeline:fromConfig(config);
local output = pipeline:apply(inputCode);
```

---

## 📊 Comparação de Presets

| Preset | Velocidade | Segurança | Tamanho Final |
|--------|-----------|-----------|---------------|
| Minify | ⚡⚡⚡⚡⚡ | ⭐ | 📦 |
| Weak | ⚡⚡⚡⚡ | ⭐⭐ | 📦📦 |
| Medium | ⚡⚡⚡ | ⭐⭐⭐ | 📦📦📦 |
| Strong | ⚡⚡ | ⭐⭐⭐⭐ | 📦📦📦📦 |
| **Ultra** | ⚡ | ⭐⭐⭐⭐⭐ | 📦📦📦📦📦 |

---

## 🎯 Quando usar cada preset?

- **Minify**: Apenas reduzir tamanho, sem obfuscação
- **Weak**: Proteção básica contra leitura casual
- **Medium**: Proteção contra engenharia reversa básica
- **Strong**: Proteção forte contra análise
- **Ultra**: Máxima proteção, código praticamente impossível de reverter

---

## 💡 Dicas de Uso

1. **Para desenvolvimento**: Use "Minify" ou "Weak" para manter o código legível durante testes
2. **Para produção**: Use "Strong" ou "Ultra" dependendo do nível de proteção necessário
3. **Performance**: "Ultra" adiciona overhead - use apenas quando segurança é crítica
4. **Tamanho**: Quanto maior a proteção, maior o código final

---

## 🔧 Configuração Personalizada

Você pode criar suas próprias configurações combinando os steps:

```lua
local customConfig = {
    LuaVersion = "Lua51";
    VarNamePrefix = "";
    NameGenerator = "MangledShuffled";
    PrettyPrint = false;
    Seed = 0;
    Steps = {
        {
            Name = "ControlFlowFlattening";
            Settings = {
                Intensity = 80;  -- Customize!
            };
        },
        {
            Name = "OpaquePredicates";
            Settings = {
                Frequency = 50;  -- Customize!
            };
        },
        -- Adicione mais steps conforme necessário
    }
}
```

---

## 📝 Notas Técnicas

### Limitações:
- Control Flow Flattening pode aumentar significativamente o tamanho do código
- Opaque Predicates adiciona overhead de execução mínimo
- Dead Code aumenta o tamanho mas não afeta performance
- Advanced Strings pode reduzir performance de inicialização

### Compatibilidade:
- Todos os steps são compatíveis com Lua 5.1+
- Testado com LuaJIT
- Compatível com Roblox Luau

---

## 🚀 Melhorias Futuras Sugeridas

- [ ] String Table Encryption
- [ ] Virtualization v2 com instruções customizadas
- [ ] Anti-Debug mais avançado
- [ ] Code Mutation (polymorphic code)
- [ ] MBA (Mixed Boolean-Arithmetic) Obfuscation
- [ ] Opaque Constants
- [ ] Jump Threading

---

## 📄 Licença

Mantém a licença original do Prometheus Obfuscator by Levno_710.
Melhorias desenvolvidas como extensão do projeto original.

---

## ✨ Créditos

**Original Prometheus:** Levno_710
**Melhorias:** Implementadas com técnicas avançadas de obfuscação de código
