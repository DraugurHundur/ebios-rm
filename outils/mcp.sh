#!/usr/bin/env bash
# Serveur MCP (Evref-BL/MCP) dans une image Pharo de développement, pour que Claude
# puisse évaluer du code, parcourir les classes et lancer les tests dans une image vivante.
#
#   outils/mcp.sh construire   image build/mcp/EbiosRM-MCP.image : code du dépôt + serveur MCP
#   outils/mcp.sh demarrer     lance le serveur sur 127.0.0.1:$MCP_PORT, en tâche de fond
#   outils/mcp.sh arreter      arrête le serveur lancé par demarrer
#   outils/mcp.sh etat         dit si le serveur répond
#
# Le dépôt reste la seule référence : rien ne doit rester dans cette image, qui se reconstruit.
# Le serveur n'écoute que sur la machine locale, mais tout programme local peut lui faire
# exécuter du code : ne le laisser tourner que pendant le travail.
source "$(dirname "$0")/commun.sh"
MCP_DIR="$BUILD/mcp"
MCP_IMAGE="$MCP_DIR/EbiosRM-MCP.image"
PID="$MCP_DIR/serveur.pid"

repond() { curl -s -o /dev/null -m 3 -w '%{http_code}' "http://127.0.0.1:$MCP_PORT/mcp" 2>/dev/null | grep -qv '^000$'; }

construire() {
  image_prete
  arreter
  etape "Copie de l'image de développement"
  rm -rf "$MCP_DIR"; mkdir -p "$MCP_DIR"
  cp "$IMAGE" "$MCP_IMAGE"; cp "${IMAGE%.image}.changes" "${MCP_IMAGE%.image}.changes"
  cp "$BUILD/image/"*.sources "$MCP_DIR/" 2>/dev/null || true
  etape "Chargement du serveur MCP ($MCP_DEPOT)"
  cd "$MCP_DIR" && "$PHARO" --headless "$MCP_IMAGE" --no-default-preferences evaluate --save "Metacello new
  baseline: 'MCP';
  repository: '$MCP_DEPOT';
  onConflictUseIncoming;
  load: #( 'Core' 'IDE' ).
(Smalltalk globals at: #MCP) name"
}

demarrer() {
  [ -f "$MCP_IMAGE" ] || echec "image MCP absente : lancer outils/mcp.sh construire"
  if repond; then echo "Le serveur répond déjà sur le port $MCP_PORT."; return; fi
  printf 'MCP startOnPort: %s.\n' "$MCP_PORT" > "$MCP_DIR/demarrer.st"
  cd "$MCP_DIR"
  setsid nohup "$PHARO" --headless "$MCP_IMAGE" --no-default-preferences st --no-source demarrer.st \
    > "$MCP_DIR/serveur.log" 2>&1 < /dev/null &
  echo $! > "$PID"
  for _ in $(seq 1 30); do repond && { echo "Serveur MCP prêt : http://127.0.0.1:$MCP_PORT/mcp (pid $(cat "$PID"))"; return; }; sleep 0.5; done
  cat "$MCP_DIR/serveur.log" >&2
  echec "le serveur ne répond pas"
}

arreter() {
  [ -f "$PID" ] || return 0
  kill "$(cat "$PID")" 2>/dev/null || true
  rm -f "$PID"
  echo "Serveur MCP arrêté."
}

etat() {
  if repond; then echo "Le serveur répond sur le port $MCP_PORT."; else echo "Aucun serveur sur le port $MCP_PORT."; fi
}

case "${1:-}" in
  construire) construire ;;
  demarrer) demarrer ;;
  arreter) arreter ;;
  etat) etat ;;
  *) echo "Usage : $0 construire|demarrer|arreter|etat" >&2; exit 2 ;;
esac
