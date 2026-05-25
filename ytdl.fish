function ytdl --description "Ferramenta profissional de download de vídeo (Youtube/Outros) via CLI"
    # ─────────────────────────────────────────────────────────────
    # 1. Configuração de Cores e Estética
    # ─────────────────────────────────────────────────────────────
    set -l c_reset (tput sgr0)
    set -l c_bold (tput bold)
    set -l c_dim (tput dim)
    set -l c_red (tput setaf 1)
    set -l c_green (tput setaf 2)
    set -l c_yellow (tput setaf 3)
    set -l c_blue (tput setaf 4)
    set -l c_magenta (tput setaf 5)
    set -l c_cyan (tput setaf 6)
    set -l c_muted (tput setaf 8)

    # ─────────────────────────────────────────────────────────────
    # 2. Verificação de Dependências Críticas
    # ─────────────────────────────────────────────────────────────
    if not type -q yt-dlp
        echo "$c_red ❌ Erro Crítico: $c_reset O comando 'yt-dlp' não foi encontrado."
        echo "$c_muted    Por favor instale via: pip install yt-dlp $c_reset"
        return 1
    end

    if not type -q ffmpeg
        echo "$c_red ❌ Erro Crítico: $c_reset O 'ffmpeg' não foi encontrado."
        echo "$c_muted    O ffmpeg é obrigatório para fundir vídeo e áudio em alta qualidade. $c_reset"
        return 1
    end

    # ─────────────────────────────────────────────────────────────
    # 3. Parsing de Argumentos (SOLID: Responsabilidade Única)
    # ─────────────────────────────────────────────────────────────
    # Opções: -s/--start (Início) e -e/--end (Fim) no formato HH:MM:SS ou segundos
    argparse 's/start=' 'e/end=' -- $argv

    if test $status -ne 0
        echo "$c_red ❌ Erro: $c_reset Argumentos inválidos."
        echo "$c_bold Uso: $c_reset ytdl [-s INÍCIO] [-e FIM] <URL>"
        return 1
    end

    if test (count $argv) -eq 0
        echo "$c_red ❌ Erro: $c_reset Nenhum URL fornecido."
        echo "$c_bold Uso: $c_reset ytdl [-s INÍCIO] [-e FIM] <URL>"
        return 1
    end

    set -l url $argv[1]

    # ─────────────────────────────────────────────────────────────
    # 4. Lógica de Segmentação (KISS: Usar o motor nativo do yt-dlp)
    # ─────────────────────────────────────────────────────────────
    set -l section_args ""
    set -l segment_info ""
    set -l name_suffix ""

    if set -q _flag_start
        set -l start_ts $_flag_start
        # Se não houver fim, assume-se que vai até ao final do vídeo
        set -l end_ts (set -q _flag_end; and echo $_flag_end; or echo "")

        if test -n "$end_ts"
            set section_args "--download-sections=*$start_ts-$end_ts"
            set segment_info "$start_ts até $end_ts"
        else
            set section_args "--download-sections=*$start_ts-inf"
            set segment_info "$start_ts até ao fim"
        end
        set name_suffix " [Segmento]"
    else if set -q _flag_end
        # Se apenas o fim for definido, começa do segundo 0
        set section_args "--download-sections=*00:00:00-$_flag_end"
        set segment_info "Início até $_flag_end"
        set name_suffix " [Segmento]"
    end

    # ─────────────────────────────────────────────────────────────
    # 5. Obtenção de Metadados e Definição do Nome
    # ─────────────────────────────────────────────────────────────
    echo "$c_dim $c_cyan ℹ️  A inspecionar conteúdo remoto... $c_reset"

    set -l raw_title (yt-dlp --get-title --no-playlist "$url" 2>/dev/null)
    set -l final_name ""

    if test -n "$raw_title"
        set -l clean_title (string replace --all --regex '[<>:"/\\|?*]' '' -- $raw_title)
        set -l clean_title (string replace --all --regex '[^\w\sÀ-ÿ-]' '' -- $clean_title)
        set -l clean_title (string trim -- $clean_title)

        if test -z "$clean_title"
            set final_name (string sub -s 1 -l 8 (random)(random))
        else
            set final_name $clean_title
        end
    else
        set final_name (string sub -s 1 -l 8 (random)(random))
    end

    # Adiciona o sufixo ao nome se for um segmento
    set final_name "$final_name$name_suffix"

    # Obter dados extras para o Header
    set -l json_data (yt-dlp --dump-json --no-playlist "$url" 2>/dev/null)

    set -l duration_sec 0
    set -l uploader "Desconhecido"
    set -l resolution "N/A"

    if test -n "$json_data"
        if type -q jq
            set duration_sec (echo "$json_data" | jq -r '.duration // 0')
            set uploader (echo "$json_data" | jq -r '.uploader // "Desconhecido"')
            set -l width (echo "$json_data" | jq -r '.width // 0')
            set -l height (echo "$json_data" | jq -r '.height // 0')

            if test $width -gt 0
                set resolution "$width"x"$height"
            end
        end
    end

    set -l dur_min (math "floor($duration_sec / 60)")
    set -l dur_sec (math "$duration_sec % 60")
    set -l dur_text (printf "%02d:%02d" $dur_min $dur_sec)

    # ─────────────────────────────────────────────────────────────
    # 6. Renderização da Interface
    # ─────────────────────────────────────────────────────────────
    clear
    echo ""
    echo "$c_bold $c_magenta 🎬 YT-DLP Downloader Pro $c_reset"
    echo "$c_muted ───────────────────────────────────────────────── $c_reset"
    echo "$c_bold 🏷  Título:    $c_reset $final_name"
    echo "$c_bold 👤 Autor:     $c_reset $uploader"
    echo "$c_bold ⏱  Duração:   $c_reset $dur_text"
    
    # Mostra informação de corte apenas se aplicável (YAGNI)
    if test -n "$segment_info"
        echo "$c_bold ✂️  Corte:     $c_reset $c_yellow$segment_info$c_reset"
    end
    
    echo "$c_bold 🖥  Resolução: $c_reset $resolution (Melhor disponível)"
    echo "$c_muted ───────────────────────────────────────────────── $c_reset"
    echo "$c_info ⏳ A iniciar descarga... $c_reset"
    echo ""

    # ─────────────────────────────────────────────────────────────
    # 7. Execução da Descarga (Defensive Programming)
    # ─────────────────────────────────────────────────────────────
    set -l output_template "$final_name.%(ext)s"

    # A flag --force-keyframes-at-cuts garante que o corte é preciso a nível de frame,
    # contudo requer re-encode. Se preferires velocidade (corte em keyframes), remove-a.
    # Deixei a lógica simples e nativa para evitar falhas de sincronia de áudio.
    yt-dlp \
        $section_args \
        --format "bestvideo[ext=mp4]+bestaudio[ext=m4a]/bestvideo+bestaudio/best" \
        --output "$output_template" \
        --merge-output-format mp4 \
        --no-mtime \
        --embed-thumbnail \
        --embed-subs \
        --progress \
        "$url"

    set -l cmd_status $status

    # ─────────────────────────────────────────────────────────────
    # 8. Relatório Final
    # ─────────────────────────────────────────────────────────────
    echo ""
    echo "$c_muted ───────────────────────────────────────────────── $c_reset"

    if test $cmd_status -eq 0
        set -l final_file "$final_name.mp4"
        if test -f "$final_file"
             set -l file_size (ls -lh "$final_file" | awk '{print $5}')
             echo "$c_green ✅ Sucesso: $c_reset Ficheiro processado com qualidade máxima."
             echo "$c_bold 📂 Ficheiro: $c_reset $final_file ($file_size)"
        else
             echo "$c_green ✅ Sucesso: $c_reset Descarga concluída."
        end
    else
        echo "$c_red ❌ Erro: $c_reset A operação falhou ou foi interrompida."
        echo "$c_muted Dica: Se o corte falhou, verifique se as timestamps estão no formato HH:MM:SS ou em segundos (ex: 90). $c_reset"
    end

    echo "$c_muted ───────────────────────────────────────────────── $c_reset"
end
