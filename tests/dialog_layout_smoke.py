"""Responsive dialog and UI copy regression tests against the simulated filesystem."""
import ast
import base64
from pathlib import Path
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parents[1]
mock=next(ast.literal_eval(n.value) for n in ast.parse((root/'tests/ui_smoke.py').read_text()).body if isinstance(n,ast.Assign) and any(isinstance(t,ast.Name) and t.id=='mock' for t in n.targets))
with sync_playwright() as p:
    b=p.chromium.launch(executable_path='/usr/bin/chromium' if Path('/usr/bin/chromium').exists() else None,args=['--no-sandbox'])
    page=b.new_page(viewport={'width':1764,'height':864})
    errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    html=(root/'extension/explorer.html').read_text().replace('<link rel="stylesheet" href="style.css">','<style>'+(root/'extension/style.css').read_text()+'</style>').replace('<script defer src="explorer.js"></script>','')
    html=html.replace('src="icon.svg"','src="data:image/svg+xml;base64,'+base64.b64encode((root/'extension/icon.svg').read_bytes()).decode()+'"')
    page.set_content(html);page.evaluate(mock+';history.replaceState=()=>{};');page.add_script_tag(content=(root/'extension/explorer.js').read_text())
    page.wait_for_function('state.home && !state.busy')
    page.locator('#quick button').filter(has_text='Downloads').click();page.wait_for_function('state.path && !state.busy')
    page.get_by_text('Notes.txt',exact=True).click()
    page.evaluate('()=>{void transferTo(false)}');page.locator('#dialog').wait_for()
    assert page.locator('#dialog').bounding_box()['width']==560
    assert len(page.locator('#dialogText').inner_text())<100
    assert page.locator('#dialogVerify').is_visible()
    page.screenshot(path=str(root.parent/'ZenExplorer-copy-polished.png'))
    for width,height in [(1764,864),(1280,800),(690,700),(520,430),(360,640),(320,480)]:
        page.set_viewport_size({'width':width,'height':height});page.wait_for_timeout(40)
        assert page.evaluate("$('dialog').scrollWidth<=$('dialog').clientWidth+1 && $('dialog').getBoundingClientRect().right<=innerWidth"),width
        assert page.locator('#dialog').bounding_box()['width']<=560
        assert page.locator('#dialogVerify').is_visible()
    page.locator('#cancelDialog').click()
    page.set_viewport_size({'width':1764,'height':864})
    page.locator('#rename').click();page.locator('#dialog').wait_for()
    assert page.locator('#dialog').bounding_box()['width']==440
    assert page.locator('#dialogText').is_hidden()
    page.screenshot(path=str(root.parent/'ZenExplorer-rename-polished.png'));page.locator('#cancelDialog').click()
    page.locator('#recycleBin').click();page.locator('#binRows').get_by_text('Deleted notes.txt',exact=True).wait_for()
    assert page.locator('#recycleDialog').bounding_box()['width']==650
    assert len(page.locator('#recycleDialog > p').nth(1).inner_text())<90
    assert page.get_by_role('button',name='Restore…').is_visible()
    assert page.get_by_role('button',name='Open Windows Recycle Bin').is_visible()
    page.screenshot(path=str(root.parent/'ZenExplorer-recycle-polished.png'))
    # Actual recycle list at narrow viewport; retain original actions.
    for width,height in [(690,700),(520,430),(360,640),(320,480)]:
        page.set_viewport_size({'width':width,'height':height});page.wait_for_timeout(40)
        assert page.evaluate("$('recycleDialog').scrollWidth<=$('recycleDialog').clientWidth+1 && $('recycleDialog').getBoundingClientRect().right<=innerWidth"),width
    page.locator('#closeRecycle').click()
    # Every dialog's normal cap and small viewport fit, including long content.
    caps={'settingsDialog':520,'historyDialog':520,'diagnosticsDialog':520,'compareDialog':560,'duplicatesDialog':700,'flagsDialog':440}
    for id,cap in caps.items():
        page.set_viewport_size({'width':1764,'height':864});page.evaluate('(id)=>$(id).showModal()',id)
        assert page.locator('#'+id).bounding_box()['width']==cap,id
        for width in [690,320]:
            page.set_viewport_size({'width':width,'height':480});page.wait_for_timeout(30)
            assert page.evaluate('(id)=>$(id).scrollWidth<=$(id).clientWidth+1 && $(id).getBoundingClientRect().right<=innerWidth',id),(id,width)
        page.evaluate('(id)=>$(id).close()',id)
    assert not errors,errors
    print('PASS: compact/destination dialog sizing; all 8 dialogs fit desktop and narrow viewports; transfer, rename and Recycle Bin copy and actions; no page errors')
    b.close()
