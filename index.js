require('dotenv').config();
const { Client, GatewayIntentBits, SlashCommandBuilder, EmbedBuilder, AttachmentBuilder } = require('discord.js');
const { exec } = require('child_process');
const { promisify } = require('util');
const fs = require('fs').promises;
const path = require('path');

const execAsync = promisify(exec);

// Criar cliente do Discord
const client = new Client({
    intents: [
        GatewayIntentBits.Guilds,
        GatewayIntentBits.GuildMessages,
        GatewayIntentBits.MessageContent,
    ]
});

// Configurações
const PREFIX = '!';
const MAX_FILE_SIZE = 5 * 1024 * 1024; // 5MB
const TEMP_DIR = path.join(__dirname, 'temp');

// Criar diretório temporário
async function ensureTempDir() {
    try {
        await fs.mkdir(TEMP_DIR, { recursive: true });
    } catch (err) {
        console.error('Erro ao criar diretório temporário:', err);
    }
}

// Limpar arquivo temporário
async function cleanupFile(filepath) {
    try {
        await fs.unlink(filepath);
    } catch (err) {
        console.error('Erro ao limpar arquivo:', err);
    }
}

// Função para obfuscar código
async function obfuscateCode(code, preset = 'Medium') {
    const timestamp = Date.now();
    const inputFile = path.join(TEMP_DIR, `input_${timestamp}.lua`);
    const outputFile = path.join(TEMP_DIR, `output_${timestamp}.lua`);
    const configFile = path.join(TEMP_DIR, `config_${timestamp}.lua`);

    try {
        // Salvar código de entrada
        await fs.writeFile(inputFile, code, 'utf8');

        // Criar arquivo de configuração Lua para executar o obfuscador
        const luaScript = `
-- Carregar Prometheus
package.path = package.path .. ";${path.join(__dirname, 'prometheus', 'src')}/?.lua"
local Prometheus = require("prometheus")

-- Ler código de entrada
local inputFile = io.open("${inputFile.replace(/\\/g, '/')}", "r")
local inputCode = inputFile:read("*all")
inputFile:close()

-- Configurar preset
local config = Prometheus.Presets["${preset}"]

-- Criar pipeline
local pipeline = Prometheus.Pipeline:fromConfig(config)

-- Aplicar obfuscação
local success, result = pcall(function()
    return pipeline:apply(inputCode)
end)

if not success then
    print("ERRO: " .. tostring(result))
    os.exit(1)
end

-- Salvar resultado
local outputFile = io.open("${outputFile.replace(/\\/g, '/')}", "w")
outputFile:write(result)
outputFile:close()

print("OK")
`;

        await fs.writeFile(configFile, luaScript, 'utf8');

        // Executar Lua
        const { stdout, stderr } = await execAsync(`lua ${configFile}`, {
            timeout: 30000 // 30 segundos
        });

        // Ler resultado
        const obfuscatedCode = await fs.readFile(outputFile, 'utf8');

        // Limpar arquivos temporários
        await cleanupFile(inputFile);
        await cleanupFile(outputFile);
        await cleanupFile(configFile);

        return {
            success: true,
            code: obfuscatedCode,
            originalSize: code.length,
            obfuscatedSize: obfuscatedCode.length
        };

    } catch (error) {
        // Limpar arquivos em caso de erro
        await cleanupFile(inputFile);
        await cleanupFile(outputFile);
        await cleanupFile(configFile);

        return {
            success: false,
            error: error.message
        };
    }
}

// Comando: obfuscar
client.on('messageCreate', async (message) => {
    // Ignorar bots
    if (message.author.bot) return;

    // Verificar prefixo
    if (!message.content.startsWith(PREFIX)) return;

    const args = message.content.slice(PREFIX.length).trim().split(/ +/);
    const command = args.shift().toLowerCase();

    if (command === 'obfuscar' || command === 'obf') {
        const preset = args[0] || 'Medium';
        const validPresets = ['Minify', 'Weak', 'Medium', 'Strong', 'Ultra'];

        if (!validPresets.includes(preset)) {
            return message.reply(`❌ Preset inválido! Use: ${validPresets.join(', ')}`);
        }

        // Verificar se há arquivo anexado
        if (message.attachments.size > 0) {
            const attachment = message.attachments.first();

            // Verificar extensão
            if (!attachment.name.endsWith('.lua') && !attachment.name.endsWith('.txt')) {
                return message.reply('❌ Por favor, envie um arquivo .lua ou .txt!');
            }

            // Verificar tamanho
            if (attachment.size > MAX_FILE_SIZE) {
                return message.reply('❌ Arquivo muito grande! Máximo: 5MB');
            }

            try {
                // Baixar arquivo
                const response = await fetch(attachment.url);
                const code = await response.text();

                // Enviar mensagem de processamento
                const processingMsg = await message.reply(`⏳ Obfuscando com preset **${preset}**...`);

                // Obfuscar
                const result = await obfuscateCode(code, preset);

                if (result.success) {
                    // Criar embed
                    const embed = new EmbedBuilder()
                        .setColor('#00ff00')
                        .setTitle('✅ Obfuscação Completa!')
                        .addFields(
                            { name: 'Preset', value: preset, inline: true },
                            { name: 'Tamanho Original', value: `${result.originalSize} bytes`, inline: true },
                            { name: 'Tamanho Final', value: `${result.obfuscatedSize} bytes`, inline: true },
                            { name: 'Aumento', value: `${((result.obfuscatedSize / result.originalSize - 1) * 100).toFixed(1)}%`, inline: true }
                        )
                        .setTimestamp();

                    // Criar arquivo
                    const buffer = Buffer.from(result.code, 'utf8');
                    const fileAttachment = new AttachmentBuilder(buffer, { name: 'obfuscated.lua' });

                    await processingMsg.edit({ content: null, embeds: [embed], files: [fileAttachment] });
                } else {
                    await processingMsg.edit(`❌ Erro ao obfuscar: ${result.error}`);
                }

            } catch (error) {
                console.error('Erro:', error);
                message.reply('❌ Erro ao processar arquivo!');
            }
        } else {
            // Mostrar ajuda
            const helpEmbed = new EmbedBuilder()
                .setColor('#0099ff')
                .setTitle('🔐 Prometheus Obfuscator Bot')
                .setDescription('Bot para obfuscar código Lua')
                .addFields(
                    { name: 'Uso', value: '`!obfuscar [preset]` + anexar arquivo .lua' },
                    { name: 'Presets', value: '`Minify`, `Weak`, `Medium`, `Strong`, `Ultra`' },
                    { name: 'Exemplo', value: '`!obfuscar Ultra` e anexe seu arquivo' }
                )
                .setFooter({ text: 'Powered by Prometheus Obfuscator' });

            message.reply({ embeds: [helpEmbed] });
        }
    }

    if (command === 'help' || command === 'ajuda') {
        const helpEmbed = new EmbedBuilder()
            .setColor('#0099ff')
            .setTitle('📚 Comandos do Bot')
            .addFields(
                { name: '!obfuscar [preset]', value: 'Obfuscar arquivo .lua\nPresets: Minify, Weak, Medium, Strong, Ultra' },
                { name: '!info', value: 'Informações sobre os presets' },
                { name: '!help', value: 'Mostrar esta mensagem' }
            )
            .setFooter({ text: 'Prometheus Obfuscator v2.0' });

        message.reply({ embeds: [helpEmbed] });
    }

    if (command === 'info') {
        const infoEmbed = new EmbedBuilder()
            .setColor('#ffa500')
            .setTitle('📊 Informações dos Presets')
            .addFields(
                { name: '⚪ Minify', value: 'Apenas reduz tamanho\n⭐☆☆☆☆' },
                { name: '🟢 Weak', value: 'Proteção básica\n⭐⭐☆☆☆' },
                { name: '🟡 Medium', value: 'Proteção média\n⭐⭐⭐☆☆' },
                { name: '🟠 Strong', value: 'Proteção forte\n⭐⭐⭐⭐☆' },
                { name: '🔴 Ultra', value: 'MÁXIMA proteção!\n⭐⭐⭐⭐⭐\n\n**Técnicas:**\n• Control Flow Flattening\n• Opaque Predicates\n• Dead Code Injection\n• Advanced Strings\n• Vmify (2x)\n• String Encryption\n• Anti-Tamper\n• E muito mais!' }
            )
            .setFooter({ text: 'Quanto maior a proteção, maior o código final' });

        message.reply({ embeds: [infoEmbed] });
    }
});

// Quando o bot estiver pronto
client.on('ready', () => {
    console.log(`✅ Bot online como ${client.user.tag}`);
    console.log(`📊 Servidores: ${client.guilds.cache.size}`);
    console.log(`👥 Usuários: ${client.user}`);
    
    // Definir status
    client.user.setActivity('!help para comandos', { type: 'PLAYING' });
});

// Login
ensureTempDir().then(() => {
    client.login(process.env.DISCORD_TOKEN);
});

// Tratamento de erros
process.on('unhandledRejection', error => {
    console.error('Erro não tratado:', error);
});
