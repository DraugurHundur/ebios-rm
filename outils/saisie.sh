# Saisie au clavier dans l'application lancée par ecran-paquet.sh (recette-atelier1.sh, recette-atelier2.sh).
# À inclure avec « source » après ecran-paquet.sh.

# Texte tapé dans le champ qui a le clavier : les lettres accentuées par leurs touches du clavier français
# (deux touches pour ê, ï…), le reste par « xdotool type ».
# « É », « → »… n'ont pas de touche sur le clavier français : clavier_francais (commun.sh) leur en donne une.
declare -A TOUCHES=([é]=eacute [è]=egrave [à]=agrave [ù]=ugrave [ç]=ccedilla [œ]=oe [«]=guillemotleft [»]=guillemotright
  [ê]="dead_circumflex e" [â]="dead_circumflex a" [î]="dead_circumflex i" [ô]="dead_circumflex o" [û]="dead_circumflex u"
  [ë]="dead_diaeresis e" [ï]="dead_diaeresis i" [→]=rightarrow [É]=Eacute)
taper() {
  local texte="$1" morceau="" c
  for ((i = 0; i < ${#texte}; i++)); do
    c="${texte:i:1}"
    if [ -n "${TOUCHES[$c]:-}" ]; then
      [ -z "$morceau" ] || xdotool type --delay 25 -- "$morceau"
      morceau=""
      # shellcheck disable=SC2086
      xdotool key --delay 40 ${TOUCHES[$c]}
    else
      morceau+="$c"
    fi
  done
  [ -z "$morceau" ] || xdotool type --delay 25 -- "$morceau"
  sleep 0.3
}
# Une ligne de tableau : le premier champ est ouvert, texte sélectionné ; Tab passe au suivant.
ligne() {
  local premier=1
  for champ in "$@"; do
    [ $premier = 1 ] || touches Tab
    premier=0
    # « ↓2 » : la deuxième proposition, prise aux flèches ; le Tab qui suit doit la valider (W4).
    if [[ "$champ" =~ ^↓([0-9])$ ]]; then for _ in $(seq "${BASH_REMATCH[1]}"); do touches Down; done
    elif [ -n "$champ" ]; then taper "$champ"; fi
  done
  touches Return; sleep 0.5
}
page() { clic 200 "$1"; sleep 1; }
# PAS=1 : une photo après chaque ligne saisie, pour comprendre un échec.
PAS_N=0
pas() { [ -z "${PAS:-}" ] || { PAS_N=$((PAS_N + 1)); photo "pas-$(printf %02d $PAS_N)"; echo "  pas $PAS_N : $(sonde etude | cut -d'|' -f1) $(sonde focus | cut -c1-40)"; }; }
