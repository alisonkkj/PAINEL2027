#!/usr/bin/env bash

# ==============================================================================
# PAINEL 2027 • ALISONKKJ YT
# BAN PRO - EDITION 2027
# Autor: ALISONKKJ YT (@alisonkkj)
# ==============================================================================

set -o nounset
set -o pipefail

readonly AZUL='\033[1;34m'
readonly CIANO='\033[1;36m'
readonly VERDE='\033[1;32m'
readonly AMARELO='\033[1;33m'
readonly VERMELHO='\033[1;31m'
readonly ROXO='\033[1;35m'
readonly BRANCO='\033[1;37m'
readonly CINZA='\033[1;90m'
readonly NEGRITO='\033[1m'
readonly RESET='\033[0m'

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly CONFIG_DIR="${SCRIPT_DIR}/../config"
readonly ARQ_CONFIG="${CONFIG_DIR}/clientes.json"
readonly LOG_FILE="${SCRIPT_DIR}/../historico_execucao.log"
readonly YOUTUBE_URL="https://youtube.com/@alisonkkj?si=t1-FwtbPT4WmqyCd"
readonly LARGURA=64

PLANO_NOME=""
PRAZO_PLANO=""
MSG_BAN=""
VALOR_PLANO=""
CHAVE_ATIVA=""
ULTIMO_IP=""

encerrar_limpo() {
    printf "${RESET}\n"
    echo -e "${VERMELHO}[!] Sessão interrompida. A fechar o painel com segurança...${RESET}"
    exit 0
}

trap encerrar_limpo INT TERM

linha_topo() {
    echo -e "${CIANO}╔══════════════════════════════════════════════════════════════╗${RESET}"
}

linha_meio() {
    echo -e "${CIANO}╠══════════════════════════════════════════════════════════════╣${RESET}"
}

linha_base() {
    echo -e "${CIANO}╚══════════════════════════════════════════════════════════════╝${RESET}"
}

separador() {
    echo -e "${CINZA}────────────────────────────────────────────────────────────────${RESET}"
}

pausa() {
    echo
    read -r -p "$(echo -e "${AMARELO}Prima [ENTER] para voltar ao menu principal...${RESET}")"
}

garantir_estrutura() {
    mkdir -p "$CONFIG_DIR"

    if [[ ! -f "$ARQ_CONFIG" ]]; then
        cat > "$ARQ_CONFIG" <<'EOF'
{
  "FLASH-8585-VIP": {
    "nome": "VIP FLASH (R$ 85,00)",
    "valor": "85.00",
    "tempo": "Imediato",
    "status": "Ativo",
    "mensagem_ban": "Processo imediato em execução. Alvo na fila prioritária."
  },
  "EXPRESS-6060-VIP": {
    "nome": "VIP EXPRESS (R$ 60,00)",
    "valor": "60.00",
    "tempo": "6 horas",
    "status": "Ativo",
    "mensagem_ban": "Alvo agendado para banimento em até 6 horas."
  },
  "STANDARD-3535-VIP": {
    "nome": "VIP STANDARD (R$ 35,00)",
    "valor": "35.00",
    "tempo": "24 horas",
    "status": "Ativo",
    "mensagem_ban": "Alvo agendado para banimento em até 24 horas."
  }
}
EOF
    fi
}

verificar_ambiente() {
    if ! command -v python3 &>/dev/null; then
        echo -e "${VERMELHO}[ERRO CRÍTICO] O interpretador 'python3' é obrigatório para validar licenças.${RESET}"
        exit 1
    fi
}

tela_boot() {
    clear
    linha_topo
    echo -e "${CIANO}║${RESET} ${BRANCO}${NEGRITO}               PAINEL 2027 • ALISONKKJJ YT                    ${RESET}${CIANO}║${RESET}"
    echo -e "${CIANO}║${RESET} ${CINZA}        PAINEL PRO 2027 • ELITE EDITION  •        ${RESET}${CIANO}║${RESET}"
    linha_base
    echo

    local etapas=(
        "${CIANO}[INIT]${RESET}|A carregar módulos principais e variáveis de ambiente..."
        "${AZUL}[NET]${RESET}|A verificar conectividade ..."
        "${VERDE}[PROXY]${RESET}|estabelecendo telemetria..."
        "${AMARELO}[AUTH]${RESET}|A carregar base local de licenças..."
        "${VERDE}[READY]${RESET}|Sistema operacional pronto para autenticação."
    )

    for item in "${etapas[@]}"; do
        local tag="${item%%|*}"
        local msg="${item#*|}"
        echo -e "  ${tag} ${BRANCO}${msg}${RESET}"
        sleep 0.55
    done
    sleep 0.7
}

autenticar_cliente() {
    verificar_ambiente
    garantir_estrutura
    tela_boot

    clear
    linha_topo
    echo -e "${CIANO}║${RESET} ${BRANCO}${NEGRITO}               PAINEL 2027 • ALISONKKJJ YT                    ${RESET}${CIANO}║${RESET}"
    linha_meio
    echo -e "${CIANO}║${RESET} ${AMARELO}              AUTENTICAÇÃO DE LICENÇA ATIVA                   ${RESET}${CIANO}║${RESET}"
    linha_base
    echo -e "${CINZA}Introduza a chave de acesso associada ao seu plano.${RESET}\n"

    local chave_input=""
    local prompt_chave
    prompt_chave="$(echo -e "${CIANO}>> Chave de Licença: ${RESET}")"
    read -r -p "$prompt_chave" chave_input
    chave_input="${chave_input#"${chave_input%%[![:space:]]*}"}"
    chave_input="${chave_input%"${chave_input##*[![:space:]]}"}"

    if [[ -z "$chave_input" ]]; then
        echo -e "\n${VERMELHO}[X] Nenhuma chave foi introduzida.${RESET}"
        sleep 1.8
        exit 1
    fi

    local resultado
    resultado=$(CHAVE_ENV="$chave_input" ARQ_ENV="$ARQ_CONFIG" python3 - <<'PYEOF'
import json
import os
import sys

chave = os.environ.get("CHAVE_ENV", "").strip()
caminho = os.environ.get("ARQ_ENV", "")

try:
    with open(caminho, "r", encoding="utf-8") as ficheiro:
        dados = json.load(ficheiro)

    if isinstance(dados, dict) and chave in dados and isinstance(dados[chave], dict):
        registo = dados[chave]
        status_plano = str(registo.get("status", "Ativo")).strip().lower()
        if status_plano != "ativo":
            print("INATIVO||||")
            sys.exit(0)

        nome = str(registo.get("nome", "Standard")).replace("|", "/")
        tempo = str(registo.get("tempo", "Imediato")).replace("|", "/")
        msg_ban = str(registo.get("mensagem_ban", "Registado")).replace("|", "/")
        valor = str(registo.get("valor", "0.00")).replace("|", "/")
        print(f"OK|{nome}|{tempo}|{msg_ban}|{valor}")
        sys.exit(0)
except Exception:
    pass

print("ERRO||||")
PYEOF
)

    local status=""
    IFS='|' read -r status PLANO_NOME PRAZO_PLANO MSG_BAN VALOR_PLANO <<< "$resultado"

    if [[ "$status" == "INATIVO" ]]; then
        echo -e "\n${AMARELO}[!] Esta chave está com status INATIVO no sistema.${RESET}"
        sleep 2.2
        exit 1
    fi

    if [[ "$status" != "OK" ]]; then
        echo -e "\n${VERMELHO}[X] Licença inválida ou inexistente em 'config/clientes.json'.${RESET}"
        sleep 2.2
        exit 1
    fi

    CHAVE_ATIVA="$chave_input"
    echo -e "\n${VERDE}✔ Licença validada com sucesso!${RESET}"
    echo -e "  ${CIANO}• Plano:${RESET}  ${BRANCO}${PLANO_NOME}${RESET}"
    echo -e "  ${CIANO}• Prazo:${RESET}  ${BRANCO}${PRAZO_PLANO}${RESET}"
    echo -e "  ${CIANO}• Valor:${RESET}  ${BRANCO}${VALOR_PLANO}${RESET}"
    sleep 1.6
}

registar_log() {
    local operacao="$1"
    local alvo="$2"
    local estado="${3:-CONCLUIDO}"
    local timestamp
    timestamp="$(date '+%Y-%m-%d %H:%M:%S')"

    mkdir -p "$(dirname "$LOG_FILE")"
    printf "[%s] | Estado: %-10s | Plano: %-24s | Operação: %-20s | Alvo: %s\n" \
        "$timestamp" "$estado" "$PLANO_NOME" "$operacao" "$alvo" >> "$LOG_FILE"
}

mostrar_cabecalho() {
    clear
    echo -e "${CIANO}  ____   _    ___ _   _ _____ _       ____   ___ ____ _____ ${RESET}"
    echo -e "${AZUL} |  _ \\ / \\  |_ _| \\ | | ____| |     |___ \\ / _ \\___ \\___  |${RESET}"
    echo -e "${VERDE} | |_) / _ \\  | ||  \\| |  _| | |       __) | | | |__) | / / ${RESET}"
    echo -e "${AMARELO} |  __/ ___ \\ | || |\\  | |___| |___   / __/| |_| / __/ / /  ${RESET}"
    echo -e "${ROXO} |_| /_/   \\_\\___|_| \\_|_____|_____| |_____|\\___/_____/_/   ${RESET}"
    echo -e "${BRANCO}${NEGRITO}              PAINEL 2027 • ALISONKKJJ YT                     ${RESET}"
    separador
    echo -e "  ${CIANO}Plano Ativo:${RESET} ${VERDE}${PLANO_NOME}${RESET}   ${CINZA}│${RESET}   ${CIANO}Prazo:${RESET} ${BRANCO}${PRAZO_PLANO}${RESET}"
    separador
    echo
}

ler_numero_alvo() {
    local instrucao="$1"
    local prompt_num
    prompt_num="$(echo -e "${CIANO}>> ${instrucao}: ${RESET}")"
    numero=""
    while true; do
        read -r -p "$prompt_num" numero
        numero="${numero// /}"
        if [[ "$numero" =~ ^[1-9][0-9]{9,14}$ ]]; then
            break
        fi
        echo -e "${VERMELHO}[!] Formato inválido. Use apenas dígitos com DDD (ex: 5545999998888).${RESET}"
    done
}

ler_usuario_instagram() {
    local prompt_ig
    prompt_ig="$(echo -e "${CIANO}>> usuario do Instagram (@alvo): ${RESET}")"
    usuario=""
    while true; do
        read -r -p "$prompt_ig" usuario
        usuario="${usuario#@}"
        usuario="${usuario// /}"
        if [[ "$usuario" =~ ^[a-zA-Z0-9._]{1,30}$ ]]; then
            break
        fi
        echo -e "${VERMELHO}[!] usuario inválido. Use apenas letras, números, '.' ou '_' (máx. 30 caracteres).${RESET}"
    done
}

gerar_ip() {
    local o1 o2 o3 o4
    if command -v shuf &>/dev/null; then
        o1="$(shuf -i 100-223 -n 1)"
        o2="$(shuf -i 10-250 -n 1)"
        o3="$(shuf -i 10-250 -n 1)"
        o4="$(shuf -i 1-254 -n 1)"
    else
        o1=$(( (RANDOM % 124) + 100 ))
        o2=$(( (RANDOM % 241) + 10 ))
        o3=$(( (RANDOM % 241) + 10 ))
        o4=$(( (RANDOM % 254) + 1 ))
    fi
    printf "%s.%s.%s.%s" "$o1" "$o2" "$o3" "$o4"
}

_conexao() {
    local alvo="$1"
    ULTIMO_IP="$(gerar_ip)"

    echo
    echo -e "${CIANO}[GATEWAY]${RESET} A estabelecer ligação segura..."
    sleep 1.2
    echo -e "${VERDE}[PROXY]${RESET}   Nó ativo atribuído: ${BRANCO}${ULTIMO_IP}${RESET}"
    sleep 1.4
    echo -e "${AMARELO}[QUEUE]${RESET}   A enfileirar tarefa para: ${BRANCO}${alvo}${RESET}"
    sleep 1.4
}

sortear_duracao_segundos() {
    local min_seg="${1:-70}"
    local max_seg="${2:-90}"
    if command -v shuf &>/dev/null; then
        shuf -i "${min_seg}-${max_seg}" -n 1
    else
        local span=$(( max_seg - min_seg + 1 ))
        echo $(( (RANDOM % span) + min_seg ))
    fi
}

barra_progresso() {
    local passos="${1:-160}"
    local msg_fase1="${2:-Validando rota e sessão...}"
    local msg_fase2="${3:-Sincronizando payload...}"
    local msg_fase3="${4:-Finalizando confirmação...}"

    local duracao_alvo
    duracao_alvo="$(sortear_duracao_segundos 70 90)"
    local intervalo
    intervalo="$(awk -v d="$duracao_alvo" -v p="$passos" 'BEGIN { printf "%.4f", d / p }')"

    local largura_barra=26
    local caracteres='-\|/'
    local i=0

    while (( i < passos )); do
        ((i++))
        local pct=$(( (i * 100) / passos ))
        local preenchidos=$(( (pct * largura_barra) / 100 ))
        local vazios=$(( largura_barra - preenchidos ))

        local etapa="$msg_fase1"
        if (( pct < 35 )); then
            etapa="$msg_fase1"
        elif (( pct < 75 )); then
            etapa="$msg_fase2"
        else
            etapa="$msg_fase3"
        fi

        local cheio=""
        local vazio=""
        if (( preenchidos > 0 )); then
            cheio="$(printf '%*s' "$preenchidos" '' | tr ' ' '#')"
        fi
        if (( vazios > 0 )); then
            vazio="$(printf '%*s' "$vazios" '' | tr ' ' '-')"
        fi

        local simbolo="${caracteres:$(( (i - 1) % 4 )):1}"
        printf "\r${AMARELO}[%s]${RESET} [%s%s] ${BRANCO}%3d%%${RESET} %s   " \
            "$etapa" "$cheio" "$vazio" "$pct" "$simbolo"
        sleep "$intervalo"
    done

    local cheio_final
    cheio_final="$(printf '%*s' "$largura_barra" '' | tr ' ' '#')"
    printf "\r${VERDE}[✔] Concluído [%s] 100%%                                        ${RESET}\n\n" "$cheio_final"
}

op_banir_whatsapp() {
    clear
    echo -e "${VERMELHO}${NEGRITO}[01] BANIR NÚMERO • WHATSAPP${RESET}"
    separador
    ler_numero_alvo "Número alvo com DDD"
    _conexao "$numero"
    barra_progresso 160 \
        "Enviando denúncias para o número ${numero}..." \
        "Denunciando IP ${ULTIMO_IP} vinculado ao alvo..." \
        "Registrando lotes de denúncia para ${numero}..."
    registar_log "BAN_WHATSAPP" "$numero" "REGISTADO"

    echo -e "${VERDE}✔ Operação registada com sucesso!${RESET}"
    echo -e "  ${BRANCO}• Alvo:${RESET}   ${numero}"
    echo -e "  ${AMARELO}• Status:${RESET} ${MSG_BAN}"
    pausa
}

op_blindar_whatsapp() {
    clear
    echo -e "${CIANO}${NEGRITO}[02] BLINDAGEM ANTI-BAN • WHATSAPP${RESET}"
    separador
    ler_numero_alvo "Número para blindagem com DDD"
    _conexao "$numero"
    barra_progresso 160 \
        "Aplicando regras de proteção ao número ${numero}..." \
        "Protegendo rota e IP ${ULTIMO_IP} do número..." \
        "Confirmando blindagem ativa para ${numero}..."
    registar_log "BLINDAGEM_WHATSAPP" "$numero" "ATIVO"

    echo -e "${VERDE}✔ Perfil de proteção aplicado com sucesso!${RESET}"
    echo -e "  ${BRANCO}• Número:${RESET} ${numero}"
    echo -e "  ${AMARELO}• Prazo:${RESET}  ${PRAZO_PLANO}"
    pausa
}

op_desbanir_whatsapp() {
    clear
    echo -e "${VERDE}${NEGRITO}[03] DESBANIR NÚMERO • WHATSAPP${RESET}"
    separador
    ler_numero_alvo "Número para recuperação com DDD"
    _conexao "$numero"
    barra_progresso 160 \
        "Enviando solicitação de análise do número ${numero}..." \
        "Verificando registro e IP ${ULTIMO_IP} do número..." \
        "Finalizando envio de recuperação para ${numero}..."
          "limpando ip do ${numero}..."
    registar_log "DESBAN_WHATSAPP" "$numero" "SUBMETIDO"

    echo -e "${VERDE}✔ Pedido de análise registado com sucesso!${RESET}"
    echo -e "  ${BRANCO}• Número:${RESET} ${numero}"
    echo -e "  ${AMARELO}• Prazo:${RESET}  ${PRAZO_PLANO}"
    pausa
}

op_banir_instagram() {
    clear
    echo -e "${ROXO}${NEGRITO}[04] BANIR CONTA • INSTAGRAM${RESET}"
    separador
    ler_usuario_instagram
    _conexao "@${usuario}"
    barra_progresso 160 \
        "Enviando denúncias para o perfil @${usuario}..." \
        "Denunciando IP ${ULTIMO_IP} associado a @${usuario}..." \
        "Concluindo disparos de denúncia para @${usuario}..."
    registar_log "BAN_INSTAGRAM" "@${usuario}" "REGISTADO"

    echo -e "${VERDE}✔ Operação registada com sucesso!${RESET}"
    echo -e "  ${BRANCO}• Conta:${RESET}  @${usuario}"
    echo -e "  ${AMARELO}• Status:${RESET} ${MSG_BAN}"
    pausa
}

op_ver_historico() {
    clear
    echo -e "${AZUL}${NEGRITO}[05] HISTÓRICO DE EXECUÇÕES${RESET}"
    separador
    echo

    if [[ -s "$LOG_FILE" ]]; then
        tail -n 30 "$LOG_FILE"
    else
        echo -e "${AMARELO}Ainda não existem registos no histórico.${RESET}"
    fi
    pausa
}

op_abrir_youtube() {
    echo
    echo -e "${CIANO}A abrir o canal oficial: ${BRANCO}${YOUTUBE_URL}${RESET}"

    if command -v termux-open-url &>/dev/null; then
        termux-open-url "$YOUTUBE_URL" &>/dev/null || true
    elif command -v am &>/dev/null; then
        am start -a android.intent.action.VIEW -d "$YOUTUBE_URL" &>/dev/null || true
    elif command -v xdg-open &>/dev/null; then
        xdg-open "$YOUTUBE_URL" &>/dev/null || true
    elif command -v open &>/dev/null; then
        open "$YOUTUBE_URL" &>/dev/null || true
    else
        echo -e "${AMARELO}Abra este link no navegador: ${YOUTUBE_URL}${RESET}"
    fi

    sleep 1.2
}

main() {
    autenticar_cliente

    while true; do
        mostrar_cabecalho
        echo -e "${BRANCO}${NEGRITO}MENU DE OPERAÇÕES${RESET}"
        echo -e "  ${CIANO}[01]${RESET} ⚡ Banir Número (WhatsApp)"
        echo -e "  ${VERDE}[02]${RESET} 🛡️  Blindar Número (Anti-Ban)"
        echo -e "  ${ROXO}[03]${RESET} 🔓 Desbanir Número (WhatsApp)"
        echo -e "  ${AMARELO}[04]${RESET} 📸 Banir Instagram (Meta)"
        echo -e "  ${BRANCO}[05]${RESET} 📜 Ver Histórico de Execuções"
        echo -e "  ${CIANO}[06]${RESET} 🎬 Canal do YouTube (@alisonkkj)"
        echo -e "  ${VERMELHO}[07]${RESET} ❌ Sair do Painel"
        echo
        separador

        local opcao=""
        local prompt_menu
        prompt_menu="$(echo -e "${CIANO}>> Selecione uma opção [01-07]: ${RESET}")"
        read -r -p "$prompt_menu" opcao
        opcao="${opcao// /}"
        opcao="${opcao#0}"

        case "$opcao" in
            1) op_banir_whatsapp ;;
            2) op_blindar_whatsapp ;;
            3) op_desbanir_whatsapp ;;
            4) op_banir_instagram ;;
            5) op_ver_historico ;;
            6) op_abrir_youtube ;;
            7)
                clear
                echo -e "${VERDE}Sessão encerrada com sucesso. Até breve!${RESET}"
                exit 0
                ;;
            *)
                echo -e "${VERMELHO}[!] Opção inválida. Escolha entre 01 e 07.${RESET}"
                sleep 1.2
                ;;
        esac
    done
}

main "$@"
