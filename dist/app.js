import {races,classes,keys,mod,signed,createCharacter,getScene,options,execute,manualRoll} from './engine.js';
import {ensure,skills,skillBonus,proficiency,talents,npcData,impressions,attitude,weapon,equip,levelCost,levelUp,advance,createAstolfo,actionCheck} from './systems.js';
import {master} from './master.js';
const $=id=>document.getElementById(id),esc=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const STORAGE='veu-cinzas-v1';
let s;let tab='inventory',view='adventure',race='Humano',cls='Guerreiro',busy=false,inventoryFilter='all',inventorySort='type',npcSelected='mira';
try {const raw=JSON.parse(localStorage.getItem(STORAGE));if(raw?.version===1&&raw.stats&&raw.log&&classes[raw.cls]&&races[raw.race])s=raw;}catch{}
const first=!s;
if(!s)s=createAstolfo();
ensure(s);
const symbols={Guerreiro:'⚔',Ladino:'✧',Mago:'✦',Guardião:'➶'};
function save(){try{localStorage.setItem(STORAGE,JSON.stringify(s));$('save').textContent='◉ Salvo neste navegador';}catch{$('save').textContent='Salvamento indisponível';}}
function pct(x,y){return Math.max(0,Math.min(100,x/y*100));}
function bar(label,value,max,kind){return '<div class="bar-label"><span>'+label+'</span><span>'+value+' / '+max+'</span></div><div class="bar '+kind+'"><span style="width:'+pct(value,max)+'%"></span></div>'}
function renderCharacter(){
 $('character').innerHTML='<section class="panel"><div class="char-head"><div class="portrait">'+symbols[s.cls]+'</div><span class="lvl">NÍVEL '+s.level+'</span><h2>'+esc(s.name)+'</h2><p>'+esc(s.race)+' · '+esc(s.subclass||s.cls)+'</p></div>'+bar('Pontos de vida',s.hp,s.maxHp,'health')+bar('Experiência',s.xp,s.level*100,'xp')+'<div class="summary"><div class="stat"><b>'+s.ac+'</b><span>DEFESA</span></div><div class="stat"><b>'+s.gold+'</b><span>OURO</span></div><div class="stat"><b>'+s.focus+'/2</b><span>FOCO</span></div></div><div class="line"></div><h3>Atributos</h3><div class="attrs">'+keys.map(k=>'<div class="attr"><span>'+k+'</span><b>'+s.stats[k]+'</b><small>'+signed(mod(s.stats[k]))+'</small></div>').join('')+'</div>'+(s.background?'<div class="line"></div><h3>História</h3><p class="small muted backstory">'+esc(s.background)+'</p>':'')+'</section>';
}
function renderSide(){
 let html='';
 const item=(icon,name,desc,extra='')=>'<div class="item"><span class="item-icon">'+icon+'</span><div><b>'+esc(name)+'</b><small>'+esc(desc)+'</small></div>'+extra+'</div>';
 if(tab==='inventory'){
 const c=weapon(s);
 html='<div class="inventory-title">Equipamento</div>'+item(symbols[s.cls],c.weapon,'1d'+c.die+' + '+c.attr)+item('⛨','Armadura de viagem','CA '+s.ac)+'<div class="inventory-title">Consumíveis</div>'+item('✚','Poção de cura','1d6 + 3 PV · '+s.potions+' restante(s)','<button class="use" id="usePotion" '+(!s.potions||!s.hp?'disabled':'')+'>Usar</button>')+'<div class="inventory-title">Tesouro</div>'+item('◉','Moedas de ouro',s.gold+' PO')+s.loot.map(i=>item('◆',i,'Item de aventura')).join('');
 }else{
 html='<div class="journal"><div class="inventory-title">Missão principal</div><div class="quest"><strong>A Relíquia do Corvo</strong><p class="'+(s.flags.complete?'done':'')+'">'+(s.flags.complete?'✓ Concluída — Brumavéu está a salvo.':s.flags.relic?'Entregue a relíquia a Mira.':s.flags.quest?'Encontre a relíquia na torre abandonada.':'Converse com Mira ou investigue a vila.')+'</p></div><div class="inventory-title">Descobertas</div><p>'+ (s.flags.clue?'✓ Símbolo do corvo — facilita decifrar runas.':'Nenhuma pista registrada.')+'</p>'+ (s.flags.forestClear?'<p>✓ Lobo corrompido derrotado.</p>':'')+(s.flags.ruinClear?'<p>✓ Sentinela de cinzas derrotada.</p>':'')+(s.flags.altarTrace?'<p>✓ Vestígios de um ritual recente.</p>':'')+(s.flags.altarLore?'<p>✓ Inscrições de proteção funerária.</p>':'')+'<div class="inventory-title">Habilidade</div><p>'+classes[s.cls].skill+' · gasta 1 foco e adiciona 1d6 de dano.</p></div>';
 }
 $('side').innerHTML=html;
 $('side').querySelector('#usePotion')?.addEventListener('click',()=>act('potion','Beber poção de cura'));
 document.querySelectorAll('[data-tab]').forEach(b=>{b.classList.toggle('active',b.dataset.tab===tab);b.setAttribute('aria-selected',b.dataset.tab===tab)});
}
function render(scroll=true){
 const scene=getScene(s);
 $('region').textContent=scene.region;$('sceneTitle').textContent=scene.title;$('sceneDesc').textContent=scene.description;
 $('scene').dataset.scene=s.scene;
 renderCharacter();renderSide();
 const nodes=[['tavern','♜','Brumavéu'],['church','✚','Capela das Cinzas'],['forest','♠','Bosque dos Sussurros'],['ruins','◈','Ruínas da Vigília']];
 $('map').innerHTML=nodes.map(([id,icon,name])=>'<div class="map-node '+(s.scene===id||(id==='tavern'&&s.scene==='ending')?'current':'')+'"><span class="node-icon">'+icon+'</span>'+name+'</div>').join('');
 const r=s.lastRoll;
 $('dieDisplay').innerHTML='<div class="die-shape"><b>'+(r?r.value:'—')+'</b></div><span>'+(r?esc(r.label)+'<br>d'+r.die+' = '+r.value+(r.bonus?' ('+signed(r.bonus)+')':''):'Faça uma rolagem')+'</span>';
 const e=s.enemy;
 $('combat').innerHTML=e?'<div class="combatbox"><div class="row"><span class="eyebrow">COMBATE · TURNO '+s.turn+'</span><span>CA '+e.ac+'</span></div><h3>'+esc(e.name)+'</h3>'+bar('Vida do inimigo',e.hp,e.maxHp,'health')+'</div>':'';
 const log=$('log'),prior=log.scrollTop;
 const label={narrator:'Mestre',npc:'Diálogo',player:s.name,roll:'Dados',system:'Registro',combat:'Combate'};
 const icons={narrator:'✦',npc:'♜',roll:'◆',system:'•',combat:'⚔'};
 log.innerHTML=s.log.map(l=>'<article class="entry '+esc(l.type)+'"><div class="entry-icon">'+(icons[l.type]||'')+'</div><div class="entry-body"><div class="entry-name">'+esc(label[l.type]||'Mestre')+'</div><p>'+esc(l.text)+'</p></div></article>').join('');
 log.scrollTop=scroll?log.scrollHeight:prior;
 if(s.hp<=0){$('actions').innerHTML='<div class="death">Sua jornada terminou. <button id="retry" class="gold">Nova aventura</button></div>';$('retry').onclick=openCreator;}
 else{$('actions').innerHTML=options(s).map(([id,name])=>'<button data-action="'+id+'" '+((id==='special'&&!s.focus)||(id==='potion'&&!s.potions)?'disabled':'')+'><span class="action-content">'+actionMarkup(s,id,name)+'</span></button>').join('');$('actions').querySelectorAll('button').forEach(b=>b.onclick=()=>act(b.dataset.action,'['+actionContext(s,b.dataset.action)+'] '+(options(s).find(x=>x[0]===b.dataset.action)?.[1]||'')));}
 $('freeText').disabled=!s.hp;$('freeForm').querySelector('button').disabled=!s.hp||busy;
 $('levelNotice').textContent=s.xp>=levelCost(s)?' •':'';$('npcCount').textContent=Object.keys(s.npcs).length;
 if(view!=='adventure')renderDetail();
 save();
}
function act(id,label){if(!s.hp||busy)return;execute(s,id,label);render();}
$('diceButtons').innerHTML=[4,6,8,10,12,20].map(n=>'<button data-die="'+n+'">d'+n+'</button>').join('');
$('diceButtons').querySelectorAll('button').forEach(b=>b.onclick=()=>{manualRoll(s,Number(b.dataset.die));render()});
document.querySelectorAll('[data-tab]').forEach(b=>b.onclick=()=>{tab=b.dataset.tab;renderSide()});
$('freeForm').onsubmit=async e=>{e.preventDefault();const text=$('freeText').value.trim();if(!text||busy||!s.hp)return;busy=true;$('freeForm').querySelector('button').disabled=true;try{const result=await master.interpret(text,s,options(s));const allowed=options(s).some(([id])=>id===result.action)||(!s.enemy&&['potion','rest'].includes(result.action));execute(s,allowed?result.action:'unknown',text);$('freeText').value='';}finally{busy=false;render();}};
function choices(){
 $('races').innerHTML=Object.entries(races).map(([n,v])=>'<button type="button" data-race="'+n+'" class="'+(n===race?'selected':'')+'" aria-pressed="'+(n===race)+'"><strong>'+n+'</strong><small>'+v.description+'</small></button>').join('');
 $('classes').innerHTML=Object.entries(classes).map(([n,v])=>'<button type="button" data-class="'+n+'" class="'+(n===cls?'selected':'')+'" aria-pressed="'+(n===cls)+'"><strong>'+symbols[n]+' '+n+'</strong><small>'+v.description+'</small></button>').join('');
 document.querySelectorAll('[data-race]').forEach(b=>b.onclick=()=>{race=b.dataset.race;choices()});document.querySelectorAll('[data-class]').forEach(b=>b.onclick=()=>{cls=b.dataset.class;choices()});
 const stats=keys.map((k,i)=>k+' '+(classes[cls].stats[i]+(races[race].bonus[k]||0))).join(' · ');$('charPreview').textContent=stats+' | CA '+classes[cls].ac;
}
function openCreator(){try{$('restoreReserve').hidden=!localStorage.getItem('veu-cinzas-reserva')}catch{}race=s.race;cls=s.cls;$('name').value=s.name;$('backstory').value=s.background||'';choices();$('creator').showModal();}
$('new').onclick=openCreator;$('closeCreate').onclick=()=>$('creator').close();
$('createForm').onsubmit=e=>{e.preventDefault();const name=$('name').value.trim();if(!name){$('name').focus();return;}s=createCharacter(name,race,cls,$('backstory').value.trim());tab='inventory';$('creator').close();setView('adventure');render();};
$('help').onclick=()=>$('helpDialog').showModal();$('closeHelp').onclick=$('closeHelp2').onclick=()=>$('helpDialog').close();

function actionContext(s,id){
 const ch=actionCheck(s,id);
 if(ch)return ch.skill;
 if(id==='attack')return 'Ataque';
 if(id==='special')return 'Habilidade';
 if(id==='defend')return 'Defesa';
 if(id==='potion')return 'Consumível';
 if(['talk','orlanTalk'].includes(id))return 'Diálogo';
 if(id==='ending')return 'Missão';
 if(id==='fight')return 'Combate';
 if(id==='rest')return 'Descanso';
 if(id==='rune')return 'Interação';
 return 'Exploração';
}
function actionMarkup(s,id,name){
 const ch=actionCheck(s,id),context=actionContext(s,id);
 const main='<span class="action-copy"><span class="dialogue-tag">['+esc(context)+']</span> '+esc(name)+'</span>';
 if(ch){
  const probability=Math.max(0,Math.min(100,(21+ch.bonus-ch.dc)*5)),strength=ch.bonus>=3?'Forte':ch.bonus<0?'Fraco':'Regular',tone=ch.bonus>=3?'positive':ch.bonus<0?'negative':'neutral';
  return main+'<span class="action-meta"><span class="'+tone+'">'+signed(ch.bonus)+' · '+strength+'</span><span>CD '+ch.dc+' · '+probability+'% de sucesso'+(s.proficiencies.includes(ch.skill)?' · Proficiente':'')+(s.talents.some(t=>talents[t]?.skill===ch.skill)?' · Talento ativo':'')+'</span></span>';
 }
 return main+'<span class="action-meta">'+(id==='attack'?'Ataque · '+signed(mod(s.stats[weapon(s).attr])+proficiency(s)):id==='special'?'Habilidade · 1 foco':id==='defend'?'Defesa · +4 CA':'Sem teste de perícia')+'</span>';
}
const tabNames={sheet:'Ficha de personagem',inventory:'Inventário',npcs:'Caderno de encontros',journal:'Diário de aventura'};
function setView(v){
 view=v;document.querySelectorAll('[data-view]').forEach(b=>{b.classList.toggle('active',b.dataset.view===v);b.setAttribute('aria-current',b.dataset.view===v?'page':'false')});
 $('adventureView').hidden=v!=='adventure';$('detailView').hidden=v==='adventure';if(v!=='adventure')renderDetail();else render();
 window.scrollTo({top:0,behavior:'instant'});
}
const skillRows=()=>Object.entries(skills).map(([name,attr])=>'<div class="skill-row"><span class="prof-dot '+(s.proficiencies.includes(name)?'trained':'')+'" title="'+(s.proficiencies.includes(name)?'Proficiente':'Sem proficiência')+'">'+(s.proficiencies.includes(name)?'◆':'◇')+'</span><span>'+esc(name)+' <small>'+attr+'</small></span><b class="'+(skillBonus(s,name)<0?'negative':'')+'">'+signed(skillBonus(s,name))+'</b></div>').join('');
function sheetHTML(){
 const ready=s.xp>=levelCost(s),can=ready&&!s.enemy&&s.hp>0;
 return '<div class="detail-grid"><section class="panel profile-card"><div class="profile-title"><div class="portrait">'+symbols[s.cls]+'</div><div><span class="eyebrow">NÍVEL '+s.level+'</span><h2>'+esc(s.name)+'</h2><p>'+esc(s.race)+' · '+esc(s.subclass||s.cls)+'</p></div></div>'+bar('Vida',s.hp,s.maxHp,'health')+bar('Experiência',s.xp,levelCost(s),'xp')+'<div class="summary"><div class="stat"><b>'+s.ac+'</b><span>CLASSE DE ARMADURA</span></div><div class="stat"><b>'+signed(proficiency(s))+'</b><span>PROFICIÊNCIA</span></div><div class="stat"><b>'+s.focus+'/2</b><span>FOCO</span></div></div><button class="gold full" id="levelUp" '+(!can?'disabled':'')+'>'+(ready?'Subir de nível':'Nível seguinte · faltam '+(levelCost(s)-s.xp)+' XP')+'</button><div class="line"></div><h3>Atributos</h3><div class="attrs large">'+keys.map(k=>'<div class="attr"><span>'+k+'</span><b>'+s.stats[k]+'</b><small>'+signed(mod(s.stats[k]))+'</small></div>').join('')+'</div><div class="line"></div><h3>História</h3><p class="backstory">'+esc(s.background||'Sem história registrada.')+'</p>'+(s.preset?'<div class="notice">Ficha de teste: estatísticas não confirmadas são provisórias. Magias estão registradas como referência; ainda não são conjuráveis.</div>':'')+'</section><section class="panel"><h3>Perícias</h3><p class="muted">◆ Proficiente · ◇ Não proficiente</p><div class="skill-table">'+skillRows()+'</div></section><section class="panel"><h3>Evolução</h3><p class="muted">Ganhe 1 ponto por nível e escolha um atributo, proficiência ou talento.</p><div class="point-label"><b>'+s.advancePoints+'</b> pontos disponíveis</div><label for="advanceType">Tipo de melhoria</label><select id="advanceType"><option value="attribute">Aumentar atributo (+1)</option><option value="skill">Aprender proficiência</option><option value="talent">Aprender talento</option></select><label for="advanceChoice">Escolha</label><select id="advanceChoice"></select><button class="gold full" id="applyAdvance" '+(!(s.advancePoints>0)||s.enemy||!s.hp?'disabled':'')+'>Aplicar melhoria</button><div class="line"></div><h3>Talentos</h3>'+ (s.talents.length?s.talents.map(t=>'<div class="detail-item"><b>'+esc(t)+'</b><small>'+esc(talents[t]?.desc||'')+'</small></div>').join(''):'<p class="muted">Nenhum talento adquirido.</p>')+'<div class="line"></div><h3>Habilidades e magias</h3><div class="detail-item"><b>'+classes[s.cls].skill+'</b><small>Ativa · 1 foco, +1d6 dano</small></div>'+s.spells.map(sp=>'<div class="detail-item"><b>'+esc(sp)+'</b><small>Registrada · ainda não implementada</small></div>').join('')+'</section></div>';
}
function inventoryHTML(){
 const all=[...s.gear.map(g=>({...g,description:g.kind==='weapon'?'1d'+g.die+' + '+g.attr+(g.haste?' · arma de haste':''):'CA '+g.ac})),{kind:'consumable',name:'Poção de cura',id:'potion',description:'1d6 + 3 PV · '+s.potions+' restante(s)'},{kind:'treasure',name:'Moedas de ouro',id:'gold',description:s.gold+' PO'},...s.loot.map((name,i)=>({kind:'quest',name,id:'loot'+i,description:'Item de aventura'}))];let items=all.filter(i=>inventoryFilter==='all'||i.kind===inventoryFilter);if(inventorySort==='name')items.sort((a,b)=>a.name.localeCompare(b.name,'pt-BR'));
 const w=weapon(s),a=s.gear.find(g=>g.id===s.equipped.armor);
 const itemKind={weapon:'Arma',armor:'Armadura',consumable:'Consumível',quest:'Missão',treasure:'Tesouro'};
 return '<div class="inventory-layout"><section class="panel"><h3>Equipado</h3><div class="equipment-slot"><span>⚔</span><div><small>ARMA PRINCIPAL</small><b>'+esc(w.name)+'</b><p>'+signed(mod(s.stats[w.attr])+proficiency(s))+' ataque · 1d'+w.die+' '+signed(mod(s.stats[w.attr]))+' dano'+(w.haste&&s.talents.includes('Mestre de armas de haste')?' +1 talento':'')+'</p></div></div><div class="equipment-slot"><span>⛨</span><div><small>ARMADURA</small><b>'+esc(a?.name||'')+'</b><p>Classe de armadura '+s.ac+'</p></div></div><p class="muted">Equipamentos somente podem ser trocados fora de combate.</p></section><section class="panel"><div class="inventory-controls"><label>Categoria<select id="invFilter"><option value="all">Todos</option>'+Object.entries(itemKind).map(([v,l])=>'<option value="'+v+'">'+l+'</option>').join('')+'</select></label><label>Ordenar<select id="invSort"><option value="type">Por tipo</option><option value="name">Por nome</option></select></label></div><div class="inventory-list">'+(items.length?items.map(i=>'<div class="inventory-row"><div class="item-icon">'+(i.kind==='weapon'?'⚔':i.kind==='armor'?'⛨':i.kind==='consumable'?'✚':'◆')+'</div><div class="grow"><span class="eyebrow">'+itemKind[i.kind]+'</span><b>'+esc(i.name)+'</b><small>'+esc(i.description)+'</small></div>'+(['weapon','armor'].includes(i.kind)?(s.equipped[i.kind]===i.id?'<span class="equipped">Equipado</span>':'<button data-equip="'+i.id+'" '+(s.enemy||!s.hp?'disabled':'')+'>Equipar</button>'):i.id==='potion'?'<button id="detailPotion" '+(!s.potions||!s.hp?'disabled':'')+'>Usar</button>':'')+'</div>').join(''):'<p class="muted">Nenhum item nesta categoria.</p>')+'</div></section></div>';
}
function npcsHTML(){
 const n=s.npcs[npcSelected]||s.npcs.mira,id=s.npcs[npcSelected]?npcSelected:'mira',data=npcData[id];
 return '<div class="npc-layout"><section class="panel npc-list"><h3>NPCs encontrados</h3>'+Object.entries(s.npcs).map(([key,record])=>'<button class="npc-card '+(key===id?'selected':'')+'" data-npc="'+key+'"><div class="npc-avatar">'+(key==='mira'?'♜':'✚')+'</div><div><b>'+esc(npcData[key].name)+'</b><small>'+esc(npcData[key].place)+'</small><span class="relationship '+(record.affinity<0?'negative':'')+'">'+attitude(record)+'</span></div></button>').join('')+'</section><section class="panel npc-detail"><div class="npc-heading"><div class="npc-avatar large-avatar">'+(id==='mira'?'♜':'✚')+'</div><div><h2>'+esc(data.name)+'</h2><p>'+esc(data.role)+'</p><span class="muted">Primeiro encontro: '+esc(n.seenAt)+'</span></div></div><p>'+esc(data.description)+'</p><div class="relation-grid"><div class="relation-box"><span class="eyebrow">ATITUDE DO NPC POR VOCÊ</span><h3 class="'+(n.affinity<0?'negative':'')+'">'+attitude(n)+' <small>'+signed(n.affinity)+'</small></h3><div class="relation-bar"><i style="left:'+((n.affinity+100)/2)+'%"></i></div><div class="relation-ends"><span>Hostil</span><span>Neutro</span><span>Aliado</span></div><p class="muted">Muda conforme suas decisões e testes.</p></div><div class="relation-box"><label for="impression">SUA IMPRESSÃO SOBRE O NPC</label><select id="impression">'+impressions.map(x=>'<option '+(n.impression===x?'selected':'')+'>'+esc(x)+'</option>').join('')+'</select><p class="muted">Definida por você, independentemente da atitude do NPC.</p></div></div><label for="npcNotes">Anotações pessoais</label><textarea id="npcNotes" rows="3" maxlength="500" placeholder="O que seu personagem pensa sobre ele?">'+esc(n.notes)+'</textarea><button id="saveNote" class="gold">Salvar anotação</button><div class="line"></div><h3>Histórico de interações</h3><ul class="npc-history">'+n.events.map(event=>'<li>'+esc(event)+'</li>').join('')+'</ul></section></div>';
}
function renderDetail(){
 const content=view==='sheet'?sheetHTML():view==='inventory'?inventoryHTML():view==='npcs'?npcsHTML():'<section class="panel journal-full">'+renderJournal()+'</section>';
 $('detail').innerHTML='<div class="detail-header"><div><span class="eyebrow">'+esc(s.name)+' · Nível '+s.level+'</span><h2>'+tabNames[view]+'</h2></div><button class="ghost" id="returnAdventure">Voltar à aventura</button></div>'+content;
 $('returnAdventure').onclick=()=>setView('adventure');
 if(view==='sheet'){
 $('levelUp').onclick=()=>{if(levelUp(s))render();};
 const populate=()=>{let t=$('advanceType').value,opts=t==='attribute'?keys.filter(k=>s.stats[k]<20).map(k=>[k,k+' ('+s.stats[k]+' → '+(s.stats[k]+1)+')']):t==='skill'?Object.keys(skills).filter(k=>!s.proficiencies.includes(k)).map(k=>[k,k]):Object.keys(talents).filter(k=>!s.talents.includes(k)).map(k=>[k,k+' — '+talents[k].desc]);$('advanceChoice').innerHTML=opts.map(([k,l])=>'<option value="'+esc(k)+'">'+esc(l)+'</option>').join('');$('applyAdvance').disabled=!opts.length||s.advancePoints<1||!!s.enemy||!s.hp;};
 $('advanceType').onchange=populate;populate();$('applyAdvance').onclick=()=>{if(advance(s,$('advanceType').value,$('advanceChoice').value))render();};
 }else if(view==='inventory'){
 $('invFilter').value=inventoryFilter;$('invSort').value=inventorySort;$('invFilter').onchange=e=>{inventoryFilter=e.target.value;renderDetail()};$('invSort').onchange=e=>{inventorySort=e.target.value;renderDetail()};document.querySelectorAll('[data-equip]').forEach(b=>b.onclick=()=>{if(equip(s,b.dataset.equip))render()});$('detailPotion')?.addEventListener('click',()=>act('potion','Beber poção de cura'));
 }else if(view==='npcs'){
 document.querySelectorAll('[data-npc]').forEach(b=>b.onclick=()=>{npcSelected=b.dataset.npc;renderDetail()});
 const n=s.npcs[npcSelected]||s.npcs.mira;$('impression').onchange=e=>{n.impression=e.target.value;save()};$('npcNotes').oninput=e=>{n.notes=e.target.value;save()};$('saveNote').onclick=()=>{n.notes=$('npcNotes').value;save();$('saveNote').textContent='Anotação salva';};
 }
}
function renderJournal(){return '<h3>A Relíquia do Corvo</h3><div class="quest"><strong>'+(s.flags.complete?'✓ Missão concluída':s.flags.relic?'Relíquia encontrada':s.flags.quest?'Missão em andamento':'Investigue o mistério')+'</strong><p>'+(s.flags.complete?'Mira recebeu a relíquia.':s.flags.relic?'Retorne à estalagem.':'Investigue a vila, a capela e as ruínas.')+'</p></div><h3>Descobertas</h3><p>'+(s.flags.clue?'✓ Símbolo do corvo':'Nenhuma pista registrada')+'</p><p>'+(s.flags.forestClear?'✓ Lobo corrompido derrotado':'')+'</p><p>'+(s.flags.ruinClear?'✓ Sentinela derrotada':'')+'</p>'+(s.flags.altarTrace?'<p>✓ Vestígios de um ritual recente.</p>':'')+(s.flags.altarLore?'<p>✓ Inscrições de proteção funerária.</p>':'');}
function loadPreset(){
 if(s.preset){if($('creator').open)$('creator').close();setView('sheet');return;}
 if(!confirm('Iniciar a aventura de teste de Astolfo? A campanha atual será guardada como reserva neste navegador.'))return;
 try{localStorage.setItem('veu-cinzas-reserva',JSON.stringify(s));}catch{}
 s=createAstolfo();npcSelected='mira';$('creator').close();setView('adventure');
}
document.querySelectorAll('[data-view]').forEach(b=>b.onclick=()=>setView(b.dataset.view));
$('preset').onclick=$('creatorPreset').onclick=loadPreset;
$('restoreReserve').onclick=()=>{try{const reserve=JSON.parse(localStorage.getItem('veu-cinzas-reserva'));if(!reserve||!classes[reserve.cls])return;localStorage.setItem('veu-cinzas-reserva',JSON.stringify(s));s=ensure(reserve);npcSelected='mira';$('creator').close();setView('adventure');}catch{alert('Não foi possível recuperar a campanha.');}};

render();
