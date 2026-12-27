import {readFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import assert from 'node:assert/strict';
import vm from 'node:vm';
const file=fileURLToPath(new URL('./index.html',import.meta.url));
const html=readFileSync(file,'utf8');
const script=html.match(/<script>([\s\S]*?)<\/script>/)[1];
// Test the pure teaching decision function; this is not a browser or a Blood test.
const context=vm.createContext({});vm.runInContext(script.split('const get=')[0],context);
const cases=[];
for(const role of ['viewer','editor','auditor','guest','Editor'])
for(const tool of ['read-note','write-note','read-audit','shell'])
for(const approval of ['yes','no','true','YES']){
  const allowed=new Set(['viewer/read-note','editor/read-note','auditor/read-audit']);
  const want=['yes','no'].includes(approval)&&(allowed.has(`${role}/${tool}`)||(role==='editor'&&tool==='write-note'&&approval==='yes'));
  assert.equal(context.decide(role,tool,approval)[0],want,`${role}/${tool}/${approval}`);cases.push(want);
}
assert.equal(cases.length,80);
console.log('80/80 JavaScript workshop truth-table cases passed. No native Blood or browser test implied.');
