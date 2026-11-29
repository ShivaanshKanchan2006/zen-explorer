"""Real Firefox + Windows native host smoke test. CI/test VM only, disposable files."""
import json
import os
import shutil
import tempfile
from pathlib import Path
from urllib.parse import urlencode

from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.firefox.options import Options
from selenium.webdriver.firefox.service import Service
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC

ROOT = Path(__file__).resolve().parents[1]
ID = "zen-explorer@local.dev"
version = json.loads((ROOT / "extension/manifest.json").read_text())["version"]
if os.name != "nt" or os.environ.get("ZEN_FIREFOX_TEST") != "1":
    raise SystemExit("Use an isolated Windows runner/test VM and set ZEN_FIREFOX_TEST=1.")
xpi = ROOT / "dist" / f"ZenExplorer-v{version}-unsigned.xpi"
assert xpi.is_file(), "Build the unsigned XPI with installer/package.py first"
gecko_dir = os.environ.get("GECKOWEBDRIVER")
gecko = str(Path(gecko_dir) / "geckodriver.exe") if gecko_dir else shutil.which("geckodriver")
assert gecko and Path(gecko).is_file(), "GeckoDriver not found"
options = Options()
if os.environ.get("ZEN_TEST_BROWSER_BINARY"):
    options.binary_location = os.environ["ZEN_TEST_BROWSER_BINARY"]
    print("Experimental Zen browser smoke", flush=True)
options.add_argument("-headless")
options.set_preference("browser.shell.checkDefaultBrowser", False)
# System-access automation is confined to this temporary test profile and local driver.
service = Service(executable_path=gecko, service_args=["--allow-system-access"])
with tempfile.TemporaryDirectory(prefix="zen-firefox-test-") as directory:
    fixture = Path(directory)
    (fixture / "sample.txt").write_text("Zen Explorer Firefox fixture", encoding="utf-8")
    driver = webdriver.Firefox(options=options, service=service)
    wait = WebDriverWait(driver, 30)
    try:
        assert driver.install_addon(str(xpi), temporary=True) == ID
        with driver.context(driver.CONTEXT_CHROME):
            uuid = driver.execute_script(
                "return JSON.parse(Services.prefs.getStringPref('extensions.webextensions.uuids', '{}'))[arguments[0]];",
                ID,
            )
        assert uuid, "Extension origin not found"
        driver.get("moz-extension://" + uuid + "/explorer.html?" + urlencode({"path": str(fixture)}))
        assert driver.execute_async_script("const done=arguments[arguments.length-1];browser.permissions.getAll().then(p=>done(Array.isArray(p.data_collection)));"), 'Firefox data consent API missing'
        def row(name):
            return driver.find_element(By.XPATH, "//div[@id='fileList']//*[@role='option' and .//*[normalize-space(text())='" + name + "']]")
        wait.until(lambda d: row("sample.txt").is_displayed())
        assert driver.find_element(By.ID, "connection").text in ("Local helper ready", "Helper + Everything")
        assert driver.execute_async_script(
            "const done=arguments[arguments.length-1]; browser.extension.isAllowedIncognitoAccess().then(done);"
        ) is False
        row("sample.txt").click()
        driver.find_element(By.ID, "details").click()
        wait.until(lambda d: "Zen Explorer Firefox fixture" in d.find_element(By.ID, "previewBody").text)
        driver.find_element(By.ID, "closePreview").click()
        driver.find_element(By.ID, "newFolder").click()
        wait.until(EC.element_to_be_clickable((By.XPATH, "//*[@id='menu']//*[normalize-space(text())='New empty file…']"))).click()
        inp = wait.until(lambda d: d.find_element(By.ID, "dialogInput") if d.find_element(By.ID, "dialogInput").is_displayed() else False)
        inp.clear()
        inp.send_keys("created.txt")
        driver.find_element(By.ID, "confirmDialog").click()
        wait.until(lambda d: (fixture / "created.txt").is_file())
        wait.until(lambda d: row("created.txt").is_displayed())
        row("created.txt").click()
        driver.find_element(By.ID, "rename").click()
        inp = wait.until(lambda d: d.find_element(By.ID, "dialogInput") if d.find_element(By.ID, "dialogInput").is_displayed() else False)
        inp.clear()
        inp.send_keys("renamed.txt")
        driver.find_element(By.ID, "confirmDialog").click()
        wait.until(lambda d: (fixture / "renamed.txt").is_file() and not (fixture / "created.txt").exists())
        wait.until(lambda d: row("renamed.txt").is_displayed())
        assert (fixture / "sample.txt").read_text(encoding="utf-8") == "Zen Explorer Firefox fixture"
        assert not driver.find_element(By.ID, "error").is_displayed()
        print("PASS: " + ("Zen" if os.environ.get("ZEN_TEST_BROWSER_BINARY") else "Firefox") + " temporary extension, real native messaging, listing, text preview, creation, rename, private-window restriction")
    finally:
        driver.quit()
