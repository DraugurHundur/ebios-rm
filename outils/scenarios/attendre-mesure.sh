# Attend le rapport de mesure écrit par l'image (voir mesurer-tableau.sh).
for i in $(seq 1500); do
  [ -s "$MESURE" ] && break
  [ ! -s "$TEMP/erreur" ] || { photo erreur; echec "erreur pendant la mesure : $(head -1 "$TEMP/erreur")"; }
  sleep 0.2
done
[ -s "$MESURE" ] || { photo attente; echec "mesure non écrite après 5 min"; }
