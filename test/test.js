const puppeteer = require('/project/node_modules/puppeteer');
const sleep = ms => new Promise(r => setTimeout(r, ms));
const scheme = process.argv[2];

function check(ok, what) {
	console.log((ok ? 'PASS ' : 'FAIL ') + scheme + ': ' + what);
	ok || (process.exitCode = 1);
}

(async () => {
	const browser = await puppeteer.launch({ headless: true, args: ['--no-sandbox'] });
	const page = await browser.newPage();
	await page.emulateMediaFeatures([{ name: 'prefers-color-scheme', value: scheme }]);
	await page.setViewport({ width: 1200, height: 750 });
	await page.goto('http://web:8000/', { waitUntil: 'domcontentloaded' });
	await page.waitForSelector('input[type=password]', { visible: true });
	await sleep(1000);
	await page.screenshot({ path: `/shots/${scheme}-login.png` });
	await page.type('input[name=Email]', 'test@example.test');
	await page.type('input[type=password]', 'pass');
	await page.keyboard.press('Enter');
	await page.waitForSelector('.messageListItem', { visible: true, timeout: 30000 });
	await sleep(1500);
	// a new account is asked for its identity first
	await page.evaluate(() => document.querySelectorAll('dialog[open]').forEach(d => d.querySelector('.close')?.click()));
	await sleep(1000);
	await page.evaluate(() => [...document.querySelectorAll('dialog[open] .btn')].find(b => 'Yes' === b.textContent.trim())?.click());
	await sleep(1000);
	const style = await page.evaluate(async () => {
		await document.fonts.ready;
		return {
			bg: getComputedStyle(document.documentElement).getPropertyValue('--fm-bg'),
			font: [...document.fonts].some(f => f.family.includes('Inter') && 'loaded' === f.status)
		};
	});
	check(!!style.bg, 'theme is applied');
	check(style.font, 'bundled font is loaded');
	await page.screenshot({ path: `/shots/${scheme}-list.png` });
	await page.click('.messageListItem');
	await sleep(2000);
	await page.screenshot({ path: `/shots/${scheme}-message.png` });
	// thumbnail for the theme picker
	await page.setViewport({ width: 1200, height: 750, deviceScaleFactor: 0.2 });
	await sleep(500);
	await page.screenshot({ path: `/shots/${scheme}-preview.png` });
	await browser.close();
})().catch(e => { console.log('FAIL ' + scheme + ': ' + e.message); process.exit(1); });
