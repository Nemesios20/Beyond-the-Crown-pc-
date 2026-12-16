#!/bin/bash
# Graba cuadros de la prueba de estilo. Uso: bash herramientas/estilo/captura.sh 2d|pixel|ps2 CUADROS [CARPETA]
M=$1; N=$2
D=${3:-/tmp/capturas/estilo_$M}
rm -rf $D; mkdir -p $D
cd "$(dirname "$0")/../../prueba-estilo"
timeout 300 xvfb-run -a -s "-screen 0 1280x720x24" ${GODOT:-godot} --path . --rendering-driver opengl3 --resolution 1152x648 --fixed-fps 60 --write-movie $D/f.png --quit-after $N -- --ir=$M > $D/log.txt 2>&1
grep -E "ERROR|SCRIPT" $D/log.txt | sort | uniq -c | head -8
ls $D | wc -l
