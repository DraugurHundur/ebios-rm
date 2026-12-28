# Texte mis en forme (J10), fenêtre de 1100x520 : saisie au clavier, boutons Gras et Liste numérotée,
# caractères ordinaires que Microdown prendrait pour du balisage, puis export HTML.
clic() { xdotool mousemove "$1" "$2"; sleep 0.2; xdotool click 1; sleep 0.6; }
taper() { xdotool type --delay 80 "$1"; sleep 0.4; }
clic 270 400
xdotool key ctrl+End Return Return; taper "Mesures prévues"
xdotool key shift+Home; sleep 0.4
clic 50 13; photo 1-gras
xdotool key End Return; taper "chiffrer les postes nomades"
xdotool key Return; taper "former l'équipe à l'hameçonnage"
xdotool key shift+Up shift+Home; sleep 0.4
clic 362 13; photo 2-liste
xdotool key ctrl+End Return Return; taper "% de réussite visé : 80 ; budget < 10 k€ ; @RSSI"
photo 3-caracteres
clic 50 505; photo 4-export
