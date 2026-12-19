"""Pack a standard single-threaded Godot 4.7.2 web build into one offline HTML file."""
from base64 import b64encode
from pathlib import Path
import gzip
import html
import re

root = Path(__file__).parent
build = root / "build"
page = (build / "index.html").read_text()
loader = (build / "index.js").read_text()
page = re.sub(r'<link [^>]+href="index[^>]+>', '', page)
page = page.replace('<head>', '<head><link rel="icon" href="data:,">')
page = page.replace('lang="en"', 'lang="de"').replace('src="index.png"', '')
page = page.replace("background-color: black;", "background-color: #193329;")
page = page.replace('</style>', '''
#status {background:#193329; color: #ffecbc; font: 24px Georgia, serif}
#status:before {content: "Motocu  ·  Auf der Veranda";}
#status-progress {accent-color:#ffc067;}
#status-splash {display:none;}
</style>''')
# Supply only local Godot assets. Stream the larger files into the usual engine loader.
assets = []
for ext in ('pck', 'wasm'):
    encoded = b64encode(gzip.compress((build / ('index.' + ext)).read_bytes(), compresslevel=5, mtime=0))
    assets.append(f'"index.{ext}":"{encoded.decode()}"')
loader = loader.replace('return fetch(file).then(', 'return localFile(file).then(')
assert 'localFile(file)' in loader
for suffix in ('.audio.worklet.js', '.audio.position.worklet.js'):
    data = b64encode((build / ('index' + suffix)).read_bytes()).decode()
    key = 'return `${loadPath}' + suffix + '`;'
    assert key in loader
    loader = loader.replace(key, f'return URL.createObjectURL(new Blob([atob("{data}")],{{type:"text/javascript"}}));')

local = '''
function localFile(file) {
    const bytes = Uint8Array.from(atob(files[file]), c => c.charCodeAt(0));
    const stream = new Blob([bytes]).stream().pipeThrough(new DecompressionStream("gzip"));
    const type = file.endsWith(".wasm") ? "application/wasm" : "application/octet-stream";
    return Promise.resolve(new Response(stream, {headers: {"Content-Type": type}}));
}
'''
notices = '\n'.join((root / ('Godot-' + key + '.txt')).read_text() for key in ('LICENSE','COPYRIGHT'))
script = '<script>const files={' + ','.join(assets) + '};\n' + local + loader + '</script>'
page = page.replace('<script src="index.js"></script>',script)
page = page.replace('</body>', '<pre hidden>' + html.escape(notices) + '</pre></body>')
(build / 'Moosflaum.html').write_text(page)
