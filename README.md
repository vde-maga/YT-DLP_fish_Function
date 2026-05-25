# 🎬 YT-DLP Downloader Pro (Fish Shell)

Uma função de terminal profissional, elegante e altamente eficiente para descarregar vídeos do YouTube e de milhares de outros sites, diretamente do teu Fish Shell.

Desenhada com princípios de engenharia de software sólidos (KISS, SOC, DRY), esta ferramenta não é apenas um *wrapper* básico: trata da validação de dependências, sanitização inteligente de nomes, extração de metadados e permite a extração de segmentos temporais sem descarregar o vídeo inteiro.

---

## 📺 Demonstração

O script provides uma interface rica e limpa no terminal, informando o utilizador de forma detalhada antes e após a descarga:

**Descarga de um segmento (Corte temporal):**
```bash
~ ❯ ytdl -s 00:01:15 -e 00:02:30 https://www.youtube.com/watch?v=dQw4w9WgXcQ

 🎬 YT-DLP Downloader Pro 
 ───────────────────────────────────────────────── 
 🏷  Título:    Rick Astley - Never Gonna Give You Up [Segmento]
 👤 Autor:     Rick Astley
 ⏱  Duração:   03:33
 ✂️  Corte:     00:01:15 até 00:02:30
 🖥  Resolução: 1920x1080 (Melhor disponível)
 ───────────────────────────────────────────────── 
 ⏳ A iniciar descarga...

[download]   0.1% of ~15.22MiB at 200.51KiB/s ETA 01:30
[...]

 ───────────────────────────────────────────────── 
 ✅ Sucesso: Ficheiro processado com qualidade máxima.
 📂 Ficheiro: Rick Astley - Never Gonna Give You Up [Segmento].mp4 (15M)
 ───────────────────────────────────────────────── 
```

---

## 🛠 Funcionalidades

- **Descarga de Segmentos (Corte Temporal):** Usa as flags `-s` (início) e `-e` (fim) para descarregar **apenas** o pedaço do vídeo que pretendes, poupando tempo e banda larga.
- **Qualidade Máxima Automática:** Prioriza sempre o melhor vídeo (MP4) e o melhor áudio (M4A), fundindo-os num ficheiro MP4 final de alta qualidade.
- **Sanitização Inteligente de Nomes:** Remove automaticamente caracteres ilegais e emojis dos títulos dos vídeos, garantindo que os ficheiros são sempre guardados sem erros no sistema de ficheiros.
- **Interface Informativa:** Apresenta de forma clara e colorida os metadados (Autor, Duração, Resolução, Estado do Corte) antes de iniciar a descarga.
- **Resiliência e Validação:** Verifica a existência do `yt-dlp` e do `ffmpeg` antes de tentar executar, evitando erros frustrantes a meio do processo.
- **Metadados Incorporados:** Insere automaticamente a miniatura (*thumbnail*) e as legendas disponíveis no ficheiro final.
- **Respeito pelo KISS:** A lógica de corte de vídeo é delegada nativamente no `yt-dlp`, em vez de criar scripts complexos de pós-processamento com o `ffmpeg`.

---

## 📋 Pré-requisitos

Antes de utilizares esta função, garante que tens as seguintes ferramentas instaladas no teu sistema:

1. **Fish Shell** (Versão 3.0 ou superior recomendada)
2. **[yt-dlp](https://github.com/yt-dlp/yt-dlp)**: O motor de descarga.
   ```bash
   pip install yt-dlp
   # ou via brew: brew install yt-dlp
   ```
3. **[ffmpeg](https://ffmpeg.org/)**: Obrigatório para fundir vídeo e áudio de alta qualidade e para processar cortes temporais.
   ```bash
   # Ubuntu/Debian
   sudo apt install ffmpeg
   # macOS
   brew install ffmpeg
   ```
4. **[jq](https://stedolan.github.io/jq/)** *(Opcional, mas altamente recomendado)*: Necessário para extrair e mostrar a duração, autor e resolução no cabeçalho. Se não estiver presente, a descarga funciona na mesma, mas a interface mostra valores padrão.

---

## 🚀 Instalação

A instalação é simples e segue a convenção de funções do Fish Shell.

1. Abre o teu terminal.
2. Cria o diretório de funções do Fish (se não existir):
   ```bash
   mkdir -p ~/.config/fish/functions/
   ```
3. Cria o ficheiro da função:
   ```bash
   nano ~/.config/fish/functions/ytdl.fish
   ```
   *(Podes usar o `vim` ou o `code` em vez do `nano`)*
4. Cola o código completo da função no ficheiro e guarda.
5. Recarrega as funções do Fish:
   ```bash
   source ~/.config/fish/functions/ytdl.fish
   ```

Já podes usar o comando `ytdl` em qualquer lado!

---

## 💻 Utilização

A sintaxe base foi desenhada para ser intuitiva, tirando partido do `argparse` nativo do Fish.

### Sintaxe

```bash
ytdl [OPÇÕES] <URL>
```

### Opções

| Flag Curta | Flag Longa | Descrição | Formato |
|:---|:---|:---|:---|
| `-s` | `--start` | Timestamp de início do vídeo. | `HH:MM:SS` ou Segundos |
| `-e` | `--end` | Timestamp de fim do vídeo. | `HH:MM:SS` ou Segundos |

> **Nota:** Se não forneceres nenhuma das flags, o vídeo inteiro será descarregado.

### Exemplos

**1. Descarregar o vídeo inteiro:**
```bash
ytdl https://www.youtube.com/watch?v=dQw4w9WgXcQ
```

**2. Descarregar a partir dos 2 minutos até ao fim:**
```bash
ytdl --start 00:02:00 https://www.youtube.com/watch?v=dQw4w9WgXcQ
```

**3. Descarregar apenas os primeiros 45 segundos:**
```bash
ytdl -e 45 https://www.youtube.com/watch?v=dQw4w9WgXcQ
```

**4. Descarregar um segmento específico (de 1:30 a 3:15):**
```bash
ytdl -s 00:01:30 -e 00:03:15 https://www.youtube.com/watch?v=dQw4w9WgXcQ
```

---

## ⚙️ Como Funciona (Arquitetura e Princípios)

Esta função não foi escrita de forma descuidada; respeita os princípios de design de software de alto nível:

### 1. Separação de Responsabilidades (SOC)
A função atua como um *Orquestrador*, não como um *Executante*. Ela trata da experiência do utilizador (UX no terminal, cores, validação de input, sanitização), mas delega o trabalho pesado para ferramentas especializadas: o `yt-dlp` faz o download e o `ffmpeg` a fusão.

### 2. KISS (Keep It Simple, Stupid) e YAGNI na Lógica de Corte
Numa abordagem ingénua, um programador poderia descarregar o vídeo inteiro e depois chamar o `ffmpeg -ss [start] -to [end]` para o cortar. Isto viola o KISS e é terrivelmente ineficiente (desperdiça tempo e banda larga). 
Em vez disso, passamos a flag `--download-sections` diretamente ao `yt-dlp`. O motor do yt-dlp irá **apenas** descarregar os segmentos relevantes e efetuar o merge. Não construímos lógica de pós-processamento porque o `yt-dlp` já o faz nativamente (YAGNI - *You Aren't Gonna Need It*).

### 3. Defesa contra Falhas (Defensive Programming)
- **Validação prévia:** Antes de iniciar qualquer download, a função verifica se os binários essenciais existem. É preferível falhar rápido e informar o utilizador do que crashar a meio de um download de 2GB.
- **Escape de Caracteres:** O código utiliza expressões regulares (`regex`) para limpar os títulos extraídos do YouTube. Isto previne erros do sistema de ficheiros ao tentar gravar nomes com `?`, `*`, `<`, `>` ou aspas, que são ilegais em NTFS/FAT32/ext4.
- **Preservação do Estado:** O `$status` do `yt-dlp` é guardado imediatamente numa variável local (`cmd_status`). Isto garante que, mesmo que a verificação do ficheiro com `ls -lh` falhe, o relatório final continua a saber se o download foi um sucesso ou não.

### 4. Escopo de Variáveis (Princípio do Menor Privilégio)
Todas as variáveis de configuração (cores) e de cálculos intermédios foram declaradas com `set -l` (local). Isto garante que o ambiente da shell do utilizador não é poluído com lixo (ex: `$c_red` ou `$clean_title`) após a execução da função terminar.

Se precisares de **precisão milimétrica** (frame-perfect), é necessário forçar a re-codificação. Podes fazer isto editando a função e adicionando a flag `--force-keyframes-at-cuts` ao comando `yt-dlp`. Tenho em conta que isto tornará o processo consideravelmente mais lento e consumirá mais CPU, pois o `ffmpeg` terá de re-codificar o segmento do zero.
```
