"""Static checks for the private GitHub source snapshot (not native testing)."""
import ast
import json
from pathlib import Path
root = Path(__file__).resolve().parents[1]
m = json.loads((root/'extension/manifest.json').read_text())
v = m['version']
assert m['browser_specific_settings']['gecko']['id'] == 'zen-explorer@local.dev'
assert m['browser_specific_settings']['gecko']['strict_min_version'] == '140.0'
assert m['browser_specific_settings']['gecko']['data_collection_permissions'] == {'required': ["personallyIdentifyingInfo","searchTerms","authenticationInfo","financialAndPaymentInfo","healthInfo","personalCommunications","locationInfo"]}
assert m['incognito'] == 'not_allowed'
assert set(m['permissions']) == {'nativeMessaging', 'storage'}
assert m['content_security_policy'] == "script-src 'self'; object-src 'none'; connect-src 'none'"
for p, token in [('extension/explorer.js', f"VERSION='{v}'"), ('native/Host.cs', f'const string Version="{v}"'), ('extension/explorer.html', 'v'+v), ('tests/WindowsSmoke.ps1', v)]:
    assert token in (root/p).read_text(encoding='utf-8-sig'), f'Version mismatch: {p}'
for p in (root/'tests').glob('*.py'):
    ast.parse(p.read_text(encoding='utf-8-sig'), filename=str(p))
for p in ('README.md', 'PRIVACY.md', 'SECURITY.md', 'CHANGELOG.md', 'docs/SIGNING.md', 'docs/TESTING.md', 'Install.cmd', 'Install.ps1', 'ReleaseCheck.cmd'):
    assert (root/p).is_file(), p
assert (root/'LICENSE').read_bytes() == (root/'extension/LICENSE.txt').read_bytes()
assert (root/'THIRD_PARTY_NOTICES.md').read_bytes() == (root/'extension/THIRD_PARTY_NOTICES.txt').read_bytes()
assert 'const int ProtocolVersion=1;' in (root/'native/Host.cs').read_text()
assert "PROTOCOL_VERSION=1, CAPABILITY_PROFILE='core-v1'" in (root/'extension/explorer.js').read_text()
for p in ('installer/Build-Companion.ps1','installer/Companion.iss','installer/package.py','tests/setup_smoke.py','tests/firefox_native_smoke.py'):
    assert (root/p).is_file(), p
print(f'PASS: v{v} manifest, source version agreement, test syntax and repository documents')
