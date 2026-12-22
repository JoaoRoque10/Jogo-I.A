import {campaignPlaces,createStory,VERSION,scenes,options,execute,bonus,sign,skills,items,talents,npcs,cap,levelUp,improve,equip,usePotion,current,combatAction,roll,mod,log} from './story-engine.js';

import {DiceScreen} from './dice-ui.js';
const $=id=>document.getElementById(id),app=$('app'),KEY='veu-cinzas-historia-v02';
const esc=x=>String(x??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
let s=null,view='home',selectedTarget=null,detailActor='astolfo',saved=true;
try{const raw=JSON.parse(localStorage.getItem(KEY));if(raw?.version===VERSION&&raw.party?.astolfo&&scenes[raw.scene])s=raw;}catch{}
const p=()=>s.party.astolfo;
function save(){if(!s)return;try{localStorage.setItem(KEY,JSON.stringify(s));saved=true;$('saveStatus').textContent='◉ Salvo neste navegador';}catch{saved=false;$('saveStatus').textContent='Salvamento indisponível';}}
function start(){if(s&&!confirm('Iniciar uma nova campanha substituirá o salvamento de História atual. Continuar?'))return;s=createStory($('permadeath')?.checked||false);view='story';detailActor='astolfo';selectedTarget=null;save();render();}
const navs=[['story','História'],['sheet','Ficha'],['inventory','Inventário'],['npcs','NPCs'],['journal','Diário']];
function home(){return '<div class="home"><section class="hero"><div class="hero-copy"><span class="eyebrow">Uma campanha autoral de fantasia sombria</span><h1>O despertar de Astolfo</h1><p>Após perder seus companheiros, um guerreiro de linhagem dracônica encontra uma lança cuja origem desafia sua compreensão. A estrada até a montanha poderá mudar seu destino.</p><div class="actions-row">'+(s?'<button class="gold" data-do="resume">Continuar campanha</button>':'<button class="gold" data-do="start">Iniciar campanha</button>')+'<button class="minimal" data-do="demoRoll">Testar D20</button><button class="minimal" data-do="help">Como jogar</button></div></div></section><div class="home-head"><div><span class="eyebrow">Selecione um modo</span><h2>Seu destino</h2></div></div><div class="mode-grid"><section class="panel mode-card"><span class="status">Capítulo inicial disponível</span><h3>Modo História</h3><p>Astolfo é o primeiro protagonista. Explore a montanha, decida o destino dos irmãos e lide com as consequências de suas escolhas.</p><label class="choice-setting"><input type="checkbox" id="permadeath"> Morte permanente (nova campanha)</label><div class="actions-row">'+(s?'<button class="gold" data-do="resume">Continuar · '+esc(scenes[s.scene].title)+'</button><button data-do="start">Nova campanha</button>':'<button class="gold" data-do="start">Jogar com Astolfo</button>')+'</div><small>Segunda protagonista: Ladina — história em desenvolvimento.</small></section><section class="panel mode-card"><span class="eyebrow">Demonstração anterior</span><h3>Modo Aventura</h3><p>Crie seu próprio personagem e experimente as antigas regras em uma aventura de teste independente e não canônica.</p><div class="actions-row"><a class="button" href="adventure.html">Abrir modo Aventura</a></div><small>O mundo aberto autoral ainda está em planejamento. O salvamento antigo é mantido.</small></section></div><p class="bottom-note">Sem IA real ou serviços pagos. Dados de ficha, regras, ilustração e diálogos são provisórios para avaliação.</p></div>';}
function nav(){return '<nav class="nav" aria-label="Menu do jogo">'+navs.map(([id,label])=>'<button data-view="'+id+'" class="'+(view===id?'active':'')+'">'+label+(id==='sheet'&&s.xp>=cap(s)&&s.level<20?' <span class="count">↑</span>':id==='npcs'?' <span class="count">'+Object.keys(s.npcs).length+'</span>':'')+'</button>').join('')+'</nav>';}
function meter(label,n,max,type=''){return '<div class="meter"><div class="meter-head"><span>'+label+'</span><span>'+n+' / '+max+'</span></div><div class="meter-bar '+type+'"><i style="width:'+Math.max(0,Math.min(100,n/max*100))+'%"></i></div></div>';}
function portrait(id){return '<span class="portrait '+(id==='astolfo'?'has-art':'')+'" aria-hidden="true">'+(id==='astolfo'?'<img src="astolfo.png" alt="" width="96" height="96">':id==='dom'||id==='brother'?'⚒':'✧')+'</span>';}
function activeHeader(){const h=$('activePortrait');if(!s||view==='home'){h.hidden=true;h.innerHTML='';return;}const id=s.combat?current(s)?.id:(['sheet','inventory'].includes(view)?detailActor:s.selected||'astolfo');const c=s.party[id]||s.combat?.units.find(u=>u.id===id);h.hidden=false;h.innerHTML=portrait(id)+'<div><span>'+esc(c?.name||'Astolfo')+'</span><small>'+(s.combat?'Turno atual':'Personagem ativo')+'</small></div>';}
function partyOrder(){
 const order=[...new Set([...(s.partyOrder||[]),...s.active])].filter(id=>s.active.includes(id));
 if(order.includes('dom')&&!s.partyOrder?.includes('dom')){
  order.splice(order.indexOf('dom'),1);
  order.splice(order.indexOf('astolfo')+1,0,'dom');
 }
 return order;
}
function moveCard(id,to){
 const order=partyOrder(),from=order.indexOf(id);
 if(from<0||to<0||to>=order.length||to===from)return;
 order.splice(from,1);
 order.splice(to,0,id);
 s.partyOrder=order;
 save();
 render();
 const card=app.querySelector('[data-member="'+id+'"]');
 card?.querySelector('[data-shift]:not(:disabled)')?.focus({preventScroll:true});
 card?.scrollIntoView({block:'nearest'});
}
function partyCards(){
 const order=partyOrder();
 const cards=order.map((id,i)=>{
  const hero=id==='astolfo',c=s.party[id],name=esc(c.name);
  const arrows=order.length===1?'':'<div class="reorder">'+[-1,1].map(step=>{
   const label='Mover '+name+' para '+(step<0?'cima':'baixo');
   return '<button data-shift="'+step+'" aria-label="'+label+'" title="'+label+'" '+(order[i+step]?'':'disabled')+'>'+(step<0?'↑':'↓')+'</button>';
  }).join('')+'</div>';
  return '<article data-member="'+id+'" class="member '+(hero?'leader':'')+'" draggable="'+(order.length>1)+'"><div class="member-head"><button class="member-info" data-sheet="'+id+'" aria-label="Abrir ficha de '+name+'">'+portrait(id)+'<span><strong>'+name+'</strong><small>'+esc(c.class)+' · Nv. '+(hero?s.level:1)+'</small></span></button>'+arrows+'</div>'+meter('Vida',c.hp,c.maxHp)+(id==='dom'?'<small class="dom-summary">Anão · '+esc(items[c.weapon].name)+'</small>':'')+(hero?meter('XP',s.xp,cap(s),'xp'):'')+'<div class="member-foot"><span>Defesa '+c.ac+'</span>'+(hero?'<span>'+s.gold+' ouro</span>':'')+'<button data-sheet="'+id+'">Ficha</button></div></article>';
 });
 const heading='<h3>Companheiros</h3>';
 if(order[0]==='astolfo')cards.splice(1,0,heading);
 else cards.unshift('<h3>Grupo</h3>');
 return '<section class="panel roster">'+cards.join('')+(order.length===1?'<small>'+(s.combat?'Aliados temporários estão no tabuleiro.':'Astolfo está sozinho.')+'</small>':'')+'</section>';
}
let dragged=null;
app.addEventListener('dragstart',e=>{
 const card=e.target.closest('[data-member]');
 if(!card)return;
 dragged=card.dataset.member;
 e.dataTransfer.setData('text/plain',dragged);
 e.dataTransfer.effectAllowed='move';
});
app.addEventListener('dragover',e=>{
 const card=e.target.closest('[data-member]');
 if(!dragged||!card)return;
 e.preventDefault();
 card.classList.add('drop-target');
});
app.addEventListener('dragleave',e=>{
 const card=e.target.closest('[data-member]');
 if(card&&!card.contains(e.relatedTarget))card.classList.remove('drop-target');
});
app.addEventListener('dragend',()=>{
 dragged=null;
 app.querySelectorAll('.drop-target').forEach(el=>el.classList.remove('drop-target'));
});
app.addEventListener('drop',e=>{
 const card=e.target.closest('[data-member]');
 if(!dragged||!card)return;
 e.preventDefault();
 card.classList.remove('drop-target');
 moveCard(dragged,partyOrder().indexOf(card.dataset.member));
 dragged=null;
});
function dice(){const r=s.lastRoll;return '<section class="panel"><h3>Dados</h3><div class="dial"><div class="die">'+(r?esc(r.d):'—')+'</div><div><b>'+esc(r?.label||'Rolagem livre')+'</b><div class="small muted">'+(r?esc(r.total+(r.ok===undefined?'':r.ok?' · Sucesso':' · Falha')):'Não altera a história')+'</div></div></div><div class="dice-buttons">'+[4,6,8,10,12,20].map(n=>'<button data-die="'+n+'">D'+n+'</button>').join('')+'</div><button class="wide minimal dice-test-button" data-do="demoRoll">Testar rolagem narrativa</button></section>';}

function world(){
 const labels={prologue:'Cativeiro',lance:'Terras desertas',cabin:'Cabana',road:'Trilha da montanha',home:'Casa dos irmãos',hub:'Montanha',library:'Biblioteca',forge:'Forja',cityRoad:'Estrada da cidade religiosa'};
 const {places,here}=campaignPlaces(s);
 return '<section class="panel"><h3>Locais da campanha</h3><div class="worldline">'+places.map(id=>'<div class="loc '+(here===id?'current':'')+'">'+labels[id]+'</div>').join('')+'</div></section>';
}
function history(){const names={player:'Escolha',roll:'Teste',narrator:'Narrador',npc:'Personagem',parallel:'Ladino · em paralelo',combat:'Combate',system:'Sistema'};return '<section class="panel"><div class="story-head"><h3>Crônica</h3><small>'+s.log.length+' registros</small></div><div class="log" id="log" role="log" aria-label="Histórico de acontecimentos">'+s.log.map(e=>'<div class="entry '+esc(e.type)+'"><div><b>'+esc(names[e.type]||'Narrador')+'</b>'+esc(e.text)+'</div></div>').join('')+'</div></section>';}
function actorSelect(id){return '<div class="actor-row"><span class="small muted">Quem age:</span>'+s.active.map(a=>'<button data-actor="'+a+'" class="'+(id===a?'active':'')+'">'+portrait(a)+esc(s.party[a].name)+'</button>').join('')+'</div>';}
function choices(){const choices=options(s);if(!choices.length)return '';return '<section class="panel"><h3>O que você faz?</h3>'+(s.active.length>1&&choices.some(a=>a.skill&&!a.actor)?actorSelect(s.selected):'')+'<div class="choice-list">'+choices.map(a=>{const actor=a.actor||s.selected,b=a.skill?bonus(s,a.skill,actor):0;return '<button class="choice" data-choice="'+esc(a.id)+'">'+(a.skill?'<span class="tag">['+esc(a.skill)+' <span class="'+(b>0?'positive':b<0?'negative':'')+'">'+sign(b)+'</span>]</span> ':'')+esc(a.text)+(a.actor||a.skill?'<small>'+esc(s.party[actor].name)+(a.skill?' · teste de perícia':' · diálogo')+'</small>':'')+'</button>';}).join('')+'</div></section>';}
function battle(){const c=s.combat,u=current(s),t=c.units.find(x=>x.id===selectedTarget&&x.hp&&x.side==='enemy');const reachable=t&&Math.abs(u.x-t.x)+Math.abs(u.y-t.y)<=items[u.weapon].reach;let cells='';for(let y=0;y<4;y++){for(let x=0;x<5;x++){const v=c.units.find(v=>v.x===x&&v.y===y&&v.hp);const walk=!v&&!c.moved&&Math.abs(x-u.x)+Math.abs(y-u.y)===1;cells+='<button class="cell '+(v?'unit '+(v.side==='enemy'?'hostile ':'')+(v.id===u.id?'acting ':'')+(v.id===selectedTarget?'selected ':''):'empty '+(walk?'walk':''))+'" '+(v&&v.side==='enemy'?'data-target="'+v.id+'"':walk?'data-move="'+x+','+y+'"':'disabled')+' aria-label="'+esc(v?v.name+' '+v.hp+' pontos de vida':walk?'Mover para '+(x+1)+', '+(y+1):'Casa vazia')+'">'+(v?'<strong>'+ (v.side==='enemy'?'✕':v.id==='astolfo'?'<img class="token-art" src="astolfo.png" alt="">':'◆')+'</strong><span class="unitname">'+esc(v.name)+'</span><small>'+v.hp+'/'+v.maxHp+'</small>':walk?'·':'')+'</button>';}}
 return '<section class="panel combat"><div class="combat-top"><div><span class="eyebrow">Rodada '+c.round+'</span><h3>Turno de '+esc(u.name)+'</h3></div><small>Alcance '+items[u.weapon].reach+' · '+(c.moved?'Moveu':'1 passo')+'</small></div><div class="order">'+c.order.map(id=>{const v=c.units.find(a=>a.id===id);return '<span class="'+(v.side==='enemy'?'enemy ':'')+(u.id===id?'active':'')+'" style="opacity:'+(v.hp?1:.38)+'">'+esc(v.name)+'</span>'}).join('')+'</div><div class="board" aria-label="Tabuleiro de combate">'+cells+'</div><p class="target-info">'+(t?esc(t.name)+' · '+(reachable?'Ao alcance da arma':'Fora de alcance'):'Selecione um inimigo no tabuleiro. As casas tracejadas são movimentos disponíveis.')+'</p><div class="combat-controls"><button class="gold" data-combat="attack" '+(!reachable?'disabled':'')+'>Atacar</button><button data-combat="special" '+(!reachable||!u.focus?'disabled':'')+'>Habilidade ('+u.focus+')</button><button data-combat="guard">Defender</button><button data-combat="potion" '+(!u.potions||u.hp===u.maxHp?'disabled':'')+'>Poção ('+u.potions+')</button><button data-combat="wait">Passar turno</button><button data-combat="flee" '+(u.id!=='astolfo'?'disabled':'')+'>Tentar fugir</button></div></section>';}
function intro(){return '<div class="intro"><section class="intro-art"><div class="intro-caption"><span class="eyebrow">Prólogo</span><h1>O despertar de Astolfo</h1><p>A jornada começa onde a honra encontra a dor.</p></div></section><section class="intro-copy"><div class="intro-top"><span class="eyebrow">Antes da jornada</span><button class="minimal" data-choice="'+(s.scene==='lance'?'wander':'escape')+'">Pular introdução</button></div><h2>Quatro dias</h2><p>Astolfo conhecia o peso da disciplina e a honra de lutar ao lado de seus irmãos de armas. Até que os cultistas o capturaram. Por quatro dias permaneceu prisioneiro, testemunhando a morte de seus companheiros. Arrancaram suas escamas; seu sangue verde marcou a pedra. No quarto dia, rompeu o cativeiro e enfrentou seus algozes. A liberdade não apagou a lembrança de sua primeira derrota.</p><h3>A lança e o silêncio</h3><p>Depois da fuga, encontrou uma lança. O horror de suas lembranças despertou nele um poder psíquico e mágico que jamais compreendera. Astolfo atribuiu aquele despertar ao divino. A origem do fenômeno, contudo, permaneceu incerta.</p><p>Sozinho e armado, vagou à procura de outros cultistas. Entre rochedos e neblina, viu uma cabana isolada. Um velho anão recebeu o guerreiro e ofereceu-lhe alimento. Era ali, diante de três caminhos desconhecidos, que começava sua verdadeira jornada.</p><button class="gold wide" data-choice="'+(s.scene==='lance'?'wander':'escape')+'">Entrar na cabana</button></section></div>';}
function story(){if(['prologue','lance'].includes(s.scene))return intro();const sc=scenes[s.scene];return '<div class="layout '+(s.combat?'in-combat':'')+'"><aside class="sidebar left">'+partyCards()+dice()+'</aside><div class="maincol"><section class="scene-banner '+s.scene+'"><div><span class="eyebrow">'+esc(sc.region)+'</span><h2>'+esc(sc.title)+'</h2></div></section><section class="panel narration"><span class="eyebrow">Narrador</span><p class="prose">'+esc(sc.text)+'</p></section>'+(s.combat?battle():choices())+(s.complete||s.dead?'<section class="panel end-note"><span class="eyebrow">Versão 0.2.1 · '+(s.dead?'Campanha encerrada':'Trecho concluído')+'</span><h3>'+esc(s.flags.endpoint||'Fim da jornada')+'</h3><p>Revise suas decisões na ficha, no diário e nos NPCs. O progresso está salvo neste navegador.</p><button class="gold" data-do="home">Menu principal</button></section>':'')+'</div><aside class="sidebar right">'+history()+world()+'</aside></div>';}
function selector(){if(!s.active.includes(detailActor))detailActor='astolfo';return '<div class="actor-row"><span class="small muted">Personagem:</span>'+partyOrder().map(id=>'<button class="'+(detailActor===id?'active':'')+'" data-detail="'+id+'">'+portrait(id)+esc(s.party[id].name)+'</button>').join('')+'</div>';}
function domProfile(c){
 const training=c.trained.map(skill=>'<div class="skill-line"><span>'+esc(skill)+'</span><strong>'+sign(bonus(s,skill,'dom'))+'</strong></div>').join('');
 return '<section class="panel dom-profile"><span class="eyebrow">Companheiro · Anão</span><h3>Dom, aprendiz de ferreiro</h3><p>Dom quer tirar a família da pobreza. Na oficina, aprendeu a trabalhar o metal ao lado do irmão mais velho. Agora quer descobrir o que consegue fazer com o martelo longe da bigorna.</p><p>As histórias sobre os avós ainda o assustam. Mesmo assim, a curiosidade o levou a seguir Astolfo.</p><h3>Perícias treinadas</h3>'+training+'<p>Poções de cura · '+c.potions+'</p></section>';
}
function sheet(){const c=s.party[detailActor]||p(),isHero=detailActor==='astolfo';return '<div class="details"><h2>Ficha de personagem</h2>'+selector()+'<div class="details-grid"><section class="panel"><div class="identity">'+portrait(detailActor)+'<div><h3>'+esc(c.name)+'</h3><small>'+esc(c.race)+' · '+esc(c.class)+' · Nível '+(isHero?s.level:1)+'</small></div></div>'+meter('Vida',c.hp,c.maxHp)+(isHero?meter('Experiência',s.xp,cap(s),'xp'):'')+'<div class="attr-grid">'+Object.entries(c.stats).map(([key,n])=>'<div class="stat"><span>'+key+'</span><b>'+n+'</b><small>'+sign(mod(n))+'</small>'+(isHero&&s.points?'<button data-improve="stat|'+key+'" '+(n>=20?'disabled':'')+'>+1</button>':'')+'</div>').join('')+'</div>'+(isHero?'<button class="gold wide" data-do="level" '+(s.xp<cap(s)||s.level>=20||s.combat||s.dead?'disabled':'')+'>Subir de nível</button><p class="small muted" style="margin-top:10px">'+s.points+' ponto(s) de evolução disponíveis. Limite 20. Parâmetros provisórios.</p>':'')+'</section><section class="panel"><h3>Perícias</h3><p class="small muted">Modificador aplicado antes da rolagem. Dificuldade oculta.</p><div class="skill-grid">'+skills.map(k=>'<div class="skill-line"><span>'+esc(k)+(c.trained.includes(k)?' <small>•</small>':'')+'</span><strong style="color:'+(bonus(s,k,detailActor)<0?'var(--red)':'var(--green)')+'">'+sign(bonus(s,k,detailActor))+'</strong>'+(isHero&&s.points&&!c.trained.includes(k)?'<button data-improve="skill|'+esc(k)+'">Treinar</button>':'')+'</div>').join('')+'</div></section>'+(detailActor==='dom'?domProfile(c):'<section class="panel"><h3>Talentos</h3><div class="item-list">'+Object.entries(talents).map(([key,t])=>'<div class="item-row"><div><b>'+esc(key)+'</b><small>'+esc(t.desc)+'</small></div>'+(c.talents.includes(key)?'<span class="badge">Aprendido</span>':isHero&&s.points?'<button data-improve="talent|'+esc(key)+'">Aprender</button>':'<small>Não aprendido</small>')+'</div>').join('')+'</div></section>')+'<section class="panel"><h3>Equipamentos e habilidades</h3><div class="item-list"><div class="item-row"><div><b>'+esc(items[c.weapon].name)+'</b><small>1d'+items[c.weapon].die+' · alcance '+items[c.weapon].reach+'</small></div></div><div class="item-row"><div><b>'+esc(items[c.armor].name)+'</b><small>Defesa '+c.ac+'</small></div></div><div class="item-row"><div><b>Golpe intensificado</b><small>Gasta 1 foco, acrescenta 1d6 de dano. Habilidade de teste.</small></div></div></div><button class="wide minimal" data-view="inventory" style="margin-top:14px">Organizar inventário</button></section></div></div>';}
function inventory(){const c=s.party[detailActor]||p();return '<div class="details"><h2>Inventário</h2>'+selector()+'<div class="details-grid"><section class="panel"><h3>Bolsa do grupo</h3><div class="item-list">'+[...new Set(s.items)].map(id=>{const i=items[id];return '<div class="item-row"><div><b>'+esc(i.name)+'</b><small>'+esc(i.desc)+'</small></div>'+(['weapon','armor'].includes(i.type)?c[i.type]===id?'<span class="badge">Equipado</span>':'<button data-equip="'+id+'" '+(s.combat?'disabled':'')+'>Equipar</button>':'<small>Item narrativo</small>')+'</div>';}).join('')+'</div><p class="small muted" style="margin-top:10px">Bolsa de teste compartilhada; peso, quantidade de armas e comércio ainda não implementados.</p></section><section class="panel"><h3>'+esc(c.name)+'</h3><div class="item-list"><div class="item-row"><div><b>Arma</b><small>'+esc(items[c.weapon].name)+'</small></div></div><div class="item-row"><div><b>Proteção</b><small>'+esc(items[c.armor].name)+'</small></div></div><div class="item-row"><div><b>Poção de cura ×'+c.potions+'</b><small>Recupera 8 PV fora de combate.</small></div><button data-do="potion" '+(s.combat||!c.potions||c.hp===c.maxHp?'disabled':'')+'>Usar</button></div><div class="item-row"><div><b>Moedas</b><small>Ouro compartilhado</small></div><strong>'+s.gold+'</strong></div></div></section></div></div>';}
const attitude=n=>n.affinity>=30?'Aliado':n.affinity>=10?'Amigável':n.affinity<=-30?'Hostil':n.affinity<=-10?'Desconfiado':'Neutro';
const impressions=['Não definida','Amigável','Interessante','Indiferente','Desconfiança','Repulsa','Hostilidade'];
function npcView(){return '<div class="details"><h2>Personagens encontrados</h2><p class="muted">A atitude do NPC responde às ações. Sua impressão é registrada separadamente.</p>'+(Object.keys(s.npcs).length?'<div class="npc-list">'+Object.entries(s.npcs).map(([id,n])=>{const d=npcs[id];return '<section class="panel"><div class="npc-top"><div><span class="eyebrow">'+esc(d.place)+'</span><h3>'+esc(d.name)+'</h3><small>'+esc(d.role)+'</small></div><span class="badge">'+esc(n.status)+'</span></div><p>'+esc(d.desc)+'</p><div class="npc-fields"><label>Atitude diante de Astolfo: <strong style="color:var(--light)">'+attitude(n)+'</strong> ('+sign(n.affinity)+')</label><label>Impressão de Astolfo<select data-impression="'+id+'">'+impressions.map(v=>'<option '+(v===n.impression?'selected':'')+'>'+esc(v)+'</option>').join('')+'</select></label><label>Anotações<textarea maxlength="400" data-notes="'+id+'" placeholder="Registre sua impressão...">'+esc(n.notes)+'</textarea></label></div><ul class="events">'+n.events.map(e=>'<li>'+esc(e)+'</li>').join('')+'</ul></section>';}).join('')+'</div>':'<section class="panel">Nenhum personagem encontrado ainda.</section>')+'</div>';}
function journal(){return '<div class="details"><h2>Diário de Astolfo</h2><div class="details-grid"><section class="panel"><h3>Missões</h3><div class="quest-entry"><b>A jornada de Astolfo</b><p class="small muted">Buscar respostas sobre a lança e os cultistas.</p></div>'+(s.flags.quest||s.journal.some(j=>j.includes('mineradores'))?'<div class="quest-entry"><b>Os dez desaparecidos</b><p class="small muted">'+(s.flags.quest==='accepted'?'Aceita · continuação em desenvolvimento':s.flags.quest==='refused'?'Recusada':'Proposta')+'</p></div>':'')+(s.flags.endpoint?'<div class="quest-entry"><b>Fim do trecho</b><p>'+esc(s.flags.endpoint)+'</p></div>':'')+'</section><section class="panel"><h3>Descobertas</h3>'+(s.journal.length?s.journal.map(j=>'<div class="quest-entry">'+esc(j)+'</div>').join(''):'<p class="muted">Nenhuma descoberta registrada.</p>')+'</section></div></div>';}
function render(){activeHeader();if(view==='home'||!s){app.innerHTML=home();return;}if(!s.active.includes(detailActor))detailActor='astolfo';app.innerHTML=nav()+({story,sheet,inventory,npcs:npcView,journal}[view]||story)()+'<div class="footer">Véu de Cinzas 0.2.1 · Narrativa pré-escrita · Regras e fichas de teste · '+(saved?'Salvo localmente':'Não foi possível salvar')+'</div>';const l=$('log');if(l)l.scrollTop=l.scrollHeight;}
function change(v){view=v;render();window.scrollTo({top:0,behavior:'instant'});}
function applyAction(id,shouldRender=true){if(!execute(s,id))return false;selectedTarget=null;save();if(shouldRender)render();return true;}
const diceUI=new DiceScreen({portrait,onClose:()=>render()});
function act(id){const a=options(s).find(x=>x.id===id);if(!a)return;if(a.skill&&!diceUI.skip){const actor=a.actor||s.selected;diceUI.open({actor,name:s.party[actor].name,skill:a.skill,text:a.text,bonus:bonus(s,a.skill,actor),resolve:()=>applyAction(id,false)?{...s.lastRoll}:null});return;}applyAction(id);}

$('menu').onclick=()=>change('home');$('help').onclick=()=>$('helpDialog').showModal();$('closeHelp').onclick=$('understood').onclick=()=>$('helpDialog').close();
app.addEventListener('click',e=>{const b=e.target.closest('button');if(!b||b.disabled)return;const d=b.dataset;
 if(d.sheet){detailActor=d.sheet;change('sheet');return;}
 if(d.shift){const id=b.closest('[data-member]').dataset.member;moveCard(id,partyOrder().indexOf(id)+Number(d.shift));return;}
 if(d.view){change(d.view);return;}if(d.do==='start'){start();return;}if(d.do==='resume'){change('story');return;}if(d.do==='home'){change('home');return;}if(d.do==='help'){$('helpDialog').showModal();return;}if(d.do==='demoRoll'){diceUI.demo();return;}if(!s)return;
 if(d.choice){act(d.choice);return;}
 if(d.die){const n=roll(+d.die);s.lastRoll={d:n,b:0,total:n,label:'D'+d.die+' livre'};log(s,'Rolagem livre de D'+d.die+': '+n+'.','roll');}
 else if(d.actor)s.selected=d.actor;
 else if(d.detail)detailActor=d.detail;
 else if(d.target)selectedTarget=d.target;
 else if(d.move){combatAction(s,'move',d.move.split(',').map(Number));}
 else if(d.combat){combatAction(s,d.combat,selectedTarget);if(!s.combat?.units.some(u=>u.id===selectedTarget&&u.hp))selectedTarget=null;}
 else if(d.equip)equip(s,detailActor,d.equip);
 else if(d.improve){const [type,key]=d.improve.split('|');improve(s,type,key);}
 else if(d.do==='level')levelUp(s);
 else if(d.do==='potion')usePotion(s,detailActor);
 else return;save();render();
});
app.addEventListener('change',e=>{const t=e.target;if(t.dataset.impression){s.npcs[t.dataset.impression].impression=t.value;save();}if(t.dataset.notes){s.npcs[t.dataset.notes].notes=t.value;save();}});

if(s)save();render();
