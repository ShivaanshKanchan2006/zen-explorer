"""Deterministic source + unsigned extension packaging. No credentials or local reports."""
import hashlib
import json
import zipfile
from pathlib import Path
root = Path(__file__).resolve().parents[1]
version = json.loads((root / 'extension/manifest.json').read_text())['version']
assert version.count('.') == 2 and all(x.isdigit() for x in version.split('.'))
dist = root / 'dist'
dist.mkdir(exist_ok=True)
xpi = dist / f'ZenExplorer-v{version}-unsigned.xpi'
source = dist / f'ZenExplorer-v{version}.zip'
def write(z, name, data):
    info = zipfile.ZipInfo(name, (2026, 1, 1, 0, 0, 0))
    info.compress_type = zipfile.ZIP_DEFLATED
    info.external_attr = 0o100644 << 16
    z.writestr(info, data)
with zipfile.ZipFile(xpi, 'w') as z:
    for p in sorted((root / 'extension').iterdir()):
        if p.is_file() and p.suffix in {'.js', '.html', '.css', '.json', '.svg', '.txt'}:
            write(z, p.name, p.read_bytes())
# Allowlist source paths; never include generated binaries, logs or local diagnostic reports.
fixed = ['LICENSE', 'THIRD_PARTY_NOTICES.md', 'README.md', 'CHANGELOG.md', 'PRIVACY.md', 'SECURITY.md', 'CONTRIBUTING.md', 'Install.cmd', 'Install.ps1', 'Uninstall.cmd', 'Uninstall.ps1', 'ReleaseCheck.cmd']
files = [root / p for p in fixed]
for folder, suffixes in [('extension', {'.js','.html','.css','.json','.svg','.txt'}), ('native',{'.cs'}), ('tests',{'.ps1','.py','.md'}), ('docs',{'.md','.csv','.png'}), ('installer',{'.ps1','.py','.iss'})]:
    files.extend(p for p in (root/folder).rglob('*') if p.is_file() and p.suffix in suffixes and not p.is_symlink())
with zipfile.ZipFile(source,'w') as z:
    for p in sorted(set(files)):
        write(z,'ZenExplorer/'+p.relative_to(root).as_posix(),p.read_bytes())
    write(z,'ZenExplorer/ZenExplorer-unsigned.xpi',xpi.read_bytes())
assets = [xpi,source]
setup = dist / f'ZenExplorer-Companion-v{version}.exe'
if setup.is_file(): assets.append(setup)
(dist/'SHA256SUMS.txt').write_text(''.join(f'{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.name}\n' for p in assets),encoding='ascii')
print(f'Built {source.name} and unsigned XPI; setup included in checksums: {setup.is_file()}')
