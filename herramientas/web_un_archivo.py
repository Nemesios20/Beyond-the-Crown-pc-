"""Junta la versión web ya preparada (build/web-publicar) en UN SOLO archivo .html.
Así se puede descargar y abrir con doble clic, sin internet y sin servidor.
Uso: python3 web_un_archivo.py build/web-publicar salida.html
"""
import base64, os, sys

origen, salida = sys.argv[1], sys.argv[2]
def leer(n, modo="r"):
    with open(os.path.join(origen, n), modo) as f:
        return f.read()
def data_uri(n, tipo):
    return "data:%s;base64,%s" % (tipo, base64.b64encode(leer(n, "rb")).decode())

html = leer("index.html")
# el motor y los datos van dentro de la página (la página ya sabe descomprimirlos)
dentro = "<script>%s</script>\n<script>%s</script>\n" % (leer("motor.js"), leer("datos.js"))
# el sonido de Godot carga dos archivos "worklet": se los damos como "data:" (funciona al abrir el archivo con doble clic)
worklets = {n: leer(n) for n in os.listdir(origen) if n.endswith("worklet.js")}
sonido = """<script>
(() => {
  const w = %s;
  const original = AudioWorklet.prototype.addModule;
  AudioWorklet.prototype.addModule = function (ruta, op) {
    for (const n in w) if (String(ruta).endsWith(n)) {
      ruta = "data:text/javascript;base64," + btoa(unescape(encodeURIComponent(w[n])));
    }
    return original.call(this, ruta, op);
  };
})();
</script>
""" % __import__("json").dumps(worklets)
html = html.replace('<script src="index.js"></script>', dentro + sonido + "<script>" + leer("index.js").replace("</script", "<\\/script") + "</script>", 1)
html = html.replace('src="index.png"', 'src="%s"' % data_uri("index.png", "image/png"))
for n in ("index.icon.png", "index.apple-touch-icon.png"):
    html = html.replace('href="%s"' % n, 'href="%s"' % data_uri(n, "image/png"))
with open(salida, "w", encoding="utf-8") as f:
    f.write(html)
print(salida, round(os.path.getsize(salida) / 1e6, 1), "MB")
