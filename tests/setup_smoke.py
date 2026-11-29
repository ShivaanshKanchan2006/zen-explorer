"""Mock-only first-launch, retry and protocol-gating checks; no native helper or network."""
import ast
import base64
from pathlib import Path
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parents[1]
mock=next(ast.literal_eval(n.value) for n in ast.parse((root/'tests/ui_smoke.py').read_text()).body if isinstance(n,ast.Assign) and any(isinstance(t,ast.Name) and t.id=='mock' for t in n.targets))
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path='/usr/bin/chromium' if Path('/usr/bin/chromium').exists() else None,args=['--no-sandbox'])
    page=browser.new_page(viewport={'width':1280,'height':800})
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    html=(root/'extension/explorer.html').read_text().replace('<link rel="stylesheet" href="style.css">','<style>'+(root/'extension/style.css').read_text()+'</style>').replace('<script defer src="explorer.js"></script>','')
    html=html.replace('src="icon.svg"','src="data:image/svg+xml;base64,'+base64.b64encode((root/'extension/icon.svg').read_bytes()).decode()+'"')
    page.set_content(html);page.evaluate(mock+";history.replaceState=()=>{};window.originalSend=browser.runtime.sendNativeMessage;browser.runtime.sendNativeMessage=async()=>{throw Error('No native host');};void 0;")
    page.add_script_tag(content=(root/'extension/explorer.js').read_text())
    page.get_by_role('heading',name='Connect your Windows companion').wait_for()
    assert page.locator('#copy').is_disabled() and page.locator('#newFolder').is_disabled()
    assert page.get_by_role('link',name='Get Windows companion').get_attribute('href')=='https://github.com/ShivaanshKanchan2006/zen-explorer/releases'
    for width in (1280,640,360,320):
        page.set_viewport_size({'width':width,'height':640})
        assert page.evaluate("(()=>{const r=document.querySelector('.setup-panel').getBoundingClientRect();return r.left>=0&&r.right<=innerWidth+1})()"), width
    page.set_viewport_size({'width':1280,'height':800})
    page.screenshot(path=str(root.parent/'ZenExplorer-setup.png'))
    page.evaluate('()=>{browser.runtime.sendNativeMessage=originalSend}')
    page.get_by_role('button',name='Check connection').click();page.wait_for_function('state.home && !state.busy')
    assert page.locator('.setup-panel').count()==0
    assert not errors, errors
    # A browser without data-consent support must never contact the native helper.
    denied=browser.new_page(viewport={'width':1280,'height':800})
    denied.set_content(html);denied.evaluate(mock+";history.replaceState=()=>{};browser.permissions.getAll=async()=>({});void 0;")
    denied.add_script_tag(content=(root/'extension/explorer.js').read_text())
    denied.get_by_role('heading',name='Local file access requires consent').wait_for()
    assert denied.evaluate('requests.length===0 && readPorts===0')
    denied.get_by_role('button',name='Check permissions again').click()
    assert denied.evaluate('requests.length===0 && readPorts===0')
    denied.evaluate("()=>{browser.permissions.getAll=async()=>({data_collection:[\"personallyIdentifyingInfo\",\"searchTerms\",\"authenticationInfo\",\"financialAndPaymentInfo\",\"healthInfo\",\"personalCommunications\",\"locationInfo\"]})}")
    denied.get_by_role('button',name='Check permissions again').click()
    denied.wait_for_function('state.home && !state.busy')
    browser.close()
print('PASS: missing companion, responsive setup, disabled writes and connection retry')
