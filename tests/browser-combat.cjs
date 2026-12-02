// Browser interaction regression: run against the actual exported Godot build.
const { chromium } = require("playwright");
(async () => {
  const browser = await chromium.launch({headless:true,args:["--no-sandbox","--enable-webgl","--use-gl=angle","--use-angle=swiftshader","--enable-unsafe-swiftshader"]});
  try {
    const page = await browser.newPage({viewport:{width:960,height:540}});
    page.on("pageerror", error => console.error("PAGE ERROR:",error.message));
    page.on("console", msg => {if(msg.type()==="error") console.error("BROWSER:",msg.text());});
    await page.goto(process.env.GAME_URL || "http://127.0.0.1:8765/index.html");
    await page.waitForFunction(() => window.platformerMouse?.ready === true, {timeout:120000});
    const canvas=page.locator("canvas");
    await canvas.focus();
    const pos=await canvas.boundingBox();
    if(!pos) throw Error("Canvas has no bounds");
    const x=pos.x+pos.width/2,y=pos.y+pos.height/2;
    await page.waitForTimeout(600);
    await page.waitForFunction(() => window.platformerMouse.spriteReady === true && window.platformerMouse.spriteFrameCount === 79, null, {timeout:6000});
    console.log("PASS all 79 character frames loaded");
    const read=()=>page.evaluate(()=>({...window.platformerMouse}));
    async function assertAttack(button, expectedInput, expectedMove){
      const before=await read();
      await page.mouse.click(x,y,{button});
      await page.waitForFunction(n=>window.platformerMouse.attackCount>n,before.attackCount,{timeout:6000});
      await page.waitForFunction(n=>window.platformerMouse.activeCount>n,before.activeCount,{timeout:6000});
      const after=await read();
      if(after.lastInput!==expectedInput || after.lastAttack!==expectedMove) throw Error(JSON.stringify({expectedInput,expectedMove,after}));
      const expectedSprite=button==="left"?"light_attack_chain":"heavy_attack_chain";
      await page.waitForFunction(clip=>window.platformerMouse.lastAttackSprite===clip && window.platformerMouse.lastAttackSpriteFrame>=3,expectedSprite,{timeout:6000});
      console.log("PASS",expectedInput,after.lastAttack,"active and animated");
      await page.waitForFunction(()=>window.platformerMouse.currentAttack==="",null,{timeout:6000});
    }
    await assertAttack("left","LMB","Neutral light");
    await assertAttack("right","RMB","Neutral heavy");
    const before=await read();
    await page.mouse.move(x,y);
    await page.mouse.down({button:"right"});
    await page.waitForFunction(()=>window.platformerMouse.charging===true,null,{timeout:6000});
    await page.waitForTimeout(150);
    await page.mouse.up({button:"right"});
    await page.waitForFunction(n=>window.platformerMouse.activeCount>n,before.activeCount,{timeout:6000});
    console.log("PASS RMB charge and release");
    await page.waitForFunction(()=>window.platformerMouse.currentAttack==="",null,{timeout:6000});
    const keyboard=await read();
    await page.keyboard.press("j");
    await page.waitForFunction(n=>window.platformerMouse.activeCount>n,keyboard.activeCount,{timeout:6000});
    console.log("PASS J keyboard light");
  } finally { await browser.close(); }
})().catch(error=>{console.error(error);process.exitCode=1;});
