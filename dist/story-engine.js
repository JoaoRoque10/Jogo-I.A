// Motor independente da interface. Conteúdo autoral pré-escrito; valores de teste.
export const VERSION=2;
export const skills=['Intimidação','Enganação','Persuasão','Investigação','Intuição','Religião','Arcana','Furtividade','Percepção','Atletismo','Sobrevivência','Forja'];
export const attributes={Intimidação:'CAR',Enganação:'CAR',Persuasão:'CAR',Investigação:'INT',Intuição:'SAB',Religião:'INT',Arcana:'INT',Furtividade:'DES',Percepção:'SAB',Atletismo:'FOR',Sobrevivência:'SAB',Forja:'INT'};
export const npcs={
 elder:{name:'Velho anão',role:'Ferreiro veterano',place:'Cabana',desc:'Experiente em batalhas e forja.'},
 dom:{name:'Dom',role:'Aprendiz de ferreiro',place:'Trilha da montanha',desc:'Curioso, quer ajudar a família e viver suas próprias aventuras.'},
 brother:{name:'Irmão de Dom',role:'Aprendiz de ferreiro',place:'Trilha da montanha',desc:'Preocupado com a família.'},
 rogue:{name:'Ladino',role:'Dissidente',place:'Trilha da montanha',desc:'Busca artefatos e informações para seus próprios interesses.'},
 family:{name:'Família de Dom',role:'Moradores da montanha',place:'Casa dos irmãos',desc:'Carrega as consequências de um passado nas minas.'},
 smith:{name:'Ferreiro',role:'Trabalhador da forja',place:'Forja',desc:'Conhece os irmãos aprendizes.'},
 chief:{name:'Chefe da forja',role:'Mestre ferreiro',place:'Forja',desc:'Leal ao rei, supervisiona materiais raros e trabalhos especiais.'}
};
const chars={
 astolfo:{name:'Astolfo',race:'Linhagem dracônica',class:'Guerreiro',hp:26,ac:14,focus:2,stats:{FOR:16,DES:8,CON:14,INT:12,SAB:10,CAR:14},trained:['Intimidação','Enganação','Atletismo'],talents:['Presença ameaçadora'],weapon:'spear',armor:'armor',potions:2},
 dom:{name:'Dom',race:'Anão',class:'Aprendiz de ferreiro',hp:18,ac:13,focus:1,stats:{FOR:14,DES:10,CON:14,INT:13,SAB:11,CAR:10},trained:['Forja','Atletismo','Investigação'],talents:[],weapon:'hammer',armor:'leather',potions:1},
 brother:{name:'Irmão de Dom',race:'Anão',class:'Aprendiz de ferreiro',hp:18,ac:13,focus:1,stats:{FOR:14,DES:10,CON:14,INT:10,SAB:12,CAR:10},trained:['Atletismo','Forja'],talents:[],weapon:'hammer',armor:'leather',potions:0},
 rogue:{name:'Ladino',race:'Não revelada',class:'Ladino',hp:16,ac:13,focus:2,stats:{FOR:10,DES:16,CON:12,INT:13,SAB:12,CAR:12},trained:['Furtividade','Enganação','Percepção','Investigação'],talents:[],weapon:'dagger',armor:'leather',potions:1}
};
export const items={spear:{name:'Lança de Astolfo',type:'weapon',die:8,attr:'FOR',reach:2,desc:'Uma arma misteriosa. Sua origem permanece desconhecida.'}, dagger:{name:'Adaga de viagem',type:'weapon',die:6,attr:'DES',reach:1,desc:'Leve, eficaz em mãos ágeis.'},hammer:{name:'Martelo de forja',type:'weapon',die:6,attr:'FOR',reach:1,desc:'Ferramenta adaptada ao combate.'},armor:{name:'Armadura de viagem',type:'armor',ac:14,desc:'Proteção de metal e couro.'},leather:{name:'Gibão de couro',type:'armor',ac:13,desc:'Proteção leve.'},bronze:{name:'Espada de bronze',type:'weapon',die:6,attr:'FOR',reach:1,desc:'Equipamento comum de teste.'},molds:{name:'Moldes de espada',type:'quest',desc:'Materiais dos irmãos, destinados à forja.'},rations:{name:'Provisões',type:'supply',desc:'Alimento recebido na cabana.'}};
export const talents={'Presença ameaçadora':{skill:'Intimidação',desc:'+2 Intimidação'},'Língua afiada':{skill:'Enganação',desc:'+2 Enganação'},'Passos leves':{skill:'Furtividade',desc:'+2 Furtividade'},'Mente atenta':{skill:'Investigação',desc:'+2 Investigação'}};
export const mod=n=>Math.floor((n-10)/2);
export const sign=n=>n>=0?'+'+n:String(n);
export const roll=(n=20,rng=Math.random)=>Math.floor(rng()*n)+1;
export const cap=s=>s.level*80;
const copy=o=>JSON.parse(JSON.stringify(o));
export function createStory(permadeath=false){const party={};for(const [id,c] of Object.entries(chars))party[id]={...copy(c),maxHp:c.hp,maxFocus:c.focus};return {version:VERSION,scene:'prologue',party,active:['astolfo'],level:1,xp:0,points:0,gold:12,items:['spear','dagger','armor','leather'],npcs:{},flags:{},journal:[],log:[],combat:null,permadeath,dead:false,complete:false,selected:'astolfo',lastRoll:null};}
export const bonus=(s,skill,id='astolfo')=>{const c=s.party[id];return mod(c.stats[attributes[skill]])+(c.trained.includes(skill)?2+Math.floor((s.level-1)/4):0)+c.talents.filter(t=>talents[t]?.skill===skill).length*2};
export function log(s,text,type='narrator'){s.log.push({text,type});if(s.log.length>160)s.log.shift();}
function meet(s,id,delta=0,event=''){if(!s.npcs[id])s.npcs[id]={affinity:0,impression:'Não definida',events:[],status:'Conhecido',notes:''};const n=s.npcs[id];n.affinity=Math.max(-100,Math.min(100,n.affinity+delta));if(event)n.events.push(event);}
function status(s,id,value){meet(s,id);s.npcs[id].status=value}
function clue(s,t){if(!s.journal.includes(t))s.journal.push(t);}
function gain(s,n){s.xp+=n;log(s,'+'+n+' XP','system');}
function set(s,scene,text){s.scene=scene;s.selected='astolfo';if(text)log(s,text);}
function recruit(s,id){if(!s.active.includes(id))s.active.push(id);status(s,id,'Companheiro');meet(s,id,15,'Aceito no grupo.');}
function end(s,route){s.flags.lastScene=s.scene;s.scene='end';s.complete=true;s.flags.endpoint=route;log(s,'Fim do trecho disponível. Seu progresso foi preservado.','system');}
function check(s,a,rng){const d=roll(20,rng),b=bonus(s,a.skill,a.actor||s.selected),ok=d+b>=a.dc;s.lastRoll={d,b,total:d+b,label:a.skill,ok};log(s,a.skill+' · '+s.party[a.actor||s.selected].name+': '+d+' '+sign(b)+' = '+(d+b)+' → '+(ok?'Sucesso':'Falha'),'roll');return ok;}
const A=(id,text,skill,dc,actor)=>({id,text,skill,dc,actor});
export const scenes={
 prologue:{region:'Prólogo',title:'Quatro dias',text:'Astolfo, guerreiro de linhagem dracônica, aprendeu a viver pela disciplina e pela honra. Durante quatro dias, cultistas o mantiveram cativo. Diante dele, seus companheiros foram mortos; suas escamas foram arrancadas, e o sangue verde marcou a pedra. No quarto dia, rompeu o cativeiro e enfrentou seus algozes. A derrota, porém, jamais deixou sua memória.'},
 lance:{region:'Terras sem nome',title:'A lança e o silêncio',text:'Após escapar, Astolfo encontrou uma lança. Entre memórias de horror e lampejos de uma força que jamais compreendera, sua aptidão psíquica e mágica despertou. Ele atribuiu o fenômeno ao divino. Nenhuma resposta confirmou sua crença. Armado e sozinho, partiu em busca de outros cultistas.'},
 cabin:{region:'Região montanhosa',title:'A cabana',text:'Depois de vagar por terras desertas, Astolfo avista uma cabana entre as pedras. Um velho anão, marcado por anos de batalhas e de forja, oferece alimento. Seus olhos se detêm na postura do guerreiro e na lança. “Há caminhos perigosos por aqui, estrangeiro. Escolha bem para onde vai.”'},
 road:{region:'Caminho da montanha',title:'Uma emboscada',text:'Dois jovens anões estão encurralados por três ladinos. Carregam material de forja e moldes de espada. Os assaltantes exigem joias e moldes. As mãos dos irmãos apertam seus martelos. Astolfo tem a oportunidade de interferir — ou continuar andando.'},
 surrender:{region:'Trilha da montanha',title:'A rendição',text:'Dois assaltantes foram derrotados. O sobrevivente baixa a arma. Ao notar a lança de Astolfo, afirma que a biblioteca de uma cidade religiosa reúne informações sobre artefatos antigos. Os irmãos dizem que a montanha também possui ferreiros capazes de estudar a arma.'},
 betrayal:{region:'Trilha da montanha',title:'A traição',text:'Os irmãos foram derrotados. Um dos ladinos revela que procurava os artefatos para si e que não pretende retornar à cidade religiosa. Seus dois comparsas, revoltados, se voltam contra ele. O dissidente olha para Astolfo: “Aquela cidade pode responder suas perguntas.”'},
 cityRoad:{region:'Estrada da cidade religiosa',title:'Outra direção',text:'O dissidente explica que a cidade é independente e que seu líder almeja um lugar entre os sete governantes. O grupo leva os moldes comuns consigo. A continuação desta rota será construída em uma próxima versão.'},
 home:{region:'Montanha do Quinto Governante',title:'O lar dos irmãos',text:'A família recebe os irmãos em uma casa humilde. Relatam que os mais velhos trabalhavam nas minas reais e que os avós encontraram uma criatura durante escavações. Vieram lutas, banimentos e mortes. “Nossa pobreza é o preço de permanecer longe das empreitadas do rei.” Dom ouve, dividido entre o medo e o desejo de mudar o destino da família.'},
 hub:{region:'Montanha do Quinto Governante',title:'Sob pedra e ferro',text:'Os sons de martelos ecoam pelos corredores. O irmão mais velho permanece com a família. Dom deseja seguir Astolfo. O ladino pretende averiguar a verdadeira natureza dos materiais da entrega. A montanha oferece caminhos distintos.'},
 library:{region:'Montanha · Biblioteca',title:'Uma pequena biblioteca',text:'Poucas estantes guardam livros sobre armas, técnicas de forja e alguns textos sobre magia. A leitura é uma possibilidade, mas o local parece comum.'},
 forge:{region:'Montanha · Forja',title:'O olhar dos ferreiros',text:'Dom e Astolfo entram na forja para entregar os materiais. O ladino se afasta para observar as movimentações. Um ferreiro ergue o olhar: “Dom? Onde está seu irmão? E quem é este estrangeiro? Faz anos que não vejo alguém de sua linhagem por aqui.”'},
 chief:{region:'Montanha · Forja',title:'Uma dívida de ferro',text:'O chefe da forja recebe os moldes de espada que faltavam. Leal e bem remunerado pelo rei, supervisiona a fabricação de materiais raros. “A entrega chegou atrasada. Vocês terão de compensar isso. Dez mineradores desceram há uma semana à procura de minérios raros. Até agora, nenhum retornou.”'},
 briefing:{region:'Montanha · Forja',title:'Os dez desaparecidos',text:'Astolfo considera a tarefa suspeita. Dez homens desapareceram e agora dois são encarregados de ir atrás deles. Dom recorda as histórias de seus avós. Para Astolfo, entretanto, a possibilidade de enfrentar algo nas profundezas e tocar minérios em estado bruto é irresistível.'},
 end:{region:'Fim da demonstração',title:'À beira do desconhecido',text:'Este é o limite do trecho narrativo disponível na versão 0.2. As próximas decisões ainda serão escritas.'},
 dead:{region:'Fim da jornada',title:'A queda de Astolfo',text:'A jornada terminou. A opção de morte permanente estava ativa.'},
 retreat:{region:'Trilha da montanha',title:'A retirada',text:'Astolfo recua. O confronto fica para trás e o destino dos envolvidos permanece incerto.'}
};
export function options(s){
 if(s.dead||s.combat)return [];
 switch(s.scene){
 case 'prologue':return [A('escape','Entrar na cabana')];
 case 'lance':return [A('wander','Seguir pelas terras desertas')];
 case 'cabin':return [...(!s.flags.elderAsked?[A('askElder','Perguntar sobre os arredores'),A('readElder','Observar sua reação à lança','Intuição',12)]:[]),A('mountain','Seguir para as terras dos anões'),A('castle','Seguir pela floresta em direção ao castelo'),A('lake','Investigar as lendas do lago')];
 case 'road':return [A('helpDwarves','Intervir em favor dos irmãos'),A('helpRogues','Apoiar os ladinos'),A('ignore','Ignorar o conflito e seguir sozinho')];
 case 'surrender':return [A('spare','Aceitar a rendição e a aliança temporária'),A('reject','Recusar o ladino e seguir com os irmãos')];
 case 'betrayal':return [A('defendRogue','Ajudar o dissidente contra seus antigos comparsas'),A('leaveRogue','Abandonar a disputa')];
 case 'cityRoad':return [A('finishCity','Encerrar este trecho')];
 case 'home':return [A('familyListen','Ouvir a família e incentivar Dom a seguir seus sonhos'),A('familyCold','Avisar que uma jornada não garante glória'),A('refuseDom','Recusar a companhia de Dom')];
 case 'hub':return [A('goForge','Acompanhar a entrega na forja'),A('goLibrary','Visitar a pequena biblioteca'),A('other','Explorar outra área (conteúdo futuro)')];
 case 'library':return [...(!s.flags.libraryRead?[A('readBooks','Pesquisar registros de armas e magia','Investigação',11),A('arcanaBooks','Examinar os textos sobre magia','Arcana',12)]:[]),A('returnHub','Voltar ao centro da montanha')];
 case 'forge':return [...(s.active.includes('dom')?[A('domTalk','Explicar a ausência do irmão e apresentar Astolfo',null,null,'dom')]:[]),A('threat','Exigir respeito e falar da entrega','Intimidação',9,'astolfo'),A('diplomacy','Explicar a emboscada e o motivo do atraso','Persuasão',12,'astolfo')];
 case 'chief':return [A('hearChief','Ouvir a tarefa proposta pelo chefe')];
 case 'briefing':return [...(!s.flags.question?[A('question','Questionar por que apenas dois devem procurar dez homens','Intimidação',12,'astolfo'),A('investigateTask','Perguntar quais minérios buscavam','Investigação',12),A('readChief','Observar a verdadeira intenção do chefe','Intuição',13),A('negotiate','Pedir uma recompensa proporcional ao perigo','Persuasão',13)]:[]),A('acceptTask','Aceitar a missão e preparar a descida'),A('refuseTask','Recusar a tarefa')];
 case 'retreat':return [A('finishRetreat','Encerrar esta rota')];
 default:return [];
 }
}
function startFight(s,route,rng){const ids=route==='dwarves'?['astolfo','dom','brother']:route==='rogues'?['astolfo','r1','r2','rogue']:['astolfo','rogue'];const enemies=route==='dwarves'?['r1','r2','r3']:route==='rogues'?['d1','d2']:['r1','r2'];const units=[];
 const addUnit=(id,side,i)=>{const base=s.party[id]||{name:id.startsWith('d')?'Anão '+(i+1):'Ladino '+(i+1),hp:id.startsWith('d')?15:11,maxHp:id.startsWith('d')?15:11,ac:12,stats:{FOR:12,DES:12},weapon:id.startsWith('d')?'hammer':'dagger',focus:0,potions:0};units.push({id,name:base.name,side,hp:Math.max(1,base.hp),maxHp:base.maxHp,ac:base.ac,attack:mod(base.stats[items[base.weapon].attr])+2,weapon:base.weapon,focus:base.focus,potions:base.potions,x:side==='ally'?i%2:4-i%2,y:Math.floor(i/2)+(i%2),init:roll(20,rng)+mod(base.stats.DES),guard:false});};
 ids.forEach((id,i)=>addUnit(id,'ally',i));enemies.forEach((id,i)=>addUnit(id,'enemy',i));const order=[...units].sort((a,b)=>b.init-a.init).map(u=>u.id);s.combat={route,units,order,index:0,round:1,moved:false};log(s,'Combate iniciado. A iniciativa define a ordem dos turnos.','combat');advanceEnemies(s,rng);
}
export const current=s=>s.combat?.units.find(u=>u.id===s.combat.order[s.combat.index]);
const dist=(a,b)=>Math.abs(a.x-b.x)+Math.abs(a.y-b.y);
function sync(s,u){if(s.party[u.id]&&u.side==='ally'){const p=s.party[u.id];p.hp=u.hp;p.focus=u.focus;p.potions=u.potions;}}
function hit(s,a,t,special,rng){const d=roll(20,rng),total=d+a.attack,ok=d===20||(d!==1&&total>=t.ac+(t.guard?3:0));s.lastRoll={d,b:a.attack,total,label:a.name+' · Ataque',ok};if(!ok){log(s,a.name+' errou '+t.name+' ('+d+' '+sign(a.attack)+' = '+total+').','combat');return;}const w=items[a.weapon],n=Math.max(1,roll(w.die,rng)+a.attack-2+(special?roll(6,rng):0)+(d===20?roll(w.die,rng):0));t.hp=Math.max(0,t.hp-n);sync(s,t);log(s,a.name+' atingiu '+t.name+': '+n+' de dano'+(d===20?' crítico':'')+'.','combat');if(!t.hp)log(s,t.name+' ficou incapacitado.','combat');}
function finishFight(s){const c=s.combat;for(const u of c.units)sync(s,u);s.combat=null;gain(s,c.route==='betrayal'?60:90);s.gold+=8;if(!s.items.includes('bronze'))s.items.push('bronze');log(s,'Combate concluído. +8 moedas; espada de bronze obtida (recompensa de teste).','system');if(c.route==='dwarves'){status(s,'rogue','Rendido');s.flags.brothersSaved=true;set(s,'surrender','O último assaltante se rende.');}else if(c.route==='rogues'){status(s,'dom','Derrotado');status(s,'brother','Derrotado');set(s,'betrayal','Os irmãos caem. O conflito muda de lado.');}else {recruit(s,'rogue');set(s,'cityRoad','O dissidente agora acompanha Astolfo.');}}
function resolved(s){if(!s.combat)return true;const c=s.combat,hero=c.units.find(u=>u.id==='astolfo');if(!hero.hp){for(const u of c.units)sync(s,u);s.combat=null;if(s.permadeath){s.dead=true;s.scene='dead';log(s,'Morte permanente: campanha encerrada.','system');}else {s.scene='retreat';s.party.astolfo.hp=1;log(s,'Astolfo foi derrotado e recuou com 1 PV. A rota foi interrompida.','system');}return true;}const alive=c.units.filter(u=>u.side==='enemy'&&u.hp>0);if(alive.length<=(c.route==='dwarves'?1:0)){finishFight(s);return true;}return false;}
function nextTurn(s,rng){if(resolved(s))return;const c=s.combat;c.index=(c.index+1)%c.order.length;if(!c.index)c.round++;c.moved=false;advanceEnemies(s,rng);}
function stepToward(c,u,t){const candidates=[[u.x+1,u.y],[u.x-1,u.y],[u.x,u.y+1],[u.x,u.y-1]].filter(([x,y])=>x>=0&&x<5&&y>=0&&y<4&&!c.units.some(v=>v.hp&&v.x===x&&v.y===y));candidates.sort((a,b)=>dist({x:a[0],y:a[1]},t)-dist({x:b[0],y:b[1]},t));if(candidates.length){[u.x,u.y]=candidates[0];}}
function advanceEnemies(s,rng){let guard=0;while(s.combat&&guard++<50){if(resolved(s))return;const c=s.combat,u=current(s);if(u.hp&&u.side==='ally'){u.guard=false;return;}if(u.hp){u.guard=false;const targets=c.units.filter(v=>v.side==='ally'&&v.hp).sort((a,b)=>dist(u,a)-dist(u,b));const t=targets[0];if(t){if(dist(u,t)>items[u.weapon].reach)stepToward(c,u,t);if(dist(u,t)<=items[u.weapon].reach)hit(s,u,t,false,rng);else log(s,u.name+' avançou.','combat');}}if(resolved(s))return;c.index=(c.index+1)%c.order.length;if(!c.index)c.round++;c.moved=false;}}
export function combatAction(s,kind,arg,rng=Math.random){if(!s.combat)return false;const c=s.combat,u=current(s);if(!u||u.side!=='ally'||!u.hp)return false;
 if(kind==='move'){const [x,y]=arg;if(c.moved||x<0||x>4||y<0||y>3||dist(u,{x,y})!==1||c.units.some(v=>v.hp&&v.x===x&&v.y===y))return false;u.x=x;u.y=y;c.moved=true;log(s,u.name+' mudou de posição.','combat');return true;}
 if(kind==='attack'||kind==='special'){const t=c.units.find(v=>v.id===arg&&v.side==='enemy'&&v.hp);if(!t||dist(u,t)>items[u.weapon].reach||kind==='special'&&!u.focus)return false;if(kind==='special')u.focus--;hit(s,u,t,kind==='special',rng);}
 else if(kind==='guard'){u.guard=true;log(s,u.name+' adotou uma postura defensiva (+3 defesa).','combat');}
 else if(kind==='potion'){if(!u.potions||u.hp===u.maxHp)return false;u.potions--;u.hp=Math.min(u.maxHp,u.hp+roll(6,rng)+4);log(s,u.name+' usou uma poção.','combat');}
 else if(kind==='wait'){log(s,u.name+' aguardou.','combat');}
 else if(kind==='flee'&&u.id==='astolfo'){if(roll(20,rng)+bonus(s,'Furtividade')>=12){for(const v of c.units)sync(s,v);s.combat=null;set(s,'retreat','Astolfo conseguiu escapar.');return true;}log(s,'A fuga falhou.','combat');}
 else return false;sync(s,u);nextTurn(s,rng);return true;}
export function execute(s,id,rng=Math.random){const a=options(s).find(v=>v.id===id);if(!a)return false;log(s,a.text,'player');const ok=a.skill?check(s,a,rng):true;
 switch(id){
 case 'escape':case 'wander':meet(s,'elder',5,'Recebeu Astolfo na cabana.');if(!s.items.includes('rations'))s.items.push('rations');set(s,'cabin');break;
 case 'askElder':case 'readElder':s.flags.elderAsked=true;log(s,id==='readElder'&&!ok?'O velho é difícil de interpretar.':'“As montanhas levam às terras do meu povo. A floresta, a um castelo. O lago... há histórias sobre uma cidade subterrânea.”','npc');clue(s,'Três destinos: montanha, castelo e lago.');break;
 case 'mountain':meet(s,'dom');meet(s,'brother');meet(s,'rogue');set(s,'road');break;
 case 'castle':end(s,'Castelo — rota ainda não desenvolvida');break;case 'lake':end(s,'Lago — rota ainda não desenvolvida');break;
 case 'helpDwarves':meet(s,'dom',20,'Interveio a favor dos irmãos.');meet(s,'brother',20,'Interveio a favor dos irmãos.');startFight(s,'dwarves',rng);break;
 case 'helpRogues':meet(s,'dom',-40,'Apoiou os assaltantes.');meet(s,'brother',-40,'Apoiou os assaltantes.');startFight(s,'rogues',rng);break;
 case 'ignore':status(s,'dom','Destino incerto');status(s,'brother','Destino incerto');end(s,'Seguiu sozinho — continuação pendente');break;
 case 'spare':recruit(s,'rogue');clue(s,'O ladino citou uma biblioteca na cidade religiosa.');s.items.push('molds');set(s,'home','Os quatro seguem até a montanha.');meet(s,'family');break;
 case 'reject':status(s,'rogue','Recusado');s.items.push('molds');meet(s,'family');set(s,'home','Astolfo segue com os irmãos.');break;
 case 'defendRogue':startFight(s,'betrayal',rng);break;case 'leaveRogue':status(s,'rogue','Abandonado');end(s,'Disputa abandonada');break;
 case 'finishCity':end(s,'Cidade religiosa — rota ainda não desenvolvida');break;
 case 'familyListen':case 'familyCold':recruit(s,'dom');meet(s,'dom',id==='familyListen'?10:-5,'Conversou sobre o futuro.');status(s,'brother','Com a família');clue(s,'A família relatou uma criatura nas minas, banimentos e mortes.');s.party.astolfo.hp=s.party.astolfo.maxHp;s.party.astolfo.focus=s.party.astolfo.maxFocus;set(s,'hub','Após uma pausa na casa, Dom se une a Astolfo.');break;
 case 'refuseDom':status(s,'dom','Recusado');status(s,'brother','Com a família');end(s,'Dom recusado — continuação pendente');break;
 case 'goLibrary':s.flags.libraryVisited=true;set(s,'library');break;case 'returnHub':s.flags.libraryVisited=true;set(s,'hub');break;
 case 'readBooks':case 'arcanaBooks':s.flags.libraryRead=true;log(s,ok?'Você encontra textos introdutórios sobre armas e magia. Nada confirma a origem da lança.':'Os poucos textos não trazem uma resposta clara.');if(ok){gain(s,15);clue(s,'Leitura: técnicas de forja e conhecimentos gerais de magia.');}break;
 case 'other':end(s,'Exploração adicional — conteúdo futuro');break;
 case 'goForge':meet(s,'smith');if(s.active.includes('rogue')){clue(s,'Ladino: na conferência faltava um molde de espada. Os materiais especiais chegaram ao rei; uma nova leva de ferramentas será feita.');log(s,'Enquanto a conversa começa, o ladino ouve os responsáveis pela conferência: um molde falta; materiais especiais chegaram ao rei e novas ferramentas serão produzidas.','parallel');}set(s,'forge');break;
 case 'domTalk':case 'threat':case 'diplomacy':meet(s,'smith',id==='threat'?(ok?-10:-18):ok?10:-5,'Conversa na forja.');log(s,id==='threat'?(ok?'O ferreiro recua, incomodado.':'O ferreiro permanece firme, mas não prolonga a discussão.'):'O ferreiro escuta a explicação.');log(s,'“Vou chamar o chefe. A entrega chegou.”','npc');meet(s,'chief');s.items=s.items.filter(i=>i!=='molds');set(s,'chief');gain(s,20);break;
 case 'hearChief':clue(s,'Dez mineradores desapareceram há uma semana em busca de minérios raros.');set(s,'briefing');break;
 case 'question':case 'investigateTask':case 'readChief':case 'negotiate':s.flags.question=true;meet(s,'chief',id==='question'?-10:0,'Questionou a tarefa.');log(s,ok?(id==='readChief'?'O chefe parece medir a reação de Astolfo. Não é possível saber sua intenção com certeza.':'O chefe evita detalhes e insiste que a tarefa compense o atraso.'):'O chefe encerra o assunto sem oferecer respostas.');break;
 case 'acceptTask':s.flags.quest='accepted';end(s,'Missão aceita: os dez desaparecidos');break;
 case 'refuseTask':s.flags.quest='refused';meet(s,'chief',-15,'Recusou a missão.');end(s,'Missão recusada — consequências futuras');break;
 case 'finishRetreat':end(s,'Retirada');break;
 default:return false;
 }return true;}
export function equip(s,id,item){if(s.combat||!s.active.includes(id)||!s.items.includes(item)||!items[item]||!['weapon','armor'].includes(items[item].type))return false;const p=s.party[id],t=items[item].type;p[t]=item;if(t==='armor')p.ac=items[item].ac;return true;}
export function levelUp(s){if(s.combat||s.dead||s.level>=20||s.xp<cap(s))return false;s.xp-=cap(s);s.level++;s.points++;const p=s.party.astolfo;p.maxHp+=4;p.hp=Math.min(p.maxHp,p.hp+4);log(s,'Nível '+s.level+'! +4 PV e 1 ponto de evolução.','system');return true;}
export function improve(s,type,key){if(s.combat||s.dead||!s.points)return false;const p=s.party.astolfo;if(type==='stat'&&key in p.stats&&p.stats[key]<20)p.stats[key]++;else if(type==='skill'&&skills.includes(key)&&!p.trained.includes(key))p.trained.push(key);else if(type==='talent'&&talents[key]&&!p.talents.includes(key))p.talents.push(key);else return false;s.points--;return true;}
export function usePotion(s,id){const p=s.party[id];if(s.combat||!s.active.includes(id)||!p.potions||p.hp===p.maxHp)return false;p.potions--;p.hp=Math.min(p.maxHp,p.hp+8);return true;}

export function campaignPlaces(s){
 const f=s.flags;
 let scene=s.scene;
 if(scene==='end'){
   const route=f.endpoint||'';
   scene=f.lastScene||(f.quest?'briefing':route.startsWith('Cidade')?'cityRoad':route.startsWith('Exploração')?'hub':route.startsWith('Dom')?'home':/^(Castelo|Lago)/.test(route)?'cabin':'road');
 }
 const here=({surrender:'road',betrayal:'road',retreat:'road',dead:'road',chief:'forge',briefing:'forge'})[scene]||scene;
 const route=['prologue','lance','cabin','road'];
 if(here==='cityRoad')route.push(here);
 else route.push('home','hub','forge');
 const places=route.slice(0,route.indexOf(here)+1);
 if(places.includes('hub')&&(f.libraryVisited||f.libraryRead))places.splice(6,0,'library');
 if(here==='library')return {here,places:[...route.slice(0,6),'library']};
 return {here,places};
}
