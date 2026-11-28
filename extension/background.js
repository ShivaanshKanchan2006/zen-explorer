const open = () => browser.tabs.create({url: browser.runtime.getURL('explorer.html')});
browser.browserAction.onClicked.addListener(open);
browser.commands.onCommand.addListener(c => { if(c === 'open-explorer') open(); });
