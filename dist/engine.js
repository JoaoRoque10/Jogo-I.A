import {ensure,skillBonus,proficiency,weapon,relation,meet,actionCheck,levelCost} from './systems.js';
export const races = {
 Humano:{description:'Versátil e resiliente.',bonus:{FOR:1,DES:1,CON:1,INT:1,SAB:1,CAR:1}},
 Elfo:{description:'Ágil e atento aos segredos antigos.',bonus:{DES:2,SAB:1}},
 Anão:{description:'Resistente e firme diante do perigo.',bonus:{CON:2,FOR:1}},
 Draconato:{description:'Herdeiro da força dos dragões.',bonus:{FOR:2,CAR:1}}
};
export const classes = {
 Guerreiro:{hp:16,ac:15,weapon:'Espada longa',die:8,attr:'FOR',skill:'Golpe poderoso',stats:[15,12,14,10,11,10],description:'Força bruta, resistência e golpes decisivos.'},
 Ladino:{hp:12,ac:14,weapon:'Adaga curva',die:6,attr:'DES',skill:'Ataque furtivo',stats:[10,15,12,11,12,13],description:'Agilidade, furtividade e precisão.'},
 Mago:{hp:10,ac:12,weapon:'Cajado arcano',die:6,attr:'INT',skill:'Chama arcana',stats:[9,12,12,15,13,10],description:'Conjuração e conhecimento proibido.'},
 Guardião:{hp:14,ac:14,weapon:'Arco de teixo',die:8,attr:'DES',skill:'Disparo marcado',stats:[11,15,13,10,14,10],description:'Exploração, percepção e ataques à distância.'}
};
export const keys=['FOR','DES','CON','INT','SAB','CAR'];
export const mod=n=>Math.floor((n-10)/2);
export const roll=(sides=20)=>Math.floor(Math.random()*sides)+1;
export const signed=n=>n>=0?'+'+n:String(n);
const scenes={
 tavern:{title:'A Estalagem do Corvo',region:'VILA DE BRUMAVÉU',description:'A última luz antes da floresta',options:[['talk','“Mira, o que você sabe sobre a relíquia?”'],['intimidate','Aproximar-se com passos pesados e exigir que Mira revele o que sabe.'],['deceive','“Fui enviado pela guarda. Conte tudo o que sabe.”'],['persuade','“Quero ajudar a vila. Pode confiar em mim.”'],['insight','Observar a expressão e o tom de voz de Mira, procurando sinais de mentira.'],['investigate','Examinar o mural de avisos em busca de pistas relevantes.'],['church','Ir até a capela e conhecer o sacerdote.'],['forest','Deixar a vila e seguir pela trilha do bosque.']]},
 church:{title:'Capela das Cinzas',region:'VILA DE BRUMAVÉU',description:'Um segredo entre as velas',options:[['orlanTalk','“Irmão Orlan, o que aconteceu na antiga torre?”'],['religion','Examinar o símbolo do altar e tentar reconhecer seu significado sagrado.'],['orlanThreat','Encarar Orlan firmemente e exigir que revele seus segredos.'],['orlanPersuade','“A vila precisa da sua ajuda. Diga-me como impedir a maldição.”'],['tavern','Voltar à estalagem'],['forest','Deixar a vila e seguir pela trilha do bosque.']]},
 forest:{title:'Bosque dos Sussurros',region:'FLORESTA SOMBRIA',description:'A névoa esconde mais que árvores',options:[['tracks','Abaixar-se e analisar as pegadas na lama, buscando a origem do perigo.'],['sneak','Avançar entre as árvores em silêncio, tentando evitar a criatura.'],['fight','Aproximar-se da origem do rosnado e preparar-se para enfrentar o perigo.'],['tavern','Voltar à estalagem']]},
 ruins:{title:'Ruínas da Vigília',region:'TORRE ABANDONADA',description:'A origem do estranho brilho',options:[['rune','Analisar a energia arcana das runas e tentar desfazer o encantamento.'],['fight','Sacar a arma e avançar contra a criatura.'],['forest','Deixar as ruínas e voltar ao bosque.']]},
 ending:{title:'O Retorno do Corvo',region:'VILA DE BRUMAVÉU',description:'Uma dívida de gratidão',options:[['rest','Descansar na estalagem'],['forest','Explorar novamente']]}
};
export const getScene=s=>scenes[s.scene]||scenes.tavern;
export function add(s,text,type='narrator'){s.log.push({id:s.nextId++,type,text}); if(s.log.length>100)s.log.shift();}
export function createCharacter(name,race,cls,background=''){
 const c=classes[cls],r=races[race],stats=Object.fromEntries(keys.map((k,i)=>[k,c.stats[i]+(r.bonus[k]||0)])),hp=c.hp+mod(stats.CON);
 const s={version:1,name:name.trim()||'Aventureiro',race,cls,background,stats,hp,maxHp:hp,ac:c.ac,level:1,xp:0,gold:15,potions:2,focus:2,scene:'tavern',enemy:null,turn:0,nextId:1,log:[],flags:{quest:false,forestClear:false,relic:false,clue:false,ruinClear:false},loot:[],lastRoll:null};
 add(s,'A chuva bate contra as janelas da estalagem. O cheiro de madeira úmida e cerveja amarga paira no ar. Ao fundo, uma estalajadeira observa você com inquietação. Há dias, uma luz azul pulsa nas ruínas da antiga torre — e viajantes não retornam do bosque.');
 add(s,'“Se procura trabalho, forasteiro, talvez possa nos ajudar. A estrada para a vigília não é mais segura.”','npc');
 return ensure(s);
}
function xp(s,n){
 s.xp+=n;
 if(s.xp>=levelCost(s))add(s,'Experiência suficiente para evoluir! Abra a ficha e selecione Subir de nível.','system');
}
function test(s,id){
 const {skill,dc,bonus}=actionCheck(s,id),d=roll(),total=d+bonus; s.lastRoll={die:20,value:d,bonus,total,label:skill,dc,success:total>=dc};
 add(s,skill+': d20 ('+d+') '+signed(bonus)+' = '+total+' · CD '+dc+' — '+(total>=dc?'Sucesso':'Falha'),'roll');return total>=dc;
}

function startBattle(s){
 if(s.scene==='forest'&&s.flags.forestClear){add(s,'O bosque está mais silencioso agora. A trilha até a torre está livre.');s.scene='ruins';return;}
 if(s.scene==='ruins'&&s.flags.ruinClear){add(s,'A criatura já foi derrotada. O altar permanece à sua espera.');return;}
 s.enemy=s.scene==='forest'?{name:'Lobo corrompido',hp:14,maxHp:14,ac:12,attack:3,die:6,reward:45,gold:8}:{name:'Sentinela de cinzas',hp:21,maxHp:21,ac:13,attack:3,die:6,reward:70,gold:12};
 s.turn=1;add(s,s.enemy.name+' surge das sombras! Prepare-se para o combate.','combat');
}
function enemyTurn(s,defend=false){
 const e=s.enemy;if(!e)return;
 const n=roll(),total=n+e.attack,ac=s.ac+(defend?4:0);
 if(n===20||(n!==1&&total>=ac)){const dmg=(roll(e.die)+(n===20?roll(e.die):0));s.hp=Math.max(0,s.hp-dmg);add(s,e.name+' ataca ('+total+') e causa '+dmg+' de dano.','combat');}else add(s,e.name+' erra o ataque ('+total+' contra CA '+ac+').','combat');
 if(s.hp===0){add(s,'Você caiu em combate. A aventura terminou. Você pode iniciar outra jornada.','system');}else s.turn++;
}
function win(s){const e=s.enemy;add(s,'Vitória! +'+e.reward+' XP e '+e.gold+' moedas de ouro.','system');s.gold+=e.gold;xp(s,e.reward);s.enemy=null;s.turn=0;
 if(s.scene==='forest'){s.flags.forestClear=true;s.loot.push('Presa corrompida');s.scene='ruins';add(s,'Entre as raízes, você encontra um caminho para as ruínas. Uma pulsação azul atrai seu olhar.');}
 else{s.flags.ruinClear=true;s.loot.push('Fragmento de obsidiana');add(s,'A sentinela desaba. No centro das ruínas, o altar finalmente se revela.');}
}
export function options(s){
 if(s.hp===0)return [];
 if(s.enemy)return [['attack','Atacar com '+weapon(s).name],['special',classes[s.cls].skill+' ('+s.focus+'/2 foco)'],['defend','Defender (+4 CA)'],['potion','Beber poção ('+s.potions+')'],['flee','Tentar fugir']];
 if(s.scene==='forest'&&s.flags.forestClear)return [['ruins','Seguir para as ruínas'],['tavern','Retornar à estalagem']];
 if(s.scene==='ruins'&&s.flags.relic)return [
 ...(!s.flags.altarExamined?[['altarInvestigate','Antes de partir, observar o altar e procurar vestígios sobre a origem da maldição.']]:[]),
 ...(!s.flags.altarRite?[['altarReligion','Examinar as inscrições religiosas e tentar compreender o propósito do altar.']]:[]),
 ['ending','Retornar à vila para entregar a relíquia a Mira.'],['forest','Deixar as ruínas e voltar ao bosque.']];
 return getScene(s).options.filter(([id])=>!s.npcAttempts?.[id]||!['intimidate','deceive','persuade','insight','religion','orlanThreat','orlanPersuade'].includes(id));
}
function actionCore(s,id){
 if(s.hp===0)return;
 if(s.enemy){
 if(id==='attack'||id==='special'){
 const c=weapon(s),special=id==='special';if(special&&s.focus<=0){add(s,'Você não possui foco suficiente.','system');return;}
 if(special)s.focus--;const d=roll(),bonus=mod(s.stats[c.attr])+proficiency(s),total=d+bonus;s.lastRoll={die:20,value:d,bonus,total,label:special?classes[s.cls].skill:'Ataque'};
 if(d===20||(d!==1&&total>=s.enemy.ac)){const dmg=Math.max(1,roll(c.die)+(d===20?roll(c.die):0)+mod(s.stats[c.attr])+(special?roll(6):0)+(c.haste&&s.talents.includes('Mestre de armas de haste')?1:0));s.enemy.hp=Math.max(0,s.enemy.hp-dmg);add(s,'Ataque: '+d+' '+signed(bonus)+' = '+total+' · '+(d===20?'Crítico! ':'')+dmg+' de dano.','roll');if(s.enemy.hp===0){win(s);return;}}
 else add(s,'Ataque: '+total+' contra CA '+s.enemy.ac+' — errou.','roll');enemyTurn(s);return;
 }
 if(id==='defend'){add(s,'Você assume uma postura defensiva.','combat');enemyTurn(s,true);return;}
 if(id==='potion'){if(s.potions<=0){add(s,'Não há poções restantes.','system');return;}heal(s);enemyTurn(s);return;}
 if(id==='flee'){if(test(s,'flee')){s.enemy=null;s.turn=0;s.scene=s.scene==='ruins'?'forest':'tavern';add(s,'Você escapou e encontrou abrigo.');}else enemyTurn(s);return;}
 add(s,'Durante o combate, escolha atacar, usar habilidade, defender, beber poção ou fugir.','system');return;
 }
 switch(id){
 case 'talk':s.flags.quest=true;if(!s.npcAttempts.talk){relation(s,'mira',5,'Conversou sobre a missão.');s.npcAttempts.talk=true;}add(s,'“Leve a relíquia da torre até mim”, diz Mira. “A luz começou quando uma pedra antiga foi desenterrada. Traga-a de volta e terá sua recompensa.”','npc');break;
 case 'intimidate':case 'deceive':case 'persuade':case 'insight':case 'orlanThreat':case 'orlanPersuade':{
 const who=id.startsWith('orlan')?'orlan':'mira';if(s.npcAttempts[id]){add(s,'Essa abordagem já foi tentada. Escolha outra.','system');break;}s.npcAttempts[id]=true;
 const ok=test(s,id);
 if(id==='insight'){if(ok){add(s,'Você percebe que Mira teme a torre, mas não parece mentir.');relation(s,who,0,'Você observou sinais de medo genuíno.');}else add(s,'É difícil ler a expressão de Mira.');break;}
 const threatening=id==='intimidate'||id==='orlanThreat',lying=id==='deceive';
 relation(s,who,threatening?(ok?-10:-20):lying?(ok?5:-20):(ok?20:-5),(ok?'Sucesso':'Falha')+' em '+actionCheck(s,id).skill+'.');
 if(ok){s.flags.quest=true;s.flags.clue=true;add(s,(who==='mira'?'Mira':'Orlan')+': “O símbolo do corvo é a chave. Grave-o na memória.”'+(threatening?' A informação foi arrancada sob pressão.':''),'npc');xp(s,10);}
 else add(s,(who==='mira'?'Mira':'Orlan')+' não cede à sua abordagem. A relação foi afetada.','npc');break;}
 case 'church':s.scene='church';meet(s,'orlan');add(s,'Na capela, Irmão Orlan acende uma vela diante do altar. Ele ergue os olhos quando você se aproxima.');break;
 case 'orlanTalk':if(!s.npcAttempts.orlanTalk){relation(s,'orlan',5,'Conversou sobre a torre.');s.npcAttempts.orlanTalk=true;}add(s,'Orlan: “A vigília era um santuário, antes que as cinzas a tomassem.”','npc');break;
 case 'religion':if(!s.npcAttempts.religion){s.npcAttempts.religion=true;if(test(s,id)){s.flags.clue=true;relation(s,'orlan',15,'Reconheceu o símbolo sagrado.');xp(s,15);add(s,'O corvo representa a passagem entre a vida e a morte. Você compreende a chave das runas.');}else add(s,'O símbolo permanece enigmático.');}else add(s,'Você já examinou o altar.','system');break;
 case 'investigate':if(!s.flags.clue){if(test(s,'investigate')){s.flags.clue=true;add(s,'Você encontra uma anotação: as runas respondem a quem conhece o símbolo do corvo.');}else add(s,'A tinta está borrada. Talvez uma nova observação revele algo.');}else add(s,'O símbolo do corvo está registrado no seu diário.');break;
 case 'forest':s.scene='forest';add(s,'Você atravessa o portão e entra no bosque. Galhos estalam sob seus pés; um rosnado ecoa na névoa.');break;
 case 'tracks':if(test(s,'tracks')){add(s,'Pegadas levam ao abrigo de uma fera. Você encontra uma bolsa abandonada.');if(!s.flags.foundPotion){s.potions++;s.flags.foundPotion=true;add(s,'+1 Poção de cura.','system');}}else add(s,'As marcas desaparecem sob a chuva.');break;
 case 'sneak':if(test(s,'sneak')){s.scene='ruins';add(s,'Você contorna a criatura sem ser percebido e alcança as ruínas da torre.');}else startBattle(s);break;
 case 'fight':startBattle(s);break;
 case 'ruins':s.scene='ruins';add(s,'Você chega ao altar, cercado por pedras cobertas de cinzas.');break;
 case 'rune':if(s.flags.relic){add(s,'A relíquia já está com você.');break;}if(s.flags.ruinClear||test(s,'rune')){s.flags.relic=true;s.loot.push('Relíquia do Corvo');xp(s,25);add(s,'As runas perdem o brilho. Você recolhe a Relíquia do Corvo. A maldição começa a se dissipar.','system');}else{add(s,'O altar desperta algo antigo.');startBattle(s);}break;
 case 'altarInvestigate':if(s.flags.altarExamined)break;s.flags.altarExamined=true;if(test(s,id)){s.flags.altarTrace=true;xp(s,10);add(s,'Você encontra restos de cera escura e vestígios de um ritual recente. A maldição não surgiu por acaso.');}else add(s,'A poeira e as cinzas ocultam qualquer vestígio útil.');break;
 case 'altarReligion':if(s.flags.altarRite)break;s.flags.altarRite=true;if(test(s,id)){s.flags.altarLore=true;xp(s,10);add(s,'Você reconhece uma inscrição de proteção funerária. O santuário originalmente protegia os vivos, não os ameaçava.');}else add(s,'As inscrições estão desgastadas demais para você compreender seu significado.');break;
 case 'ending':if(!s.flags.relic){add(s,'Você ainda precisa recuperar a relíquia.');break;}s.scene='ending';if(!s.flags.complete){s.flags.complete=true;s.flags.quest=true;relation(s,'mira',40,'Entregou a relíquia e salvou Brumavéu.');s.loot=s.loot.filter(i=>i!=='Relíquia do Corvo');s.gold+=35;xp(s,45);add(s,'Mira recebe a relíquia com alívio. “Brumavéu não esquecerá sua coragem.” Você recebe 35 moedas. Missão concluída!','system');}else add(s,'Mira lhe dá as boas-vindas.');break;
 case 'tavern':s.scene=s.flags.complete?'ending':'tavern';add(s,'Você retorna à estalagem. O calor da lareira afasta o frio do bosque.');break;
 case 'rest':if(s.scene!=='tavern'&&s.scene!=='ending'){add(s,'Não é seguro descansar aqui.');break;}s.hp=s.maxHp;s.focus=2;add(s,'Você descansa junto à lareira. Vida e foco restaurados.','system');break;
 case 'potion':if(s.potions>0)heal(s);else add(s,'Você não tem poções.','system');break;
 default:add(s,'O mestre simulado não reconheceu essa ação. Tente uma das opções disponíveis ou use palavras como conversar, investigar, atacar, fugir ou descansar.','system');
 }
}
function heal(s){s.potions--;const n=Math.min(s.maxHp-s.hp,roll(6)+3);s.hp+=n;add(s,'Você bebe uma poção e recupera '+n+' PV.','system');}
export function execute(s,id,label){if(s.hp===0)return s;ensure(s);add(s,label||id,'player');actionCore(s,id);return s;}
export function manualRoll(s,sides){const value=roll(sides);s.lastRoll={die:sides,value,bonus:0,total:value,label:'Rolagem livre'};add(s,'Rolagem livre de d'+sides+': '+value+'. Não altera a aventura.','roll');return value;}
