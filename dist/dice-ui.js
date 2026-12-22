import {roll} from './story-engine.js';
const PREF='veu-cinzas-skip-roll-v1';
const $=id=>document.getElementById(id);
const esc=x=>String(x??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
export class DiceScreen {
 constructor({portrait,onClose}){
  this.portrait=portrait;this.onClose=onClose;this.pending=null;this.timers=[];this.skip=false;
  try{this.skip=localStorage.getItem(PREF)==='true'}catch{}
  $('helpSkipRoll').checked=this.skip;
  $('helpSkipRoll').addEventListener('change',e=>this.setSkip(e.target.checked));
  $('rollContent').addEventListener('click',e=>{
   const b=e.target.closest('button');if(!b)return;
   if(['rollLaunch','d20Button'].includes(b.id))this.launch();
   if(['rollClose','rollContinue'].includes(b.id))this.close();
  });
  $('rollContent').addEventListener('change',e=>{
   if(e.target.id==='rollSkip'){this.setSkip(e.target.checked);
    if(this.skip&&this.pending?.phase==='ready'&&!this.pending.demo){this.launch(true);this.close();}
   }
  });
  $('rollDialog').addEventListener('cancel',e=>{e.preventDefault();this.close();});
 }
 setSkip(value){this.skip=!!value;try{localStorage.setItem(PREF,String(this.skip));}catch{}$('helpSkipRoll').checked=this.skip;const el=$('rollSkip');if(el)el.checked=this.skip;}
 open({actor='astolfo',name='Astolfo',skill='Intimidação',text='Sustentar o olhar e exigir respeito do interlocutor.',bonus=6,demo=false,resolve}){
  if(this.pending)return;this.pending={actor,name,skill,text,bonus,demo,resolve,phase:'ready'};
  this.render();$('rollDialog').showModal();$('d20Button').focus();
 }
 demo(){this.open({demo:true,resolve:()=>{const d=roll(20);return {d,b:6,total:d+6,ok:d+6>=13};}});}
 render(){
  const p=this.pending;
  $('rollContent').innerHTML='<div class="roll-top"><span class="eyebrow">'+(p.demo?'Simulação de teste':'Teste de perícia')+'</span><button id="rollClose" class="roll-close" aria-label="Fechar rolagem">×</button></div><div class="roll-actor">'+this.portrait(p.actor)+'<span>'+esc(p.name)+'</span></div><h2 id="rollTitle">'+esc(p.skill)+'</h2><p class="roll-action">'+esc(p.text)+'</p><div class="roll-stage" id="rollStage"><button type="button" class="d20-button" id="d20Button" aria-label="Rolar dado de vinte faces"><span class="d20-shadow"></span><span class="d20-shell"><span class="d20-inner"><span class="facet facet-a"></span><span class="facet facet-b"></span><span class="facet facet-c"></span><span class="facet facet-d"></span><span class="facet facet-e"></span><span class="facet facet-f"></span><span class="facet facet-center"></span><span class="d20-number" id="d20Number">20</span></span></span></button><div class="roll-hint" id="rollHint">Toque no dado para lançar</div></div><div class="roll-equation" id="rollEquation" aria-label="Cálculo do teste"><div><strong id="rollRaw">—</strong><small>D20</small></div><span class="equation-op">'+(p.bonus<0?'−':'+')+'</span><div><strong id="rollModifier">'+Math.abs(p.bonus)+'</strong><small>Modificador</small></div><span class="equation-op">=</span><div class="roll-total"><strong id="rollTotal">—</strong><small>Total</small></div></div><div class="roll-result" id="rollResult" aria-live="polite">Aguardando lançamento</div><button class="gold wide roll-primary" id="rollLaunch">Rolar D20</button><button class="gold wide roll-primary" id="rollContinue" hidden>'+(p.demo?'Fechar teste':'Continuar')+'</button><label class="choice-setting roll-pref"><input id="rollSkip" type="checkbox" '+(this.skip?'checked':'')+'> Dispensar esta tela nos próximos testes</label><p class="roll-foot">'+(p.demo?'Simulação: não altera sua campanha.':'A dificuldade permanece oculta.')+'</p>';
 }
 clear(){this.timers.forEach(id=>{clearInterval(id);clearTimeout(id)});this.timers=[];}
 launch(immediate=false){
  const p=this.pending;if(!p||p.phase!=='ready')return;
  p.phase='rolling';$('rollClose').disabled=true;$('rollLaunch').disabled=true;$('d20Button').disabled=true;
  $('rollStage').classList.add('rolling');$('rollHint').textContent='Lançando...';$('rollResult').textContent='Calculando';
  try{p.outcome=p.resolve();if(!p.outcome)throw Error('Sem resultado');}catch{p.phase='ready';this.close();return;}
  if(immediate||window.matchMedia('(prefers-reduced-motion: reduce)').matches){this.reveal();return;}
  this.timers.push(setInterval(()=>{$('d20Number').textContent=roll(20)},65));
  this.timers.push(setTimeout(()=>{this.clear();if(!this.pending)return;$('rollStage').classList.remove('rolling');$('d20Number').textContent=p.outcome.d;$('rollRaw').textContent=p.outcome.d;$('rollHint').textContent='Aplicando modificador';$('rollEquation').classList.add('adding');this.timers.push(setTimeout(()=>this.reveal(),400));},760));
 }
 reveal(){
  const p=this.pending;if(!p?.outcome)return;this.clear();p.phase='done';const o=p.outcome;
  $('rollStage').classList.remove('rolling');$('rollStage').classList.toggle('victory',!!o.ok);$('rollStage').classList.toggle('failure',!o.ok);
  $('d20Number').textContent=o.d;$('rollRaw').textContent=o.d;$('rollTotal').textContent=o.total;$('rollHint').textContent='Lançamento concluído';
  const r=$('rollResult');r.className='roll-result '+(o.ok?'success':'fail');r.textContent=o.ok?'Sucesso':'Falha';
  $('rollEquation').classList.remove('adding');$('rollLaunch').hidden=true;$('rollContinue').hidden=false;$('rollClose').disabled=false;$('d20Button').disabled=true;$('rollContinue').focus();
 }
 close(){if(!this.pending||this.pending.phase==='rolling')return;this.clear();const completed=this.pending.phase==='done'&&!this.pending.demo;this.pending=null;$('rollDialog').close();this.onClose(completed);}
}
