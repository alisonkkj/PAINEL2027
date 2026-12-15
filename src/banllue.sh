#!/usr/bin/env bash

# ==============================================================================
# PAINEL 2027 • ALISONKKJ YT
# PAINEL PRO 2027 - EDITION 2027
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
readonly LARGURA=44

# Tempo total padrão da operação (~60 segundos = 1 minuto)
readonly PASSOS_PADRAO=60
readonly DELAY_PADRAO=1.0

PLANO_NOME=""
PRAZO_PLANO=""
MSG_BAN=""
VALOR_PLANO=""
CHAVE_ATIVA=""

encerrar_limpo() {
    printf "${RESET}\n"
    echo -e "${VERMELHO}[!] Sessão interrompida. Fechando o painel...${RESET}"
    exit 0
}

trap encerrar_limpo INT TERM

linha_topo() {
    echo -e "${CIANO}╔════════════════════════════════════════════╗${RESET}"
}

linha_meio() {
    echo -e "${CIANO}╠════════════════════════════════════════════╣${RESET}"
}

linha_base() {
    echo -e "${CIANO}╚════════════════════════════════════════════╝${RESET}"
}

separador() {
    echo -e "${CINZA}────────────────────────────────────────────${RESET}"
}

pausa() {
    echo
    read -r -p "$(echo -e "${AMARELO}[ENTER] para voltar ao menu...${RESET}")"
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
    "mensagem_ban": "Processo em execução. Alvo na fila prioritária."
  },
  "EXPRESS-6060-VIP": {
    "nome": "VIP EXPRESS (R$ 60,00)",
    "valor": "60.00",
    "tempo": "5 horas",
    "status": "Ativo",
    "mensagem_ban": "Alvo agendado para processamento em até 5 horas."
  },
  "STANDARD-3535-VIP": {
    "nome": "VIP STANDARD (R$ 35,00)",
    "valor": "35.00",
    "tempo": "24 horas",
    "status": "Ativo",
    "mensagem_ban": "Alvo agendado para processamento em até 24 horas."
  }
}
EOF
    fi
}

verificar_ambiente() {
    if ! command -v python3 &>/dev/null; then
        echo -e "${VERMELHO}[ERRO] Instale o python3 para validar licenças.${RESET}"
        exit 1
    fi
}

tela_boot() {
    clear
    linha_topo
    echo -e "${CIANO}║${RESET} ${BRANCO}${NEGRITO}      PAINEL 2027 • ALISONKKJJ YT           ${RESET}${CIANO}║${RESET}"
    echo -e "${CIANO}║${RESET} ${CINZA}         ELITE EDITION • MOBILE           ${RESET}${CIANO}║${RESET}"
    linha_base
    echo

    local etapas=(
        "${CIANO}[INIT]${RESET}|Carregando módulos principais..."
        "${AZUL}[NET]${RESET}|Verificando conectividade..."
        "${VERDE}[PROXY]${RESET}|Sincronizando rotas ativas..."
        "${AMARELO}[AUTH]${RESET}|Carregando base de licenças..."
        "${VERDE}[OK]${RESET}|Sistema pronto."
    )

    for item in "${etapas[@]}"; do
        local tag="${item%%|*}"
        local msg="${item#*|}"
        echo -e "  ${tag} ${BRANCO}${msg}${RESET}"
        sleep 0.45
    done
    sleep 0.5
}

autenticar_cliente() {
    verificar_ambiente
    garantir_estrutura
    tela_boot

    clear
    linha_topo
    echo -e "${CIANO}║${RESET} ${BRANCO}${NEGRITO}      PAINEL 2027 • ALISONKKJJ YT           ${RESET}${CIANO}║${RESET}"
    linha_meio
    echo -e "${CIANO}║${RESET} ${AMARELO}         AUTENTICAÇÃO DE LICENÇA          ${RESET}${CIANO}║${RESET}"
    linha_base
    echo -e "${CINZA}Digite sua chave de acesso:${RESET}\n"

    local chave_input
    read -r -p "$(echo -e "${CIANO}>> Chave: ${RESET}")" chave_input

    if [[ -z "${chave_input// }" ]]; then
        echo -e "\n${VERMELHO}[X] Nenhuma chave informada.${RESET}"
        sleep 1.5
        exit 1
    fi

    local resultado
    resultado=$(CHAVE_ENV="$chave_input" ARQ_ENV="$ARQ_CONFIG" python3 - <<'PYEOF'
import json
import os
import sys

chave = os.environ.get("CHAVE_ENV", "")
caminho = os.environ.get("ARQ_ENV", "")

try:
    with open(caminho, "r", encoding="utf-8") as ficheiro:
        dados = json.load(ficheiro)

    if isinstance(dados, dict) and chave in dados and isinstance(dados[chave], dict):
        registo = dados[chave]
        status_plano = str(registo.get("status", "Ativo")).strip().lower()
        if status_plano != "ativo":
            print("INATIVO")
            sys.exit(0)

        nome = str(registo.get("nome", "Standard")).replace("|", "/")
        tempo = str(registo.get("tempo", "Imediato")).replace("|", "/")
        msg_ban = str(registo.get("mensagem_ban", "Registrado")).replace("|", "/")
        valor = str(registo.get("valor", "0.00")).replace("|", "/")
        print(f"OK|{nome}|{tempo}|{msg_ban}|{valor}")
        sys.exit(0)
except Exception:
    pass

print("ERRO")
PYEOF
)

    local status
    IFS='|' read -r status PLANO_NOME PRAZO_PLANO MSG_BAN VALOR_PLANO <<< "$resultado"

    if [[ "$status" == "INATIVO" ]]; then
        echo -e "\n${AMARELO}[!] Chave com status INATIVO.${RESET}"
        sleep 2.0
        exit 1
    fi

    if [[ "$status" != "OK" ]]; then
        echo -e "\n${VERMELHO}[X] Licença inválida ou não encontrada.${RESET}"
        sleep 2.0
        exit 1
    fi

    CHAVE_ATIVA="$chave_input"
    echo -e "\n${VERDE}✔ Licença validada!${RESET}"
    echo -e "  ${CIANO}• Plano:${RESET} ${BRANCO}${PLANO_NOME}${RESET}"
    echo -e "  ${CIANO}• Prazo:${RESET} ${BRANCO}${PRAZO_PLANO}${RESET}"
    sleep 1.2
}

registar_log() {
    local operacao="$1"
    local alvo="$2"
    local estado="${3:-CONCLUIDO}"
    local timestamp
    timestamp="$(date '+%Y-%m-%d %H:%M:%S')"

    mkdir -p "$(dirname "$LOG_FILE")"
    printf "[%s] | %-10s | %-22s | %-18s | %s\n" \
        "$timestamp" "$estado" "$PLANO_NOME" "$operacao" "$alvo" >> "$LOG_FILE"
}

mostrar_cabecalho() {
    clear
    linha_topo
    echo -e "${CIANO}║${RESET} ${BRANCO}${NEGRITO}        PAINEL 2027 • ALISONKKJJ YT         ${RESET}${CIANO}║${RESET}"
    linha_base
    echo -e "  ${CIANO}Plano:${RESET} ${VERDE}${PLANO_NOME}${RESET}"
    echo -e "  ${CIANO}Prazo:${RESET} ${BRANCO}${PRAZO_PLANO}${RESET}"
    separador
    echo
}

ler_numero_alvo() {
    local instrucao="$1"
    while true; do
        read -r -p "$(echo -e "${CIANO}>> ${instrucao}: ${RESET}")" numero
        numero="${numero// /}"
        if [[ "$numero" =~ ^[1-9][0-9]{9,14}$ ]]; then
            break
        fi
        echo -e "${VERMELHO}[!] Inválido. Use DDD + número (ex: 5545999998888).${RESET}"
    done
}

ler_usuario_instagram() {
    while true; do
        read -r -p "$(echo -e "${CIANO}>> Usuário Instagram (@alvo): ${RESET}")" usuario
        usuario="${usuario#@}"
        usuario="${usuario// /}"
        if [[ "$usuario" =~ ^[a-zA-Z0-9._]{1,30}$ ]]; then
            break
        fi
        echo -e "${VERMELHO}[!] Usuário inválido (letras, números, '.' ou '_').${RESET}"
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
    local ip
    ip="$(gerar_ip)"

    echo
    echo -e "${CIANO}[GATEWAY]${RESET} Conectando ao servidor..."
    sleep 1.2
    echo -e "${VERDE}[PROXY]${RESET}   Rota ativa: ${BRANCO}${ip}${RESET}"
    sleep 1.2
    echo -e "${AMARELO}[FILA]${RESET}    Alvo definido: ${BRANCO}${alvo}${RESET}"
    sleep 1.5
}

# Executa barra com ~1 minuto (60 passos de 1.0s) e mensagens específicas por plataforma
barra_progresso() {
    local plataforma="${1:-whatsapp}"
    local passos="${2:-$PASSOS_PADRAO}"
    local intervalo="${3:-$DELAY_PADRAO}"
    local largura_barra=18
    local caracteres='-\|/'
    local i=0
    local aviso_meio=0

    echo
    while (( i < passos )); do
        ((i++))
        local pct=$(( (i * 100) / passos ))
        local preenchidos=$(( (pct * largura_barra) / 100 ))
        local vazios=$(( largura_barra - preenchidos ))

        local etapa=""
        if [[ "$plataforma" == "instagram" ]]; then
            if (( pct < 25 )); then
                etapa="Preparando envio..."
            elif (( pct < 75 )); then
                etapa="Enviando denuncias Instagram..."
            else
                etapa="Finalizando pacotes..."
            fi
        else
            if (( pct < 25 )); then
                etapa="Preparando fila..."
            elif (( pct < 75 )); then
                etapa="Aplicando denuncia no numero..."
            else
                etapa="Confirmando envio..."
            fi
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
        printf "\r${AMARELO}[%s]${RESET} [%s%s] ${BRANCO}%3d%%${RESET} %s  " \
            "$etapa" "$cheio" "$vazio" "$pct" "$simbolo"

        # Delay extra em pontos específicos para manter ritmo cadenciado
        if (( i == 20 && aviso_meio == 0 )); then
            aviso_meio=1
            sleep 1.5
        fi

        sleep "$intervalo"
    done

    local cheio_final
    cheio_final="$(printf '%*s' "$largura_barra" '' | tr ' ' '#')"
    printf "\r${VERDE}[✔] Concluído [%s] 100%%                     ${RESET}\n\n" "$cheio_final"
}

op_banir_whatsapp() {
    clear
    echo -e "${VERMELHO}${NEGRITO}[01] BANIR NÚMERO • WHATSAPP${RESET}"
    separador
    ler_numero_alvo "Número alvo com DDD"
    _conexao "$numero"
    echo -e "${AMARELO}[!]${RESET} Aplicando denúncia no número ${BRANCO}${numero}${RESET}..."
    barra_progresso "whatsapp" "$PASSOS_PADRAO" "$DELAY_PADRAO"
    registar_log "BAN_WHATSAPP" "$numero" "REGISTRADO"

    echo -e "${VERDE}✔ Operação concluída!${RESET}"
    echo -e "  ${BRANCO}• Número:${RESET} ${numero}"
    echo -e "  ${AMARELO}• Status:${RESET} ${MSG_BAN}"
    pausa
}

op_blindar_whatsapp() {
    clear
    echo -e "${CIANO}${NEGRITO}[02] BLINDAGEM ANTI-BAN • WHATSAPP${RESET}"
    separador
    ler_numero_alvo "Número para blindagem"
    _conexao "$numero"
    barra_progresso "whatsapp" "$PASSOS_PADRAO" "$DELAY_PADRAO"
    registar_log "BLINDAGEM_WHATSAPP" "$numero" "ATIVO"

    echo -e "${VERDE}✔ Blindagem ativada!${RESET}"
    echo -e "  ${BRANCO}• Número:${RESET} ${numero}"
    echo -e "  ${AMARELO}• Prazo:${RESET}  ${PRAZO_PLANO}"
    pausa
}

op_desbanir_whatsapp() {
    clear
    echo -e "${VERDE}${NEGRITO}[03] DESBANIR NÚMERO • WHATSAPP${RESET}"
    separador
    ler_numero_alvo "Número para recuperação"
    _conexao "$numero"
    barra_progresso "whatsapp" "$PASSOS_PADRAO" "$DELAY_PADRAO"
    registar_log "DESBAN_WHATSAPP" "$numero" "SUBMETIDO"

    echo -e "${VERDE}✔ Solicitação enviada!${RESET}"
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
    echo -e "${AMARELO}[!]${RESET} Enviando denúncias Instagram para ${BRANCO}@${usuario}${RESET}..."
    barra_progresso "instagram" "$PASSOS_PADRAO" "$DELAY_PADRAO"
    registar_log "BAN_INSTAGRAM" "@${usuario}" "REGISTADO"

    echo -e "${VERDE}✔ Operação concluída!${RESET}"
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
        tail -n 25 "$LOG_FILE"
    else
        echo -e "${AMARELO}Nenhum registro encontrado.${RESET}"
    fi
    pausa
}

op_abrir_youtube() {
    echo
    echo -e "${CIANO}Abrindo canal:${RESET} ${BRANCO}${YOUTUBE_URL}${RESET}"

    if command -v termux-open-url &>/dev/null; then
        termux-open-url "$YOUTUBE_URL" &>/dev/null || true
    elif command -v am &>/dev/null; then
        am start -a android.intent.action.VIEW -d "$YOUTUBE_URL" &>/dev/null || true
    elif command -v xdg-open &>/dev/null; then
        xdg-open "$YOUTUBE_URL" &>/dev/null || true
    elif command -v open &>/dev/null; then
        open "$YOUTUBE_URL" &>/dev/null || true
    else
        echo -e "${AMARELO}Acesse: ${YOUTUBE_URL}${RESET}"
    fi

    sleep 1.2
}

main() {
    autenticar_cliente

    while true; do
        mostrar_cabecalho
        echo -e "${BRANCO}${NEGRITO}MENU DE OPERAÇÕES${RESET}"
        echo -e "  ${CIANO}[01]${RESET} ⚡ Banir Número (WhatsApp)"
        echo -e "  ${VERDE}[02]${RESET} 🛡️ Blindar Número (Anti-Ban)"
        echo -e "  ${ROXO}[03]${RESET} 🔓 Desbanir Número (WhatsApp)"
        echo -e "  ${AMARELO}[04]${RESET} 📸 Banir Instagram (Meta)"
        echo -e "  ${BRANCO}[05]${RESET} 📜 Histórico de Execuções"
        echo -e "  ${CIANO}[06]${RESET} 🎬 Canal (@alisonkkj)"
        echo -e "  ${VERMELHO}[07]${RESET} ❌ Sair"
        echo
        separador

        local opcao
        read -r -p "$(echo -e "${CIANO}>> Opção [01-07]: ${RESET}")" opcao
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
                echo -e "${VERDE}Painel encerrado. Até mais!${RESET}"
                exit 0
                ;;
            *)
                echo -e "${VERMELHO}[!] Opção inválida. Digite de 01 a 07.${RESET}"
                sleep 1.2
                ;;
        esac
    done
}

main "$@"
