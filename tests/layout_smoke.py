"""Layout regressions using the same simulated filesystem as ui_smoke.py.
Run with Python + Playwright + Chromium. No native filesystem operations.
"""
import ast
import base64
from pathlib import Path
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parents[1]
mock=next(ast.literal_eval(n.value) for n in ast.parse((root/'tests/ui_smoke.py').read_text()).body if isinstance(n,ast.Assign) and any(isinstance(t,ast.Name) and t.id=='mock' for t in n.targets))
with sync_playwright() as p:
    b=p.chromium.launch(executable_path='/usr/bin/chromium' if Path('/usr/bin/chromium').exists() else None,args=['--no-sandbox'])
    page=b.new_page(viewport={'width':1280,'height':800})
    errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    html=(root/'extension/explorer.html').read_text().replace('<link rel="stylesheet" href="style.css">','<style>'+(root/'extension/style.css').read_text()+'</style>').replace('<script defer src="explorer.js"></script>','')
    html=html.replace('src="icon.svg"','src="data:image/svg+xml;base64,'+base64.b64encode((root/'extension/icon.svg').read_bytes()).decode()+'"')
    page.set_content(html);page.evaluate(mock+';history.replaceState=()=>{};');page.add_script_tag(content=(root/'extension/explorer.js').read_text())
    page.wait_for_function('state.home && !state.busy')
    page.evaluate(r'''()=>{window.longPath='D:\\Projects\\'+ 'ExtremelyLongUnbrokenParentFolder'.repeat(3)+'\\'+'ExtremelyLongPinnedFolderName'.repeat(5);state.prefs.pins=[longPath,'C:\\Users\\Test\\Downloads'];state.prefs.recent=[longPath];state.prefs.rememberRecent=true;state.history=[null,longPath];render();}''')
    if '--baseline' in __import__('sys').argv:
        page.screenshot(path=str(root.parent/'baseline-long-path.png'))
        print(page.evaluate("""()=>({tile: [...document.querySelectorAll('.tile small')].map(n=>[n.clientWidth,n.scrollWidth]),sidebar:[$('sidebar').clientWidth,$('sidebar').scrollWidth],content:[$('content').clientWidth,$('content').scrollWidth]})"""));b.close();raise SystemExit
    for width,height in [(1280,800),(850,650),(690,700),(520,430),(360,640),(320,480)]:
        page.set_viewport_size({'width':width,'height':height});page.wait_for_timeout(60)
        assert page.evaluate("document.documentElement.scrollWidth<=innerWidth+1"),f'page overflow {width}'
        assert page.evaluate("$('sidebar').scrollWidth<=$('sidebar').clientWidth+1"),f'sidebar overflow {width}'
        assert page.evaluate("$('content').scrollWidth<=$('content').clientWidth+1"),f'home overflow {width}'
        assert page.evaluate("[...document.querySelectorAll('.tile small')].every(n=>n.scrollWidth<=n.clientWidth+1)"),f'tile path overflow {width}'
        assert page.evaluate("$('pins').querySelector('.nav').title===longPath && $('pins').querySelector('.pinrow>button:last-child').getBoundingClientRect().right<=$('sidebar').getBoundingClientRect().right"),f'unpin clipped {width}'
        assert page.evaluate("[...document.querySelectorAll('.pinrow .nav .fileicon')].every(n=>n.getBoundingClientRect().width>=16)"),f'pin icon clipped {width}'
        assert page.evaluate("[...document.querySelectorAll('.tile')].some(n=>n.title===longPath)"), 'full path tooltip missing'
        # A path in navigation history must not make the context menu wider than the viewport.
        page.evaluate("showNavHistory({clientX:innerWidth-5,clientY:innerHeight-5})")
        assert page.evaluate("(()=>{const m=$('menu'),r=m.getBoundingClientRect();return r.right<=innerWidth+1&&r.bottom<=innerHeight+1&&m.scrollWidth<=m.clientWidth+1})()"),f'menu overflow {width}'
        page.keyboard.press('Escape')
        if width==690:page.screenshot(path=str(root.parent/'ZenExplorer-long-pins-split.png'))
        if width==1280:page.screenshot(path=str(root.parent/'ZenExplorer-long-pins.png'))
    # Home tiles must update immediately on unpin, not wait for navigation.
    page.set_viewport_size({'width':1280,'height':800})
    page.locator('#pins .pinrow>button:last-child').first.click()
    assert page.evaluate("![...document.querySelectorAll('.tile')].some(n=>n.title===longPath)")
    page.evaluate("state.prefs.pins.unshift(longPath);render()")
    # The same layout should remain usable in light mode and narrow dialogs.
    page.set_viewport_size({'width':320,'height':480})
    page.locator('#settings').click();page.locator('#themeMode').select_option('light');page.locator('#closeSettings').click()
    page.wait_for_function("document.documentElement.style.colorScheme==='light'")
    assert page.evaluate("$('content').scrollWidth<=$('content').clientWidth+1")
    page.evaluate("()=>{void ask('Copy to folder','A very long destination: '+longPath,longPath,'Continue',true,[{name:longPath,path:longPath}],false,true)}")
    assert page.evaluate("$('dialog').scrollWidth<=$('dialog').clientWidth+1 && $('confirmDialog').getBoundingClientRect().right<=innerWidth")
    page.locator('#cancelDialog').click()
    page.locator('#settings').click();page.locator('#themeMode').select_option('auto');page.locator('#closeSettings').click()
    # Verify the actual pin path, not the shortened display label, is used for actions.
    page.set_viewport_size({'width':1280,'height':800});page.locator('#pins .nav').first.click();page.wait_for_function('state.path===longPath && !state.busy')
    assert page.locator('#address').input_value()==page.evaluate('longPath')
    assert page.evaluate("requests.some(r=>r.op==='list'&&r.path===longPath)")
    page.wait_for_timeout(100)
    assert page.evaluate("Math.abs($('crumb').scrollWidth-$('crumb').clientWidth-$('crumb').scrollLeft)<3")
    page.locator('#pins .pinrow>button:last-child').first.click();assert page.evaluate('!state.prefs.pins.includes(longPath)')
    # Preview heading and details paths with long unbroken names, selection and narrow view.
    page.evaluate(r'''()=>{state.items=[{name:'VeryLongFileName'.repeat(12)+'.txt',path:longPath+'\\'+ 'VeryLongFileName'.repeat(12)+'.txt',kind:'file',size:1024,type:'Text document',modified:'2026-11-28T00:00:00Z'}];state.total=1;render();select(0);showPreview();}''')
    for width in [1280,850,690,520,360,320]:
        page.set_viewport_size({'width':width,'height':640});page.wait_for_timeout(60)
        assert page.evaluate("$('preview').scrollWidth<=$('preview').clientWidth+1"),f'preview overflow {width}'
        assert page.evaluate("$('preview').getBoundingClientRect().right<=innerWidth+1"),f'preview clipped {width}'
    assert page.evaluate("same('C:/Users/Test','c:\\\\Users\\\\Test') && bytes(.5).endsWith(' B') && bytes(-1)==='—'")
    assert not errors,errors
    print('PASS: long pin and recent paths, home tiles, full-path tooltips, unpin and navigation, breadcrumb end visibility, history menus and preview at 320–1280 px; no page errors')
    b.close()
