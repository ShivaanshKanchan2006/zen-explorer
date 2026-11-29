"""Development-only package check; no Windows or third-party dependencies.
Usage: python tests/PackageCheck.py path/to/ZenExplorer-vX.Y.Z.zip
Checks consistency and ZIP integrity, not security/signatures or native execution.
"""
import hashlib
import io
import json
import re
import sys
import zipfile
from pathlib import PurePosixPath, Path

path = Path(sys.argv[1])
with zipfile.ZipFile(path) as package:
    assert package.testzip() is None, 'Damaged release ZIP'
    names = package.namelist()
    assert len(names) == len(set(names)), 'Duplicate package paths'
    assert all(PurePosixPath(n).parts[0] == 'ZenExplorer' and '..' not in PurePosixPath(n).parts and '\\' not in n for n in names), 'Unexpected package paths'
    read = lambda name: package.read('ZenExplorer/' + name)
    manifest = json.loads(read('extension/manifest.json'))
    version = manifest['version']
    assert re.fullmatch(r'\d+\.\d+\.\d+', version)
    assert version in path.name
    assert manifest['browser_specific_settings']['gecko']['id'] == 'zen-explorer@local.dev'
    assert manifest['browser_specific_settings']['gecko']['strict_min_version'] == '140.0'
    assert manifest['browser_specific_settings']['gecko']['data_collection_permissions'] == {'required': ["personallyIdentifyingInfo","searchTerms","authenticationInfo","financialAndPaymentInfo","healthInfo","personalCommunications","locationInfo"]}
    assert set(manifest['permissions']) == {'nativeMessaging', 'storage'}
    assert manifest['content_security_policy'] == "script-src 'self'; object-src 'none'; connect-src 'none'"
    for filename, token in [('extension/explorer.js', f"VERSION='{version}'"), ('native/Host.cs', f'const string Version="{version}"'), ('extension/explorer.html', 'v' + version), ('tests/WindowsSmoke.ps1', version)]:
        assert token in read(filename).decode('utf-8'), f'Version mismatch: {filename}'
    with zipfile.ZipFile(io.BytesIO(read('ZenExplorer-unsigned.xpi'))) as xpi:
        assert xpi.testzip() is None, 'Damaged unsigned XPI'
        extension_files = {n.split('extension/', 1)[1] for n in names if n.startswith('ZenExplorer/extension/') and not n.endswith('/')}
        assert set(xpi.namelist()) == extension_files, 'Unexpected XPI files'
        for name in extension_files:
            assert xpi.read(name) == read('extension/' + name), f'XPI mismatch: {name}'
    assert read('LICENSE') == read('extension/LICENSE.txt'), 'License mismatch'
    read('THIRD_PARTY_NOTICES.md')
    assert read('extension/THIRD_PARTY_NOTICES.txt') == read('THIRD_PARTY_NOTICES.md'), 'Notices mismatch'
    for required in ('Install.cmd','Install.ps1','Uninstall.cmd','Uninstall.ps1','ReleaseCheck.cmd','README.md','docs/SIGNING.md','docs/TESTING.md','tests/ReleaseCheck.ps1','tests/NativeTestSupport.ps1','tests/ProtocolSmoke.ps1','tests/WindowsSmoke.ps1','tests/ImportSmoke.ps1','tests/Benchmark.ps1','tests/ReadSessionSmoke.ps1','tests/SessionBenchmark.ps1','tests/TransferBenchmark.ps1','tests/ReleaseValidationManual.md'):
        read(required)
    print(f'PASS: v{version} release ZIP and unsigned XPI integrity, source parity, manifest, versions and required files')
print('SHA-256:', hashlib.sha256(path.read_bytes()).hexdigest())
