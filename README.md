# Procedural Fighting Game for Roblox (Mobile Optimized)

Um jogo de luta procedural completo para Roblox, compilado com Rojo. **Agora com suporte total para celular!** 📱

## 📁 Estrutura do Projeto

```
/workspace/
├── default.project.json      # Configuração do Rojo
├── FightingGame.rbxl         # Arquivo compilado original (PC)
├── FightingGame_Mobile.rbxl  # Arquivo compilado COM BOTÕES TOUCH PARA CELULAR ⭐
└── src/
    ├── ServerScriptService/
    │   └── ServerScript.lua  # Lógica do servidor, geração procedural e combate
    ├── StarterPlayer/
    │   └── StarterPlayerScripts/
    │       └── ClientScript.lua  # Interface com controles touch para mobile
    ├── ReplicatedStorage/    # Para RemoteEvents
    └── Workspace/            # Arena gerada proceduralmente
```

## 🎮 Funcionalidades

### Sistema de Combate
- **4 movimentos únicos** por jogador (gerados proceduralmente)
- Cada movimento tem dano, velocidade e alcance diferentes
- Sistema de cooldown para balanceamento
- Efeitos visuais de ataque
- Knockback nos inimigos atingidos

### Geração Procedural de Arena
- Plataforma principal de 100x100 studs
- **5-15 obstáculos aleatórios** (pilares, plataformas, torres, paredes)
- Cores e materiais aleatórios
- Paredes de limite transparentes
- Seed aleatória a cada nova arena

### Sistema de Jogo
- Suporte para até 10 jogadores
- Barra de vida dinâmica com mudança de cor
- Spawn aleatório na arena
- Comandos de chat:
  - `/newarena` - Gera uma nova arena procedural
  - `/regen` - Restaura a vida

### 🎯 Controles (PC + Mobile)

#### PC (Teclado/Mouse):
- **WASD** - Movimentação
- **1-4** - Selecionar movimento
- **Clique esquerdo** - Atacar inimigo mais próximo

#### 📱 Mobile (Touch):
- **Joystick Virtual** - Movimentação (automático no Roblox mobile)
- **Botões 1-4** - Selecionar movimento (parte inferior esquerda)
- **Botão ATTACK ⚔️** - Atacar inimigo mais próximo (parte inferior direita)
- Botões grandes e fáceis de tocar
- Feedback visual do movimento selecionado (cor dourada)

## 🛠️ Como Usar

### Pré-requisitos
- Roblox Studio instalado
- Rojo 7.7.0 (já instalado neste ambiente)

### Passos para Importar no Roblox Studio

1. **Abra o Roblox Studio**
2. **Vá em Home → Plugins → Manage Plugins** (se necessário)
3. **Instale o Rojo** (se ainda não tiver):
   - Baixe de: https://github.com/rojo-rbx/rojo/releases
   - Ou use o arquivo já compilado `FightingGame_Mobile.rbxl`

### Método 1: Importar Direto (Mais Fácil) - VERSÃO MOBILE ⭐
1. No Roblox Studio, abra um lugar vazio
2. Vá em **File → Open** e selecione `FightingGame_Mobile.rbxl`
3. Pressione **Play** para testar!
4. No Roblox Player, ative o modo mobile nas configurações para testar os controles touch

### Método 2: Usando Rojo em Tempo Real
1. No terminal, execute:
   ```bash
   rojo serve
   ```
2. No Roblox Studio:
   - Abra o Plugin do Rojo
   - Conecte ao endereço mostrado (geralmente `localhost:34872`)
   - Clique em **Connect**
3. Qualquer alteração nos arquivos `.lua` será sincronizada automaticamente!

### Método 3: Build Manual
```bash
cd /workspace
rojo build --output FightingGame_Mobile.rbxl
```
Depois importe o arquivo no Roblox Studio.

## 📋 Estrutura do Código

### ServerScript.lua
- **Fighter Class**: Gerencia cada lutador com moveset procedural
- **ArenaGenerator**: Cria arenas únicas com seed aleatória
- **GameManager**: Controla o estado do jogo e jogadores
- **RemoteEvents**: Comunicação cliente-servidor

### ClientScript.lua (OTIMIZADO PARA MOBILE 📱)
- **UI System Adaptativo**: 
  - Barras de vida maiores
  - Display de movimentos ampliado
  - Instruções claras para mobile
- **Touch Controls**:
  - Botão ATTACK grande (vermelho, fácil de ver)
  - 4 botões de movimento numerados
  - Highlight dourado no movimento selecionado
- **Input Handling Híbrido**: 
  - Funciona com teclado (PC) e touch (mobile)
  - Detecção automática do tipo de entrada
- **Target System**: Detecta inimigo mais próximo automaticamente

## 🎲 Elementos Procedurais

1. **Moveset de Cada Jogador**: Baseado no UserId, cada jogador tem 4 movimentos únicos
2. **Obstáculos da Arena**: Tipo, posição, cor e material aleatórios
3. **Seed da Arena**: Muda a cada `/newarena` ou reinício

## 🔧 Personalização

Edite o `CONFIG` no início do `ServerScript.lua`:

```lua
local CONFIG = {
    MaxPlayers = 10,           -- Máximo de jogadores
    ArenaSize = Vector3.new(100, 1, 100),  -- Tamanho da arena
    FighterHealth = 100,       -- Vida inicial
    FighterDamage = 10,        -- Dano base
    AttackCooldown = 0.5,      -- Cooldown global
}
```

## 📱 Dicas para Mobile

- Os botões de controle aparecem na parte inferior da tela
- O botão ATTACK é o maior e mais fácil de alcançar
- Os botões 1-4 mostram o nome do movimento
- O movimento selecionado fica dourado
- Use ambas as mãos para melhor experiência (joystick esquerdo + botões direitos)

## 🚀 Pronto para Jogar!

O arquivo `FightingGame_Mobile.rbxl` já está compilado e pronto para usar no Roblox Studio. Basta importar e começar a lutar no PC ou celular!

---

**Divirta-se criando arenas únicas e batalhas épicas! 🥊📱**
